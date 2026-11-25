"""Generate a reproducible iPad-only host project; no signing material is embedded."""
from pathlib import Path
import hashlib,json,os,plistlib
root=Path(__file__).resolve().parent.parent
out=root/'build/Resources';out.mkdir(parents=True,exist_ok=True)
assets=out/'Assets.xcassets/AppIcon.appiconset';assets.mkdir(parents=True,exist_ok=True)
(assets/'Contents.json').write_text(json.dumps({'images':[{'filename':'AppIcon.png','idiom':'universal','platform':'ios','size':'1024x1024'}],'info':{'author':'xcode','version':1}}))
info=dict(CFBundleDisplayName='QCPad',CFBundleName='QCPad',CFBundleExecutable='$(EXECUTABLE_NAME)',CFBundleIdentifier='$(PRODUCT_BUNDLE_IDENTIFIER)',CFBundlePackageType='APPL',CFBundleShortVersionString='0.3.0',CFBundleVersion='12',LSRequiresIPhoneOS=True,UIRequiresFullScreen=True,UILaunchScreen={},UIStatusBarHidden=True,UISupportedInterfaceOrientations=['UIInterfaceOrientationLandscapeLeft','UIInterfaceOrientationLandscapeRight'],ITSAppUsesNonExemptEncryption=False)
info.update(NSLocalNetworkUsageDescription='Connect QCPad to your paired PedalBridge helper to edit Quad Cortex.',NSBonjourServices=['_pedalbridge._tcp'])
(out/'Info.plist').write_bytes(plistlib.dumps(info))
(root/'ios/CortexPad.entitlements').write_bytes(plistlib.dumps({}))
objects={}
def obj(k,v):
 i=hashlib.sha256(k.encode()).hexdigest()[:24].upper();objects[i]=v;return i
def ref(path,kind):return obj(path,f'isa = PBXFileReference; lastKnownFileType = {kind}; path = {json.dumps(path)}; sourceTree = "<group>";')
src=ref('ios/App.swift','sourcecode.swift');bridge=ref('ios/BridgeClient.swift','sourcecode.swift');web=ref('web','folder');privacy=ref('PrivacyInfo.xcprivacy','text.xml');assets=ref('build/Resources/Assets.xcassets','folder.assetcatalog');settingsBundle=ref('ios/Settings.bundle','wrapper.plug-in')
def bf(name,r):return obj(name,f'isa=PBXBuildFile;fileRef={r};')
sb=bf('swiftbuild',src);bb=bf('bridgebuild',bridge);wb=bf('webbuild',web);pb=bf('privacybuild',privacy);ab=bf('assetbuild',assets);st=bf('settingsbuild',settingsBundle)
sp=obj('sources',f'isa=PBXSourcesBuildPhase;buildActionMask=2147483647;files=({sb},{bb},);runOnlyForDeploymentPostprocessing=0;')
rp=obj('resources',f'isa=PBXResourcesBuildPhase;buildActionMask=2147483647;files=({wb},{pb},{ab},{st},);runOnlyForDeploymentPostprocessing=0;')
fp=obj('frameworks','isa=PBXFrameworksBuildPhase;buildActionMask=2147483647;files=();runOnlyForDeploymentPostprocessing=0;')
configs=[]
for config in ['Debug','Release']:
 settings=dict(PRODUCT_NAME='CortexPad',PRODUCT_BUNDLE_IDENTIFIER='com.privatezero.cortexpad',SDKROOT='iphoneos',SUPPORTED_PLATFORMS='iphoneos iphonesimulator',ARCHS='arm64',TARGETED_DEVICE_FAMILY='2',IPHONEOS_DEPLOYMENT_TARGET='18.0',SWIFT_VERSION='5.0',INFOPLIST_FILE='build/Resources/Info.plist',CODE_SIGN_STYLE='Automatic',DEVELOPMENT_TEAM=os.environ.get('CORTEXPAD_TEAM_ID',''),SWIFT_OPTIMIZATION_LEVEL='-Onone' if config=='Debug' else '-O',SWIFT_ACTIVE_COMPILATION_CONDITIONS='DEBUG' if config=='Debug' else '',SKIP_INSTALL='NO',CLANG_ENABLE_MODULES='YES',CLANG_ENABLE_OBJC_ARC='YES',SUPPORTS_MACCATALYST='NO',ASSETCATALOG_COMPILER_APPICON_NAME='AppIcon',CODE_SIGN_ENTITLEMENTS='ios/CortexPad.entitlements',ENABLE_USER_SCRIPT_SANDBOXING='NO',OTHER_LDFLAGS='$(inherited)',LD_RUNPATH_SEARCH_PATHS='$(inherited) @executable_path/Frameworks')
 configs.append(obj(config,'isa = XCBuildConfiguration; name = '+config+'; buildSettings = {'+' '.join(f'{k} = {json.dumps(v)};' for k,v in settings.items())+'};'))
cl=obj('configlist',f'isa = XCConfigurationList; buildConfigurations = ({",".join(configs)},); defaultConfigurationName = Release; defaultConfigurationIsVisible = 0;')
product=obj('product','isa = PBXFileReference; explicitFileType = wrapper.application; path = CortexPad.app; sourceTree = BUILT_PRODUCTS_DIR;')
target=obj('target',f'isa = PBXNativeTarget; name = CortexPad; productName = CortexPad; productReference = {product}; productType = "com.apple.product-type.application"; buildConfigurationList = {cl}; buildPhases = ({sp},{fp},{rp},); buildRules = (); dependencies = ();')
group=obj('group',f'isa = PBXGroup; children = ({src},{bridge},{web},{privacy},{assets},{settingsBundle},{product},); sourceTree = "<group>";')
project=obj('project',f'isa = PBXProject; attributes = {{LastUpgradeCheck = 2600;}}; buildConfigurationList = {cl}; compatibilityVersion = "Xcode 14.0"; developmentRegion = en; knownRegions = (en,Base,); mainGroup = {group}; projectDirPath = ""; projectRoot = ""; targets = ({target},);')
p=root/'CortexPad.xcodeproj';p.mkdir(exist_ok=True);(p/'project.pbxproj').write_text('// !$*UTF8*$!\n{archiveVersion = 1; classes = {}; objectVersion = 56; objects = {'+''.join(f'{i} = {{{v}}};\n' for i,v in objects.items())+f'}}; rootObject = {project};}}')
s=p/'xcshareddata/xcschemes';s.mkdir(parents=True,exist_ok=True)
r=f'<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{target}" BuildableName="CortexPad.app" BlueprintName="CortexPad" ReferencedContainer="container:CortexPad.xcodeproj"/>'
(s/'CortexPad.xcscheme').write_text(f'<?xml version="1.0"?><Scheme LastUpgradeVersion="2600" version="1.3"><BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES"><BuildActionEntries><BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">{r}</BuildActionEntry></BuildActionEntries></BuildAction><LaunchAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB"><BuildableProductRunnable runnableDebuggingMode="0">{r}</BuildableProductRunnable></LaunchAction><ArchiveAction buildConfiguration="Release" revealArchiveInOrganizer="YES"/></Scheme>')
print('Prepared iPad project.')
