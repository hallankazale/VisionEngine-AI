import math, subprocess
from PIL import Image, ImageDraw, ImageOps, ImageFont
import imageio_ffmpeg
W,H,FPS=360,640,24
def frame(t, action, caption, background=None, actor=None):
    im=ImageOps.fit(background,(W,H)).convert("RGB") if background else Image.new("RGB",(W,H),"#192738")
    d=ImageDraw.Draw(im)
    if background is None:
        d.polygon([(0,640),(120,230),(240,230),(360,640)],fill="#354355")
        d.rectangle((120,100,240,300),fill="#080e18",outline="#65768a",width=4)
    x=180+int(30*math.sin(t*3)) if action=="Caminhar" else 180
    a=math.sin(t*5)
    if actor is not None:
        sprite=actor.copy().convert("RGBA"); sprite.thumbnail((220,340))
        im.paste(sprite,(x-sprite.width//2,470-sprite.height),sprite)
    else:
        d.line((x-22,390,x-28+int(20*a),470),fill="#50677c",width=18)
        d.line((x+22,390,x+28-int(20*a),470),fill="#50677c",width=18)
        d.line((x-35,330,x-65,380),fill="#a6b9cc",width=16)
        d.line((x+35,330,x+70,300+int(35*a) if action=="Acenar" else 380),fill="#a6b9cc",width=16)
        d.rounded_rectangle((x-42,310,x+42,400),12,fill="#385773")
        d.ellipse((x-42,235,x+42,320),fill="#cba78e",outline="#111827",width=3)
        for dx in (-17,17):
            d.ellipse((x+dx-8,260,x+dx+8,275),fill="white")
            d.ellipse((x+dx-3,263,x+dx+3,273),fill="#111827")
        d.ellipse((x-10,290,x+10,293+int(10*abs(math.sin(t*17))) if caption else 293),fill="#482831")
    import textwrap
    d.rectangle((0,510,W,H),fill="#10141d")
    d.multiline_text((180,530),"\n".join(textwrap.wrap(caption,30)),font=ImageFont.load_default(size=19),fill="#ffe4a3",anchor="ma",align="center")
    return im
def render(path,action,caption,seconds,background=None,actor=None,audio=None,progress=lambda p:None):
    if not 1<=seconds<=60: raise ValueError("Duração: 1–60 segundos")
    cmd=[imageio_ffmpeg.get_ffmpeg_exe(),"-y","-loglevel","error","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r",str(FPS),"-i","-"]
    if audio: cmd+=["-i",str(audio),"-af","apad","-c:a","aac"]
    cmd+=["-t",str(seconds),"-c:v","libx264","-threads","2","-pix_fmt","yuv420p",str(path)]
    p=subprocess.Popen(cmd,stdin=subprocess.PIPE)
    try:
        total=int(seconds*FPS)
        for i in range(total):
            p.stdin.write(frame(i/FPS,action,caption,background,actor).tobytes())
            progress((i+1)/total)
        p.stdin.close()
        if p.wait(): raise RuntimeError("Falha FFmpeg")
    finally:
        if p.poll() is None: p.kill(); p.wait()
