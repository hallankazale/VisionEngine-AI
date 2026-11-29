import subprocess
from pathlib import Path
from blender_bridge import find_blender
from diagnostics import log
import imageio_ffmpeg
base=Path(__file__).resolve().parent
out=base/"teste_blender"
out.mkdir(exist_ok=True)
try:
    for p in out.glob("frame_*.png"): p.unlink()
    with (out/"render.log").open("w",encoding="utf-8") as stream:
        subprocess.run([find_blender(),"--background","--factory-startup","--python-exit-code","1","--python",str(base/"blender_render_test.py"),"--",str(out)],stdout=stream,stderr=subprocess.STDOUT,check=True,timeout=1800)
    if len(list(out.glob("frame_*.png")))!=48: raise RuntimeError("Render incompleto")
    subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),"-y","-framerate","24","-i",str(out/"frame_%04d.png"),"-c:v","libx264","-pix_fmt","yuv420p",str(out/"teste.mp4")],check=True)
    print("VIDEO OK:",out/"teste.mp4")
except Exception:
    log.exception("Teste Blender falhou")
    raise
