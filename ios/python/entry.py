"""On-device editor: same checked protocol engine, native DriverKit USB transport.

No listening socket, Mac process or network bridge is started by this module.
"""
import os,sys,json,pathlib,uuid,time
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent/'third_party/pyquadcortex'))
import _cortexusb
from pyquadcortex.protocol import session
from companion.backend import Backend
from companion.editor_features import FeatureRejected
class NativeHID:
 def __init__(self):_cortexusb.open()
 def write(self,report):return _cortexusb.write(bytes(report))
 def read(self,size,timeout=100):return _cortexusb.read(timeout)
 def close(self):_cortexusb.close()
session.open_device=NativeHID
class NativeBackend(Backend):
 def refresh(self,p=None):
  super().refresh(p)
  if getattr(self,'native_connection',None) is not self.q:self.native_connection=self.q;self.native_id=uuid.uuid4().hex
  self.snapshot={**self.snapshot,'transport':'usb','_connectionID':self.native_id}
 def midi(self,action,value=0):
  _cortexusb.midi(str(action),int(value),self.midi_settings.midi_channel or 1)
from companion.direct_dispatch import DirectDispatcher
editor=DirectDispatcher(lambda:NativeBackend(pathlib.Path(os.environ['CORTEXPAD_NATIVE_DATA'])/'Live Backups'),message='Waiting for direct Quad Cortex USB. Requires an M-series iPad, enabled QCPad driver, and direct USB cable. Close any other editors using this pedal, then tap OK to reconnect.')
from qualification import ControlQualification
qualification=ControlQualification(editor)
def dispatch(action,payload):
 try:return json.dumps(qualification.dispatch(json.loads(payload)) if action=="qualification" else editor.dispatch(action,json.loads(payload)),allow_nan=False)
 except Exception as e:return json.dumps({'error':str(e)})
