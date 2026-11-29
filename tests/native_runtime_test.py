"""Reject a direct runtime with missing transitively imported modules."""
import pathlib,sys,tempfile,shutil,unittest
root=pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'scripts'))
from native_runtime import validate_companion_runtime,validate_current_sources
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
 def test_current_source_check_rejects_stale_or_missing_staging(self):
  with tempfile.TemporaryDirectory() as td:
   engine=pathlib.Path(td);shutil.copytree(root/'companion',engine/'companion')
   for name in ['entry.py','qualification.py','regression.py']:shutil.copy2(root/'ios/python'/name,engine/name)
   self.assertTrue(validate_current_sources(engine,root))
   backend=engine/'companion/backend.py';original=backend.read_bytes();backend.write_text('old staged engine')
   with self.assertRaisesRegex(RuntimeError,'backend.py'):validate_current_sources(engine,root)
   backend.write_bytes(original);(engine/'companion/official_editor.py').unlink()
   with self.assertRaisesRegex(RuntimeError,'official_editor.py'):validate_current_sources(engine,root)
if __name__=='__main__':unittest.main()
