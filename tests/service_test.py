"""Safety guards are exercised against a fake device; no hardware access."""
import sys,pathlib,unittest,threading,types
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]));sys.path.insert(0,'third_party/pyquadcortex')
from companion.service import Backend
class SafetyTest(unittest.TestCase):
 def backend(self):
  b=Backend.__new__(Backend);b.lock=threading.RLock();b.snapshot={'connected':True};b.position=types.SimpleNamespace(folder_key='/synthetic/user',position=7,is_factory=False)
  b.q=types.SimpleNamespace(loaded_position=lambda **kw:b.position,read_current_preset=lambda **kw:None,list_presets=lambda *a,**kw:[types.SimpleNamespace(index=8,name='Occupied')]);return b
 def test_stale_context_rejected_before_preset_read(self):
  b=self.backend();b.q.read_current_preset=lambda **kw:self.fail('Stale client must not edit')
  with self.assertRaisesRegex(ValueError,'changed presets'):b.command({'action':'parameter','context':{'folder':'/synthetic/user','position':6}})
 def test_empty_slot_guard(self):
  b=self.backend()
  with self.assertRaisesRegex(ValueError,'occupied'):b.command({'action':'save','context':{'folder':'/synthetic/user','position':7},'folder':'/synthetic/user','position':8,'name':'Test','overwrite':True})
 def test_disconnected_refuses_writes(self):
  b=self.backend();b.snapshot={'connected':False,'message':'Unplugged'}
  with self.assertRaisesRegex(RuntimeError,'Unplugged'):b.command({'action':'bypass'})
if __name__=='__main__':unittest.main()
