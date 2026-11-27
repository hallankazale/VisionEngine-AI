import tkinter as tk
from tkinter import ttk,filedialog,messagebox
import threading,queue,tempfile,time
from pathlib import Path
from PIL import Image,ImageTk
from engine import frame,render
root=tk.Tk(); root.title("VisionEngine AI 0.1"); root.geometry("860x720")
panel=ttk.Frame(root,padding=24); panel.pack(side="left",fill="both",expand=True)
preview=ttk.Label(root); preview.pack(side="right",padx=16)
assets={"background":None,"actor":None,"audio":None}; q=queue.Queue()
action=tk.StringVar(value="Acenar"); duration=tk.StringVar(value="5"); voice=tk.BooleanVar(value=True); status=tk.StringVar(value="Pronto")
ttk.Label(panel,text="VISIONENGINE / 2.5D",font=("Segoe UI",19,"bold")).pack(pady=18)
def choose(key):
    p=filedialog.askopenfilename(filetypes=[("WAV","*.wav")] if key=="audio" else [("Imagem","*.png *.jpg *.jpeg")])
    if p:
        try: assets[key]=p if key=="audio" else Image.open(p).convert("RGBA"); status.set(Path(p).name)
        except Exception as e: messagebox.showerror("Erro",str(e))
for k,l in [("background","Importar cenário"),("actor","Importar personagem PNG"),("audio","Importar áudio WAV")]:
    ttk.Button(panel,text=l,command=lambda k=k:choose(k)).pack(fill="x",pady=5)
ttk.Combobox(panel,textvariable=action,values=["Acenar","Caminhar","Parado"],state="readonly").pack(fill="x",pady=12)
dialog=tk.Text(panel,height=4,width=30); dialog.insert("1.0","Tem alguém aí?"); dialog.pack(fill="x")
ttk.Checkbutton(panel,text="Voz local Windows",variable=voice).pack(anchor="w")
ttk.Label(panel,text="Duração (segundos)").pack(); ttk.Entry(panel,textvariable=duration).pack(fill="x")
bar=ttk.Progressbar(panel,maximum=100); bar.pack(fill="x",pady=18)
ttk.Label(panel,textvariable=status,wraplength=300).pack()
def start():
    try:
        sec=float(duration.get())
        if not 1<=sec<=60: raise ValueError("Use 1–60 segundos")
    except ValueError as e: messagebox.showerror("Erro",str(e));return
    p=filedialog.asksaveasfilename(defaultextension=".mp4",filetypes=[("MP4","*.mp4")])
    if not p:return
    a=action.get(); text=dialog.get("1.0","end").strip(); s=assets.copy(); v=voice.get()
    button.config(state="disabled"); status.set("Preparando...")
    def job():
        try:
            with tempfile.TemporaryDirectory() as tmp:
                audio=s["audio"]
                if not audio and v and text:
                    import pyttsx3
                    audio=str(Path(tmp)/"voice.wav")
                    tts=pyttsx3.init(); tts.save_to_file(text,audio); tts.runAndWait()
                    if not Path(audio).exists(): raise RuntimeError("Voz indisponível; importe WAV")
                render(p,a,text,sec,s["background"],s["actor"],audio,lambda n:q.put(("progress",n)))
            q.put(("done",p))
        except Exception as e:q.put(("error",str(e)))
    threading.Thread(target=job,daemon=True).start()
button=ttk.Button(panel,text="Exportar MP4",command=start);button.pack(fill="x",pady=10)
def tick():
    preview.image=ImageTk.PhotoImage(frame(time.monotonic(),action.get(),dialog.get("1.0","end").strip(),assets["background"],assets["actor"]))
    preview.config(image=preview.image)
    while not q.empty():
        kind,val=q.get()
        if kind=="progress":bar["value"]=val*100;status.set(f"Renderizando {val:.0%}")
        else:
            button.config(state="normal");status.set(val)
            if kind=="error":messagebox.showerror("Erro",val)
    root.after(100,tick)
tick();root.mainloop()
