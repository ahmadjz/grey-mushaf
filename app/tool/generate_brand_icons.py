"""Regenerate all brand and launcher icons locally from the SVG master."""
from math import hypot
from pathlib import Path
import re
import subprocess
import tempfile
import xml.etree.ElementTree as ET

brand = Path(__file__).resolve().parents[1] / 'assets' / 'brand'
master = brand / 'icon.svg'
ET.register_namespace('', 'http://www.w3.org/2000/svg')
with tempfile.TemporaryDirectory() as temporary:
    for name in ('icon', 'foreground', 'monochrome'):
        svg = ET.parse(master)
        root = svg.getroot()
        if name != 'icon':
            root.remove(next(node for node in root if node.get('id') == 'background'))
        if name == 'monochrome':
            for node in root.iter():
                if 'stroke' in node.attrib:
                    node.set('stroke', '#000000')
        source = Path(temporary) / f'{name}.svg'
        svg.write(source)
        subprocess.run(['magick', '-background', 'none', str(source),
                        '-resize', '1024x1024', str(brand / f'{name}.png')], check=True)

app = brand.parents[1]
subprocess.run(['dart', 'run', 'flutter_launcher_icons'], cwd=app, check=True)
for layer in ('foreground', 'monochrome'):
    source = brand / f'{layer}.png'
    geometry = subprocess.check_output([
        'magick', str(source), '-alpha', 'extract', '-threshold', '0',
        '-format', '%@', 'info:',
    ], text=True)
    width, height, left, top = map(int, re.fullmatch(
        r'(\d+)x(\d+)\+(\d+)\+(\d+)', geometry).groups())
    assert width > 0 and height > 0, (layer, geometry)
    print(f'{layer}: source alpha bounds {geometry}', flush=True)
    for drawable in sorted((app / 'android/app/src/main/res').glob(
            f'drawable-*/ic_launcher_{layer}.png')):
        canvas = int(subprocess.check_output([
            'magick', 'identify', '-format', '%w', str(drawable),
        ], text=True))
        scale = (31.5 / 108 * canvas) / hypot(width / 2, height / 2)
        fitted_width = int(width * scale)
        fitted_height = int(height * scale)
        subprocess.run([
            'magick', str(source), '-crop', geometry, '+repage',
            '-filter', 'Lanczos', '-resize', f'{fitted_width}x{fitted_height}!',
            '-gravity', 'center', '-background', 'none',
            '-extent', f'{canvas}x{canvas}', f'PNG32:{drawable}',
        ], check=True)
        bounds = subprocess.check_output([
            'magick', str(drawable), '-alpha', 'extract', '-threshold', '0',
            '-format', '%@', 'info:',
        ], text=True)
        w, h, x, y = map(int, re.fullmatch(
            r'(\d+)x(\d+)\+(\d+)\+(\d+)', bounds).groups())
        corners = [hypot(cx - canvas / 2, cy - canvas / 2) * 108 / canvas
                   for cx in (x, x + w) for cy in (y, y + h)]
        assert w > 0 and h > 0 and 31 <= max(corners) <= 32, (drawable, bounds, corners)
        assert max(corners) < 33, (drawable, bounds, corners)
        print(f'{drawable.parent.name}/{layer}: {bounds}; '
              f'farthest corner {max(corners):.3f}dp < 33dp', flush=True)

for size in (192, 512):
    subprocess.run(['magick', str(brand / 'icon.png'), '-resize', '82%',
                    '-background', 'white', '-gravity', 'center', '-extent', '1024x1024',
                    '-resize', f'{size}x{size}',
                    str(app / 'web' / 'icons' / f'Icon-maskable-{size}.png')], check=True)
