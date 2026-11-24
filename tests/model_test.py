import sys,pathlib,unittest,types
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]));sys.path.insert(0,'third_party/pyquadcortex')
from companion.model import normalize,category,catalog_view
from pyquadcortex.protocol.proto import Preset_pb2 as bp
class FakeParam:
 index=0;name='GAIN';hidden=False;type='knob';options=[];minimum=0.;maximum=10.;units='';default=5.
 def to_real(self,v):return v*10
class ModelTest(unittest.TestCase):
 def model(self,id=1,category='Overdrive'):
  return types.SimpleNamespace(id=id,name='Example',category=category,category_id=1,based_on='',parameters=[FakeParam()],hidden=False,internal=False,category_hidden=False)
 def test_categories(self):
  self.assertEqual(category('Cabsim Guitar (M)'),'CAB');self.assertEqual(category('Neural Capture'),'NEURAL CAPTURE')
 def test_catalog_filters_internal(self):
  a=self.model();b=self.model(2);b.hidden=True
  self.assertEqual([m['id'] for m in catalog_view([a,b])],[1])
 def test_numeric_value_and_position(self):
  p=bp.BinaryPreset();chain=p.chains.add();chain.in_portid=1;m=chain.models.add();m.hash=1;v=m.params.add();v.index=0;v.param_values.add().float_value=.25
  q=types.SimpleNamespace(catalog={1:self.model()});state=normalize(q,p,0,'Example',255,'/synthetic')
  self.assertEqual(state['slot'],'32H');self.assertEqual(state['rows'][0]['cells'][0]['parameters'][0]['real'],2.5)
  self.assertNotIn('author',state)
 def test_capture_title_omits_identifier(self):
  a=self.model(14000,'Neural Capture');pr=FakeParam();pr.name='file_name';pr.type='string';a.parameters=[pr];p=bp.BinaryPreset();m=p.chains.add().models.add();m.hash=14000;m.params.add().param_values.add().string_value='a'*64+'Example Capture'
  s=normalize(types.SimpleNamespace(catalog={14000:a}),p)
  self.assertEqual(s['rows'][0]['cells'][0]['name'],'Example Capture')
if __name__=='__main__':unittest.main()
