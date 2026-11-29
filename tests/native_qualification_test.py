"""Native qualification may write only a new spare and restore captured state."""
import sys,pathlib,tempfile,types,threading,unittest
from unittest.mock import patch
root=pathlib.Path(__file__).resolve().parents[1]
sys.path[:0]=[str(root),str(root/'ios/python'),str(root/'third_party/pyquadcortex')]
from qualification import ControlQualification
from companion.backend import Backend
from pyquadcortex.protocol.proto import Preset_pb2 as bp
class FakeEditor:
 def __init__(self,path):
  b=Backend.__new__(Backend);self.backend=b;b.lock=threading.RLock();b.private=path;b.native_id='connection';b.history_device='device';self.calls=[]
  b.preset=bp.BinaryPreset();row=b.preset.chains.add(row=0);m=row.models.add(column=1,hash=100)
  for index in range(2):m.params.add(index=index).param_values.add().float_value=.5
  self.stored={3:bp.BinaryPreset.FromString(b.preset.SerializeToString())};self.stored[3].chains[0].models[0].params[0].param_values[0].float_value=.2
  self.entries={3:'Existing preset'};self.empty=True
  b.snapshot=dict(connected=True,folder='/media/user/presets',position=3,scene=0,dirty=True,directory=[dict(key='/media/user/presets',factory=False)])
  def refresh():
   b.snapshot['_connectionID']=b.native_id
   b.snapshot['rows']=[dict(row=0,cells=[dict(row=0,col=1,id=100,category='AMP',parameters=[dict(index=i,name='BASS' if i==0 else 'TREBLE',editable=True,minimum=0,maximum=10,wire=p.param_values[0].float_value,real=p.param_values[0].float_value*10) for i,p in enumerate(b.preset.chains[0].models[0].params)])])]
  b.refresh=refresh;b.q=types.SimpleNamespace(switch_scene=lambda v:b.snapshot.update(scene=v));refresh()
 def dispatch(self,action,body):
  b=self.backend
  if action=='state':return b.snapshot
  op=body['action'];self.calls.append(op)
  if op=='slots':return [dict(index=k,name=v) for k,v in self.entries.items()]+([dict(index=250,name='')] if self.empty and 250 not in self.entries else [])
  if op=='save':
   assert body['position']==250 and 250 not in self.entries and not body['overwrite']
   self.stored[250]=bp.BinaryPreset.FromString(b.preset.SerializeToString());self.entries[250]=body['name'];b.snapshot.update(position=250,dirty=False)
  if op=='recall':b.preset=bp.BinaryPreset.FromString(self.stored[body['position']].SerializeToString());b.snapshot.update(position=body['position'],dirty=False)
  b.refresh();return b.snapshot
class QualificationTests(unittest.TestCase):
 def setup_session(self,td):
  e=FakeEditor(pathlib.Path(td));q=ControlQualification(e);return e,q
 def test_new_spare_observation_and_original_unsaved_restoration(self):
  with tempfile.TemporaryDirectory() as td:
   e,q=self.setup_session(td);original=q.engine().preset.SerializeToString();q.dispatch({'operation':'begin'})
   self.assertEqual(e.backend.snapshot['position'],250);self.assertAlmostEqual(e.stored[3].chains[0].models[0].params[0].param_values[0].float_value,.2)
   e.backend.preset.chains[0].models[0].params[0].param_values[0].float_value=.4
   proof=q.dispatch({'operation':'observe','view':'knobs'});self.assertTrue(proof['changed']);self.assertTrue(proof['otherSettingsPreserved'])
   def restore(b,p):
    self.assertEqual(b.snapshot['position'],3);self.assertEqual(p.SerializeToString(),original);b.preset.CopyFrom(p);b.snapshot['dirty']=True
   with patch('qualification.apply',restore):result=q.dispatch({'operation':'finish'})
   self.assertTrue(all(result[k] for k in ['toneRestored','locationRestored','dirtyPreserved','savedPresetsPreserved']))
 def test_persisted_recovery_verifies_device_and_original_bytes(self):
  with tempfile.TemporaryDirectory() as td:
   e,q=self.setup_session(td);original=e.backend.preset.SerializeToString();q.dispatch({'operation':'begin'})
   recovery=ControlQualification(e);e.backend.history_device='another pedal'
   with self.assertRaisesRegex(RuntimeError,'Different pedal'):recovery.dispatch({'operation':'recover'})
   e.backend.history_device='device'
   def restore(b,p):b.preset.CopyFrom(p);b.snapshot['dirty']=True
   with patch('qualification.apply',restore):result=recovery.dispatch({'operation':'recover'})
   self.assertTrue(result['toneRestored']);self.assertEqual(e.backend.preset.SerializeToString(),original)
 def test_unique_short_spare_name_and_recoverable_listing_failure(self):
  with tempfile.TemporaryDirectory() as td:
   e,q=self.setup_session(td);dispatch=e.dispatch;reads=[0]
   def broken(action,body):
    result=dispatch(action,body)
    if body.get('action')=='slots':
     reads[0]+=1
     if reads[0]==2:return []
    return result
   e.dispatch=broken
   with self.assertRaisesRegex(RuntimeError,'directory readback'):q.dispatch({'operation':'begin'})
   ledger=__import__('json').loads((pathlib.Path(td)/'direct-controls-session.json').read_text())
   self.assertIn('spareFingerprint',ledger);self.assertLessEqual(len(ledger['name']),20)
   self.assertTrue(ledger['name'].startswith('QC USB '))
   self.assertEqual(e.backend.snapshot['position'],250)
 def test_linked_scene_values_change_together_and_other_values_remain_guarded(self):
  with tempfile.TemporaryDirectory() as td:
   e,q=self.setup_session(td)
   param=e.backend.preset.chains[0].models[0].params[0]
   for _ in range(7):param.param_values.add().float_value=.5
   q.dispatch({'operation':'begin'})
   param=e.backend.preset.chains[0].models[0].params[0]
   for value in param.param_values:value.float_value=.4
   self.assertTrue(q.dispatch({'operation':'observe','view':'knobs'})['changed'])
   param.param_values[7].float_value=.3
   with self.assertRaisesRegex(RuntimeError,'mirror differs'):q.dispatch({'operation':'observe','view':'knobs'})
 def test_no_empty_spare_rejects_before_save(self):
  with tempfile.TemporaryDirectory() as td:
   e,q=self.setup_session(td);e.empty=False
   with self.assertRaisesRegex(RuntimeError,'No empty'):q.dispatch({'operation':'begin'})
   self.assertNotIn('save',e.calls)
 def test_changed_identity_and_unrelated_parameter_reject(self):
  with tempfile.TemporaryDirectory() as td:
   e,q=self.setup_session(td);q.dispatch({'operation':'begin'});e.backend.native_id='replacement'
   with self.assertRaisesRegex(RuntimeError,'identity changed'):q.dispatch({'operation':'finish'})
   e.backend.native_id='connection';e.backend.preset.chains[0].models[0].params[1].param_values[0].float_value=.7
   before=len(e.calls)
   with self.assertRaisesRegex(RuntimeError,'test was checking BASS.*Finish USB test'):q.dispatch({'operation':'observe','view':'sliders'})
   self.assertEqual(len(e.calls),before,'A paused observation must not replay or restore an edit')
 def test_restoration_refuses_another_loaded_preset(self):
  with tempfile.TemporaryDirectory() as td:
   e,q=self.setup_session(td);q.dispatch({'operation':'begin'});e.backend.snapshot['position']=4;before=len(e.calls)
   with self.assertRaisesRegex(RuntimeError,'Not on the allocated'):q.dispatch({'operation':'finish'})
   self.assertEqual(len(e.calls),before)
if __name__=='__main__':unittest.main()
