from pathlib import Path
import json, math, subprocess, tempfile, wave, re
from PIL import Image, ImageOps
import imageio_ffmpeg
from engine import frame, W, H, FPS
from diagnostics import log

from functools import lru_cache

@lru_cache(maxsize=128)
def _duration_cached(path, size, modified):
    # Decode to a null sink: measures playable duration without trusting MP3 metadata.
    ff=imageio_ffmpeg.get_ffmpeg_exe()
    result=subprocess.run([ff,"-nostdin","-v","error","-i",path,"-map","0:a:0","-vn","-t","3601","-progress","pipe:1","-nostats","-f","null","-"],capture_output=True,text=True,timeout=120)
    if result.returncode:
        log.error("Falha ao decodificar áudio: %s",result.stderr[-2000:])
        raise ValueError("Não foi possível decodificar o áudio.")
    times=re.findall(r"^out_time_us=(\d+)$",result.stdout,re.MULTILINE)
    seconds=int(times[-1])/1000000 if times else 0
    if not 0<seconds<=3600: raise ValueError("Áudio inválido ou acima de uma hora")
    return seconds

def audio_duration(path):
    p=Path(path).resolve()
    stat=p.stat()
    return _duration_cached(str(p),stat.st_size,stat.st_mtime_ns)

def save_project(path, scenes):
    p=Path(path)
    tmp=p.with_suffix(p.suffix+".tmp")
    tmp.write_text(json.dumps({"version":1,"scenes":scenes},ensure_ascii=False,indent=2),encoding="utf-8")
    tmp.replace(p)
    log.info("Projeto salvo: %d cenas",len(scenes))

def load_project(path):
    data=json.loads(Path(path).read_text(encoding="utf-8"))
    if data.get("version")!=1 or not isinstance(data.get("scenes"),list): raise ValueError("Projeto inválido")
    return data["scenes"]

def render_project(path, scenes, progress):
    if not scenes: raise ValueError("Adicione cenas")
    ff=imageio_ffmpeg.get_ffmpeg_exe()
    durations=[audio_duration(s["audio"]) if s.get("audio") else float(s["seconds"]) for s in scenes]
    if any(not math.isfinite(d) or not 0<d<=3600 for d in durations): raise ValueError("Duração inválida")
    total=sum(math.ceil(d*FPS) for d in durations)
    done=0
    with tempfile.TemporaryDirectory() as tmp:
        folder=Path(tmp)
        for idx,(s,seconds) in enumerate(zip(scenes,durations)):
            log.info("Render cena %d: %.3f s",idx+1,seconds)
            bg=Image.open(s["background"]).convert("RGBA") if s.get("background") else None
            actor=Image.open(s["actor"]).convert("RGBA") if s.get("actor") else None
            count=math.ceil(seconds*FPS)
            duration=count/FPS
            cmd=[ff,"-y","-loglevel","error","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r",str(FPS),"-i","-"]
            if s.get("audio"): cmd+=["-i",s["audio"]]
            else: cmd+=["-f","lavfi","-i","anullsrc=r=48000:cl=stereo"]
            cmd+=["-map","0:v:0","-map","1:a:0","-af","apad","-t",str(duration),"-c:v","libx264","-pix_fmt","yuv420p","-c:a","aac","-ar","48000","-ac","2",str(folder/f"{idx}.mp4")]
            with tempfile.TemporaryFile() as errors:
                p=subprocess.Popen(cmd,stdin=subprocess.PIPE,stderr=errors)
                try:
                    for i in range(count):
                        t=i/FPS
                        backdrop=bg
                        if bg is not None and s.get("camera"):
                            z=1+0.035*(1+math.sin(t*0.7))
                            base=ImageOps.fit(bg,(W,H))
                            backdrop=ImageOps.fit(base,(int(W*z),int(H*z))).crop(((int(W*z)-W)//2,(int(H*z)-H)//2,(int(W*z)-W)//2+W,(int(H*z)-H)//2+H))
                        sprite=actor
                        if actor is not None:
                            sprite=actor.rotate(1.5*math.sin(t*3),resample=Image.Resampling.BICUBIC,expand=True)
                        p.stdin.write(frame(t,s.get("action","Parado"),s.get("caption",""),backdrop,sprite,s.get("layout",{})).tobytes())
                        done+=1
                        progress(done/total*0.98)
                    p.stdin.close()
                    if p.wait(): raise RuntimeError("FFmpeg falhou na cena "+str(idx+1))
                finally:
                    if p.poll() is None: p.kill(); p.wait()
                    errors.seek(0)
                    if errors.read(1): log.warning("FFmpeg emitiu diagnóstico na cena %d",idx+1)
        manifest=folder/"concat.txt"
        manifest.write_text("".join(f"file '{i}.mp4'\n" for i in range(len(scenes))),encoding="utf-8")
        target=Path(path)
        staging=target.with_name(target.stem+".partial.mp4")
        try:
            subprocess.run([ff,"-y","-loglevel","error","-f","concat","-safe","1","-i",str(manifest),"-c","copy",str(staging)],check=True,capture_output=True)
            staging.replace(target)
        finally:
            staging.unlink(missing_ok=True)
    progress(1)
    log.info("Exportação concluída: %d cenas",len(scenes))
