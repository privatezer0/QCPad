"""Shared direct guards and Mac USB target selection, no physical I/O."""
import pathlib,sys,unittest,types,tempfile,threading
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]))
from companion.direct_dispatch import DirectDispatcher
from mac.usb_transport import open_editor
class DirectTests(unittest.TestCase):
 def test_lazy_no_network_backend_and_transport(self):
  made=[];b=types.SimpleNamespace(snapshot={'connected':False,'rows':[]},catalog=[],lock=threading.RLock())
  def factory():made.append(1);return b
  d=DirectDispatcher(factory,engine='test',message='Connect direct USB')
  self.assertEqual(made,[]);s=d.dispatch('state',{});self.assertEqual(s['transport'],'usb');self.assertFalse(s['networkRequired']);self.assertEqual(s['message'],'Connect direct USB');self.assertEqual(made,[1])
 def test_state_waits_for_complete_refresh_identity(self):
  raw=threading.RLock();attempted=threading.Event();done=threading.Event();results=[]
  class ObservedLock:
   def __enter__(self):attempted.set();raw.acquire()
   def __exit__(self,*args):raw.release()
  b=types.SimpleNamespace(lock=ObservedLock(),snapshot={'connected':True,'rows':[]})
  d=DirectDispatcher(lambda:b)
  def read():
   results.append(d.dispatch('state',{}));done.set()
  with raw:
   # Native refresh temporarily installs the grid before its USB identity.
   reader=threading.Thread(target=read);reader.start()
   self.assertTrue(attempted.wait(1),'State must participate in the refresh lock')
   self.assertFalse(done.is_set())
   b.snapshot={**b.snapshot,'_connectionID':'same-physical-session','canUndo':True}
  reader.join(1);self.assertFalse(reader.is_alive())
  self.assertEqual(results[0]['_connectionID'],'same-physical-session')
  self.assertTrue(results[0]['canUndo'])
 def test_disconnected_write_refused_without_backend_command(self):
  b=types.SimpleNamespace(snapshot={'connected':False},lock=threading.RLock())
  d=DirectDispatcher(lambda:b)
  for action in ['parameter','irFileImport','scene','presetFileImport']:
   with self.assertRaisesRegex(ValueError,'not connected'):d.dispatch('command',{'action':action})
 def test_mac_opens_only_one_editor_hid_path(self):
  opened=[];hid=types.SimpleNamespace(enumerate=lambda v,p:[{'path':b'wrong','interface_number':1,'usage_page':1,'usage':0},{'path':b'editor','interface_number':5,'usage_page':1,'usage':0}],device=lambda:types.SimpleNamespace(open_path=opened.append))
  open_editor(hid);self.assertEqual(opened,[b'editor'])
  hid.enumerate=lambda v,p:[{'path':b'a','interface_number':5,'usage_page':1,'usage':0}]*2
  with self.assertRaises(OSError):open_editor(hid)
if __name__=='__main__':unittest.main()
