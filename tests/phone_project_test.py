"""Phone builds remain separate from the owner's full USB-capable iPad target."""
import os,plistlib,subprocess,sys,unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
class PhoneProjectTests(unittest.TestCase):
 def test_phone_generation_preserves_ipad_project_and_resources(self):
  paths=[ROOT/'CortexPad.xcodeproj/project.pbxproj',ROOT/'build/Resources/Info.plist',ROOT/'ios/CortexPad.entitlements']
  before={p:p.read_bytes() for p in paths if p.exists()}
  subprocess.run([sys.executable,str(ROOT/'scripts/prepare_project.py')],cwd=ROOT,env=dict(os.environ,QCPAD_PHONE='1',QCPAD_UI_TESTS='1'),check=True,capture_output=True)
  for path,data in before.items():self.assertEqual(path.read_bytes(),data,str(path))
  info=plistlib.loads((ROOT/'build/PhoneResources/Info.plist').read_bytes())
  self.assertEqual(info['CFBundleVersion'],'62');self.assertIn('UIInterfaceOrientationPortrait',info['UISupportedInterfaceOrientations'])
  project=(ROOT/'QCPadPhone.xcodeproj/project.pbxproj').read_text()
  self.assertIn('QCPAD_PHONE',project);self.assertIn('QCPAD_STORE',project);self.assertIn('TARGETED_DEVICE_FAMILY = "1"',project)
  self.assertIn('ios/StoreNativeEditor.m',project)
