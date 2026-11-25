"""Generate a reproducible iPad-only host project; no signing material is embedded."""
from pathlib import Path
import hashlib,json,os,plistlib
root=Path(__file__).resolve().parent.parent
out=root/'build/Resources';out.mkdir(parents=True,exist_ok=True)
assets=out/'Assets.xcassets/AppIcon.appiconset';assets.mkdir(parents=True,exist_ok=True)
(assets/'Contents.json').write_text(json.dumps({'images':[{'filename':'AppIcon.png','idiom':'universal','platform':'ios','size':'1024x1024'}],'info':{'author':'xcode','version':1}}))
info=dict(CFBundleDisplayName='CortexPad',CFBundleName='CortexPad',CFBundleExecutable='$(EXECUTABLE_NAME)',CFBundleIdentifier='$(PRODUCT_BUNDLE_IDENTIFIER)',CFBundlePackageType='APPL',CFBundleShortVersionString='0.2.0',CFBundleVersion='11',LSRequiresIPhoneOS=True,UIRequiresFullScreen=True,UILaunchScreen={},UIStatusBarHidden=True,UISupportedInterfaceOrientations=['UIInterfaceOrientationLandscapeLeft','UIInterfaceOrientationLandscapeRight'],ITSAppUsesNonExemptEncryption=False)
(out/'Info.plist').write_bytes(plistlib.dumps(info))
(root/'ios/CortexPad.entitlements').write_bytes(plistlib.dumps({'com.apple.developer.driverkit.communicates-with-drivers':True,'com.apple.developer.system-extension.install':True}))
objects={}
def obj(k,v):
 i=hashlib.sha256(k.encode()).hexdigest()[:24].upper();objects[i]=v;return i
def ref(path,kind):return obj(path,f'isa = PBXFileReference; lastKnownFileType = {kind}; path = {json.dumps(path)}; sourceTree = "<group>";')
src=ref('ios/App.swift','sourcecode.swift');native=ref('ios/NativeEditor.m','sourcecode.c.objc');web=ref('web','folder');privacy=ref('PrivacyInfo.xcprivacy','text.xml');assets=ref('build/Resources/Assets.xcassets','folder.assetcatalog');engine=ref('build/NativeResources/engine','folder');settingsBundle=ref('ios/Settings.bundle','wrapper.plug-in');python=ref('work/python-ios/Python.xcframework','wrapper.xcframework')
driver=ref('build/Driver/Build/Products/Debug-driverkit/com.privatezero.cortexpad.usbdriver.dext','wrapper.driver-extension')
def bf(name,r,settings=''):return obj(name,f'isa=PBXBuildFile;fileRef={r};{settings}')
sb=bf('swiftbuild',src);nb=bf('nativebuild',native);wb=bf('webbuild',web);pb=bf('privacybuild',privacy);ab=bf('assetbuild',assets);eb=bf('enginebuild',engine);st=bf('settingsbuild',settingsBundle);pf=bf('pythonlink',python);pe=bf('pythonembed',python,'settings={ATTRIBUTES=(CodeSignOnCopy,RemoveHeadersOnCopy,);};')
de=bf('driverembed',driver,'settings={ATTRIBUTES=(RemoveHeadersOnCopy,);};')
dp=obj('embeddriver',f'isa=PBXCopyFilesBuildPhase;buildActionMask=2147483647;dstPath="$(SYSTEM_EXTENSIONS_FOLDER_PATH)";dstSubfolderSpec=16;files=({de},);name="Embed System Extensions";runOnlyForDeploymentPostprocessing=0;')
sp=obj('sources',f'isa=PBXSourcesBuildPhase;buildActionMask=2147483647;files=({sb},{nb},);runOnlyForDeploymentPostprocessing=0;')
rp=obj('resources',f'isa=PBXResourcesBuildPhase;buildActionMask=2147483647;files=({wb},{pb},{ab},{eb},{st},);runOnlyForDeploymentPostprocessing=0;')
fp=obj('frameworks',f'isa=PBXFrameworksBuildPhase;buildActionMask=2147483647;files=({pf},);runOnlyForDeploymentPostprocessing=0;')
cp=obj('embedframeworks',f'isa=PBXCopyFilesBuildPhase;buildActionMask=2147483647;dstPath="";dstSubfolderSpec=10;files=({pe},);name="Embed Frameworks";runOnlyForDeploymentPostprocessing=0;')
pp=obj('pythonprocess','isa=PBXShellScriptBuildPhase;buildActionMask=2147483647;files=();inputPaths=();outputPaths=();name="Embed native protocol runtime";runOnlyForDeploymentPostprocessing=0;shellPath=/bin/bash;shellScript='+json.dumps('bash "$PROJECT_DIR/scripts/embed_native_python.sh"')+';alwaysOutOfDate=1;')

configs=[]
for config in ['Debug','Release']:
 settings=dict(PRODUCT_NAME='CortexPad',PRODUCT_BUNDLE_IDENTIFIER='com.privatezero.cortexpad',SDKROOT='iphoneos',SUPPORTED_PLATFORMS='iphoneos iphonesimulator',ARCHS='arm64',TARGETED_DEVICE_FAMILY='2',IPHONEOS_DEPLOYMENT_TARGET='18.0',SWIFT_VERSION='5.0',INFOPLIST_FILE='build/Resources/Info.plist',CODE_SIGN_STYLE='Automatic',DEVELOPMENT_TEAM=os.environ.get('CORTEXPAD_TEAM_ID',''),SWIFT_OPTIMIZATION_LEVEL='-Onone' if config=='Debug' else '-O',SWIFT_ACTIVE_COMPILATION_CONDITIONS='DEBUG' if config=='Debug' else '',SKIP_INSTALL='NO',CLANG_ENABLE_MODULES='YES',CLANG_ENABLE_OBJC_ARC='YES',SUPPORTS_MACCATALYST='NO',ASSETCATALOG_COMPILER_APPICON_NAME='AppIcon',CODE_SIGN_ENTITLEMENTS='ios/CortexPad.entitlements',SWIFT_OBJC_BRIDGING_HEADER='ios/NativeEditor.h',ENABLE_USER_SCRIPT_SANDBOXING='NO',OTHER_LDFLAGS='$(inherited) -framework IOKit -framework CoreMIDI -framework SystemExtensions',LD_RUNPATH_SEARCH_PATHS='$(inherited) @executable_path/Frameworks',HEADER_SEARCH_PATHS='$(inherited) $(BUILT_PRODUCTS_DIR)/Python.framework/Headers')
 configs.append(obj(config,'isa = XCBuildConfiguration; name = '+config+'; buildSettings = {'+' '.join(f'{k} = {json.dumps(v)};' for k,v in settings.items())+'};'))
cl=obj('configlist',f'isa = XCConfigurationList; buildConfigurations = ({",".join(configs)},); defaultConfigurationName = Release; defaultConfigurationIsVisible = 0;')
product=obj('product','isa = PBXFileReference; explicitFileType = wrapper.application; path = CortexPad.app; sourceTree = BUILT_PRODUCTS_DIR;')
target=obj('target',f'isa = PBXNativeTarget; name = CortexPad; productName = CortexPad; productReference = {product}; productType = "com.apple.product-type.application"; buildConfigurationList = {cl}; buildPhases = ({sp},{fp},{rp},{pp},{cp},{dp},); buildRules = (); dependencies = ();')
group=obj('group',f'isa = PBXGroup; children = ({src},{native},{web},{privacy},{assets},{engine},{settingsBundle},{python},{driver},{product},); sourceTree = "<group>";')
project=obj('project',f'isa = PBXProject; attributes = {{LastUpgradeCheck = 2600;}}; buildConfigurationList = {cl}; compatibilityVersion = "Xcode 14.0"; developmentRegion = en; knownRegions = (en,Base,); mainGroup = {group}; projectDirPath = ""; projectRoot = ""; targets = ({target},);')
p=root/'CortexPad.xcodeproj';p.mkdir(exist_ok=True);(p/'project.pbxproj').write_text('// !$*UTF8*$!\n{archiveVersion = 1; classes = {}; objectVersion = 56; objects = {'+''.join(f'{i} = {{{v}}};\n' for i,v in objects.items())+f'}}; rootObject = {project};}}')
s=p/'xcshareddata/xcschemes';s.mkdir(parents=True,exist_ok=True)
r=f'<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{target}" BuildableName="CortexPad.app" BlueprintName="CortexPad" ReferencedContainer="container:CortexPad.xcodeproj"/>'
(s/'CortexPad.xcscheme').write_text(f'<?xml version="1.0"?><Scheme LastUpgradeVersion="2600" version="1.3"><BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES"><BuildActionEntries><BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">{r}</BuildActionEntry></BuildActionEntries></BuildAction><LaunchAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB"><BuildableProductRunnable runnableDebuggingMode="0">{r}</BuildableProductRunnable></LaunchAction><ArchiveAction buildConfiguration="Release" revealArchiveInOrganizer="YES"/></Scheme>')
print('Prepared iPad project.')
