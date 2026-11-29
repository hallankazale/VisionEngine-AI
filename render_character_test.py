import subprocess, tempfile
from pathlib import Path
from tkinter import Tk, filedialog, messagebox
from blender_bridge import find_blender
from diagnostics import log
import imageio_ffmpeg
root=Tk();root.withdraw()
base=Path(__file__).resolve().parent
try:
    source=filedialog.askopenfilename(title="Selecione o PNG original do Carlos",filetypes=[("PNG","*.png")])
    if source:
        out=Path(tempfile.mkdtemp(prefix="carlos_",dir=str(base)))
        with (out/"render.log").open("w",encoding="utf-8") as stream:
            subprocess.run([find_blender(),"--background","--factory-startup","--python-exit-code","1","--python",str(base/"blender_character_test.py"),"--",source,str(out)],stdout=stream,stderr=subprocess.STDOUT,check=True,timeout=1800)
        if len(list(out.glob("frame_*.png")))!=72: raise RuntimeError("Render incompleto")
        subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),"-y","-framerate","24","-i",str(out/"frame_%04d.png"),"-c:v","libx264","-pix_fmt","yuv420p",str(out/"carlos.mp4")],check=True)
        print("VIDEO OK:",out/"carlos.mp4")
        import os
        os.startfile(str(out))
except Exception as exc:
    log.exception("Teste Carlos falhou")
    messagebox.showerror("Erro",str(exc))
    raise
finally:
    root.destroy()
