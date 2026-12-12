#!/usr/bin/env python3
"""Verify and mirror one published tutorial using the VPS Telegram runtime."""

import argparse
import asyncio
from contextlib import nullcontext
import hashlib
import html
import importlib.util
import json
import logging
import math
import os
from pathlib import Path
import re
import sys
import tempfile

MEDIA = Path('/srv/mushaf.ahmadjz.tech/web/tutorials')
LINK_TEXT = 'كل الشروحات: https://mushaf.ahmadjz.tech/tutorials'
NAME = re.compile(r'[a-z0-9][a-z0-9-]{0,99}\.mp4')
SHA256 = re.compile(r'[a-f0-9]{64}')

# The runner verifies this adjacent helper before invoking Python in isolated mode.
spec = importlib.util.spec_from_file_location('release_poster', Path(__file__).with_name('post_telegram.py'))
setup = importlib.util.module_from_spec(spec)
spec.loader.exec_module(setup)


class PublicationError(ValueError):
    """A fixed diagnostic safe to include in a worker result."""


def positive_id(value):
    return type(value) is int and value > 0


def unique_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise PublicationError('duplicate key in tutorials ledger')
        result[key] = value
    return result


def read_ledger(path, bot_id):
    # A missing or unreadable ledger must never permit a new send.
    try:
        records = json.loads(setup.read_private(path), object_pairs_hook=unique_keys)
    except (OSError, ValueError) as error:
        raise PublicationError('tutorials ledger is unavailable or invalid') from error
    if not isinstance(records, dict) or not records:
        raise PublicationError('tutorials ledger is empty or invalid')
    for name, row in records.items():
        if not (NAME.fullmatch(name) and isinstance(row, dict)
                and isinstance(row.get('sha256'), str) and SHA256.fullmatch(row['sha256'])
                and positive_id(row.get('bot_id')) and positive_id(row.get('channel_id'))
                and row.get('nosound_video') is True
                and row.get('status') in ('pending', 'sent', 'deleted-animation')
                and (row['status'] == 'pending' and 'message_id' not in row
                     or positive_id(row.get('message_id')))):
            raise PublicationError('invalid tutorials ledger record')
    if {row['bot_id'] for row in records.values()} != {bot_id}:
        raise PublicationError('tutorials ledger bot differs from configured bot')
    if len({row['channel_id'] for row in records.values()}) != 1:
        raise PublicationError('tutorials ledger destinations disagree')
    return records


def write_ledger(path, records):
    fd, temporary = tempfile.mkstemp(prefix='.tutorials-', dir=path.parent)
    try:
        with os.fdopen(fd, 'w', encoding='utf-8') as output:
            json.dump(records, output, ensure_ascii=False, indent=2)
            output.flush()
            os.fsync(output.fileno())
        os.replace(temporary, path)
        setup.sync_directory(path.parent)
        setup.secure(path, private=True)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def payload(entries, name, sha256):
    path = MEDIA / name
    if path.is_symlink() or not path.is_file():
        raise PublicationError('published video is unavailable')
    matches = [entry for entry in entries if entry['file'] == name]
    if len(matches) != 1:
        raise PublicationError('tutorial must have one live manifest entry')
    return recording_material(path, matches[0], sha256)


def recording_material(path, entry, sha256):
    title, description = entry['title'], entry['description']
    if title.strip() != title or title.strip('\ufeff') != title:
        raise PublicationError('title has leading or trailing whitespace')
    caption = f'<b>{html.escape(title)}</b>\n\n{html.escape(description)}\n\n{LINK_TEXT}'
    rendered = f'{title}\n\n{description}\n\n{LINK_TEXT}'
    bold_length = len(title.encode('utf-16-le')) // 2
    with path.open('rb') as video:
        fingerprint = hashlib.file_digest(video, 'sha256')
        if fingerprint.hexdigest() != sha256:
            raise PublicationError('published video hash differs from recording')
    fingerprint.update(caption.encode())
    return path, caption, rendered, bold_length, fingerprint.hexdigest()


def is_animated(message, types):
    document = getattr(message, 'document', None)
    return document and any(isinstance(attribute, types.DocumentAttributeAnimated)
                            for attribute in document.attributes)


async def verify(client, message, types, path, rendered, bold_length, duration, sha256):
    document = getattr(message, 'document', None)
    if not document or message.message != rendered:
        raise PublicationError('Telegram caption or document verification failed')
    bold = [(entity.offset, entity.length) for entity in message.entities or ()
            if isinstance(entity, types.MessageEntityBold)]
    attributes = document.attributes
    video = [attribute for attribute in attributes if isinstance(attribute, types.DocumentAttributeVideo)]
    filenames = [attribute.file_name for attribute in attributes
                 if isinstance(attribute, types.DocumentAttributeFilename)]
    if (bold != [(0, bold_length)] or document.mime_type != 'video/mp4'
            or document.size != path.stat().st_size or filenames != [path.name]
            or len(video) != 1 or not video[0].supports_streaming
            or (video[0].w, video[0].h) != (860, 1864)
            or not math.isclose(video[0].duration, duration, abs_tol=0.05)):
        raise PublicationError('Telegram video metadata or bold title verification failed')
    data = await client.download_media(message, file=bytes)
    if hashlib.sha256(data).hexdigest() != sha256:
        raise PublicationError('Telegram video hash verification failed')


async def deliver(transport, ledger, records, credentials, material, duration, sha256):
    path, caption, rendered, bold_length, fingerprint = material
    types = transport.types
    bot_id = int(credentials['TELEGRAM_BOT_TOKEN'].split(':')[0])
    record = records.get(path.name)
    client = transport.TelegramClient(str(setup.STATE / 'bot.session'), int(credentials['TELEGRAM_API_ID']),
                                      credentials['TELEGRAM_API_HASH'], request_retries=0,
                                      connection_retries=1, timeout=15, flood_sleep_threshold=0)
    try:
        await client.connect()
        if not await client.is_user_authorized():
            await client.sign_in(bot_token=credentials['TELEGRAM_BOT_TOKEN'])
        me = await client.get_me()
        if not me.bot or me.username != setup.BOT or me.id != bot_id:
            raise PublicationError('unexpected Telegram bot session')
        peer = await client.get_input_entity(setup.CHANNEL)
        if {row['channel_id'] for row in records.values()} != {peer.channel_id}:
            raise PublicationError('Telegram channel differs from the tutorials ledger')

        new = record is None or record['status'] == 'deleted-animation'
        sent = None
        if new:
            record = {'sha256': fingerprint, 'channel_id': peer.channel_id, 'bot_id': bot_id,
                      'status': 'pending', 'nosound_video': True}
            records[path.name] = record
            write_ledger(ledger, records)
            video = types.DocumentAttributeVideo(duration=duration, w=860, h=1864, supports_streaming=True)
            sent = await client.send_file(peer, str(path), caption=caption, parse_mode='html',
                                          mime_type='video/mp4', supports_streaming=True, nosound_video=True,
                                          attributes=[types.DocumentAttributeFilename(file_name=path.name), video])
            if not positive_id(getattr(sent, 'id', None)):
                raise PublicationError('Telegram acknowledgement is uncertain')
            record['message_id'] = sent.id
            write_ledger(ledger, records)

        message_id = record['message_id']
        # The response may already identify an animation even if readback is unavailable.
        message = sent if is_animated(sent, types) else await client.get_messages(peer, ids=message_id)
        if is_animated(message, types):
            if new:
                await client.delete_messages(peer, [message_id])
                remaining = await client.get_messages(peer, ids=message_id)
                if remaining is None or isinstance(remaining, types.MessageEmpty):
                    record['status'] = 'deleted-animation'
                    write_ledger(ledger, records)
                    raise PublicationError(f'Telegram animation removed (message {message_id})')
                raise PublicationError(f'Telegram animation removal unconfirmed (message {message_id})')
            raise PublicationError(f'previous Telegram message is an animation (message {message_id})')
        await verify(client, message, types, path, rendered, bold_length, duration, sha256)
        if new:
            record['status'] = 'sent'
            write_ledger(ledger, records)
        return message_id
    finally:
        await client.disconnect()
        setup.check_runtime_files()


def check_submission(entries, records, name, fingerprint, mode):
    for other, row in records.items():
        if other != name and row['sha256'] == fingerprint:
            raise PublicationError(f'fingerprint already belongs to {other}; reconcile the tutorials ledger')
    record = records.get(name)
    owned = mode in ('new', 'retry')
    allowed = ('sent', 'deleted-animation') if owned else ('sent',)
    if record and (record['status'] not in allowed or record['sha256'] != fingerprint):
        suffix = f" (message {record['message_id']})" if 'message_id' in record else ''
        raise PublicationError('existing submission requires reconciliation' + suffix)
    for entry in entries:
        filename = entry['file']
        if filename == name and (mode in ('new', 'preflight') or (mode == 'retry' and record)):
            # The append-only manifest can gain entries after this run's guarded append.
            break
        if records.get(filename, {}).get('status') != 'sent':
            raise PublicationError(f'live tutorial {filename} lacks a confirmed ledger entry; '
                                   'reconcile the tutorials ledger')


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--file', required=True)
    parser.add_argument('--sha256', required=True)
    parser.add_argument('--duration', required=True, type=float)
    parser.add_argument('--expected-lock')
    operations = parser.add_mutually_exclusive_group()
    operations.add_argument('--dry-run', action='store_true')
    operations.add_argument('--preflight', type=json.loads, metavar='CANDIDATE')
    operations.add_argument('--new-entry', dest='mode', action='store_const', const='new',
                            help='allow a first send for this run’s guarded append')
    operations.add_argument('--retry-entry', dest='mode', action='store_const', const='retry',
                            help='allow a resend after this run’s verified animation deletion')
    parser.set_defaults(mode='post')
    args = parser.parse_args(argv)
    previous_umask = os.umask(0o077)
    logging.disable(logging.CRITICAL)
    try:
        if not NAME.fullmatch(args.file) or not SHA256.fullmatch(args.sha256):
            raise PublicationError('invalid recording filename or hash')
        if not math.isfinite(args.duration) or args.duration <= 0:
            raise PublicationError('invalid recording duration')
        setup.check_runtime_files()
        setup.check_dependencies(args.expected_lock)
        import telethon

        ledger = setup.STATE / 'tutorials.json'
        credentials = setup.load_credentials()
        bot_id = int(credentials['TELEGRAM_BOT_TOKEN'].split(':')[0])
        preflight = args.preflight
        no_send = args.dry_run or preflight is not None
        with nullcontext() if no_send else setup.locked():
            records = read_ledger(ledger, bot_id)
            raw = (MEDIA / 'manifest.json').read_bytes()
            entries = json.loads(raw)
            if preflight is not None:
                entry, fingerprint = preflight['entry'], preflight['fingerprint']
                if (entry['file'] != args.file or not SHA256.fullmatch(fingerprint)
                        or any(existing['file'] == args.file for existing in entries)):
                    raise PublicationError('invalid poster preflight candidate')
                if hashlib.sha256(raw).hexdigest() != preflight['manifest_sha256']:
                    raise PublicationError('live manifest changed before poster preflight; retry the same run')
                check_submission([*entries, entry], records, args.file, fingerprint, 'preflight')
                print(f'Telegram preflight passed: {args.file}')
                return 0
            material = payload(entries, args.file, args.sha256)
            check_submission(entries, records, args.file, material[-1], args.mode)
            if args.dry_run:
                print(f'Telegram dry run: {args.file} {material[-1]}')
                return 0
            message_id = asyncio.run(deliver(telethon, ledger, records, credentials,
                                             material, args.duration, args.sha256))
        print(f'https://t.me/thabit_mushaf/{message_id}')
        return 0
    except PublicationError as error:
        print(f'Telegram tutorial stopped: {error}', file=sys.stderr)
        return 1
    except Exception:
        # Transport exception text and tracebacks may contain credentials.
        print('Telegram tutorial stopped; check the ledger before retrying', file=sys.stderr)
        return 1
    finally:
        os.umask(previous_umask)


if __name__ == '__main__':
    raise SystemExit(main())
