"""The unattended hardware harness must stop and preserve restoration evidence."""
import pathlib,sys,tempfile,types,unittest
from unittest.mock import patch
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]/'ios/python'))
import regression
class NativeRegressionTests(unittest.TestCase):
 def test_begin_failure_never_calls_cleanup_for_an_uncaptured_session(self):
  with tempfile.TemporaryDirectory() as td:
   b=types.SimpleNamespace(private=pathlib.Path(td),clipboard='original')
   calls=[]
   def dispatch(body):raise RuntimeError('No empty spare')
   q=types.SimpleNamespace(session=None,dispatch=dispatch,finish=lambda b:calls.append('write'))
   result=regression.run(q,b)
   self.assertEqual(result['stage'],'regression-failed');self.assertIn('No empty spare',result['failure']);self.assertFalse(calls);self.assertEqual(b.clipboard,'original')
 def test_failure_after_allocation_always_attempts_native_restoration_once(self):
  with tempfile.TemporaryDirectory() as td:
   calls=[];b=types.SimpleNamespace(private=pathlib.Path(td),clipboard='original',refresh=lambda:None,snapshot={'transport':'bridge'})
   restored=dict(toneRestored=True,locationRestored=True,dirtyPreserved=True,savedPresetsPreserved=True)
   def finish(b):calls.append('finish');return restored
   q=types.SimpleNamespace(session={'cell':(0,1,42),'index':0},dispatch=lambda v:{},finish=finish)
   with patch.object(regression.State,'capture',return_value=types.SimpleNamespace(fingerprint='native')):result=regression.run(q,b)
   self.assertEqual(calls,['finish']);self.assertEqual(result['restoration'],restored);self.assertEqual(result['stage'],'regression-failed');self.assertEqual(b.clipboard,'original')
