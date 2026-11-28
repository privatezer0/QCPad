"""Exercise the on-device entry point with an absent USB driver, without networking."""
import sys,pathlib,types,unittest,tempfile,os,json,importlib.util,time
from unittest.mock import patch
root=pathlib.Path(__file__).resolve().parents[1];sys.path.insert(0,str(root));sys.path.insert(0,str(root/'third_party/pyquadcortex'))
class NativeEngineTest(unittest.TestCase):
 def test_absent_driver_is_reported_locally_without_network(self):
  from pyquadcortex.protocol import session
  original=session.open_device
  fake=types.ModuleType('_cortexusb');fake.open=lambda:(_ for _ in ()).throw(OSError('Enable CortexPad driver'));fake.close=lambda:None;fake.read=lambda timeout:b'';fake.write=lambda report:len(report)
  spec=importlib.util.spec_from_file_location('native_entry_test',root/'ios/python/entry.py');module=importlib.util.module_from_spec(spec)
  try:
   with tempfile.TemporaryDirectory() as directory,patch.dict(os.environ,{'CORTEXPAD_NATIVE_DATA':directory}),patch.dict(sys.modules,{'_cortexusb':fake}),patch('socket.socket',side_effect=AssertionError('Native editor must not create a socket')):
    spec.loader.exec_module(module)
    self.assertIsNone(module.editor.backend)
    for _ in range(20):
     state=json.loads(module.dispatch('state','{}'))
     if 'M-series' in state.get('message',''):break
     time.sleep(.01)
    self.assertFalse(state['connected']);self.assertEqual(state['transport'],'usb');self.assertIn('M-series',state['message']);self.assertIn('QCPad driver',state['message'])
    self.assertIn('error',json.loads(module.dispatch('command','{"action":"scene","scene":0}')))
    self.assertFalse(list(pathlib.Path(directory).glob('**/*.key')))
    module.dispatch('stop','{}')
  finally:
   session.open_device=original
   if getattr(getattr(module,'editor',None),'backend',None):module.editor.backend.stop()
if __name__=='__main__':unittest.main()
