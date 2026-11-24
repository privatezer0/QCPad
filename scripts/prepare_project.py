"""Generate a reproducible iPad-only host project; no signing material is embedded."""
from pathlib import Path
import hashlib,json,os,plistlib
root=Path(__file__).resolve().parent.parent
out=root/'build/Resources';out.mkdir(parents=True,exist_ok=True)
assets=out/'Assets.xcassets/AppIcon.appiconset';assets.mkdir(parents=True,exist_ok=True)
(assets/'Contents.json').write_text(json.dumps({'images':[{'filename':'AppIcon.png','idiom':'universal','platform':'ios','size':'1024x1024'}],'info':{'author':'xcode','version':1}}))
info=dict(CFBundleDisplayName='CortexPad',CFBundleName='CortexPad',CFBundleExecutable='$(EXECUTABLE_NAME)',CFBundleIdentifier='$(PRODUCT_BUNDLE_IDENTIFIER)',CFBundlePackageType='APPL',CFBundleShortVersionString='0.1.0',CFBundleVersion='1',LSRequiresIPhoneOS=True,UIRequiresFullScreen=True,UILaunchScreen={},UIStatusBarHidden=True,UISupportedInterfaceOrientations=['UIInterfaceOrientationLandscapeLeft','UIInterfaceOrientationLandscapeRight'],NSLocalNetworkUsageDescription='CortexPad connects to your paired Mac USB bridge to control Quad Cortex. No cloud service is used.',NSAppTransportSecurity={'NSAllowsLocalNetworking':True},ITSAppUsesNonExemptEncryption=False)
(out/'Info.plist').write_bytes(plistlib.dumps(info))
objects={}
def obj(k,v):
 i=hashlib.sha256(k.encode()).hexdigest()[:24].upper();objects[i]=v;return i
def ref(path,kind):return obj(path,f'isa = PBXFileReference; lastKnownFileType = {kind}; path = {json.dumps(path)}; sourceTree = "<group>";')
src=ref('ios/App.swift','sourcecode.swift');web=ref('web','folder');privacy=ref('PrivacyInfo.xcprivacy','text.xml');assets=ref('build/Resources/Assets.xcassets','folder.assetcatalog')
sb=obj('srcbuild',f'isa = PBXBuildFile; fileRef = {src};');wb=obj('webbuild',f'isa = PBXBuildFile; fileRef = {web};');pb=obj('privbuild',f'isa = PBXBuildFile; fileRef = {privacy};');ab=obj('assetbuild',f'isa = PBXBuildFile; fileRef = {assets};')
sp=obj('sources',f'isa = PBXSourcesBuildPhase; buildActionMask = 2147483647; files = ({sb},); runOnlyForDeploymentPostprocessing = 0;');rp=obj('resources',f'isa = PBXResourcesBuildPhase; buildActionMask = 2147483647; files = ({wb},{pb},{ab},); runOnlyForDeploymentPostprocessing = 0;');fp=obj('frameworks','isa = PBXFrameworksBuildPhase; buildActionMask = 2147483647; files = (); runOnlyForDeploymentPostprocessing = 0;')
configs=[]
for config in ['Debug','Release']:
 settings=dict(PRODUCT_NAME='CortexPad',PRODUCT_BUNDLE_IDENTIFIER='com.privatezero.cortexpad',SDKROOT='iphoneos',SUPPORTED_PLATFORMS='iphoneos iphonesimulator',TARGETED_DEVICE_FAMILY='2',IPHONEOS_DEPLOYMENT_TARGET='18.0',SWIFT_VERSION='5.0',INFOPLIST_FILE='build/Resources/Info.plist',CODE_SIGN_STYLE='Automatic',DEVELOPMENT_TEAM=os.environ.get('CORTEXPAD_TEAM_ID',''),SWIFT_OPTIMIZATION_LEVEL='-Onone' if config=='Debug' else '-O',SWIFT_ACTIVE_COMPILATION_CONDITIONS='DEBUG' if config=='Debug' else '',SKIP_INSTALL='NO',CLANG_ENABLE_MODULES='YES',SUPPORTS_MACCATALYST='NO',ASSETCATALOG_COMPILER_APPICON_NAME='AppIcon')
 configs.append(obj(config,'isa = XCBuildConfiguration; name = '+config+'; buildSettings = {'+' '.join(f'{k} = {json.dumps(v)};' for k,v in settings.items())+'};'))
cl=obj('configlist',f'isa = XCConfigurationList; buildConfigurations = ({",".join(configs)},); defaultConfigurationName = Release; defaultConfigurationIsVisible = 0;')
product=obj('product','isa = PBXFileReference; explicitFileType = wrapper.application; path = CortexPad.app; sourceTree = BUILT_PRODUCTS_DIR;')
target=obj('target',f'isa = PBXNativeTarget; name = CortexPad; productName = CortexPad; productReference = {product}; productType = "com.apple.product-type.application"; buildConfigurationList = {cl}; buildPhases = ({sp},{fp},{rp},); buildRules = (); dependencies = ();')
group=obj('group',f'isa = PBXGroup; children = ({src},{web},{privacy},{assets},{product},); sourceTree = "<group>";')
project=obj('project',f'isa = PBXProject; attributes = {{LastUpgradeCheck = 2600;}}; buildConfigurationList = {cl}; compatibilityVersion = "Xcode 14.0"; developmentRegion = en; knownRegions = (en,Base,); mainGroup = {group}; projectDirPath = ""; projectRoot = ""; targets = ({target},);')
p=root/'CortexPad.xcodeproj';p.mkdir(exist_ok=True);(p/'project.pbxproj').write_text('// !$*UTF8*$!\n{archiveVersion = 1; classes = {}; objectVersion = 56; objects = {'+''.join(f'{i} = {{{v}}};\n' for i,v in objects.items())+f'}}; rootObject = {project};}}')
s=p/'xcshareddata/xcschemes';s.mkdir(parents=True,exist_ok=True)
r=f'<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{target}" BuildableName="CortexPad.app" BlueprintName="CortexPad" ReferencedContainer="container:CortexPad.xcodeproj"/>'
(s/'CortexPad.xcscheme').write_text(f'<?xml version="1.0"?><Scheme LastUpgradeVersion="2600" version="1.3"><BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES"><BuildActionEntries><BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">{r}</BuildActionEntry></BuildActionEntries></BuildAction><LaunchAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB"><BuildableProductRunnable runnableDebuggingMode="0">{r}</BuildableProductRunnable></LaunchAction><ArchiveAction buildConfiguration="Release" revealArchiveInOrganizer="YES"/></Scheme>')
print('Prepared iPad project.')
