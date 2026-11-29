import math, subprocess
from PIL import Image, ImageDraw, ImageOps, ImageFont, ImageFilter
import imageio_ffmpeg
W,H,FPS=360,640,24
def frame(t, action, caption, background=None, actor=None, layout=None):
    im=ImageOps.fit(background,(W,H)).convert("RGB") if background else Image.new("RGB",(W,H),"#192738")
    if layout is not None:
        return compose_scene(im,t,action,caption,actor,layout)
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

def compose_scene(im,t,action,caption,actor,layout):
    # Normalized coordinates anchor the sprite at its feet, independent of resolution.
    if actor is not None and layout.get("visible",True):
        scale=max(0.05,min(2.0,float(layout.get("scale",0.53))))
        height=max(1,round(H*scale))
        sprite=actor.convert("RGBA")
        sprite=sprite.resize((max(1,round(sprite.width*height/sprite.height)),height),Image.Resampling.LANCZOS)
        x=float(layout.get("x",0.5))*W
        y=float(layout.get("y",0.85))*H
        if action=="Caminhar": x+=W*0.04*math.sin(t*3)
        left,top=round(x-sprite.width/2),round(y-height)
        shadow=Image.new("RGBA",im.size)
        radius=max(4,sprite.width*0.23)
        ImageDraw.Draw(shadow).ellipse((x-radius,y-5,x+radius,y+5),fill=(0,0,0,120))
        im=Image.alpha_composite(im.convert("RGBA"),shadow.filter(ImageFilter.GaussianBlur(4))).convert("RGB")
        mouth=layout.get("mouth")
        speech=float(layout.get("speech",0))
        if mouth and speech>0.08:
            mx,my=round(mouth[0]*sprite.width),round(mouth[1]*sprite.height)
            rx=max(2,round(mouth[2]*sprite.width))
            ry=max(1,round(rx*0.40*speech))
            # Local mouth aperture only; the rest of the original sprite stays intact.
            ImageDraw.Draw(sprite).ellipse((mx-rx,my-ry,mx+rx,my+ry),fill=(48,24,26,255))
        im.paste(sprite,(left,top),sprite)
    if caption.strip():
        import textwrap
        overlay=Image.new("RGBA",im.size)
        draw=ImageDraw.Draw(overlay)
        font=ImageFont.load_default(size=19)
        words="\n".join(textwrap.wrap(caption,30))
        bounds=draw.multiline_textbbox((0,0),words,font=font,spacing=4)
        height=bounds[3]-bounds[1]+20
        draw.rounded_rectangle((12,H-height-18,W-12,H-18),radius=8,fill=(0,0,0,175))
        draw.multiline_text((W/2,H-height-8),words,font=font,fill="white",anchor="ma",align="center",spacing=4)
        im=Image.alpha_composite(im.convert("RGBA"),overlay).convert("RGB")
    return im
