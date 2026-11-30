from pathlib import Path
import zipfile
import sys

root = Path(__file__).resolve().parents[1]
source = Path(sys.argv[1]) if len(sys.argv)>1 else Path.home()/"Downloads"/"audios rota 47.zip"
dest = root/"godot"/"world3d"/"audio"
names = ["01_aviso","02_viagem","03_senhora","04_retrovisor","05_radio","06_desespero","07_entidade"]
with zipfile.ZipFile(source) as archive:
    clips = {Path(n).name:n for n in archive.namelist()}
    missing = [n for n in names if n+".mp3" not in clips]
    if missing:
        raise SystemExit("Missing: "+str(missing))
    dest.mkdir(parents=True,exist_ok=True)
    for name in names:
        target = dest/(name+".mp3")
        target.write_bytes(archive.read(clips[target.name]))
        print("Installed",target.name)
