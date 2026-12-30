"""Build an isolated mobile version, retaining full quality desktop assets."""
from pathlib import Path
import shutil,subprocess,sys,runpy
root=Path(__file__).resolve().parents[1]
stage=root/'builds/mobile-src'
stage.mkdir(exist_ok=True,parents=True)
godot=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else next((root/'.tools').glob('*console.exe'))
for filename in ['project.godot','export_presets.cfg','main.tscn']:
 shutil.copy(root/filename,stage)
for folder in ['scripts','assets']:
 shutil.copytree(root/folder,stage/folder,dirs_exist_ok=True)
for f in (stage/'assets').rglob('*.import'):
 s=f.read_text(encoding='utf8')
 if 'importer="texture"' in s:
  if not f.name.startswith('sky'): s=s.replace('process/size_limit=0','process/size_limit=512')
  if not f.name.startswith(('sky','pine')):
   s=s.replace('compress/mode=0','compress/mode=1')
  f.write_text(s,encoding='utf8')
# The mobile course uses instanced pines and lightweight bushes instead of dense roadside scans.
p=stage/'scripts/world.gd'
s=p.read_text(encoding='utf8')
s=s[:s.index('func shoulder():')]+'func shoulder():\n pass\n'+s[s.index('func cliffs():'):]
p.write_text(s,encoding='utf8')
preset=stage/'export_presets.cfg'
s=preset.read_text(encoding='utf8').replace('tests/*,builds/*,web/*,node_modules/*','tests/*,builds/*,web/*,node_modules/*,assets/shrub_01*,assets/quiver_tree*,assets/namaqualand_rocks*,assets/textures/shrub_01*,assets/textures/quiver_tree*,assets/textures/namaqualand_rocks*')
template=root/'.tools/templates/web_nothreads_release.zip'
s=s.replace('.tools/templates/web_nothreads_release.zip',template.as_posix() if template.exists() else '')
preset.write_text(s,encoding='utf8')
out=root/'builds/webraw/game.html'
out.parent.mkdir(exist_ok=True,parents=True)
for options in [['--import'],['--export-release','Web',str(out)]]:
 subprocess.run([str(godot),'--headless','--path',str(stage),*options],check=True)
runpy.run_path(str(root/'web/package.py'))

