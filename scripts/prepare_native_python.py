"""Stage pure-Python protocol sources; binary runtime stays outside Git."""
from pathlib import Path
import shutil,hashlib,subprocess,tarfile
from importlib.metadata import distribution
root=Path(__file__).resolve().parent.parent
archive=root/'work/Python-3.13-iOS-support.b18.tar.gz'
url='https://github.com/beeware/Python-Apple-support/releases/download/3.13-b18/Python-3.13-iOS-support.b18.tar.gz'
expected='d06acf2a9c7964a8689566353a0e707402eff822037de5e29ba0e16040f7047d'
archive.parent.mkdir(parents=True,exist_ok=True)
if not archive.exists():subprocess.run(['/usr/bin/curl','--fail','--location','--retry','2','--output',str(archive),url],check=True)
if hashlib.sha256(archive.read_bytes()).hexdigest()!=expected:raise RuntimeError('Python support archive SHA256 mismatch; build refused.')
runtime=root/'work/python-ios'
if not (runtime/'Python.xcframework/Info.plist').exists():
 with tarfile.open(archive) as source:source.extractall(runtime,filter='data')
out=root/'build/NativeResources/engine';out.mkdir(parents=True,exist_ok=True)
shutil.copy2(root/'ios/python/entry.py',out/'entry.py')
shutil.copy2(root/'ios/python/qualification.py',out/'qualification.py')
shutil.copy2(root/'ios/python/regression.py',out/'regression.py')
ignore=shutil.ignore_patterns('__pycache__','*.pyc')
native_companion=out/'companion';native_companion.mkdir(exist_ok=True)
for name in ['__init__.py','backend.py','official_editor.py','edit_history.py','direct_dispatch.py','model.py','editor_features.py','routing_features.py','global_eq.py','physical_io.py','advanced_features.py','library_features.py','bulk_library.py','calibration.py','looper_features.py','capture_library.py','ir_features.py','ir_files.py','two_track.py','preset_files.py']:shutil.copy2(root/'companion'/name,native_companion/name)
for name in ['service.py','app.py']:
 p=native_companion/name
 if p.exists():p.unlink()
shutil.copytree(root/'third_party',out/'third_party',dirs_exist_ok=True,ignore=ignore)
for name,path in [('protobuf','google'),('typing_extensions','typing_extensions.py')]:
 d=distribution(name)
 if name=='protobuf':
  target=out/'google';target.mkdir(exist_ok=True)
  shutil.copytree(d.locate_file('google/protobuf'),target/'protobuf',dirs_exist_ok=True,ignore=shutil.ignore_patterns('__pycache__','*.pyc','*.so'))
 else:shutil.copy2(d.locate_file(path),out/path)
print('Python support SHA256:',hashlib.sha256(archive.read_bytes()).hexdigest())
print('Staged on-device protocol engine; no server is started.')

licenses=out/'Licenses';licenses.mkdir(exist_ok=True)
for source,name in [(root/'LICENSE','CortexPad.txt'),(root/'ACKNOWLEDGEMENTS.md','Acknowledgements.md'),(root/'third_party/AppleDriverSample-LICENSE.txt','AppleDriverSample.txt'),(runtime/'Python.xcframework/lib/python3.13/LICENSE.txt','Python.txt')]:shutil.copy2(source,licenses/name)
for package in ['protobuf','typing_extensions']:
 d=distribution(package)
 for file in d.files or []:
  if 'license' in str(file).lower() and d.locate_file(file).is_file():shutil.copy2(d.locate_file(file),licenses/(package+'-'+Path(str(file)).name))

from native_runtime import validate_companion_runtime
validate_companion_runtime(out/"companion")
