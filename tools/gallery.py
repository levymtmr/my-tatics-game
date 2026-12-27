"""Package the current source sheets and their measured Godot frame coordinates."""
from pathlib import Path
import json
import re
import zipfile

root = Path(__file__).resolve().parents[1]
art = root / 'art'
game = root / 'game'
source = (game / 'frames.gd').read_text()
frames = {}
for name, data in re.findall(r'\[ # (\w+)\n(.*?)\n \],', source, re.S)[:14]:
    frames[name] = [list(map(int, args.split(','))) for args in re.findall(r'Rect2\((.*?)\)', data)]
assert len(frames) == 14 and all(len(group) == 16 for group in frames.values())
html = (root / 'tools' / 'gallery.html').read_text().replace('/*RECTS*/{}', json.dumps(frames))
version = re.search(r'config/version="([^"]+)"', (game / 'project.godot').read_text())[1]
(art / f'galeria-{version}.html').write_text(html.replace('src="./"', 'src="../game/"'))
with zipfile.ZipFile(art / f'folhas-{version}.zip', 'w', compression=zipfile.ZIP_DEFLATED) as bundle:
    bundle.writestr('index.html', html)
    bundle.writestr('frames.json', json.dumps(frames, indent=2))
    for key in frames:
        bundle.write(game / (key+'.png'), key+'.png')
