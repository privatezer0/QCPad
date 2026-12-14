"""Generate isolated iPad and phone host projects; no signing material is embedded."""
from pathlib import Path
import hashlib,json,os,plistlib,shutil
root=Path(__file__).resolve().parent.parent
phone=os.environ.get("QCPAD_PHONE")=="1"
resource_dir="build/PhoneResources" if phone else "build/Resources"
out=root/resource_dir;out.mkdir(parents=True,exist_ok=True)
assets=out/'Assets.xcassets/AppIcon.appiconset';assets.mkdir(parents=True,exist_ok=True)
shutil.copy2(root/'resources/brand/qcpad-icon.png',assets/'AppIcon.png')
(assets/'Contents.json').write_text(json.dumps({'images':[{'filename':'AppIcon.png','idiom':'universal','platform':'ios','size':'1024x1024'}],'info':{'author':'xcode','version':1}}))
info=dict(CFBundleDisplayName='QCPad',CFBundleName='QCPad',CFBundleExecutable='$(EXECUTABLE_NAME)',CFBundleIdentifier='$(PRODUCT_BUNDLE_IDENTIFIER)',CFBundlePackageType='APPL',CFBundleShortVersionString='1.1' if phone else '1.0',CFBundleVersion='62' if phone else '60',LSRequiresIPhoneOS=True,UIRequiresFullScreen=True,UILaunchScreen={},UIStatusBarHidden=True,UISupportedInterfaceOrientations=['UIInterfaceOrientationLandscapeLeft','UIInterfaceOrientationLandscapeRight'],ITSAppUsesNonExemptEncryption=False)
info['CFBundleShortVersionString']=os.environ.get('QCPAD_VERSION',info['CFBundleShortVersionString'])
info['CFBundleVersion']=os.environ.get('QCPAD_BUILD',info['CFBundleVersion'])
info.update(UIFileSharingEnabled=True,LSSupportsOpeningDocumentsInPlace=True,UTExportedTypeDeclarations=[dict(UTTypeIdentifier='com.privatezero.qcpreset',UTTypeDescription='QCPad Preset',UTTypeConformsTo=['public.json'],UTTypeTagSpecification={'public.filename-extension':['qcpreset']})],NSBluetoothAlwaysUsageDescription='Find and reconnect to your chosen PedalBridge to control Quad Cortex.',NSLocalNetworkUsageDescription='Connect QCPad to your paired PedalBridge helper to edit Quad Cortex.',NSBonjourServices=['_pedalbridge._tcp'])
if phone:
 info['UISupportedInterfaceOrientations']=['UIInterfaceOrientationPortrait','UIInterfaceOrientationLandscapeLeft','UIInterfaceOrientationLandscapeRight']
 info['UIStatusBarHidden']=False
(out/'Info.plist').write_bytes(plistlib.dumps(info))
if not phone:(root/'ios/CortexPad.entitlements').write_bytes(plistlib.dumps({'com.apple.developer.driverkit.communicates-with-drivers':True}))
store=phone or os.environ.get('QCPAD_DISTRIBUTION')=='1'
objects={}
def obj(k,v):
 i=hashlib.sha256(k.encode()).hexdigest()[:24].upper();objects[i]=v;return i
def ref(path,kind):return obj(path,f'isa = PBXFileReference; lastKnownFileType = {kind}; path = {json.dumps(path)}; sourceTree = "<group>";')
automatic=ref('ios/AutomaticHelper.swift','sourcecode.swift')
native=ref('ios/StoreNativeEditor.m' if store else 'ios/NativeEditor.m','sourcecode.c.objc');ble=ref('ios/BluetoothEditor.swift','sourcecode.swift');engine=ref('build/NativeResources/engine','folder');python=ref('work/python-ios/Python.xcframework','wrapper.xcframework');src=ref('ios/App.swift','sourcecode.swift');bridge=ref('ios/BridgeClient.swift','sourcecode.swift');web=ref('web','folder');privacy=ref('PrivacyInfo.xcprivacy','text.xml');assets=ref(resource_dir+'/Assets.xcassets','folder.assetcatalog');settingsBundle=ref('ios/Settings.bundle','wrapper.plug-in')
def bf(name,r):return obj(name,f'isa=PBXBuildFile;fileRef={r};')
automaticbuild=bf('automaticbuild',automatic)
sb=bf('swiftbuild',src);bb=bf('bridgebuild',bridge);wb=bf('webbuild',web);pb=bf('privacybuild',privacy);ab=bf('assetbuild',assets);st=bf('settingsbuild',settingsBundle)
pe=obj('pythonembed',f'isa=PBXBuildFile;fileRef={python};settings={{ATTRIBUTES=(CodeSignOnCopy,RemoveHeadersOnCopy,);}};')
cp=obj('embedframeworks',f'isa=PBXCopyFilesBuildPhase;buildActionMask=2147483647;dstPath="";dstSubfolderSpec=10;files=({pe},);name="Embed Frameworks";runOnlyForDeploymentPostprocessing=0;')
nb=bf('nativebuild',native);bl=bf('blebuild',ble);eb=bf('enginebuild',engine);pf=bf('pythonlink',python)
if store:
 cp=obj('store-no-embed','isa=PBXCopyFilesBuildPhase;buildActionMask=2147483647;dstPath="";dstSubfolderSpec=10;files=();name="No experimental driver in App Store builds";runOnlyForDeploymentPostprocessing=0;')
sp=obj('sources',f'isa=PBXSourcesBuildPhase;buildActionMask=2147483647;files=({sb},{bb},{nb},{bl},{automaticbuild},);runOnlyForDeploymentPostprocessing=0;')
smoke=ref('ios/RouteSmoke.js','sourcecode.javascript');smokebuild=bf('smokebuild',smoke) if os.environ.get('QCPAD_UI_TESTS')=='1' and not store else ''
rp=obj('resources',f'isa=PBXResourcesBuildPhase;buildActionMask=2147483647;files=({wb},{pb},{ab},{st}{','+eb if not store else ''}{','+smokebuild if smokebuild else ''},);runOnlyForDeploymentPostprocessing=0;')
fp=obj('frameworks',f'isa=PBXFrameworksBuildPhase;buildActionMask=2147483647;files=({pf+',' if not store else ''});runOnlyForDeploymentPostprocessing=0;')
pp=obj('runtime','isa=PBXShellScriptBuildPhase;buildActionMask=2147483647;files=();inputPaths=();outputPaths=();name="Embed protocol runtime and USB driver";runOnlyForDeploymentPostprocessing=0;shellPath=/bin/bash;shellScript='+json.dumps('bash "$PROJECT_DIR/scripts/embed_native_python.sh"')+';alwaysOutOfDate=1;')
if store:
 pp=obj('store-flag','isa=PBXShellScriptBuildPhase;buildActionMask=2147483647;files=();inputPaths=();outputPaths=();name="App Store bridge-only host";runOnlyForDeploymentPostprocessing=0;shellPath=/bin/bash;shellScript="true";')
 (out/'Store.entitlements').write_bytes(plistlib.dumps({}))
configs=[]
for config in ['Debug','Release']:
 settings=dict(PRODUCT_NAME='CortexPad',PRODUCT_BUNDLE_IDENTIFIER='com.privatezero.cortexpad',SDKROOT='iphoneos',SUPPORTED_PLATFORMS='iphoneos iphonesimulator',ARCHS='arm64',TARGETED_DEVICE_FAMILY='1' if phone else '2',IPHONEOS_DEPLOYMENT_TARGET='18.0',SWIFT_VERSION='5.0',INFOPLIST_FILE=resource_dir+'/Info.plist',CODE_SIGN_STYLE='Automatic',DEVELOPMENT_TEAM=os.environ.get('CORTEXPAD_TEAM_ID',''),SWIFT_OPTIMIZATION_LEVEL='-Onone' if config=='Debug' else '-O',GCC_PREPROCESSOR_DEFINITIONS='$(inherited) DEBUG=1' if config=='Debug' else '$(inherited)',SWIFT_ACTIVE_COMPILATION_CONDITIONS='DEBUG' if config=='Debug' else '',SKIP_INSTALL='NO',CLANG_ENABLE_MODULES='YES',CLANG_ENABLE_OBJC_ARC='YES',SUPPORTS_MACCATALYST='NO',ASSETCATALOG_COMPILER_APPICON_NAME='AppIcon',CODE_SIGN_ENTITLEMENTS='ios/CortexPad.entitlements',ENABLE_USER_SCRIPT_SANDBOXING='NO',SWIFT_OBJC_BRIDGING_HEADER='ios/NativeEditor.h',HEADER_SEARCH_PATHS='$(inherited) $(BUILT_PRODUCTS_DIR)/Python.framework/Headers',OTHER_LDFLAGS='$(inherited) -framework IOKit -framework CoreMIDI -framework SystemExtensions',LD_RUNPATH_SEARCH_PATHS='$(inherited) @executable_path/Frameworks')
 if store:settings.update(CODE_SIGN_ENTITLEMENTS=resource_dir+'/Store.entitlements',SWIFT_ACTIVE_COMPILATION_CONDITIONS='QCPAD_STORE QCPAD_PHONE' if phone else 'QCPAD_STORE',OTHER_LDFLAGS='$(inherited)',HEADER_SEARCH_PATHS='$(inherited)')
 configs.append(obj(config,'isa = XCBuildConfiguration; name = '+config+'; buildSettings = {'+' '.join(f'{k} = {json.dumps(v)};' for k,v in settings.items())+'};'))
cl=obj('configlist',f'isa = XCConfigurationList; buildConfigurations = ({",".join(configs)},); defaultConfigurationName = Release; defaultConfigurationIsVisible = 0;')
product=obj('product','isa = PBXFileReference; explicitFileType = wrapper.application; path = CortexPad.app; sourceTree = BUILT_PRODUCTS_DIR;')
target=obj('target',f'isa = PBXNativeTarget; name = CortexPad; productName = CortexPad; productReference = {product}; productType = "com.apple.product-type.application"; buildConfigurationList = {cl}; buildPhases = ({sp},{fp},{rp},{pp},{cp},); buildRules = (); dependencies = ();')
group=obj('group',f'isa = PBXGroup; children = ({src},{bridge},{ble},{automatic},{native},{engine},{python},{web},{privacy},{assets},{settingsBundle},{smoke},{product},); sourceTree = "<group>";')
project=obj('project',f'isa = PBXProject; attributes = {{LastUpgradeCheck = 2600;}}; buildConfigurationList = {cl}; compatibilityVersion = "Xcode 14.0"; developmentRegion = en; knownRegions = (en,Base,); mainGroup = {group}; projectDirPath = ""; projectRoot = ""; targets = ({target},);')
p=root/('QCPadPhone.xcodeproj' if phone else 'QCPadStore.xcodeproj' if store else 'CortexPad.xcodeproj');p.mkdir(exist_ok=True);(p/'project.pbxproj').write_text('// !$*UTF8*$!\n{archiveVersion = 1; classes = {}; objectVersion = 56; objects = {'+''.join(f'{i} = {{{v}}};\n' for i,v in objects.items())+f'}}; rootObject = {project};}}')
s=p/'xcshareddata/xcschemes';s.mkdir(parents=True,exist_ok=True)
r=f'<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{target}" BuildableName="CortexPad.app" BlueprintName="CortexPad" ReferencedContainer="container:{p.name}"/>'
(s/'CortexPad.xcscheme').write_text(f'<?xml version="1.0"?><Scheme LastUpgradeVersion="2600" version="1.3"><BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES"><BuildActionEntries><BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">{r}</BuildActionEntry></BuildActionEntries></BuildAction><LaunchAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB"><BuildableProductRunnable runnableDebuggingMode="0">{r}</BuildableProductRunnable></LaunchAction><ArchiveAction buildConfiguration="Release" revealArchiveInOrganizer="YES"/></Scheme>')
if os.environ.get('QCPAD_UI_TESTS')=='1' and not phone:
 import runpy
 runpy.run_path(str(root/'scripts/prepare_ui_tests.py'))
else:
 (s/'QCPadConnection.xcscheme').unlink(missing_ok=True)
print('Prepared iPhone PedalBridge project.' if phone else 'Prepared iPad project.')
