"""Android host adapter for the shared native editor engine and USB guards."""
import os,json,pathlib,uuid,base64
os.environ['PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION']='python'
from pyquadcortex.protocol import session
from companion.backend import Backend
from companion.direct_dispatch import DirectDispatcher
usb=None;editor=None
class AndroidHID:
 def __init__(self):usb.open()
 def write(self,report):return usb.writeBase64(base64.b64encode(bytes(report)).decode())
 def read(self,size,timeout=100):return base64.b64decode(str(usb.readBase64(timeout)),validate=True)
 def close(self):usb.close()
class AndroidBackend(Backend):
 def refresh(self,p=None):
  super().refresh(p)
  if getattr(self,'native_connection',None) is not self.q:self.native_connection=self.q;self.native_id=uuid.uuid4().hex
  self.snapshot={**self.snapshot,'transport':'usb','_connectionID':self.native_id}
 def midi(self,action,value=0):
  from java import jclass
  jclass('com.privatezero.qcpad.USBBulkMIDI').send(usb.activity,str(action),int(value),self.midi_settings.midi_channel or 1)
def dispatch(action,payload,transport,private):
 global usb,editor
 usb=transport;session.open_device=AndroidHID
 if editor is None:editor=DirectDispatcher(lambda:AndroidBackend(pathlib.Path(private)/'Live Backups'),engine='android-usb',message='Connect Quad Cortex directly by USB and allow its USB permission.')
 try:return json.dumps(editor.dispatch(action,json.loads(payload)),allow_nan=False)
 except Exception as e:return json.dumps({'error':str(e)})
