from pathlib import Path
import hashlib,json,plistlib,os
root=Path(__file__).resolve().parent.parent
info=dict(CFBundleExecutable='$(EXECUTABLE_NAME)',CFBundleIdentifier='$(PRODUCT_BUNDLE_IDENTIFIER)',CFBundleName='$(PRODUCT_NAME)',CFBundleDisplayName='CortexPad USB Editor',CFBundleInfoDictionaryVersion='6.0',CFBundlePackageType='DEXT',CFBundleShortVersionString='0.2.0',CFBundleVersion='9',OSBundleUsageDescription='CortexPad uses only Quad Cortex USB HID interface5 for direct iPad editing.',IOKitPersonalities={'CortexUSBDriver':dict(CFBundleIdentifier='$(PRODUCT_BUNDLE_IDENTIFIER)',CFBundleIdentifierKernel='com.apple.kpi.iokit',IOClass='IOUserService',IOProviderClass='IOUSBHostInterface',IOUserClass='CortexUSBDriver',IOUserServerName='$(PRODUCT_BUNDLE_IDENTIFIER)',IOProbeScore=100000,idVendor=5418,idProduct=34826,bInterfaceNumber=5,bInterfaceClass=3,UserClientProperties=dict(IOClass='IOUserUserClient',IOUserClass='CortexUSBClient'))})
(root/'driver/Info.plist').write_bytes(plistlib.dumps(info));(root/'driver/CortexUSBDriver.entitlements').write_bytes(plistlib.dumps({'com.apple.developer.driverkit':True,'com.apple.developer.driverkit.transport.usb':[{'idVendor':5418}]}))
objects={}
def obj(k,v):
 i=hashlib.sha256(k.encode()).hexdigest()[:24].upper();objects[i]=v;return i
def ref(p,t):return obj(p,f'isa=PBXFileReference;lastKnownFileType={t};path={json.dumps(p)};sourceTree="<group>";')
refs=[];build=[]
for p in ['CortexUSBDriver.cpp','CortexUSBClient.cpp','CortexUSBDriver.iig','CortexUSBClient.iig']:
 r=ref('driver/'+p,'sourcecode.cpp.cpp' if p.endswith('.cpp') else 'sourcecode.iig');refs.append(r);build.append(obj('build'+p,f'isa=PBXBuildFile;fileRef={r};'))
sp=obj('sources',f'isa=PBXSourcesBuildPhase;buildActionMask=2147483647;files=({",".join(build)},);runOnlyForDeploymentPostprocessing=0;')
configs=[]
for config in ['Debug','Release']:
 s=dict(PRODUCT_NAME='$(PRODUCT_BUNDLE_IDENTIFIER)',PRODUCT_BUNDLE_IDENTIFIER='com.privatezero.cortexpad.usbdriver',SDKROOT='driverkit',DRIVERKIT_DEPLOYMENT_TARGET='22.0',ARCHS='arm64',SUPPORTED_PLATFORMS='driverkit',INFOPLIST_FILE='driver/Info.plist',CODE_SIGN_ENTITLEMENTS='driver/CortexUSBDriver.entitlements',CODE_SIGN_STYLE='Automatic',EMBEDDED_PROFILE_NAME='embedded.mobileprovision',CODE_SIGN_IDENTITY='Apple Development',DEVELOPMENT_TEAM=os.getenv('CORTEXPAD_TEAM_ID',''),CLANG_CXX_LANGUAGE_STANDARD='gnu++17',CLANG_CXX_LIBRARY='libc++',GCC_PREPROCESSOR_DEFINITIONS='$(inherited) DRIVERKIT=1',HEADER_SEARCH_PATHS='$(inherited) $(DERIVED_SOURCES_DIR)/CortexUSBDriver',ALWAYS_SEARCH_USER_PATHS='NO',OTHER_LDFLAGS='$(inherited) -framework DriverKit -framework USBDriverKit',SKIP_INSTALL='YES')
 configs.append(obj(config,'isa=XCBuildConfiguration;name='+config+';buildSettings={'+''.join(f'{k}={json.dumps(v)};' for k,v in s.items())+'};'))
cl=obj('configlist',f'isa=XCConfigurationList;buildConfigurations=({",".join(configs)},);defaultConfigurationName=Debug;defaultConfigurationIsVisible=0;')
product=obj('product','isa=PBXFileReference;explicitFileType="wrapper.driver-extension";path=com.privatezero.cortexpad.usbdriver.dext;sourceTree=BUILT_PRODUCTS_DIR;')
target=obj('target',f'isa=PBXNativeTarget;name=CortexUSBDriver;productName=CortexUSBDriver;productReference={product};productType="com.apple.product-type.driver-extension";buildConfigurationList={cl};buildPhases=({sp},);buildRules=();dependencies=();')
group=obj('group',f'isa=PBXGroup;children=({",".join(refs+[product])},);sourceTree="<group>";')
proj=obj('project',f'isa=PBXProject;attributes={{LastUpgradeCheck=2600;}};buildConfigurationList={cl};compatibilityVersion="Xcode 14.0";developmentRegion=en;mainGroup={group};projectDirPath="";projectRoot="";targets=({target},);')
p=root/'CortexUSBDriver.xcodeproj';p.mkdir(exist_ok=True);(p/'project.pbxproj').write_text('// !$*UTF8*$!\n{archiveVersion=1;classes={};objectVersion=56;objects={'+''.join(f'{i}={{{v}}};\n' for i,v in objects.items())+f'}};rootObject={proj};}}')
print('Prepared native USB driver target.')
