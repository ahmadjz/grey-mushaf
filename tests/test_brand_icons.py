from math import hypot
from pathlib import Path
import re
import subprocess
import xml.etree.ElementTree as ET

import pytest

ROOT = Path(__file__).resolve().parents[1]
ANDROID = ROOT / 'app/android/app/src/main/res'


@pytest.mark.parametrize('density', ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi'])
@pytest.mark.parametrize('layer', ['foreground', 'monochrome'])
def test_adaptive_book_bounds_fit_smallest_android_mask(layer, density):
    xml = ET.parse(ANDROID / 'mipmap-anydpi-v26/ic_launcher.xml')
    inset = xml.find(f'{layer}/inset')
    fraction = float(inset.get('{http://schemas.android.com/apk/res/android}inset').rstrip('%')) / 100 if inset is not None else 0
    image = ANDROID / f'drawable-{density}/ic_launcher_{layer}.png'
    geometry = subprocess.check_output([
        'magick', str(image), '-alpha', 'extract', '-threshold', '0',
        '-format', '%wx%h %@', 'info:',
    ], text=True)
    width, height, box_width, box_height, left, top = map(int, re.fullmatch(
        r'(\d+)x(\d+) (\d+)x(\d+)\+(\d+)\+(\d+)', geometry).groups())
    assert box_width > 0 and box_height > 0
    assert fraction == 0
    distances = [
        hypot((x / width - .5) * (1 - 2 * fraction),
              (y / height - .5) * (1 - 2 * fraction)) * 108
        for x in (left, left + box_width)
        for y in (top, top + box_height)
    ]
    assert max(distances) <= 32, (layer, geometry, distances)
    assert max(distances) >= 31, (layer, geometry, distances)
