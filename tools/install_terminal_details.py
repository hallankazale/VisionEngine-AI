import zipfile
from pathlib import Path
import sys
root = Path(__file__).resolve().parents[1]
archive = Path(sys.argv[1]) if len(sys.argv)>1 else Path.home()/"Downloads"/"asents 3d.zip"
dest = root/"godot"/"assets3d"/"local"
dest.mkdir(parents=True,exist_ok=True)
with zipfile.ZipFile(archive) as z:
    for name in ("decayed-floor-tile.glb","hanging-ceiling-light.glb"):
        match = next(n for n in z.namelist() if n.replace(chr(92),"/").split("/")[-1]==name)
        (dest/name).write_bytes(z.read(match))
        print("Installed",name)
