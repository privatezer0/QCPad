"""Private stdio-only Mac USB worker. No network listener or credentials."""
import os,sys,json,pathlib,uuid
ROOT=pathlib.Path(getattr(sys,'_MEIPASS',pathlib.Path(__file__).resolve().parents[1]))
sys.path[:0]=[str(ROOT),str(ROOT/'third_party/pyquadcortex')]
# Keep third-party diagnostic output off the framed response stream.
wire=sys.stdout;sys.stdout=sys.stderr
from companion.backend import Backend
from pyquadcortex.protocol import session
from mac.usb_transport import open_editor,usb_present
from mac.usb_ownership import DirectUSBLease
import hid
session.open_device=lambda:open_editor(hid)
class MacBackend(Backend):
 def refresh(self,p=None):
  super().refresh(p)
  if getattr(self,'native_connection',None) is not self.q:self.native_connection=self.q;self.native_id=uuid.uuid4().hex
  self.snapshot={**self.snapshot,'transport':'usb','_connectionID':self.native_id}

def main():
 from companion.direct_dispatch import DirectDispatcher
 # hidapi schedules a process-global IOHIDManager on the initializing run loop.
 # Initialize on this long-lived main thread, before any backend worker exists.
 usb_present(hid)
 private=pathlib.Path(os.environ['QCPAD_PRIVATE_DATA'])
 lease=DirectUSBLease()
 def backend():
  lease.acquire()
  return MacBackend(private/'Live Backups')
 editor=DirectDispatcher(backend,engine='mac-usb',message='Connect Quad Cortex directly to this Mac by USB. Close any other editors on this system or other devices connected to the pedal, then tap OK to reconnect.')
 for line in sys.stdin.buffer:
  request={}
  try:
   if len(line)>800000:raise ValueError('Request too large.')
   request=json.loads(line)
   if request['action']=='usbPresence':
    result={'present':usb_present(hid)}
   else:result=editor.dispatch(request['action'],request.get('payload',{}))
  except Exception as e:result={'error':str(e)}
  wire.write(json.dumps(result,allow_nan=False)+'\n');wire.flush()
  if request.get('action')=='stop':break
 if editor.backend:editor.dispatch('stop',{})
 lease.release()
if __name__=='__main__':main()
