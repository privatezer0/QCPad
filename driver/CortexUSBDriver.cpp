// CortexPad native USB transport. Matches only Quad Cortex's HID interface.
#include <DriverKit/IOLib.h>
#include <DriverKit/IOBufferMemoryDescriptor.h>
#include <USBDriverKit/IOUSBHostInterface.h>
#include <USBDriverKit/IOUSBHostDevice.h>
#include <USBDriverKit/USBDriverKitDefs.h>
#include <USBDriverKit/IOUSBHostPipe.h>
#include "CortexUSBDriver.h"
#include "CortexUSBClient.h"
struct CortexUSBDriver_IVars {
 IOUSBHostDevice *device=nullptr;bool deviceOpen=false,interfaceOpen=false;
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
void CortexUSBDriver::free(){if(ivars){OSSafeReleaseNULL(ivars->readAction);OSSafeReleaseNULL(ivars->readBuffer);OSSafeReleaseNULL(ivars->writeBuffer);OSSafeReleaseNULL(ivars->input);OSSafeReleaseNULL(ivars->output);OSSafeReleaseNULL(ivars->interface);OSSafeReleaseNULL(ivars->device);if(ivars->lock)IOLockFree(ivars->lock);if(ivars->writeLock)IOLockFree(ivars->writeLock);IOSafeDeleteNULL(ivars,CortexUSBDriver_IVars,1);}super::free();}
kern_return_t CortexUSBDriver::Start_Impl(IOService *provider){
 auto ret=Start(provider,SUPERDISPATCH);if(ret!=kIOReturnSuccess)return ret;
 auto fail=[&](const char *stage,kern_return_t error){IOLog("QCPad USB start failed at %s: 0x%x",stage,error);ivars->stopped=true;if(ivars->interfaceOpen){ivars->interface->Close(this,0);ivars->interfaceOpen=false;}if(ivars->deviceOpen){ivars->device->Close(this,0);ivars->deviceOpen=false;}return error;};
 // iPad USB HID must match the device, before the built-in HID interface owner.
 // The only interface opened for editor I/O remains Quad Cortex HID number 5.
 IOLog("QCPad USB device-level start");
 ivars->device=OSDynamicCast(IOUSBHostDevice,provider);if(!ivars->device)return fail("provider",kIOReturnBadArgument);ivars->device->retain();
 const auto *descriptor=ivars->device->CopyDeviceDescriptor();if(!descriptor)return fail("device descriptor",kIOReturnNotFound);
 const bool exactDevice=descriptor->idVendor==5418&&descriptor->idProduct==34826;IOUSBHostFreeDescriptor(descriptor);
 if(!exactDevice)return fail("device identity",kIOReturnUnsupported);
 ret=ivars->device->Open(this,0,0);if(ret!=kIOReturnSuccess)return fail("device open",ret);ivars->deviceOpen=true;
 const auto *active=ivars->device->CopyConfigurationDescriptor(this);
 if(active){IOUSBHostFreeDescriptor(active);}else{
  const auto *initial=ivars->device->CopyConfigurationDescriptor((uint8_t)0);if(!initial)return fail("configuration descriptor",kIOReturnNotFound);
  const auto value=initial->bConfigurationValue;IOUSBHostFreeDescriptor(initial);
  // Configure only an unconfigured device; never reset an existing audio setup.
  ret=ivars->device->SetConfiguration(value,true);if(ret!=kIOReturnSuccess)return fail("initial configuration",ret);
 }
 uintptr_t iterator=0;ret=ivars->device->CreateInterfaceIterator(&iterator);if(ret!=kIOReturnSuccess)return fail("interface iterator",ret);
 for(unsigned i=0;i<32;i++){
  IOUSBHostInterface *candidate=nullptr;ret=ivars->device->CopyInterface(iterator,&candidate);if(ret!=kIOReturnSuccess||!candidate)break;
  const auto *configuration=candidate->CopyConfigurationDescriptor();const auto *info=configuration?candidate->GetInterfaceDescriptor(configuration):nullptr;
  const bool editor=info&&info->bInterfaceNumber==5&&info->bInterfaceClass==3;
  if(configuration)IOUSBHostFreeDescriptor(configuration);
  if(editor){ivars->interface=candidate;break;}candidate->release();
 }
 ivars->device->DestroyInterfaceIterator(iterator);
 if(!ivars->interface)return fail("editor interface",kIOReturnNotFound);
 ret=ivars->interface->Open(this,0,nullptr);if(ret!=kIOReturnSuccess)return fail("editor interface open",ret);ivars->interfaceOpen=true;
 const auto *config=ivars->interface->CopyConfigurationDescriptor();if(!config)return fail("interface configuration",kIOReturnNotFound);
 const auto *intf=ivars->interface->GetInterfaceDescriptor(config);if(!intf){IOUSBHostFreeDescriptor(config);return kIOReturnNotFound;}
 ivars->interfaceNumber=intf->bInterfaceNumber;
 // Never attach to audio or MIDI interfaces, even if matching metadata changes.
 if(ivars->interfaceNumber!=5||intf->bInterfaceClass!=3){IOUSBHostFreeDescriptor(config);return fail("interface identity",kIOReturnUnsupported);}
 auto p=(const uint8_t*)intf+intf->bLength;auto end=(const uint8_t*)config+config->wTotalLength;
 while(p+2<=end&&p[0]>=2&&(uint64_t)(end-p)>=p[0]){if(p[1]==4)break;if(p[1]==5&&p[0]>=7){auto ep=(const IOUSBEndpointDescriptor*)p;if((ep->bmAttributes&3)==3){if(ep->bEndpointAddress&0x80)ret=ivars->interface->CopyPipe(ep->bEndpointAddress,&ivars->input);else ret=ivars->interface->CopyPipe(ep->bEndpointAddress,&ivars->output);if(ret!=kIOReturnSuccess)break;}}p+=p[0];}
 IOUSBHostFreeDescriptor(config);if(!ivars->input)return fail("input pipe",kIOReturnNotFound);
 ret=IOBufferMemoryDescriptor::Create(kIOMemoryDirectionInOut,129,0,&ivars->readBuffer);if(ret!=kIOReturnSuccess)return fail("read buffer",ret);
 ret=IOBufferMemoryDescriptor::Create(kIOMemoryDirectionInOut,129,0,&ivars->writeBuffer);if(ret!=kIOReturnSuccess)return fail("write buffer",ret);
 ivars->readBuffer->SetLength(129);ivars->writeBuffer->SetLength(129);
 ret=CreateActionReceived(0,&ivars->readAction);if(ret!=kIOReturnSuccess)return fail("read action",ret);
 ivars->stopped=false;ret=ivars->input->AsyncIO(ivars->readBuffer,129,ivars->readAction,0);if(ret!=kIOReturnSuccess)return fail("receive start",ret);
 IOLog("QCPad USB HID interface 5 ready");
 SetName("CortexUSBDriver");return RegisterService();
}
kern_return_t CortexUSBDriver::Stop_Impl(IOService *provider){ivars->stopped=true;if(ivars->interfaceOpen){ivars->interface->Close(this,0);ivars->interfaceOpen=false;}if(ivars->deviceOpen){ivars->device->Close(this,0);ivars->deviceOpen=false;}return Stop(provider,SUPERDISPATCH);}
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
