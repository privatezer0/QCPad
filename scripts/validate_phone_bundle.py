"""Validate the complete iPhone PedalBridge host without changing the iPad build."""
import hashlib,pathlib,plistlib,subprocess,sys
app=pathlib.Path(sys.argv[1]);root=pathlib.Path(__file__).resolve().parents[1]
info=plistlib.loads((app/'Info.plist').read_bytes())
assert info['CFBundleIdentifier']=='com.privatezero.cortexpad' and info['CFBundleDisplayName']=='QCPad'
assert info['UIDeviceFamily']==[1]
assert info['CFBundleShortVersionString']=='1.1' and info['CFBundleVersion']=='61'
assert info['UISupportedInterfaceOrientations']==['UIInterfaceOrientationPortrait','UIInterfaceOrientationLandscapeLeft','UIInterfaceOrientationLandscapeRight']
assert info['NSBluetoothAlwaysUsageDescription'] and info['NSLocalNetworkUsageDescription'] and '_pedalbridge._tcp' in info['NSBonjourServices']
assert info.get('UIFileSharingEnabled') and info.get('LSSupportsOpeningDocumentsInPlace')
assert not list(app.rglob('*.dext')) and not list(app.rglob('Python.framework')) and not (app/'engine').exists()
for source in (root/'web').iterdir():
 if source.is_file():assert (app/'web'/source.name).read_bytes()==source.read_bytes(),'Shared editor asset mismatch: '+source.name
assert (app/'Settings.bundle/Root.plist').read_bytes()==(root/'ios/Settings.bundle/Root.plist').read_bytes()
ent=plistlib.loads(subprocess.check_output(['codesign','-d','--entitlements',':-',str(app)],stderr=subprocess.DEVNULL))
assert not any('driverkit' in key or 'system-extension' in key for key in ent)
subprocess.run(['codesign','--verify','--deep','--strict',str(app)],check=True)
profile=plistlib.loads(subprocess.check_output(['security','cms','-D','-i',str(app/'embedded.mobileprovision')],stderr=subprocess.DEVNULL))
assert profile['Entitlements']['application-identifier'].endswith('.com.privatezero.cortexpad')
assert profile.get('ProvisionedDevices'),'Development installer must have provisioned devices'
print('Validated signed full iPhone editor: identity, 1.1(61), portrait/landscape, all shared features/resources, Bluetooth/PedalBridge, Files, no unsupported USB driver.')
