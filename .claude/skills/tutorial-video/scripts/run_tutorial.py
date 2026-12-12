#!/usr/bin/env python3
"""Record and publish a released-app tutorial."""

import argparse
import hashlib
import importlib.util
import io
import json
import math
import os
from pathlib import Path
import re
import secrets
import shlex
import shutil
import struct
import subprocess
import sys
import tarfile
from tempfile import NamedTemporaryFile
import time
from urllib.request import Request, urlopen

TOOLS = Path(__file__).resolve().parent
REPO = TOOLS.parents[3]
PROOFS = REPO / 'docs/runs/shots/tutorial-video'
SITE = 'https://mushaf.ahmadjz.tech'
MANIFEST = '/srv/mushaf.ahmadjz.tech/web/tutorials/manifest.json'
VPS_RUNS = '/opt/pocketbase-mushaf/telegram/tutorial-video-runs'
NAME = re.compile(r'[a-z0-9][a-z0-9-]{0,99}\.mp4')
SHA256 = re.compile(r'[a-f0-9]{64}')
POSTER_FILES = ('post_tutorial_telegram.py', 'post_telegram.py')
RELEASE_FIELDS = ('app_name', 'version', 'build_number')
PROFILE = {'codec_type': 'video', 'codec_name': 'h264', 'pix_fmt': 'yuv420p',
           'width': 860, 'height': 1864, 'r_frame_rate': '30/1', 'avg_frame_rate': '30/1'}


def write_json(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')


def write_durable(path, data):
    with NamedTemporaryFile(dir=path.parent, delete=False) as temporary:
        try:
            temporary.write(data)
            temporary.flush()
            os.fsync(temporary.fileno())
            os.replace(temporary.name, path)
            directory = os.open(path.parent, os.O_RDONLY | os.O_DIRECTORY)
            try:
                os.fsync(directory)
            finally:
                os.close(directory)
        finally:
            Path(temporary.name).unlink(missing_ok=True)


def digest(path):
    with path.open('rb') as source:
        return hashlib.file_digest(source, 'sha256').hexdigest()


def atoms(path):
    kinds = []
    end = path.stat().st_size
    with path.open('rb') as source:
        while (offset := source.tell()) < end:
            header = source.read(8)
            if len(header) != 8:
                raise ValueError('invalid MP4 atom header')
            size, kind = struct.unpack('>I4s', header)
            minimum = 8
            if size == 1:
                extended = source.read(8)
                if len(extended) != 8:
                    raise ValueError('invalid extended MP4 atom')
                size = int.from_bytes(extended, 'big')
                minimum = 16
            elif size == 0:
                size = end - offset
            if not minimum <= size <= end - offset:
                raise ValueError('invalid MP4 atom size')
            kinds.append(kind)
            source.seek(offset + size)
    return kinds


def probe(path):
    result = subprocess.run(['ffprobe', '-v', 'error', '-show_entries',
                             'stream=codec_type,codec_name,pix_fmt,width,height,r_frame_rate,avg_frame_rate,duration',
                             '-of', 'json', str(path)], check=True, stdout=subprocess.PIPE)
    streams = json.loads(result.stdout)['streams']
    if len(streams) != 1 or any(streams[0].get(key) != value for key, value in PROFILE.items()):
        raise ValueError('video has the wrong profile or an extra stream')
    duration = float(streams[0]['duration'])
    if not math.isfinite(duration) or duration <= 0:
        raise ValueError('invalid video duration')
    kinds = atoms(path)
    if b'moov' not in kinds or b'mdat' not in kinds or kinds.index(b'moov') > kinds.index(b'mdat'):
        raise ValueError('MP4 faststart verification failed')
    return streams[0]


def record(config, output):
    output.mkdir(parents=True)
    package = output / 'recorder'
    package.mkdir()
    for name in ('package.json', 'package-lock.json', 'record_tutorial.mjs'):
        shutil.copyfile(TOOLS / name, package / name)
    run = output / 'run.json'
    shutil.copyfile(config, run)
    subprocess.run(['npm', 'ci', '--ignore-scripts'], cwd=package, check=True)
    frames = output / 'frames'
    subprocess.run(['node', 'record_tutorial.mjs', str(run), str(frames)], cwd=package, check=True)
    capture = json.loads((frames / 'capture.json').read_bytes())
    scenario = json.loads(run.read_bytes())
    entry = {key: scenario[key] for key in ('file', 'title', 'description')}
    media = output / entry['file']
    subprocess.run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-n', '-f', 'concat', '-safe', '1',
                    '-i', str(frames / 'frames.txt'), '-an', '-vf', 'fps=30,format=yuv420p',
                    '-c:v', 'libx264', '-preset', 'fast', '-crf', '19', '-movflags', '+faststart',
                    str(media)], check=True)
    video = probe(media)
    write_json(output / 'record.json', {'entry': entry, 'capture': capture, 'video': video,
                                        'sha256': digest(media), 'faststart': True})
    print(f'Recorded {media}')


def read_record(output):
    recorded = json.loads((output / 'record.json').read_bytes())
    entry = recorded['entry']
    capture = recorded['capture']
    if capture['source'] != SITE + '/' or capture['signedOut'] is not True:
        raise ValueError('recording lacks a live signed-out provenance record')
    if not NAME.fullmatch(entry['file']):
        raise ValueError('invalid recording filename')
    title = entry['title']
    if not isinstance(title, str) or title.strip() != title or title.strip('\ufeff') != title:
        raise ValueError('title has leading or trailing whitespace or is invalid')
    release = release_fields(capture.get('release'))
    path = output / entry['file']
    sha256 = digest(path)
    if sha256 != recorded['sha256']:
        raise ValueError('recording hash differs')
    return entry, sha256, float(probe(path)['duration']), release


def ssh(*args, **kwargs):
    return subprocess.run(['ssh', '-o', 'BatchMode=yes', '-o', 'ConnectTimeout=10', 'vps', shlex.join(args)],
                          stdout=subprocess.PIPE, timeout=60, **kwargs)


def candidate(raw, entry):
    current = json.loads(raw)
    if not isinstance(current, list):
        raise ValueError('live manifest must be a list')
    matches = [existing for existing in current if existing['file'] == entry['file']]
    if matches == [entry]:
        return None
    if matches:
        raise ValueError('filename is already listed with different metadata')
    return [*current, entry]


def download(url, path=None):
    with urlopen(url, timeout=45) as response:
        if response.geturl() != url or response.status != 200:
            raise ValueError('public response redirected or failed')
        if path is not None:
            with path.open('xb') as output:
                shutil.copyfileobj(response, output)
            return None
        return hashlib.file_digest(response, 'sha256').hexdigest()


def release_fields(data):
    if not isinstance(data, dict) or any(not isinstance(data.get(key), str) or not data[key]
                                         for key in RELEASE_FIELDS):
        raise ValueError('invalid released app version metadata')
    return {key: data[key] for key in RELEASE_FIELDS}


def verify_release(recorded):
    url = f'{SITE}/version.json'
    request = Request(url, headers={'Cache-Control': 'no-cache'})
    with urlopen(request, timeout=45) as response:
        if response.geturl() != url or response.status != 200:
            raise ValueError('cannot verify the live app release')
        current = release_fields(json.load(response))
    if current != recorded:
        raise ValueError('released app changed since recording; capture the current release')


def website(output, entry, sha256, intended, manifest_sha256):
    if intended is not None:
        plan = output / 'manifest.json'
        write_json(plan, intended)
        # Supply only the new video, regardless of other files in the recording directory.
        upload = output / 'upload'
        upload.mkdir(exist_ok=True)
        media = upload / entry['file']
        if not media.exists():
            shutil.copyfile(output / entry['file'], media)
        if digest(media) != sha256:
            raise ValueError('upload copy differs from the recording')
        # Survive an interruption after the manifest switch and before Telegram staging.
        write_durable(output / 'website-append.json', json.dumps({'entry': entry, 'sha256': sha256}).encode())
        subprocess.run(['bash', str(REPO / 'scripts/publish_tutorials.sh'), str(plan), str(upload),
                        '--expected-live-sha256', manifest_sha256], check=True)
    url = f"{SITE}/tutorials/videos/{entry['file']}"
    with urlopen(f'{SITE}/tutorials', timeout=45) as response:
        if (response.geturl() != f'{SITE}/tutorials' or response.status != 200
                or f'<source src="/tutorials/videos/{entry["file"]}"'.encode() not in response.read()):
            raise ValueError('tutorial is missing from the public listing')
    if download(url) != sha256:
        raise ValueError('public video hash differs from the recording')
    print(f'Website verified {url}', flush=True)


def git(*args):
    return subprocess.check_output(['git', *args], cwd=REPO)


def reviewed(sha):
    if not re.fullmatch(r'[a-f0-9]{40}', sha) or git('rev-parse', 'HEAD').decode().strip() != sha:
        raise ValueError('pass the full commit SHA checked out at HEAD')
    paths = ['.claude/skills/tutorial-video', 'scripts/publish_tutorials.sh', 'scripts/telegram-requirements.txt',
             *(f'scripts/{name}' for name in POSTER_FILES)]
    if subprocess.run(['git', 'diff', '--quiet', sha, '--', *paths], cwd=REPO).returncode:
        raise ValueError('tutorial code differs from the commit at HEAD')


def stage_poster(ticket, sha, entry, sha256, duration, mode, *extra, check):
    sources = {name: git('show', f'{sha}:scripts/{name}') for name in POSTER_FILES}
    lock = hashlib.sha256(git('show', f'{sha}:scripts/telegram-requirements.txt')).hexdigest()
    archive = io.BytesIO()
    with tarfile.open(fileobj=archive, mode='w') as bundle:
        for name, data in sources.items():
            member = tarfile.TarInfo(name)
            member.size = len(data)
            member.mode = 0o600
            bundle.addfile(member, io.BytesIO(data))
    return ssh('sudo', '-n', 'bash', '-c', (TOOLS / 'stage_poster.sh').read_text(), 'stage-poster',
               f'{VPS_RUNS}/{ticket}', *(hashlib.sha256(data).hexdigest() for data in sources.values()),
               lock, mode, entry['file'], sha256, str(duration), *extra,
               input=archive.getvalue(), check=check)


def preflight_poster(output, sha, entry, sha256, duration, manifest_sha256):
    spec = importlib.util.spec_from_file_location('tutorial_poster', REPO / 'scripts' / POSTER_FILES[0])
    poster = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(poster)
    fingerprint = poster.recording_material(output / entry['file'], entry, sha256)[-1]
    request = json.dumps({'entry': entry, 'fingerprint': fingerprint, 'manifest_sha256': manifest_sha256})
    result = stage_poster(secrets.token_hex(12), sha, entry, sha256, duration, 'preflight', request, check=False)
    if result.returncode:
        raise ValueError('Telegram poster preflight refused; see VPS diagnostic above')
    print(result.stdout.decode(), end='', flush=True)


def start_poster(output, sha, entry, sha256, duration, *, mode):
    ticket = secrets.token_hex(12)
    write_durable(output / 'poster-ticket', (ticket + '\n').encode())
    print(f'Telegram worker ticket {ticket}', flush=True)
    stage_poster(ticket, sha, entry, sha256, duration, mode, check=True)
    return ticket


def collect_poster(output, ticket):
    if not re.fullmatch(r'[a-f0-9]{24}', ticket):
        raise ValueError('invalid Telegram worker ticket')
    stage = f'{VPS_RUNS}/{ticket}'
    status = r'''
        [ -d "$1" ] && [ ! -L "$1" ] || exit 76
        if [[ ! -f "$1/exit" ]]; then
            if [[ -f "$1/pid" ]]; then
                if read -r pid started < "$1/pid" && [[ $pid =~ ^[1-9][0-9]*$ ]] &&
                    read -r state actual < <(LC_ALL=C ps -p "$pid" -o stat= -o lstart=) &&
                    [[ $state != Z* && $actual == "$started" ]]; then
                    exit 75
                fi
            else
                # The wrapper may still be starting. A missing PID cannot stall retries.
                modified=$(stat -c %Y -- "$1") || exit 76
                (( $(date +%s) - modified >= 30 )) || exit 75
            fi
            [[ -f "$1/exit" ]] || exit 77
        fi
        cat -- "$1/exit" "$1/worker.log"
    '''
    deadline = time.monotonic() + 930
    while True:
        result = ssh('sudo', '-n', 'bash', '-c', status, 'poster-status', stage, check=False)
        if result.returncode == 76:
            (output / 'poster-ticket').unlink(missing_ok=True)
            raise ValueError('worker directory is absent; rerun publish to check the ledger')
        if result.returncode == 77:
            raise ValueError('Telegram worker is orphaned; reconcile the ledger before clearing its ticket')
        if result.returncode != 75:
            result.check_returncode()
            break
        if time.monotonic() >= deadline:
            raise ValueError('worker deadline elapsed; collect the same ticket later')
        time.sleep(5)
    write_durable(output / 'poster-result.log', result.stdout)
    code, _, details = result.stdout.decode().partition('\n')
    print(details, end='')
    ssh('sudo', '-n', 'rm', '-rf', '--', stage, check=True)
    (output / 'poster-ticket').unlink(missing_ok=True)
    if code != '0':
        raise ValueError(f'Telegram worker exited {code}; inspect the saved result and ledger')


def publish(output, sha):
    entry, sha256, duration, release = read_record(output)
    raw = ssh('cat', MANIFEST, check=True).stdout
    intended = candidate(raw, entry)
    manifest_sha256 = hashlib.sha256(raw).hexdigest()
    intent = output / 'website-append.json'
    owned = (intended is None and intent.exists()
             and json.loads(intent.read_bytes()) == {'entry': entry, 'sha256': sha256})
    if not owned:
        verify_release(release)
    if intended is not None:
        preflight_poster(output, sha, entry, sha256, duration, manifest_sha256)
        owned = True
    website(output, entry, sha256, intended, manifest_sha256)
    saved = output / 'poster-ticket'
    mode = 'post'
    if owned:
        # Once a worker result is collected, a missing ledger row cannot authorize a resend.
        mode = 'retry' if (output / 'poster-result.log').exists() else 'new'
    ticket = (saved.read_text().strip() if saved.exists()
              else start_poster(output, sha, entry, sha256, duration, mode=mode))
    collect_poster(output, ticket)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest='operation', required=True)
    recorder = commands.add_parser('record')
    recorder.add_argument('config', type=Path)
    recorder.add_argument('output', type=Path)
    for operation in ('publish', 'collect', 'poster-dry-run'):
        command = commands.add_parser(operation)
        command.add_argument('output', type=Path)
        command.add_argument('--after-gate', required=True)
        if operation == 'poster-dry-run':
            command.add_argument('--file', required=True)
    args = parser.parse_args(argv)
    output = args.output.resolve()
    try:
        if output == PROOFS or not output.is_relative_to(PROOFS):
            raise ValueError(f'use a run directory under {PROOFS}')
        if args.operation == 'record':
            record(args.config, output)
        else:
            reviewed(args.after_gate)
            if args.operation == 'publish':
                publish(output, args.after_gate)
            elif args.operation == 'collect':
                collect_poster(output, (output / 'poster-ticket').read_text().strip())
            else:
                if not NAME.fullmatch(args.file):
                    raise ValueError('invalid existing tutorial filename')
                output.mkdir(parents=True)
                media = output / args.file
                download(f'{SITE}/tutorials/videos/{args.file}', media)
                ticket = start_poster(output, args.after_gate, {'file': args.file},
                                      digest(media), float(probe(media)['duration']), mode='dry')
                collect_poster(output, ticket)
        return 0
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        print(f'Tutorial stopped: {error}', file=sys.stderr)
        return 1


if __name__ == '__main__':
    raise SystemExit(main())
