import os,subprocess,sys,tempfile,threading,time,types,unittest
from pathlib import Path
from unittest.mock import patch
from mac.usb_ownership import DirectUSBLease,direct_usb_requested
from companion.backend import Backend
from companion.editor_features import FeatureRejected

class OwnershipTests(unittest.TestCase):
 def test_presence_stale_file_and_active_lock(self):
  with tempfile.TemporaryDirectory() as tmp:
   path=Path(tmp)/'intent';self.assertFalse(direct_usb_requested(path))
   lease=DirectUSBLease(path);lease.acquire();self.assertTrue(direct_usb_requested(path))
   with self.assertRaisesRegex(RuntimeError,'Another QCPad'):DirectUSBLease(path).acquire()
   lease.release();self.assertTrue(path.exists());self.assertFalse(direct_usb_requested(path))
 def test_process_exit_releases_lock_without_deleting_file(self):
  with tempfile.TemporaryDirectory() as tmp:
   path=Path(tmp)/'intent'
   p=subprocess.Popen([sys.executable,'-c','from mac.usb_ownership import DirectUSBLease;import sys,time;lease=DirectUSBLease(sys.argv[1]);lease.acquire();print("ready",flush=True);time.sleep(30)',str(path)],stdout=subprocess.PIPE,text=True)
   try:
    self.assertEqual(p.stdout.readline().strip(),'ready');self.assertTrue(direct_usb_requested(path))
   finally:p.terminate();p.wait(timeout=5);p.stdout.close()
   self.assertFalse(direct_usb_requested(path))
 def test_local_intent_is_not_an_official_editor_claim(self):
  b=Backend.__new__(Backend);b.priority_owner=lambda:True
  with patch('companion.backend.running_editor',return_value=False):
   state=b.priority_state();self.assertTrue(state['directEditor']);self.assertFalse(state.get('officialEditor',False))
   b.lock=threading.RLock()
   with self.assertRaisesRegex(FeatureRejected,'Another editor is using'):b.command({'action':'parameter'})
 def test_official_editor_keeps_priority(self):
  b=Backend.__new__(Backend);b.priority_owner=lambda:True
  with patch('companion.backend.running_editor',return_value=True):
   state=b.priority_state();self.assertTrue(state['officialEditor']);self.assertFalse(state.get('directEditor',False))

class USBFailureTests(unittest.TestCase):
 def test_failed_open_closes_and_explains_without_claiming_success(self):
  from mac.usb_transport import open_editor,USBEditorUnavailable
  closed=[]
  def fail(path):raise OSError('private operating system detail')
  handle=types.SimpleNamespace(open_path=fail,close=lambda:closed.append(True))
  hid=types.SimpleNamespace(enumerate=lambda *a:[dict(path=b'qc',interface_number=5,usage_page=1,usage=0)],device=lambda:handle)
  with self.assertRaisesRegex(USBEditorUnavailable,'USB is busy') as e:open_editor(hid)
  self.assertEqual(closed,[True]);self.assertNotIn('private operating',str(e.exception))
 def test_stop_does_not_close_a_worker_owned_handle_from_another_thread(self):
  b=Backend.__new__(Backend);b.running=True;b.changed=threading.Event();b.tuner_active=False;b.q=types.SimpleNamespace(close=lambda:self.fail('Caller must not close worker HID'))
  b.stop();self.assertFalse(b.running);self.assertTrue(b.changed.is_set())
