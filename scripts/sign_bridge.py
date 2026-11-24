"""Sign all bundled Mach-O code with the owner's existing Apple identity."""
import os,pathlib,plistlib,subprocess
root=pathlib.Path(__file__).resolve().parent.parent
app=root/'build/dist/CortexPad Bridge.app'
info=app/'Contents/Info.plist';p=plistlib.loads(info.read_bytes());p.update(CFBundleShortVersionString='0.1.0',CFBundleVersion='1',NSLocalNetworkUsageDescription='CortexPad Bridge accepts encrypted connections from your paired iPad to control your USB-connected Quad Cortex.',LSApplicationCategoryType='public.app-category.music');info.write_bytes(plistlib.dumps(p))
identity=os.environ.get('APPLE_SIGNING_IDENTITY','Apple Development: JASOA ALLEN CARNELL (ZS9744RKX5)')
def sign(path):subprocess.run(['/usr/bin/codesign','--force','--sign',identity,'--options','runtime','--timestamp=none',str(path)],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
files=[]
for path in app.rglob('*'):
 if path.is_symlink() or not path.is_file():continue
 kind=subprocess.run(['/usr/bin/file','-b',str(path)],capture_output=True,text=True).stdout
 if 'Mach-O' in kind:files.append(path)
for path in sorted(files,key=lambda p:len(p.parts),reverse=True):sign(path)
for path in sorted(app.rglob('*.framework'),key=lambda p:len(p.parts),reverse=True):sign(path)
sign(app);subprocess.run(['/usr/bin/codesign','--verify','--deep','--strict','--verbose=2',str(app)],check=True)
print('Signed and verified',len(files),'native binaries. Development signing; not notarized.')
