import sys,pathlib,threading,json,socket,tkinter as tk
from tkinter import ttk
ROOT=pathlib.Path(getattr(sys,'_MEIPASS',pathlib.Path(__file__).resolve().parents[1]))
sys.path.insert(0,str(ROOT/'third_party/pyquadcortex'));sys.path.insert(0,str(ROOT))
from companion.service import Service

def main():
 service=Service();threading.Thread(target=service.serve,daemon=True).start()
 root=tk.Tk();root.title('CortexPad Bridge');root.geometry('620x350');root.configure(bg='#101010')
 try:
  s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM);s.connect(('8.8.8.8',80));ip=s.getsockname()[0];s.close()
 except OSError:ip='127.0.0.1'
 payload=dict(url=f'https://{ip}:{service.settings["port"]}',token=service.settings['token'],pin=service.pin)
 label=tk.Label(root,text='CortexPad Bridge',font=('Helvetica',25,'bold'),fg='#f3f3f3',bg='#101010');label.pack(pady=(25,8))
 tk.Label(root,text='Quad Cortex USB → this Mac → iPad',font=('Helvetica',13),fg='#aaaaaa',bg='#101010').pack()
 status=tk.Label(root,text='Connecting…',font=('Helvetica',14),wraplength=560,fg='#65e687',bg='#101010');status.pack(pady=20)
 tk.Label(root,text=payload['url'],fg='#cccccc',bg='#101010',font=('Helvetica',15)).pack(pady=4)
 def copy():root.clipboard_clear();root.clipboard_append(json.dumps(payload));root.update();status.configure(text='Pairing details copied. Paste into CortexPad’s Bridge connection.')
 ttk.Button(root,text='Copy iPad pairing details',command=copy).pack(pady=12)
 tk.Label(root,text='Keep Cortex Control closed while the bridge owns USB.\nOnly paired iPads can access the encrypted bridge.',fg='#aaaaaa',bg='#101010',font=('Helvetica',11)).pack(pady=8)
 def update():
  state=service.backend.snapshot
  status.configure(text=(f'Connected · CorOS {state.get("firmware","")} · {state.get("slot","")} {state.get("name","")}' if state.get('connected') else state.get('message','Connecting…')))
  root.after(1500,update)
 def close():
  service.backend.running=False
  threading.Thread(target=service.stop,daemon=True).start()
  root.destroy()
 root.protocol('WM_DELETE_WINDOW',close);root.after(500,update);root.mainloop()
if __name__=='__main__':main()
