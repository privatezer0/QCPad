#include <DriverKit/IOLib.h>
#include <DriverKit/OSData.h>
#include "CortexUSBClient.h"
#include "CortexUSBDriver.h"
struct CortexUSBClient_IVars {CortexUSBDriver *driver=nullptr;};
bool CortexUSBClient::init(){if(!super::init())return false;ivars=IONewZero(CortexUSBClient_IVars,1);return ivars!=nullptr;}
void CortexUSBClient::free(){if(ivars){OSSafeReleaseNULL(ivars->driver);IOSafeDeleteNULL(ivars,CortexUSBClient_IVars,1);}super::free();}
kern_return_t CortexUSBClient::Start_Impl(IOService *provider){auto ret=Start(provider,SUPERDISPATCH);if(ret!=kIOReturnSuccess)return ret;ivars->driver=OSDynamicCast(CortexUSBDriver,provider);if(!ivars->driver)return kIOReturnBadArgument;ivars->driver->retain();return kIOReturnSuccess;}
kern_return_t CortexUSBClient::Stop_Impl(IOService *provider){return Stop(provider,SUPERDISPATCH);}
kern_return_t CortexUSBClient::ExternalMethod(uint64_t selector,IOUserClientMethodArguments *args,const IOUserClientMethodDispatch *,OSObject *,void *){
 if(!args||args->completion||args->scalarInputCount||args->scalarOutputCount||args->structureInputDescriptor||args->structureOutputDescriptor)return kIOReturnBadArgument;
 if(selector==0){if(!args->structureInput||args->structureInput->getLength()!=129||args->structureOutputMaximumSize!=0)return kIOReturnBadArgument;return ivars->driver->WriteReport((const uint8_t*)args->structureInput->getBytesNoCopy(),129);}
 if(selector==1){if(args->structureInput&&args->structureInput->getLength())return kIOReturnBadArgument;if(args->structureOutputMaximumSize!=129)return kIOReturnBadArgument;uint8_t report[129]={};uint64_t length=0;auto ret=ivars->driver->ReadReport(report,&length);if(ret==kIOReturnSuccess){args->structureOutput=OSData::withBytes(report,length);if(!args->structureOutput)return kIOReturnNoMemory;}return ret;}
 return kIOReturnUnsupported;
}
