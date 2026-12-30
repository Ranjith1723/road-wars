"""Package the Godot single-threaded export for GitHub Pages."""
from pathlib import Path
import shutil, gzip, json
root=Path(__file__).resolve().parents[1]
src=root/'builds/webraw'
out=root/'builds/mobile/dist'
out.mkdir(parents=True,exist_ok=True)
sizes={}
for file in ['game.wasm','game.pck']:
 data=(src/file).read_bytes()
 sizes[file]=len(data)
 (out/(file+'.bin')).write_bytes(gzip.compress(data,6,mtime=0))
for f in src.glob('*.js'):shutil.copy(f,out)
for f in ['cover.jpg','index.html']:shutil.copy(root/'web'/f,out)
(out/'play.js').write_text((root/'web/play.js').read_text(encoding='utf8').replace('GAME_SIZES',json.dumps(sizes)),encoding='utf8')
(out/'credits.txt').write_text('\n'.join((root/f).read_text(encoding='utf8') for f in ['ASSET_LICENSES.md','web/GODOT_LICENSE.txt','web/GODOT_COPYRIGHT.txt']),encoding='utf8')
(out/'.nojekyll').touch()
