"""On-device editor: same checked protocol engine, native DriverKit USB transport.

No listening socket, Mac process or network bridge is started by this module.
"""
import os,sys,json,pathlib
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent/'third_party/pyquadcortex'))
import _cortexusb
from pyquadcortex.protocol import session
from companion.backend import Backend
class NativeHID:
 def __init__(self):_cortexusb.open()
 def write(self,report):return _cortexusb.write(bytes(report))
 def read(self,size,timeout=100):return _cortexusb.read(timeout)
 def close(self):_cortexusb.close()
session.open_device=NativeHID
class NativeBackend(Backend):
 def refresh(self,p=None):
  super().refresh(p);self.snapshot={**self.snapshot,'transport':'usb'}
 def midi(self,action,value=0):
  _cortexusb.midi(str(action),int(value),self.midi_settings.midi_channel or 1)
backend=NativeBackend(pathlib.Path(os.environ['CORTEXPAD_NATIVE_DATA'])/'Live Backups')
def dispatch(action,payload):
 try:
  body=json.loads(payload)
  if action=='state':
   result={**backend.snapshot,'transport':'usb','engine':'on-device','runtimePlatform':sys.platform,'networkRequired':False}
   if result.get('message'):result['message']=result['message'].replace(' Close Cortex Control and check the USB cable; reconnecting…',' Reconnecting over USB…')
  elif action=='catalog':result=backend.catalog
  elif action=='captures':result=backend.captures()
  elif action=='command':result=backend.command(body)
  else:raise ValueError('Unsupported direct USB editor request.')
  return json.dumps(result,allow_nan=False)
 except Exception as e:return json.dumps({'error':str(e)})
