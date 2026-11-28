"""Reject a direct runtime with missing transitively imported modules."""
import pathlib,sys,tempfile,shutil,unittest
root=pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'scripts'))
from native_runtime import validate_companion_runtime
class NativeRuntimeTests(unittest.TestCase):
 def test_dependency_closure_and_missing_runtime_modules(self):
  with tempfile.TemporaryDirectory() as td:
   package=pathlib.Path(td)/'companion';shutil.copytree(root/'companion',package)
   for name in ['app.py','service.py']:(package/name).unlink()
   self.assertTrue(validate_companion_runtime(package))
   for name in ['official_editor.py','edit_history.py']:
    original=(package/name).read_bytes();(package/name).unlink()
    with self.assertRaisesRegex(RuntimeError,name):validate_companion_runtime(package)
    (package/name).write_bytes(original)
if __name__=='__main__':unittest.main()
