// CortexPad native USB transport. Matches only Quad Cortex's HID interface.
#include <DriverKit/IOLib.h>
#include <DriverKit/IOBufferMemoryDescriptor.h>
#include <USBDriverKit/IOUSBHostInterface.h>
#include <USBDriverKit/USBDriverKitDefs.h>
#include <USBDriverKit/IOUSBHostPipe.h>
#include "CortexUSBDriver.h"
#include "CortexUSBClient.h"
struct CortexUSBDriver_IVars {
 IOUSBHostInterface *interface=nullptr;
 IOUSBHostPipe *input=nullptr,*output=nullptr;
 IOBufferMemoryDescriptor *readBuffer=nullptr,*writeBuffer=nullptr;
 OSAction *readAction=nullptr;
 IOLock *lock=nullptr,*writeLock=nullptr;
 uint8_t reports[8192][129];
 uint32_t head=0,tail=0;bool stopped=true,overflow=false;
 uint8_t interfaceNumber=5;
};
bool CortexUSBDriver::init(){if(!super::init())return false;ivars=IONewZero(CortexUSBDriver_IVars,1);if(!ivars)return false;ivars->lock=IOLockAlloc();ivars->writeLock=IOLockAlloc();return ivars->lock!=nullptr&&ivars->writeLock!=nullptr;}
void CortexUSBDriver::free(){if(ivars){OSSafeReleaseNULL(ivars->readAction);OSSafeReleaseNULL(ivars->readBuffer);OSSafeReleaseNULL(ivars->writeBuffer);OSSafeReleaseNULL(ivars->input);OSSafeReleaseNULL(ivars->output);OSSafeReleaseNULL(ivars->interface);if(ivars->lock)IOLockFree(ivars->lock);if(ivars->writeLock)IOLockFree(ivars->writeLock);IOSafeDeleteNULL(ivars,CortexUSBDriver_IVars,1);}super::free();}
kern_return_t CortexUSBDriver::Start_Impl(IOService *provider){
 auto ret=Start(provider,SUPERDISPATCH);if(ret!=kIOReturnSuccess)return ret;
 ivars->interface=OSDynamicCast(IOUSBHostInterface,provider);if(!ivars->interface)return kIOReturnBadArgument;ivars->interface->retain();
 ret=ivars->interface->Open(this,0,nullptr);if(ret!=kIOReturnSuccess)return ret;
 const auto *config=ivars->interface->CopyConfigurationDescriptor();if(!config)return kIOReturnNotFound;
 const auto *intf=ivars->interface->GetInterfaceDescriptor(config);if(!intf){IOUSBHostFreeDescriptor(config);return kIOReturnNotFound;}
 ivars->interfaceNumber=intf->bInterfaceNumber;
 // Never attach to audio or MIDI interfaces, even if matching metadata changes.
 if(ivars->interfaceNumber!=5||intf->bInterfaceClass!=3){IOUSBHostFreeDescriptor(config);return kIOReturnUnsupported;}
 auto p=(const uint8_t*)intf+intf->bLength;auto end=(const uint8_t*)config+config->wTotalLength;
 while(p+2<=end&&p[0]>=2&&(uint64_t)(end-p)>=p[0]){if(p[1]==4)break;if(p[1]==5&&p[0]>=7){auto ep=(const IOUSBEndpointDescriptor*)p;if((ep->bmAttributes&3)==3){if(ep->bEndpointAddress&0x80)ret=ivars->interface->CopyPipe(ep->bEndpointAddress,&ivars->input);else ret=ivars->interface->CopyPipe(ep->bEndpointAddress,&ivars->output);if(ret!=kIOReturnSuccess)break;}}p+=p[0];}
 IOUSBHostFreeDescriptor(config);if(!ivars->input)return kIOReturnNotFound;
 ret=IOBufferMemoryDescriptor::Create(kIOMemoryDirectionInOut,129,0,&ivars->readBuffer);if(ret!=kIOReturnSuccess)return ret;
 ret=IOBufferMemoryDescriptor::Create(kIOMemoryDirectionInOut,129,0,&ivars->writeBuffer);if(ret!=kIOReturnSuccess)return ret;
 ivars->readBuffer->SetLength(129);ivars->writeBuffer->SetLength(129);
 ret=CreateActionReceived(0,&ivars->readAction);if(ret!=kIOReturnSuccess)return ret;
 ivars->stopped=false;ret=ivars->input->AsyncIO(ivars->readBuffer,129,ivars->readAction,0);if(ret!=kIOReturnSuccess)return ret;
 SetName("CortexUSBDriver");return RegisterService();
}
kern_return_t CortexUSBDriver::Stop_Impl(IOService *provider){ivars->stopped=true;if(ivars->interface)ivars->interface->Close(this,0);return Stop(provider,SUPERDISPATCH);}
void CortexUSBDriver::Received_Impl(OSAction *action,IOReturn status,uint32_t count,uint64_t timestamp){
 if(ivars->stopped)return;
 if(status==kIOReturnSuccess&&count==129){IOAddressSegment segment={};if(ivars->readBuffer->GetAddressRange(&segment)==kIOReturnSuccess){IOLockLock(ivars->lock);auto next=(ivars->head+1)%8192;if(next==ivars->tail)ivars->overflow=true;else{memcpy(ivars->reports[ivars->head],(void*)segment.address,129);ivars->head=next;}IOLockUnlock(ivars->lock);}}
 else if(status!=kIOReturnSuccess){ivars->stopped=true;return;}
 if(!ivars->stopped)ivars->input->AsyncIO(ivars->readBuffer,129,ivars->readAction,0);
}
kern_return_t CortexUSBDriver::WriteReport(const uint8_t *bytes,uint64_t length){
 if(length!=129||bytes[0]!=2||bytes[1]>126)return kIOReturnBadArgument;if(ivars->stopped)return kIOReturnOffline;
 struct Guard{IOLock *lock;Guard(IOLock *l):lock(l){IOLockLock(lock);}~Guard(){IOLockUnlock(lock);}} guard(ivars->writeLock);
 IOAddressSegment segment={};auto ret=ivars->writeBuffer->GetAddressRange(&segment);if(ret!=kIOReturnSuccess)return ret;memcpy((void*)segment.address,bytes,129);
 if(ivars->output){uint32_t count=0;ret=ivars->output->IO(ivars->writeBuffer,129,&count,0);return ret==kIOReturnSuccess&&count!=129?kIOReturnUnderrun:ret;}
 uint16_t count=0;ret=ivars->interface->DeviceRequest(0x21,0x09,0x0202,ivars->interfaceNumber,129,ivars->writeBuffer,&count,2000);return ret==kIOReturnSuccess&&count!=129?kIOReturnUnderrun:ret;
}
kern_return_t CortexUSBDriver::ReadReport(uint8_t *bytes,uint64_t *length){
 IOLockLock(ivars->lock);if(ivars->overflow){IOLockUnlock(ivars->lock);return kIOReturnOverrun;}if(ivars->tail==ivars->head){*length=0;auto ret=ivars->stopped?kIOReturnOffline:kIOReturnSuccess;IOLockUnlock(ivars->lock);return ret;}memcpy(bytes,ivars->reports[ivars->tail],129);ivars->tail=(ivars->tail+1)%8192;*length=129;IOLockUnlock(ivars->lock);return kIOReturnSuccess;
}
kern_return_t CortexUSBDriver::NewUserClient_Impl(uint32_t type,IOUserClient **client){if(type!=0)return kIOReturnUnsupported;IOLockLock(ivars->lock);ivars->head=0;ivars->tail=0;ivars->overflow=false;IOLockUnlock(ivars->lock);IOService *service=nullptr;auto ret=Create(this,"UserClientProperties",&service);if(ret!=kIOReturnSuccess)return ret;*client=OSDynamicCast(CortexUSBClient,service);if(!*client){service->release();return kIOReturnError;}return kIOReturnSuccess;}
