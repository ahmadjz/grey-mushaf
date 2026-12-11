"""Destructive migration must refuse every invite before mutating any state."""
import json
import os
import shutil
import sqlite3
import subprocess
import uuid
import pytest
from invite_support import ROOT, LocalPB

pytestmark = pytest.mark.skipif(not os.environ.get('PB_BIN'), reason='set PB_BIN')
MIGRATION = '1797000000_open_signup.js'

@pytest.mark.parametrize('invite', [None, 'unused', 'expired', 'used'])
def test_upgrade_is_atomic_and_preserves_settings(tmp_path, invite):
    legacy = tmp_path / 'legacy'; legacy.mkdir()
    for path in (ROOT / 'server/pb_migrations').glob('*.js'):
        if path.name < '1797000000': shutil.copy(path, legacy)
    pb = LocalPB(migrations=legacy)
    try:
        pb.settings({'meta': {'appURL':'https://preserved.test'}})
        if invite:
            record = {'code_hash':'a'*64, 'created_by':'owner0000000000',
                'expires_at':'2000-01-01 00:00:00Z' if invite == 'expired' else '2099-01-01 00:00:00Z'}
            if invite == 'used': record.update(used_by='owner0000000000', used_at='2026-01-01 00:00:00Z')
            assert pb.request('POST','/api/collections/invites/records', record, pb.admin)[0] == 200
        before_settings = pb.request('GET','/api/settings',token=pb.admin)[1]
        before_users = pb.request('GET','/api/collections/users',token=pb.admin)[1]
        pb.stop()
        def snapshot():
            with sqlite3.connect(pb.directory / 'data/data.db') as db:
                return {name: db.execute(f'SELECT * FROM {name}').fetchall()
                    for name in ['users','_collections','_params','_migrations','invites']}
        before = snapshot()
        result = subprocess.run([pb.binary,'migrate','up',pb.args[0],
            '--migrationsDir='+str(ROOT/'server/pb_migrations')], capture_output=True)
        pb.start()
        if invite:
            assert result.returncode != 0
            assert b'invite' in result.stdout.lower() + result.stderr.lower()
            assert snapshot() == before
        else:
            assert result.returncode == 0, result.stderr
            pb.args[1] = '--migrationsDir='+str(ROOT/'server/pb_migrations')
            after = pb.request('GET','/api/settings',token=pb.admin)[1]
            users = pb.request('GET','/api/collections/users',token=pb.admin)[1]
            assert after['smtp'] == before_settings['smtp']
            assert after['meta'] == before_settings['meta']
            expected_limits = dict(before_settings['rateLimits'])
            expected_limits['rules'] = [r for r in expected_limits['rules'] if r['label'] != 'POST /api/mushaf/invites']
            assert after['rateLimits'] == expected_limits
            assert users['authRule'] == '' and users['createRule'] is None and users['deleteRule'] is None
            for key in ['fields','resetPasswordTemplate','listRule','viewRule','updateRule','manageRule']:
                assert users[key] == before_users[key]
            assert pb.request('GET','/api/collections/invites',token=pb.admin)[0] == 404
            with sqlite3.connect(pb.directory/'data/data.db') as db:
                assert db.execute('SELECT count(*) FROM _migrations WHERE file=?',(MIGRATION,)).fetchone()[0] == 1
    finally:
        pb.close()
