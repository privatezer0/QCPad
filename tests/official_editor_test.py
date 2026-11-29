import threading,unittest,tempfile,types
from pathlib import Path
from unittest.mock import patch,Mock
from companion.backend import Backend
from companion.official_editor import matches_editor
class OfficialEditorTest(unittest.TestCase):
 def test_official_open_prevents_connect(self):
  b=Backend.__new__(Backend);b.running=True;b.q=None;b.connector=Mock();b.lock=threading.RLock()
  def finish(_):b.running=False
  with patch('companion.backend.running_editor',return_value=True),patch('companion.backend.time.sleep',side_effect=finish):b.run()
  b.connector.assert_not_called();self.assertTrue(b.snapshot['officialEditor']);self.assertFalse(b.snapshot['connected'])
 def test_official_open_blocks_queued_write(self):
  b=Backend.__new__(Backend);b.lock=threading.RLock()
  with patch('companion.backend.running_editor',return_value=True):
   with self.assertRaisesRegex(ValueError,'Another editor is using'):b.command({'action':'parameter'})
 def test_exact_path(self):
  self.assertTrue(matches_editor('qc','/Applications/Neural DSP/Cortex Control.app/Contents/MacOS/Cortex Control'))
  self.assertFalse(matches_editor('qc','/Applications/QCPad.app/Contents/MacOS/QCPad'))

 def test_connected_session_closes_before_pause_and_fresh_read_only_reconnect(self):
  from pyquadcortex.protocol.proto import ProductionAutomation_pb2 as pa
  trace=[];handles=[]
  with tempfile.TemporaryDirectory() as directory:
   b=Backend.__new__(Backend);b.private=Path(directory);b.running=True;b.q=None
   b.lock=threading.RLock();b.event_lock=threading.Lock()
   def connector(**kwargs):
    if handles:self.assertTrue(handles[-1].closed)
    class Handle:
     closed=False;catalog={}
     def version(self):return types.SimpleNamespace(zenos_git_hash='4.1.1',device_serial_number='synthetic-unit',device_type=pa.VersionMessage.QC)
     def settings(self):return {}
     def mode(self,**kwargs):return types.SimpleNamespace(mode=0)
     def read_current_preset(self):
      trace.append('read')
      return types.SimpleNamespace(SerializeToString=lambda:b'synthetic private test tone')
     def close(self):self.closed=True;trace.append('closed')
    handle=Handle();handles.append(handle);trace.append('connected');return handle
   def refresh(p=None):
    b.snapshot={'connected':True,'rows':[]}
    if len(handles)==2:b.running=False
   b.connector=connector;b.refresh=refresh
   def sleeping(seconds):
    self.assertTrue(handles[0].closed)
    self.assertTrue(b.snapshot['officialEditor'])
    self.assertEqual(len(handles),1)
    trace.append('paused')
   with patch('companion.backend.running_editor',side_effect=[False,True,True,False]),patch('companion.backend.time.sleep',side_effect=sleeping),patch('companion.backend.catalog_view',return_value=[]):b.run()
   self.assertEqual(trace,['connected','read','closed','paused','paused','connected','read','closed'])
   self.assertEqual(len(handles),2);self.assertTrue(b.snapshot['connected'])
   self.assertEqual(len(list(b.private.glob('live-before-*.preset'))),2)
