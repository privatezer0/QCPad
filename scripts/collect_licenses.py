from pathlib import Path
from importlib.metadata import distribution
import shutil
root=Path(__file__).resolve().parent.parent
out=root/'build/BridgeLicenses';out.mkdir(parents=True,exist_ok=True)
for p,name in [(root/'LICENSE','CortexPad-MIT.txt'),(root/'third_party/pyquadcortex/LICENSE','pyquadcortex-MIT.txt'),(root/'ACKNOWLEDGEMENTS.md','Acknowledgements.md')]:shutil.copy2(p,out/name)
for name in ['hidapi','protobuf','typing_extensions','pyinstaller']:
 d=distribution(name)
 for f in d.files or []:
  if 'license' in str(f).lower() and d.locate_file(f).is_file():
   dest=out/name/str(f).split('/')[-1];dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(d.locate_file(f),dest)
python_license=Path('/Library/Frameworks/Python.framework/Versions/3.13/Resources/English.lproj/License.rtf')
if python_license.exists():shutil.copy2(python_license,out/'Python-License.rtf')
