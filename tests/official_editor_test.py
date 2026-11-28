import threading,unittest
from unittest.mock import patch,Mock
from companion.backend import Backend
from companion.official_editor import matches_editor
class OfficialEditorTest(unittest.TestCase):
 def test_official_open_prevents_connect(self):
  b=Backend.__new__(Backend);b.running=True;b.q=None;b.connector=Mock()
  def finish(_):b.running=False
  with patch('companion.backend.running_editor',return_value=True),patch('companion.backend.time.sleep',side_effect=finish):b.run()
  b.connector.assert_not_called();self.assertTrue(b.snapshot['officialEditor']);self.assertFalse(b.snapshot['connected'])
 def test_official_open_blocks_queued_write(self):
  b=Backend.__new__(Backend)
  with patch('companion.backend.running_editor',return_value=True):
   with self.assertRaisesRegex(ValueError,'Cortex Control is open'):b.command({'action':'parameter'})
 def test_exact_path(self):
  self.assertTrue(matches_editor('qc','/Applications/Neural DSP/Cortex Control.app/Contents/MacOS/Cortex Control'))
  self.assertFalse(matches_editor('qc','/Applications/QCPad.app/Contents/MacOS/QCPad'))
