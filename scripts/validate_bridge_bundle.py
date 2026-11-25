"""Reject accidental legacy drivers/runtime or direct-USB entitlements in QCPad."""
import pathlib,plistlib,subprocess,sys
p=pathlib.Path(sys.argv[1]);info=plistlib.loads((p/'Info.plist').read_bytes())
assert info['CFBundleDisplayName']=='QCPad'
assert info['UISupportedInterfaceOrientations']==['UIInterfaceOrientationLandscapeLeft','UIInterfaceOrientationLandscapeRight']
assert info.get('NSLocalNetworkUsageDescription') and '_pedalbridge._tcp' in info['NSBonjourServices']
assert not list(p.rglob('*.dext')) and not list(p.rglob('Python.framework')) and not (p/'engine').exists()
assert not (p/'SystemExtensions').exists()
raw=subprocess.check_output(['codesign','-d','--entitlements',':-',str(p)],stderr=subprocess.DEVNULL)
ent=plistlib.loads(raw)
assert not any('driverkit' in key or 'system-extension' in key for key in ent)
subprocess.run(['codesign','--verify','--deep','--strict',str(p)],check=True)
print('QCPad bridge-only signed bundle verified: landscape, network permission, no driver/Python or legacy USB entitlements.')
