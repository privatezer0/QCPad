"""One original brand master for Apple and Android hosts."""
import pathlib,unittest
class IconTests(unittest.TestCase):
 def test_all_builders_use_same_tracked_master(self):
  root=pathlib.Path(__file__).resolve().parents[1];master=root/'resources/brand/qcpad-icon.png'
  self.assertTrue(master.read_bytes().startswith(bytes.fromhex('89504e470d0a1a0a')))
  for script in ['build_android.py','build_mac.py','prepare_project.py']:
   self.assertIn('resources/brand/qcpad-icon.png',(root/'scripts'/script).read_text())
  self.assertIn('@drawable/qcpad_icon',(root/'Android/app/src/main/res/drawable/icon.xml').read_text())
