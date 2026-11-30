import zipfile
from pathlib import Path
import shutil
import sys

root = Path(__file__).resolve().parents[1]
archive = Path(sys.argv[1]) if len(sys.argv)>1 else Path.home()/"Downloads"/"asents 3d.zip"
if not archive.is_file():
    raise SystemExit("ZIP not found: "+str(archive))
dest = root/"godot"/"assets3d"/"local"
dest.mkdir(parents=True,exist_ok=True)
with zipfile.ZipFile(archive) as z:
    matches = [n for n in z.namelist() if n.replace(chr(92),"/").split("/")[-1]=="city-bus.glb"]
    if not matches:
        raise SystemExit("city-bus.glb not found")
    with z.open(matches[0]) as src, (dest/"city-bus.glb").open("wb") as out:
        shutil.copyfileobj(src,out)
exclude = root/".git"/"info"/"exclude"
if exclude.parent.exists():
    with exclude.open("a",encoding="utf-8") as f:
        f.write("\n/godot/assets3d/local/\n")
print("Bus installed. Return to Godot, wait for import, then run terminal.tscn with F6.")
