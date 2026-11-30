"""Build a standalone Mac QCPad. No local config, account or signing data is bundled."""
from pathlib import Path
import os,plistlib,shutil,subprocess
root=Path(__file__).resolve().parents[1];os.chdir(root)
os.environ.setdefault('PYINSTALLER_CONFIG_DIR',str(root/'work/pyinstaller-cache'))
python=root/'work/venv/bin/python';build=Path(os.environ.get('QCPAD_MAC_BUILD_DIR',str(root/'build/Mac'))).resolve();out=build/'QCPad.app';resources=out/'Contents/Resources';binary=out/'Contents/MacOS';resources.mkdir(parents=True,exist_ok=True);binary.mkdir(exist_ok=True)
subprocess.run(['xcrun','swiftc','-parse-as-library','-O','mac/App.swift','mac/DirectEditor.swift','mac/ShareSession.swift','ios/BridgeClient.swift','ios/BluetoothEditor.swift','-target','arm64-apple-macos14.0','-module-cache-path','work/module-cache','-framework','AppKit','-framework','WebKit','-framework','CoreBluetooth','-framework','Network','-framework','Security','-lcompression','-o',str(binary/'QCPad')],check=True)
subprocess.run(['xcrun','swiftc','-O','native/MIDICommand.swift','-module-cache-path','work/module-cache','-framework','CoreMIDI','-o',str(resources/'qcpad-midi')],check=True)
subprocess.run([str(python),'-m','PyInstaller','--noconfirm','--clean','--onedir','--name','qcpad-usb-engine','--paths','.','--paths','third_party/pyquadcortex','--collect-all','pyquadcortex','--hidden-import','hid','--hidden-import','companion.direct_dispatch','--distpath',str(build/'EngineDist'),'--workpath',str(build/'PyInstaller'),'--specpath',str(build),'mac/usb_engine.py'],check=True)
if (resources/'DirectEngine').exists():shutil.rmtree(resources/'DirectEngine')
shutil.copytree(build/'EngineDist/qcpad-usb-engine',resources/'DirectEngine',symlinks=True)
shutil.copytree(root/'web',resources/'web',dirs_exist_ok=True)
fixture=subprocess.check_output(['node','-e',"process.stdout.write(JSON.stringify(require('./tests/fixture.cjs')))"],text=True);(resources/'PreviewFixture.json').write_text(fixture)
subprocess.run([str(python),'scripts/collect_licenses.py'],check=True);shutil.copytree(root/'build/BridgeLicenses',resources/'Licenses',dirs_exist_ok=True)
for name in ['LICENSE','ACKNOWLEDGEMENTS.md']:shutil.copy2(root/name,resources/name)
info=dict(CFBundleDisplayName='QCPad',CFBundleName='QCPad',CFBundleExecutable='QCPad',CFBundleIdentifier='com.privatezero.qcpad.mac',CFBundlePackageType='APPL',CFBundleShortVersionString='0.13.3',CFBundleVersion='58',LSMinimumSystemVersion='14.0',LSApplicationCategoryType='public.app-category.music',NSHighResolutionCapable=True,NSBluetoothAlwaysUsageDescription='Find and reconnect to your selected PedalBridge.',NSLocalNetworkUsageDescription='Find and communicate with PedalBridge on your local network.',NSBonjourServices=['_pedalbridge._tcp'])
icon=root/'resources/brand/qcpad-icon.png'
if icon.exists():
 iconset=build/'QCPad.iconset';iconset.mkdir(exist_ok=True)
 for size in [16,32,128,256,512]:
  for scale in [1,2]:subprocess.run(['sips','-z',str(size*scale),str(size*scale),str(icon),'--out',str(iconset/f'icon_{size}x{size}{"@2x" if scale==2 else ""}.png')],check=True,stdout=subprocess.DEVNULL)
 subprocess.run(['iconutil','-c','icns',str(iconset),'-o',str(resources/'QCPad.icns')],check=True);info['CFBundleIconFile']='QCPad'
(out/'Contents/Info.plist').write_bytes(plistlib.dumps(info))
identity=os.environ.get('CODE_SIGN_IDENTITY','Apple Development');magic={bytes.fromhex(s) for s in ['feedface','cefaedfe','feedfacf','cffaedfe','cafebabe','bebafeca','cafebabf']}
for p in sorted(out.rglob('*'),key=lambda p:len(p.parts),reverse=True):
 if p.is_file() and not p.is_symlink():
  with p.open('rb') as f:head=f.read(4)
  if head in magic:subprocess.run(['codesign','--force','--sign',identity,'--timestamp=none',str(p)],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
subprocess.run(['codesign','--force','--sign',identity,'--timestamp=none',str(out)],check=True)
subprocess.run(['codesign','--verify','--deep','--strict',str(out)],check=True)
print(out)
