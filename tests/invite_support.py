"""Isolated PocketBase and SMTP capture shared by invite tests and local proofs."""
import json
import os
from pathlib import Path
import shutil
import socket
import socketserver
import subprocess
import tempfile
import threading
import time
import urllib.error
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
OWNER_ID = 'owner0000000000'
ADMIN = ('invite-admin@test.local', 'invite-admin-password-123')
PASSWORD = 'friend-password-123'


def call(base, method, path, body=None, token=None, headers=None):
    request = urllib.request.Request(base + path, method=method,
        data=None if body is None else json.dumps(body).encode(),
        headers={'Content-Type': 'application/json', **({'Authorization': token} if token else {}), **(headers or {})})
    try:
        response = urllib.request.urlopen(request)
    except urllib.error.HTTPError as error:
        response = error
    with response:
        raw = response.read()
        result = json.loads(raw) if raw else None
        proof = os.environ.get('PROOF_IDENTIFIERS')
        if proof and method == 'POST' and response.code < 300 and isinstance(result, dict):
            identifier = result.get('id') or result.get('record', {}).get('id')
            if identifier:
                with open(proof, 'a') as log:
                    log.write(json.dumps({'endpoint': path, 'id': identifier,
                        'cleanup': 'isolated PocketBase directory removed'}) + '\n')
        return response.code, result


class SMTP(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True

    def __init__(self):
        self.messages = []
        self.fail = False
        super().__init__(('127.0.0.1', 0), SMTPHandler)
        threading.Thread(target=self.serve_forever, daemon=True).start()


class SMTPHandler(socketserver.StreamRequestHandler):
    def handle(self):
        self.wfile.write(b'220 local capture\r\n')
        while line := self.rfile.readline():
            verb = line.split(b' ', 1)[0].strip().upper()
            if verb in (b'EHLO', b'HELO'):
                reply = b'250-localhost\r\n250 8BITMIME\r\n'
            elif verb == b'DATA':
                if self.server.fail:
                    self.wfile.write(b'451 capture failure\r\n'); continue
                self.wfile.write(b'354 send message\r\n')
                parts = []
                while (part := self.rfile.readline()) not in (b'.\r\n', b''):
                    parts.append(part)
                self.server.messages.append(b''.join(parts))
                reply = b'250 captured\r\n'
            elif verb == b'QUIT':
                self.wfile.write(b'221 bye\r\n'); return
            else:
                reply = b'250 OK\r\n'
            self.wfile.write(reply)


class LocalPB:
    def __init__(self, owner=OWNER_ID, limits=False, migrations=None):
        self.directory = Path(tempfile.mkdtemp(prefix='mushaf-invite-'))
        self.smtp = SMTP()
        with socket.socket() as probe:
            probe.bind(('127.0.0.1', 0)); self.port = probe.getsockname()[1]
        self.base = f'http://127.0.0.1:{self.port}'
        self.env = {**os.environ, 'MUSHAF_OWNER_USER_ID': owner}
        self.args = [f'--dir={self.directory}/data',
            f'--migrationsDir={migrations or ROOT / "server/pb_migrations"}',
            f'--hooksDir={ROOT}/server/pb_hooks']
        self.binary = os.environ['PB_BIN']
        subprocess.run([self.binary, 'migrate', 'up', *self.args], check=True, capture_output=True, env=self.env)
        subprocess.run([self.binary, 'superuser', 'upsert', *ADMIN, self.args[0]], check=True, capture_output=True)
        self.start()
        self.admin = self.request('POST', '/api/collections/_superusers/auth-with-password',
            {'identity': ADMIN[0], 'password': ADMIN[1]})[1]['token']
        self.user(OWNER_ID, 'owner@test.local')
        self.owner_token = self.login('owner@test.local')
        self.settings({'smtp': {'enabled': True, 'host': '127.0.0.1',
            'port': self.smtp.server_address[1], 'tls': False},
            'rateLimits': {'enabled': limits}})

    def start(self):
        self.log = open(self.directory / 'server.log', 'ab')
        self.process = subprocess.Popen([self.binary, 'serve', '--automigrate=false',
            f'--http=127.0.0.1:{self.port}', *self.args],
            stdout=self.log, stderr=self.log, env=self.env)
        for _ in range(100):
            try:
                urllib.request.urlopen(self.base + '/api/health'); return
            except OSError:
                time.sleep(.05)
        raise RuntimeError(f'PocketBase did not start: {self.directory}/server.log')

    def stop(self):
        self.process.terminate(); self.process.wait(timeout=10); self.log.close()

    def close(self):
        ledger = Path(os.environ.get('PROOF_IDENTIFIERS', ROOT / 'docs/runs/shots/invite-proof-identifiers.jsonl'))
        ledger.parent.mkdir(parents=True, exist_ok=True)
        with ledger.open('a') as output:
            for collection in ['users', '_superusers', 'invites']:
                status, result = self.request('GET', f'/api/collections/{collection}/records?perPage=100', token=self.admin)
                if status == 200:
                    for record in result['items']:
                        output.write(json.dumps({'collection': collection, 'id': record['id'],
                            'tokens': 'auth/verification/reset by record ID and purpose; no values retained',
                            'cleanup': 'isolated data directory removed after process shutdown'}) + '\n')
        self.stop(); self.smtp.shutdown(); self.smtp.server_close(); shutil.rmtree(self.directory)

    def request(self, method, path, body=None, token=None, headers=None):
        return call(self.base, method, path, body, token, headers)

    def settings(self, body):
        status, result = self.request('PATCH', '/api/settings', body, self.admin)
        assert status == 200, result

    def user(self, identifier=None, email=None):
        body = {'email': email or f'{time.time_ns()}@test.local', 'password': PASSWORD,
            'passwordConfirm': PASSWORD, 'verified': True}
        if identifier: body['id'] = identifier
        status, result = self.request('POST', '/api/collections/users/records', body, self.admin)
        assert status == 200, result
        return result

    def login(self, email, password=PASSWORD):
        status, result = self.request('POST', '/api/collections/users/auth-with-password',
            {'identity': email, 'password': password})
        assert status == 200, result
        return result['token']

    def invite(self):
        return self.request('POST', '/api/mushaf/invites', {}, self.owner_token)

    def signup(self, code, email=None, **extra):
        return self.request('POST', '/api/mushaf/signup', {'code': code, 'name': 'صديق',
            'email': email or f'{time.time_ns()}@test.local', 'password': PASSWORD, **extra})
