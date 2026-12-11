"""Local Android signup proof against isolated PB/SMTP. No VPS access."""
import json
import os
import subprocess
import threading
from invite_support import LocalPB, ROOT

OUT = ROOT / 'docs/runs/shots'
FLUTTER = '/home/ahmadjz/development/flutter/bin/flutter'
ADB = '/home/ahmadjz/Android/Sdk/platform-tools/adb'
os.environ['PB_BIN'] = str(ROOT / os.environ.get('PB_BIN', 'docs/runs/shots/invite-tools/pocketbase'))
os.environ['PROOF_IDENTIFIERS'] = str(OUT / 'open-signup-live-identifiers.jsonl')
serial = os.environ.get('ANDROID_SERIAL', 'emulator-5554')

def run(command, name, cwd=ROOT, env=None):
    with (OUT/name).open('w') as log:
        result = subprocess.run(command, cwd=cwd, env=env or os.environ, stdout=log, stderr=subprocess.STDOUT)
    (OUT/(name+'.exit')).write_text(str(result.returncode)+'\n')
    print(f'{name}: exit={result.returncode}', flush=True)
    if result.returncode:
        print('\n'.join((OUT/name).read_text().splitlines()[-50:]), flush=True)
        raise RuntimeError(name)


def capture(stop):
    captured = set()
    while not stop.wait(.2):
        log = OUT/'open-signup-emulator.log'
        text = log.read_text(errors='replace') if log.exists() else ''
        for phase in ['form','signed-in']:
            if phase in captured or f'OPEN_SIGNUP_SHOT {phase}' not in text: continue
            captured.add(phase)
            raw = OUT/f'open-signup-android-{phase}-raw.png'
            with raw.open('wb') as output:
                subprocess.run([ADB,'-s',serial,'exec-out','screencap','-p'], stdout=output, check=True)
            subprocess.run(['magick',str(raw),'-resize','720x>',str(OUT/f'open-signup-android-{phase}-preview.png')],check=True)


if __name__ == '__main__':
    pb = LocalPB(owner='')
    stop = threading.Event()
    watcher = threading.Thread(target=capture,args=(stop,),daemon=True)
    try:
        run([FLUTTER,'devices'],'open-signup-live-devices.log',ROOT/'app')
        watcher.start()
        run(['heavy',FLUTTER,'drive','-d',serial,'--driver=test_driver/proof_driver.dart',
            '--target=integration_test/open_signup_proof_test.dart','--dart-define=SYNC_URL='+pb.base.replace('127.0.0.1','10.0.2.2')],
            'open-signup-emulator.log',ROOT/'app',{**os.environ,'PROOF_OUT':str(OUT/'open-signup-emulator.json')})
        proof=json.loads((OUT/'open-signup-emulator.json').read_text())
        print(json.dumps({key:proof.get(key) for key in ['phase','pid','assertions','cleanup']},ensure_ascii=False),flush=True)
    finally:
        stop.set()
        if watcher.is_alive(): watcher.join()
        pb.close()
