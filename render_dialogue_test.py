import subprocess, tempfile, math, array, json, os
from pathlib import Path
from tkinter import Tk, filedialog, messagebox
from blender_bridge import find_blender
from diagnostics import log
import imageio_ffmpeg
root=Tk();root.withdraw()
base=Path(__file__).resolve().parent
def main():
    source=filedialog.askopenfilename(title="PNG original do Carlos",filetypes=[("PNG","*.png")])
    if not source:return
    bg=filedialog.askopenfilename(title="Cenário da garagem",filetypes=[("Imagens","*.png *.jpg *.jpeg")])
    if not bg:return
    audio=filedialog.askopenfilename(title="Áudio da fala",filetypes=[("Áudio","*.mp3 *.wav")])
    if not audio:return
    out=Path(tempfile.mkdtemp(prefix="dialogo_",dir=str(base)))
    ff=imageio_ffmpeg.get_ffmpeg_exe()
    raw=subprocess.run([ff,"-v","error","-i",audio,"-t","60","-ac","1","-ar","12000","-f","s16le","pipe:1"],capture_output=True,check=True).stdout
    samples=array.array("h",raw)
    levels=[math.sqrt(sum(v*v for v in samples[i:i+500])/len(samples[i:i+500])) for i in range(0,len(samples),500)]
    if not levels:raise ValueError("Áudio vazio")
    peak=max(300,sorted(levels)[int(.9*(len(levels)-1))])
    levels=[min(1,max(0,(v-100)/peak)) for v in levels]
    p=out/"levels.json";p.write_text(json.dumps(levels))
    print("Renderizando",len(levels),"quadros. Log:",out/"render.log",flush=True)
    with (out/"render.log").open("w",encoding="utf-8") as stream:
        subprocess.run([find_blender(),"--background","--factory-startup","--python-exit-code","1","--python",str(base/"blender_dialogue_test.py"),"--",source,str(out),bg,str(p)],stdout=stream,stderr=subprocess.STDOUT,check=True,timeout=7200)
    if len(list(out.glob("frame_*.png")))!=len(levels):raise RuntimeError("Render incompleto")
    subprocess.run([ff,"-y","-framerate","24","-i",str(out/"frame_%04d.png"),"-i",audio,"-map","0:v:0","-map","1:a:0","-c:v","libx264","-pix_fmt","yuv420p","-c:a","aac","-shortest",str(out/"carlos_dialogo.mp4")],check=True)
    os.startfile(str(out))
try:main()
except Exception as exc:
    log.exception("Falha no diálogo")
    messagebox.showerror("Erro",str(exc))
    raise
finally:root.destroy()
