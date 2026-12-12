#!/usr/bin/env python3
"""Root-only Telegram release mirror. Run only after the website PATCH succeeds.

System Python first saves retry input; the fixed venv then sends it. The caller must
bound this entire process with timeout (including the shared lock and worker exec).
"""
import argparse
import asyncio
from contextlib import contextmanager
import fcntl
import hashlib
import json
import logging
import os
from pathlib import Path
import re
import secrets
import shutil
import stat
import sys
import tempfile

STATE = Path('/opt/pocketbase-mushaf/telegram')
CREDENTIALS = Path('/opt/pocketbase-mushaf/telegram.env')
PYTHON = Path('/opt/pocketbase-mushaf/telegram-venv/bin/python')
TRUST_ROOT = Path('/')
OWNER = 0
CHANNEL = '@thabit_mushaf'
BOT = 'thabit_mushaf_bot'
VERSION = re.compile(r'^\d{1,4}\.\d{1,4}\.\d{1,4}$')


def secure(path, private=False, directory=False):
    """lstat every parent; nothing untrusted can replace a checked leaf."""
    path = Path(path).absolute()
    for parent in reversed(path.parents):
        if parent == TRUST_ROOT or TRUST_ROOT in parent.parents:
            info = parent.lstat()
            if not stat.S_ISDIR(info.st_mode) or info.st_uid != OWNER or info.st_mode & 0o022:
                raise ValueError('unsafe parent')
    info = path.lstat()
    kind = stat.S_ISDIR if directory else stat.S_ISREG
    if not kind(info.st_mode) or info.st_uid != OWNER or info.st_mode & (0o077 if private else 0o022):
        raise ValueError('unsafe path')


def private_dir(path):
    if not path.exists() and not path.is_symlink():
        secure(path.parent, directory=True)
        path.mkdir(mode=0o700)
        sync_directory(path.parent)
    secure(path, private=True, directory=True)


def read_private(path):
    secure(path, private=True)
    with os.fdopen(os.open(path, os.O_RDONLY | os.O_NOFOLLOW), encoding='utf-8') as source:
        return source.read()


def digest(path):
    with open(path, 'rb') as source:
        return hashlib.file_digest(source, 'sha256').hexdigest()


def check_runtime_files():
    secure(STATE, private=True, directory=True)
    for suffix in ['bot.session', 'bot.session-journal', 'bot.session-wal', 'bot.session-shm', 'post.lock']:
        path = STATE / suffix
        if path.exists() or path.is_symlink():
            secure(path, private=True)


@contextmanager
def locked():
    private_dir(STATE)
    check_runtime_files()
    fd = os.open(STATE / 'post.lock', os.O_CREAT | os.O_RDWR | os.O_NOFOLLOW, 0o600)
    with os.fdopen(fd, 'w') as lock:
        secure(STATE / 'post.lock', private=True)
        fcntl.flock(lock, fcntl.LOCK_EX)
        yield


def save_record(folder, record):
    path = folder / 'record.json'
    if path.exists() or path.is_symlink():
        secure(path, private=True)
    fd, temporary = tempfile.mkstemp(prefix='.record-', dir=folder)
    try:
        with os.fdopen(fd, 'w', encoding='utf-8') as output:
            json.dump(record, output, ensure_ascii=False)
            output.flush()
            os.fsync(output.fileno())
        os.replace(temporary, path)
        sync_directory(folder)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def sync_directory(path):
    fd = os.open(path, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    try:
        os.fsync(fd)
    finally:
        os.close(fd)


def build_caption(entry):
    changes = entry['changes']
    if not changes or not all(isinstance(item, str) and item.strip() for item in changes):
        raise ValueError('missing Arabic notes')
    header = f"مصحف التثبيت — الإصدار {entry['version']}\n{entry['date']}\n\nما الجديد:\n"
    footer = '\n\nالتحميل وسجل التغييرات:\nhttps://mushaf.ahmadjz.tech/app'
    lines = []
    for change in changes:
        candidate = header + '\n'.join([*lines, '• ' + change])
        if len((candidate + '\nبقية التغييرات في الرابط أدناه' + footer).encode('utf-16-le')) // 2 > 1024:
            lines.append('بقية التغييرات في الرابط أدناه')
            break
        lines.append('• ' + change)
    return header + '\n'.join(lines) + footer


def payload(version, apk, changelog):
    if not VERSION.fullmatch(version):
        raise ValueError('invalid version')
    entries = json.loads(Path(changelog).read_text(encoding='utf-8'))
    selected = [entry for entry in entries if entry['version'] == version]
    if len(selected) != 1:
        raise ValueError('missing or duplicate version')
    return {'version': version, 'sha256': digest(apk), 'caption': build_caption(selected[0]), 'channel': CHANNEL}


def payload_hash(record):
    fields = {key: record[key] for key in ['version', 'sha256', 'caption', 'channel']}
    return hashlib.sha256(json.dumps(fields, sort_keys=True, ensure_ascii=False).encode()).hexdigest()


def existing_release(folder, expected):
    path = folder / 'record.json'
    if path.exists() or path.is_symlink():
        record = json.loads(read_private(path))
        if (any(record[key] != value for key, value in expected.items())
                or payload_hash(record) != record['payload_sha256']):
            raise ValueError('release payload changed')
        secure(folder / 'release.apk', private=True)
        if digest(folder / 'release.apk') != record['sha256']:
            raise ValueError('saved APK changed')
        return record
    return None


def check_publication(version, apk, changelog):
    """Check a recorded version before website mutation; no runtime/authentication needed."""
    expected = payload(version, apk, changelog)
    with locked():
        existing_release(STATE / 'releases' / version, expected)


def prepare(version, apk, changelog):
    expected = payload(version, apk, changelog)
    with locked():
        private_dir(STATE / 'releases')
        folder = STATE / 'releases' / version
        private_dir(folder)
        record = existing_release(folder, expected)
        if record is not None:
            return record, folder
        # A partial copy never becomes a prepared record. Original publisher input survives failure.
        fd, temporary = tempfile.mkstemp(prefix='.apk-', dir=folder)
        try:
            with os.fdopen(fd, 'wb') as output, open(apk, 'rb') as source:
                shutil.copyfileobj(source, output)
                output.flush()
                os.fsync(output.fileno())
            if digest(temporary) != expected['sha256']:
                raise ValueError('APK changed while copying')
            os.replace(temporary, folder / 'release.apk')
            record = {**expected, 'payload_sha256': payload_hash(expected),
                      'random_id': secrets.randbelow(2**63 - 1) + 1, 'status': 'prepared'}
            save_record(folder, record)
            sync_directory(folder.parent)
            return record, folder
        finally:
            if os.path.exists(temporary):
                os.unlink(temporary)


def load_credentials():
    values = {}
    for line in read_private(CREDENTIALS).splitlines():
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        key, value = line.split('=', 1)
        if key in values:
            raise ValueError('duplicate credential')
        value = value.strip()
        if value[:1] in ('"', "'"):
            if len(value) < 2 or value[-1] != value[0]:
                raise ValueError('unbalanced credential quotes')
            value = value[1:-1]
        values[key] = value
    if set(values) != {'TELEGRAM_BOT_TOKEN', 'TELEGRAM_API_ID', 'TELEGRAM_API_HASH', 'TELEGRAM_CHANNEL'}:
        raise ValueError('credential keys')
    if not re.fullmatch(r'[1-9]\d*:[A-Za-z0-9_-]+', values['TELEGRAM_BOT_TOKEN']):
        raise ValueError('bot token')
    if not re.fullmatch(r'[1-9]\d*', values['TELEGRAM_API_ID']):
        raise ValueError('API id')
    if not re.fullmatch(r'[a-fA-F0-9]{32}', values['TELEGRAM_API_HASH']):
        raise ValueError('API hash')
    if values['TELEGRAM_CHANNEL'] != CHANNEL:
        raise ValueError('channel changed')
    return values


async def send_media(client, peer, record, apk):
    """Re-upload expired handles, but always reuse the durable message random_id."""
    from telethon import functions, types
    uploaded = await client.upload_file(str(apk))
    media = types.InputMediaUploadedDocument(
        file=uploaded, mime_type='application/vnd.android.package-archive', force_file=True,
        attributes=[types.DocumentAttributeFilename(f"mushaf-{record['version']}.apk")])
    result = await client(functions.messages.SendMediaRequest(
        peer=peer, media=media, message=record['caption'], random_id=record['random_id'], entities=[]))
    for update in result.updates:
        if isinstance(update, types.UpdateMessageID) and update.random_id == record['random_id']:
            return update.id
    # RANDOM_ID_DUPLICATE or a missing mapping is pending, never fabricated confirmation.
    raise ValueError('no message mapping')


async def deliver(record, folder, credentials):
    logging.disable(logging.CRITICAL)
    from telethon import TelegramClient
    check_runtime_files()
    client = TelegramClient(str(STATE / 'bot.session'), int(credentials['TELEGRAM_API_ID']),
                            credentials['TELEGRAM_API_HASH'], request_retries=0,
                            connection_retries=1, timeout=15, flood_sleep_threshold=0)
    try:
        await client.connect()
        if not await client.is_user_authorized():
            await client.sign_in(bot_token=credentials['TELEGRAM_BOT_TOKEN'])
        me = await client.get_me()
        if not me.bot or me.username != BOT or me.id != int(credentials['TELEGRAM_BOT_TOKEN'].split(':')[0]):
            raise ValueError('unexpected bot session')
        peer = await client.get_input_entity(CHANNEL)
        identity = {'bot_id': me.id, 'channel_id': peer.channel_id}
        if any(key in record and record[key] != value for key, value in identity.items()):
            raise ValueError('destination identity changed')
        record.update(identity, status='sending')
        save_record(folder, record)
        return await send_media(client, peer, record, folder / 'release.apk')
    finally:
        await client.disconnect()
        check_runtime_files()


def attempt(version):
    if not VERSION.fullmatch(version):
        raise ValueError('invalid version')
    with locked():
        folder = STATE / 'releases' / version
        record = json.loads(read_private(folder / 'record.json'))
        credentials = load_credentials()
        secure(folder / 'release.apk', private=True)
        if (record['version'] != version or record['channel'] != credentials['TELEGRAM_CHANNEL']
                or digest(folder / 'release.apk') != record['sha256']
                or payload_hash(record) != record['payload_sha256']
                or ('bot_id' in record and record['bot_id'] != int(credentials['TELEGRAM_BOT_TOKEN'].split(':')[0]))):
            raise ValueError('retry payload changed')
        if record['status'] == 'confirmed':
            return
        message_id = asyncio.run(deliver(record, folder, credentials))
        record.update(status='confirmed', message_id=message_id)
        save_record(folder, record)


def check_dependencies(expected):
    secure(STATE / 'requirements.txt')
    installed = read_private(STATE / 'requirements.sha256').strip()
    if digest(STATE / 'requirements.txt') != installed or (expected and installed != expected):
        raise ValueError('runtime dependencies differ from release')


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--version')
    parser.add_argument('--apk', type=Path)
    parser.add_argument('--changelog', type=Path)
    parser.add_argument('--retry')
    parser.add_argument('--expected-lock')
    parser.add_argument('--dry-run', action='store_true')
    parser.add_argument('--check-publication', action='store_true')
    parser.add_argument('--worker', action='store_true', help=argparse.SUPPRESS)
    args = parser.parse_args(argv)
    previous_umask = os.umask(0o077)
    try:
        if bool(args.retry) == bool(args.version) or (args.version and not (args.apk and args.changelog)):
            raise ValueError('provide release input or --retry')
        version = args.retry or args.version
        if args.check_publication:
            if args.retry or args.worker or args.dry_run:
                raise ValueError('publication check requires original inputs')
            check_publication(version, args.apk, args.changelog)
            return 0
        if args.dry_run:
            if args.retry:
                raise ValueError('dry-run requires original inputs')
            payload(version, args.apk, args.changelog)
            print('telegram dry run: no state, authentication or upload')
            return 0
        if args.version:
            prepare(version, args.apk, args.changelog)
        check_dependencies(args.expected_lock)
        if not args.worker:
            # Always execute this fixed deployed file in the isolated venv, never an uploaded script.
            secure(STATE / 'post_telegram.py')
            os.execve(PYTHON, [str(PYTHON), '-I', str(STATE / 'post_telegram.py'), '--worker', '--retry', version,
                              '--expected-lock', digest(STATE / 'requirements.txt')],
                      {key: value for key, value in os.environ.items() if not key.startswith('PYTHON')})
        attempt(version)
        print(f'telegram mirror confirmed {version}')
        return 0
    except Exception:
        # Telethon exception text/reprs can contain the bot token or API hash.
        print('telegram mirror pending; check channel if acknowledgement was lost, then --retry VERSION', file=sys.stderr)
        return 1
    finally:
        os.umask(previous_umask)


if __name__ == '__main__':
    raise SystemExit(main())
