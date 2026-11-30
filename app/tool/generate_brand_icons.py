"""Regenerate all brand and launcher icons locally from the SVG master."""
from pathlib import Path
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
# Keep the complete book inside the central maskable safe zone.
for size in (192, 512):
    subprocess.run(['magick', str(brand / 'icon.png'), '-resize', '82%',
                    '-background', 'white', '-gravity', 'center', '-extent', '1024x1024',
                    '-resize', f'{size}x{size}',
                    str(app / 'web' / 'icons' / f'Icon-maskable-{size}.png')], check=True)
