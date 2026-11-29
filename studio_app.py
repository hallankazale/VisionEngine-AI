import tkinter as tk
from tkinter import ttk,filedialog,messagebox
import threading,queue,os,sys
from pathlib import Path
from PIL import Image,ImageTk
from engine import frame
from studio import audio_duration,save_project,load_project,render_project
from diagnostics import log,LOG_DIR
root=tk.Tk()
root.title("VisionEngine AI Studio - Windows")
root.geometry("980x740")
scenes=[]
current=None
events=queue.Queue()
assets={}
action=tk.StringVar(value="Parado")
duration=tk.StringVar(value="8")
camera=tk.BooleanVar(value=True)
status=tk.StringVar(value="Pronto")
visible=tk.BooleanVar(value=True)
actor_x=tk.DoubleVar(value=0.5)
actor_y=tk.DoubleVar(value=0.85)
actor_scale=tk.DoubleVar(value=0.53)
mouth=None
def layout():
    return {"visible":visible.get(),"x":actor_x.get(),"y":actor_y.get(),"scale":actor_scale.get(),"mouth":mouth}
panel=ttk.Frame(root,padding=16);panel.pack(side="left",fill="both",expand=True)
preview=ttk.Label(root);preview.pack(side="right",padx=12)
ttk.Label(panel,text="VISIONENGINE STUDIO",font=("Segoe UI",20,"bold")).pack()
lst=tk.Listbox(panel,height=6,exportselection=False);lst.pack(fill="x")
caption=tk.Text(panel,height=3);caption.pack(fill="x")
ttk.Combobox(panel,textvariable=action,values=["Acenar","Caminhar","Parado"],state="readonly").pack(fill="x")
ttk.Label(panel,text="Duração (automática com áudio)").pack()
ttk.Entry(panel,textvariable=duration).pack(fill="x")
ttk.Checkbutton(panel,text="Movimento de câmera",variable=camera).pack()
ttk.Checkbutton(panel,text="Exibir personagem (desmarque para POV)",variable=visible,command=lambda:show_preview()).pack()
for title,var,low,high in [("Posição horizontal",actor_x,0,1),("Posição vertical dos pés",actor_y,0,1.2),("Tamanho do personagem",actor_scale,0.05,1.5)]:
    line=ttk.Frame(panel);line.pack(fill="x")
    ttk.Label(line,text=title,width=26).pack(side="left")
    ttk.Scale(line,variable=var,from_=low,to=high,command=lambda _:show_preview()).pack(side="left",fill="x",expand=True)
def report(e):
    log.error("Falha: %s",type(e).__name__)
    messagebox.showerror("Erro",str(e))
def commit():
    if current is None:return
    seconds=audio_duration(assets["audio"]) if assets.get("audio") else float(duration.get())
    if not 0<seconds<=3600:raise ValueError("Duração inválida")
    scenes[current]={**assets,"seconds":seconds,"caption":caption.get("1.0","end-1c"),"action":action.get(),"camera":camera.get(),"layout":layout()}
def refresh():
    lst.delete(0,"end")
    for i,s in enumerate(scenes):lst.insert("end",f"Cena {i+1:02d} | {s['seconds']:.2f}s")
    if current is not None:lst.selection_set(current)
def select(i):
    global current,assets,mouth
    current=i;s=scenes[i];assets={k:s.get(k) for k in ("background","actor","audio")}
    duration.set(str(s["seconds"]));action.set(s.get("action","Parado"));camera.set(s.get("camera",True))
    settings=s.get("layout",{});mouth=settings.get("mouth");visible.set(settings.get("visible",True));actor_x.set(settings.get("x",0.5));actor_y.set(settings.get("y",0.85));actor_scale.set(settings.get("scale",0.53))
    caption.delete("1.0","end");caption.insert("1.0",s.get("caption",""))
    refresh();show_preview()
def switch(e):
    selected=lst.curselection()
    if selected and selected[0]!=current:
        try:commit();select(selected[0])
        except Exception as exc:report(exc);refresh()
lst.bind("<<ListboxSelect>>",switch)
def add():
    try:
        commit();scenes.append({"seconds":8,"caption":"","action":"Parado","camera":True});select(len(scenes)-1);log.info("Cena criada")
    except Exception as e:report(e)
def show_preview():
    try:
        bg=Image.open(assets["background"]).convert("RGBA") if assets.get("background") else None
        actor=Image.open(assets["actor"]).convert("RGBA") if assets.get("actor") else None
        preview.image=ImageTk.PhotoImage(frame(0,action.get(),caption.get("1.0","end-1c"),bg,actor,layout()));preview.config(image=preview.image)
    except Exception as e:report(e)
def calibrate_mouth():
    if not assets.get("actor"): return messagebox.showinfo("Boca","Importe um personagem primeiro.")
    win=tk.Toplevel(root);win.title("Clique no centro da boca")
    win.transient(root);win.grab_set()
    with Image.open(assets["actor"]) as source:
        img=source.convert("RGBA")
    img.thumbnail((500,650))
    photo=ImageTk.PhotoImage(img)
    canvas=tk.Canvas(win,width=img.width,height=img.height,highlightthickness=0)
    canvas.pack();canvas.create_image(0,0,anchor="nw",image=photo);canvas.image=photo
    ttk.Label(win,text="Ajuste a largura e clique no centro da boca.").pack()
    width=tk.DoubleVar(value=0.025)
    ttk.Scale(win,variable=width,from_=0.005,to=0.12).pack(fill="x")
    def pick(event):
        global mouth
        mouth=[event.x/img.width,event.y/img.height,width.get()]
        win.destroy();show_preview()
    canvas.bind("<Button-1>",pick)
def clear_mouth():
    global mouth
    mouth=None
def choose(key):
    global mouth
    p=filedialog.askopenfilename(filetypes=[("Áudio MP3 ou WAV","*.mp3 *.wav"),("MP3","*.mp3"),("WAV","*.wav")] if key=="audio" else [("Imagem","*.png *.jpg *.jpeg")])
    if not p:return
    try:
        if key=="audio":duration.set(str(audio_duration(p)))
        else:
            with Image.open(p) as im:im.verify()
        if key=="actor": mouth=None
        assets[key]=p;commit();refresh();show_preview();log.info("Recurso importado: %s",key)
    except Exception as e:report(e)
def save():
    try:
        commit();p=filedialog.asksaveasfilename(defaultextension=".json",filetypes=[("Projeto","*.json")])
        if p:save_project(p,scenes)
    except Exception as e:report(e)
def load():
    p=filedialog.askopenfilename(filetypes=[("Projeto","*.json")])
    if not p:return
    try:
        loaded=load_project(p)
        if not loaded:raise ValueError("Projeto vazio")
        scenes[:]=loaded;select(0);log.info("Projeto aberto")
    except Exception as e:report(e)
def export():
    try:
        commit();p=filedialog.asksaveasfilename(defaultextension=".mp4",filetypes=[("MP4","*.mp4")])
        if not p:return
        snapshot=[s.copy() for s in scenes];button.config(state="disabled")
        def job():
            try:render_project(p,snapshot,lambda n:events.put(("progress",n)));events.put(("done",None))
            except Exception as e:log.error("Exportação falhou: %s",type(e).__name__);events.put(("error",str(e)))
        threading.Thread(target=job,daemon=True).start()
    except Exception as e:report(e)
def tick():
    while not events.empty():
        kind,value=events.get()
        if kind=="progress":bar["value"]=value*100;status.set(f"Renderizando {value:.0%}")
        else:
            button.config(state="normal");status.set("Concluído" if kind=="done" else "Falha")
            if kind=="error":messagebox.showerror("Erro",value)
    root.after(100,tick)
def remove():
    if len(scenes)<=1:return
    scenes.pop(current);select(min(current,len(scenes)-1));log.info("Cena removida")
for label,fn in [("Adicionar cena",add),("Remover cena",remove),("Importar cenário",lambda:choose("background")),("Importar personagem PNG",lambda:choose("actor")),("Importar áudio MP3 / WAV",lambda:choose("audio")),("Marcar boca (experimental)",calibrate_mouth),("Desativar boca",clear_mouth),("Atualizar prévia",show_preview),("Salvar projeto",save),("Abrir projeto",load),("Abrir logs",lambda:os.startfile(str(LOG_DIR)))]:
    ttk.Button(panel,text=label,command=fn).pack(fill="x",pady=2)
bar=ttk.Progressbar(panel,maximum=100);bar.pack(fill="x")
ttk.Label(panel,textvariable=status).pack()
button=ttk.Button(panel,text="Exportar vídeo completo MP4",command=export);button.pack(fill="x")
log.info("Studio iniciado")
add();tick();root.mainloop()
