"""Add opt-in physical-iPad qualification tests; spare write tests are separately gated."""
from pathlib import Path
import hashlib,json,os
root=Path(__file__).resolve().parents[1];project=root/'CortexPad.xcodeproj/project.pbxproj';text=project.read_text();objects=[]
def ident(k):return hashlib.sha256(k.encode()).hexdigest()[:24].upper()
def obj(k,v):
 i=ident(k);objects.append(f'{i} = {{{v}}};\n');return i
src=obj('connection-test-source','isa=PBXFileReference;lastKnownFileType=sourcecode.swift;path="ios/UITests/ConnectionUITests.swift";sourceTree=SOURCE_ROOT;')
build=obj('connection-test-build',f'isa=PBXBuildFile;fileRef={src};')
sp=obj('connection-test-sources',f'isa=PBXSourcesBuildPhase;buildActionMask=2147483647;files=({build},);runOnlyForDeploymentPostprocessing=0;')
fp=obj('connection-test-frameworks','isa=PBXFrameworksBuildPhase;buildActionMask=2147483647;files=();runOnlyForDeploymentPostprocessing=0;')
configs=[]
for name in ['Debug','Release']:
 settings=dict(PRODUCT_NAME='QCPadConnectionTests',PRODUCT_BUNDLE_IDENTIFIER='com.privatezero.cortexpad.ConnectionTests',GENERATE_INFOPLIST_FILE='YES',CODE_SIGN_ENTITLEMENTS='',SWIFT_OBJC_BRIDGING_HEADER='',OTHER_LDFLAGS='$(inherited)',TEST_TARGET_NAME='CortexPad',SWIFT_VERSION='5.0',IPHONEOS_DEPLOYMENT_TARGET='18.0',TARGETED_DEVICE_FAMILY='2',SDKROOT='iphoneos',CODE_SIGN_STYLE='Automatic',DEVELOPMENT_TEAM=os.environ.get('CORTEXPAD_TEAM_ID',''),SUPPORTS_MACCATALYST='NO')
 configs.append(obj('connection-test-'+name,'isa=XCBuildConfiguration;name='+name+';buildSettings={'+''.join(k+'='+json.dumps(v)+';' for k,v in settings.items())+'};'))
cl=obj('connection-test-configs',f'isa=XCConfigurationList;buildConfigurations=({",".join(configs)},);defaultConfigurationName=Debug;')
product=obj('connection-test-product','isa=PBXFileReference;explicitFileType=wrapper.cfbundle;path=QCPadConnectionTests.xctest;sourceTree=BUILT_PRODUCTS_DIR;')
target=obj('connection-test-target',f'isa=PBXNativeTarget;name=QCPadConnectionTests;productName=QCPadConnectionTests;productType="com.apple.product-type.bundle.ui-testing";productReference={product};buildConfigurationList={cl};buildPhases=({sp},{fp},);buildRules=();dependencies=();')
text=text.replace('targets = ('+ident('target')+',);','targets = ('+ident('target')+','+target+',);')
text=text.replace('}; rootObject =',''.join(objects)+'}; rootObject =');project.write_text(text)
def ref(i,name):return f'<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{i}" BuildableName="{name}" BlueprintName="{name.split(".")[0]}" ReferencedContainer="container:CortexPad.xcodeproj"/>'
entries=''.join(f'<BuildActionEntry buildForTesting="YES" buildForRunning="NO" buildForProfiling="NO" buildForArchiving="NO" buildForAnalyzing="YES">{ref(i,n)}</BuildActionEntry>' for i,n in [(ident('target'),'CortexPad.app'),(target,'QCPadConnectionTests.xctest')])
(root/'CortexPad.xcodeproj/xcshareddata/xcschemes/QCPadConnection.xcscheme').write_text(f'<?xml version="1.0"?><Scheme version="1.3"><BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES"><BuildActionEntries>{entries}</BuildActionEntries></BuildAction><TestAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB"><Testables><TestableReference skipped="NO">{ref(target,"QCPadConnectionTests.xctest")}</TestableReference></Testables></TestAction></Scheme>')
