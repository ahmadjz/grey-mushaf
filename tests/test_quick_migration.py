"""Upgrade existing PocketBase actions, rather than only testing a fresh schema."""
import json
import os
from pathlib import Path
import shutil
import sqlite3
import subprocess
import uuid

import pytest

ROOT = Path(__file__).resolve().parents[1]
PB_BIN = os.environ.get('PB_BIN')
pytestmark = pytest.mark.skipif(not PB_BIN, reason='set PB_BIN to PocketBase 0.40')


def test_quick_migration_preserves_existing_actions_and_owner_rules(tmp_path):
    legacy = tmp_path / 'legacy_migrations'
    legacy.mkdir()
    for migration in (ROOT / 'server/pb_migrations').glob('*.js'):
        if migration.name != '1796500000_quick_kind.js':
            shutil.copy(migration, legacy)
    data = tmp_path / 'pb_data'

    def migrate(directory):
        subprocess.run([PB_BIN, 'migrate', 'up', f'--dir={data}',
                        f'--migrationsDir={directory}'], check=True, capture_output=True)

    migrate(legacy)
    tables = ['plan_actions', 'day_log_actions']
    with sqlite3.connect(data / 'data.db') as db:
        before_rules = db.execute(
            "SELECT name, listRule, viewRule, createRule, updateRule, deleteRule "
            "FROM _collections WHERE name IN ('plan_actions', 'day_log_actions') ORDER BY name"
        ).fetchall()
        for table in tables:
            # Migration-only fixture: SQLite rows need no live auth session.
            fields = {'id': uuid.uuid4().hex[:15], 'user': 'migration-owner',
                      'uuid': str(uuid.uuid4()), 'device': str(uuid.uuid4()),
                      'created_at': 100, 'seq': 3, 'kind': 'review',
                      'data': json.dumps({'removed': True} if table == 'plan_actions' else {'pages': [10]})}
            if table == 'day_log_actions':
                fields['date'] = '2026-12-06'
            db.execute(f"INSERT INTO {table} ({','.join(fields)}) VALUES ({','.join('?' for _ in fields)})", list(fields.values()))
        before = {table: db.execute(f'SELECT * FROM {table}').fetchall() for table in tables}
        identifiers = {table: db.execute(f'SELECT id, uuid FROM {table}').fetchall() for table in tables}
    migrate(ROOT / 'server/pb_migrations')
    migrate(ROOT / 'server/pb_migrations')  # Applied migrations are not applied twice.
    with sqlite3.connect(data / 'data.db') as db:
        for table in tables:
            assert db.execute(f'SELECT * FROM {table}').fetchall() == before[table]
            fields = json.loads(db.execute('SELECT fields FROM _collections WHERE name = ?', (table,)).fetchone()[0])
            kinds = next(field['values'] for field in fields if field['name'] == 'kind')
            assert kinds == (['review', 'hifz', 'quick'] if table == 'plan_actions' else ['review', 'hifz', 'recent', 'quick'])
        assert db.execute(
            "SELECT name, listRule, viewRule, createRule, updateRule, deleteRule "
            "FROM _collections WHERE name IN ('plan_actions', 'day_log_actions') ORDER BY name"
        ).fetchall() == before_rules
    proof = os.environ.get('PROOF_IDENTIFIERS')
    if proof:
        with open(proof, 'a') as log:
            for table, rows in identifiers.items():
                log.write(json.dumps({'collection': table, 'id': rows[0][0], 'uuid': rows[0][1], 'cleanup': 'pytest temporary directory removed'}) + '\n')
    shutil.rmtree(data)
    shutil.rmtree(legacy)
