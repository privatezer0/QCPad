"""Validate actual iPad packaging, not just the existence of a signed dext."""
import pathlib,sys,plistlib,subprocess
from native_runtime import validate_companion_runtime,validate_current_sources
from python_privacy import validate as validate_python_privacy
app=pathlib.Path(sys.argv[1]);info=plistlib.loads((app/'Info.plist').read_bytes())
assert (app/'Frameworks/Python.framework/Python').is_file(),'Linked Python runtime must be embedded'
assert (app/'engine/entry.py').is_file(),'Direct editor engine is missing'
assert (app/'engine/qualification.py').is_file(),'Native qualification module required by entry is missing'
assert (app/'engine/regression.py').is_file(),'Native regression module is missing'
validate_companion_runtime(app/'engine/companion')
validate_current_sources(app/'engine',pathlib.Path(__file__).resolve().parents[1])
if int(info['CFBundleVersion'])>=26:
 assert (app/'engine/companion/bulk_library.py').is_file(),'Bulk librarian engine missing'
 assert (app/'web/bulk-library.js').is_file(),'Bulk librarian UI missing'
if int(info['CFBundleVersion'])>=24:
 for module in ('two_track.py','preset_files.py'):assert (app/'engine/companion'/module).is_file(),'File/track engine missing'
 assert (app/'web/preset-files.js').is_file(),'Preset file UI missing'
 assert info.get('UIFileSharingEnabled') is True
if int(info['CFBundleVersion'])>=23:
 for module in ('looper_features.py','ir_features.py'):assert (app/'engine/companion'/module).is_file(),'Looper/library engine missing'
 assert (app/'web/looper.js').is_file(),'Looper panel missing'
if int(info['CFBundleVersion'])>=22:
 for module in ('advanced_features.py','library_features.py','calibration.py'):assert (app/'engine/companion'/module).is_file(),'Advanced editor engine missing'
 for module in ('advanced.js','librarian.js'):assert (app/'web'/module).is_file(),'Advanced editor UI missing'
if int(info['CFBundleVersion'])>=21:
 assert (app/'engine/companion/physical_io.py').is_file(),'Physical I/O engine missing'
 assert (app/'web/io.js').is_file(),'Physical I/O interface missing'
if int(info['CFBundleVersion'])>=20:
 for module in ('routing_features.py','global_eq.py'):assert (app/'engine/companion'/module).is_file(),'Checked routing/EQ engine is missing'
 assert (app/'web/eq.js').is_file(),'Global EQ interface must ship'
if int(info['CFBundleVersion'])>=19:assert (app/'engine/companion/editor_features.py').is_file(),'Checked editing and history engine is missing'
if int(info['CFBundleVersion'])>=16:
 assert (app/'web/presentation.js').is_file(),'Responsive presentation layer must ship with the editor'
expected=app/'SystemExtensions/com.privatezero.cortexpad.usbdriver.dext'
assert expected.is_dir(),'iPad driver must be in the shallow bundle SystemExtensions folder'
assert not (app/'Library/SystemExtensions').exists(),'Mac-style driver directory is not an iPad registration path'
assert len(list(app.rglob('*.dext')))==1,'Duplicate driver bundles can confuse registration'
assert (app/'Settings.bundle/Root.plist').is_file(),'App settings should provide system driver access'
d=plistlib.loads((expected/'Info.plist').read_bytes());assert d['CFBundleIdentifier']=='com.privatezero.cortexpad.usbdriver'
assert (expected/'embedded.mobileprovision').is_file()
assert expected.stem==d['CFBundleIdentifier'],'Driver filename must match its bundle identifier'
assert (expected/d['CFBundleExecutable']).is_file()
host=plistlib.loads(subprocess.check_output(['/usr/bin/codesign','--display','--entitlements',':-',str(app)],stderr=subprocess.DEVNULL))
assert 'com.apple.developer.system-extension.install' not in host,'macOS extension-install entitlement must not ship on iPad'
assert host.get('com.apple.developer.driverkit.communicates-with-drivers') is True
validate_python_privacy(app)
profile=plistlib.loads(subprocess.check_output(['/usr/bin/security','cms','-D','-i',str(expected/'embedded.mobileprovision')]))
assert 'iOS' in profile.get('Platform',[]),'Driver profile must support iOS'
signed=plistlib.loads(subprocess.check_output(['/usr/bin/codesign','--display','--entitlements',':-',str(expected)],stderr=subprocess.DEVNULL))
allowed=profile['Entitlements']['com.apple.developer.driverkit.transport.usb']
for requested in signed['com.apple.developer.driverkit.transport.usb']:
 assert any(all(k in grant and (grant[k]=='*' or grant[k]==v) for k,v in requested.items()) for grant in allowed),'Driver USB entitlement must match the development profile grant shape'
personality=d['IOKitPersonalities']['CortexUSBDriver']
assert (personality['idVendor'],personality['idProduct'],personality['IOProviderClass'])==(5418,34826,'IOUSBHostDevice'),'Driver device match must remain scoped to Quad Cortex'
subprocess.run(['/usr/bin/codesign','--verify','--deep','--strict',str(app)],check=True)
print('Validated iPad SystemExtensions placement, one signed driver, settings bundle and provisioning. Host build',info['CFBundleVersion'],'driver build',d['CFBundleVersion'])
