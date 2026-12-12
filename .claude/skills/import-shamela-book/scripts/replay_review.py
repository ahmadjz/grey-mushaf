#!/usr/bin/env python3
"""Rebuild a completed independent recheck with recorded review corrections."""
import argparse
import fcntl
import json
from pathlib import Path
import re
import subprocess
import sys

import run_import as runner


def replay(source, corrections_path, name):
    source = source.resolve()
    if not re.fullmatch(r'[a-z][a-z0-9-]{0,59}', name):
        raise ValueError('Invalid correction run name')
    destination = source.with_name(name)
    if subprocess.run(['git', '-C', str(source), 'check-ignore', '-q',
                       str(destination / 'manifest.json')]).returncode != 0:
        raise ValueError('Correction output must be a gitignored sibling of the recheck')
    corrections_raw = corrections_path.read_bytes()
    corrections = json.loads(corrections_raw)
    with (source / '.lock').open('rb') as lock:
        fcntl.flock(lock, fcntl.LOCK_SH | fcntl.LOCK_NB)
        manifest_raw = (source / 'manifest.json').read_bytes()
        if runner.digest(manifest_raw) != corrections['source_manifest_sha256']:
            raise ValueError('Correction file pins a different source manifest')
        original = json.loads(manifest_raw)
        status = runner.load(source / 'status.json')
        if (status['state'] != 'completed' or status['exit_code'] != 0
                or 'recheck' not in original or 'build' not in original['completed_stages']):
            raise ValueError('Corrections require a completed independent recheck')
        cfg = original['config']
        snapshot = source / 'snapshot'
        inputs = source / 'recheck-inputs'
        if runner.hashes(snapshot) != original['snapshot_hashes']:
            raise ValueError('Pinned dataset snapshot has changed')
        runner.verify_recheck_inputs(inputs, original['recheck']['inputs'])
        words = cfg.get('words')
        if words and runner.digest(Path(words).read_bytes()) != original['words_sha256']:
            raise ValueError('Pinned external word table has changed')

        checked = {}
        for number, batch in original['batches'].items():
            path = source / 'batches' / number / 'checked.json'
            raw = path.read_bytes()
            if runner.digest(raw) != batch['check']['output_sha256']:
                raise ValueError(f'Pinned checked batch {number} has changed')
            checked[number] = json.loads(raw)
        for replacement in corrections['replacements']:
            parent = checked[replacement['batch']]
            *keys, field = replacement['path']
            for key in keys:
                parent = parent[key]
            if parent[field] != replacement['before']:
                raise ValueError(f'Correction preimage mismatch: {replacement["path"]}')
            parent[field] = replacement['after']

        destination.mkdir()
        (destination / 'corrections.json').write_bytes(corrections_raw)
        fragments = []
        corrected = {}
        for number, value in checked.items():
            for skip in value['recheck']['skips']:
                # Legacy receipts inferred restoration from the recorded entry links.
                skip.setdefault('restored', bool(skip['entry_ids']))
            folder = destination / 'batches' / number
            path = folder / 'checked.json'
            runner.save(path, value)
            receipt = original['batches'][number]['check']
            first, last = receipt['coverage']
            runner.validate_output(path, range(first, last + 1), cfg, snapshot,
                                   folder / 'validate.log', book=inputs / 'book')
            runner.validate_recheck(value, runner.load(inputs / 'batches' / number / 'previous-checked.json'))
            fragments.append(path)
            corrected[number] = {'coverage': receipt['coverage'], 'source_sha256': receipt['output_sha256'],
                                 'corrected_sha256': runner.digest(path.read_bytes())}
        staging, id_map = runner.stage_authoring(destination, snapshot, fragments, cfg)
        report = destination / 'merge-report.json'
        stages = ['reviewed-checks', 'combine']
        for stage, extra in (
                ('merge', ['--report', str(report)]),
                ('validate', []),
                ('build', ['--version', str(cfg['version']), '--output', str(destination / 'dist'),
                           '--export-output', str(destination / 'export')])):
            command = [sys.executable, '-B', str(snapshot / 'tools/dataset.py'), stage,
                       '--data', str(staging), *(['--words', words] if words else []), *extra]
            runner.execute(command, snapshot, destination / f'{stage}.log')
            stages.append(stage)
        runner.annotate_merge_report(report, id_map)
        runner.save(destination / 'manifest.json', {
            'dataset_base_sha': original['dataset_base_sha'], 'version': cfg['version'],
            'source_run': source.name, 'source_manifest_sha256': corrections['source_manifest_sha256'],
            'corrections_sha256': runner.digest(corrections_raw),
            'runner_sha256': runner.digest(Path(runner.__file__).read_bytes()),
            'replay_sha256': runner.digest(Path(__file__).read_bytes()),
            'batches': corrected, 'completed_stages': stages,
            'artifacts': {name: runner.hashes(destination / name) for name in ('data', 'dist', 'export')},
            'merge_report_sha256': runner.digest(report.read_bytes()),
        })
    return destination


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    parser.add_argument('corrections', type=Path)
    parser.add_argument('name')
    args = parser.parse_args()
    try:
        print(replay(args.source, args.corrections, args.name))
    except (ValueError, KeyError, TypeError, IndexError, OSError, RuntimeError) as error:
        parser.exit(1, f'Review replay stopped: {error}\n')


if __name__ == '__main__':
    main()
