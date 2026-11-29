#define PY_SSIZE_T_CLEAN
#include <Python/Python.h>
#import <Foundation/Foundation.h>
#import <IOKit/IOKitLib.h>
#import <CoreMIDI/CoreMIDI.h>
#import <TargetConditionals.h>
#import "NativeEditor.h"
#import <SystemExtensions/SystemExtensions.h>
#include <unistd.h>
static io_connect_t connection=IO_OBJECT_NULL;
static PyObject *dispatchFunction=NULL;
static NSString *initializationError=nil;
static PyObject *usb_open(PyObject *self,PyObject *args){
#if TARGET_OS_SIMULATOR
 return PyErr_Format(PyExc_OSError,"Direct USB editing requires a physical M-series iPad with the CortexPad driver enabled.");
#else
 if(connection)return PyLong_FromLong(0);
 CFMutableDictionaryRef match=IOServiceNameMatching("CortexUSBDriver");io_service_t service=IOServiceGetMatchingService(kIOMainPortDefault,match);
 if(!service)return PyErr_Format(PyExc_OSError,"Enable CortexPad under Settings > General > Drivers, then connect Quad Cortex directly to this M-series iPad by USB.");
 kern_return_t status=IOServiceOpen(service,mach_task_self(),0,&connection);IOObjectRelease(service);
 if(status!=KERN_SUCCESS){connection=0;return PyErr_Format(PyExc_OSError,"CortexPad USB driver connection failed (0x%x). Check that the driver is enabled.",status);}return PyLong_FromLong(0);
#endif
}
static PyObject *usb_close(PyObject *self,PyObject *args){if(connection){IOServiceClose(connection);connection=0;}Py_RETURN_NONE;}
static PyObject *usb_read(PyObject *self,PyObject *args){int timeout=100;if(!PyArg_ParseTuple(args,"i",&timeout))return NULL;uint8_t report[129]={};size_t size=129;kern_return_t status=KERN_SUCCESS;int elapsed=0;
 Py_BEGIN_ALLOW_THREADS
 do {size=129;if(!connection){status=kIOReturnOffline;break;}status=IOConnectCallStructMethod(connection,1,NULL,0,report,&size);if(status!=KERN_SUCCESS||size)break;usleep(2000);elapsed+=2;}while(elapsed<timeout);
 Py_END_ALLOW_THREADS
 if(status!=KERN_SUCCESS)return PyErr_Format(PyExc_OSError,"Quad Cortex USB receive failed (0x%x).",status);
 return PyBytes_FromStringAndSize((const char*)report,size);
}
static PyObject *usb_write(PyObject *self,PyObject *args){const char *bytes=NULL;Py_ssize_t size=0;if(!PyArg_ParseTuple(args,"y#",&bytes,&size))return NULL;if(size!=129||((uint8_t*)bytes)[0]!=2)return PyErr_Format(PyExc_ValueError,"Invalid Quad Cortex report.");kern_return_t status;
 Py_BEGIN_ALLOW_THREADS
 status=connection?IOConnectCallStructMethod(connection,0,bytes,size,NULL,NULL):kIOReturnOffline;
 Py_END_ALLOW_THREADS
 if(status!=KERN_SUCCESS)return PyErr_Format(PyExc_OSError,"Quad Cortex USB send failed (0x%x).",status);return PyLong_FromLong(129);
}
static OSStatus send_midi(MIDIPortRef port,MIDIEndpointRef dest,const UInt8 *bytes,size_t n){MIDIPacketList list;MIDIPacket *packet=MIDIPacketListInit(&list);MIDIPacketListAdd(&list,sizeof(list),packet,0,n,bytes);return MIDISend(port,dest,&list);}
static PyObject *midi(PyObject *self,PyObject *args){const char *action;int value,channel;if(!PyArg_ParseTuple(args,"sii",&action,&value,&channel))return NULL;if(channel<1||channel>16)return PyErr_Format(PyExc_ValueError,"Invalid MIDI channel.");MIDIEndpointRef endpoint=0;for(ItemCount i=0;i<MIDIGetNumberOfDestinations();i++){MIDIEndpointRef e=MIDIGetDestination(i);CFStringRef name=NULL;MIDIObjectGetStringProperty(e,kMIDIPropertyDisplayName,&name);BOOL matches=name&&[(__bridge NSString*)name localizedCaseInsensitiveContainsString:@"Quad Cortex"];if(name)CFRelease(name);if(matches){if(endpoint)return PyErr_Format(PyExc_OSError,"Choose only one Quad Cortex USB MIDI device.");endpoint=e;}}
 if(!endpoint)return PyErr_Format(PyExc_OSError,"Enable MIDI over USB on Quad Cortex for this performance command.");UInt8 cc=0,v=127;if((!strcmp(action,"tap")||!strcmp(action,"tuner")||!strcmp(action,"looperEditor"))&&(value==0||value==1)){cc=!strcmp(action,"tap")?44:!strcmp(action,"tuner")?45:48;v=value?127:0;}else if((!strcmp(action,"looperRecordRelease")||!strcmp(action,"looperPunchRelease"))&&value==0){cc=!strcmp(action,"looperRecordRelease")?53:52;v=0;}else if(value==1){if(!strcmp(action,"looperRecord"))cc=53;else if(!strcmp(action,"looperPlay"))cc=54;else if(!strcmp(action,"looperUndo"))cc=56;else if(!strcmp(action,"looperDuplicate"))cc=49;else if(!strcmp(action,"looperOneShot"))cc=50;else if(!strcmp(action,"looperHalf"))cc=51;else if(!strcmp(action,"looperPunch"))cc=52;else if(!strcmp(action,"looperReverse"))cc=55;else return PyErr_Format(PyExc_ValueError,"Unsupported MIDI action.");}else return PyErr_Format(PyExc_ValueError,"Unsupported MIDI value.");MIDIClientRef client=0;MIDIPortRef port=0;OSStatus result=MIDIClientCreate(CFSTR("CortexPad USB"),NULL,NULL,&client);if(result==noErr)result=MIDIOutputPortCreate(client,CFSTR("CortexPad"),&port);if(result!=noErr){if(client)MIDIClientDispose(client);return PyErr_Format(PyExc_OSError,"Could not open Quad Cortex MIDI.");}UInt8 bytes[]={0xb0|(UInt8)(channel-1),cc,v};result=send_midi(port,endpoint,bytes,3);MIDIPortDispose(port);MIDIClientDispose(client);if(result!=noErr)return PyErr_Format(PyExc_OSError,"Quad Cortex MIDI transmission failed (%d).",(int)result);Py_RETURN_NONE;
}
static PyMethodDef methods[]={{"open",usb_open,METH_NOARGS,NULL},{"close",usb_close,METH_NOARGS,NULL},{"read",usb_read,METH_VARARGS,NULL},{"write",usb_write,METH_VARARGS,NULL},{"midi",midi,METH_VARARGS,NULL},{NULL,NULL,0,NULL}};
static struct PyModuleDef module={PyModuleDef_HEAD_INIT,"_cortexusb",NULL,-1,methods};
static PyObject *PyInit_cortexusb(void){return PyModule_Create(&module);}
static NSString *pythonError(void){PyObject *type=NULL,*value=NULL,*traceback=NULL;PyErr_Fetch(&type,&value,&traceback);PyObject *text=value?PyObject_Str(value):NULL;const char *message=text?PyUnicode_AsUTF8(text):NULL;NSString *result=message?[NSString stringWithUTF8String:message]:@"Native editor initialization failed.";Py_XDECREF(text);Py_XDECREF(type);Py_XDECREF(value);Py_XDECREF(traceback);return result;}
static void initialize(const char *bundle,const char *data){
 setenv("PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION","python",1);setenv("CORTEXPAD_NATIVE_DATA",data,1);
 PyImport_AppendInittab("_cortexusb",PyInit_cortexusb);PyConfig config;PyConfig_InitIsolatedConfig(&config);config.write_bytecode=0;config.install_signal_handlers=0;config.buffered_stdio=0;
 NSString *home=[[NSString stringWithUTF8String:bundle] stringByAppendingPathComponent:@"python"];wchar_t *whome=Py_DecodeLocale(home.UTF8String,NULL);PyConfig_SetString(&config,&config.home,whome);PyMem_RawFree(whome);
 PyStatus status=Py_InitializeFromConfig(&config);PyConfig_Clear(&config);if(PyStatus_Exception(status)){initializationError=[NSString stringWithUTF8String:status.err_msg?status.err_msg:"Could not initialize native editor."];return;}
 NSString *engine=[[NSString stringWithUTF8String:bundle] stringByAppendingPathComponent:@"engine"];PyObject *sysPath=PySys_GetObject("path");PyObject *path=PyUnicode_FromString(engine.UTF8String);PyList_Insert(sysPath,0,path);Py_DECREF(path);
 PyObject *entry=PyImport_ImportModule("entry");if(!entry){initializationError=pythonError();}else{dispatchFunction=PyObject_GetAttrString(entry,"dispatch");Py_DECREF(entry);if(!dispatchFunction)initializationError=pythonError();}
 PyEval_SaveThread();
}
char *CPNativeJSON(const char *action,const char *payload,const char *bundle,const char *data){@autoreleasepool{static dispatch_once_t once;dispatch_once(&once,^{initialize(bundle,data);});
 if(!strcmp(action,"qualification")){
#if DEBUG
  if(![NSProcessInfo.processInfo.arguments containsObject:@"--verify-direct-controls"])return strdup("{\"error\":\"Native qualification requires the explicit DEBUG test launch.\"}");
#else
  return strdup("{\"error\":\"Native qualification is unavailable in Release builds.\"}");
#endif
 }
 if(initializationError){NSData *d=[NSJSONSerialization dataWithJSONObject:@{@"error":initializationError} options:0 error:nil];return strdup([[NSString alloc]initWithData:d encoding:NSUTF8StringEncoding].UTF8String);}
 PyGILState_STATE gil=PyGILState_Ensure();PyObject *result=PyObject_CallFunction(dispatchFunction,"ss",action,payload);char *text=NULL;if(result){const char *s=PyUnicode_AsUTF8(result);if(s)text=strdup(s);Py_DECREF(result);}if(!text){NSString *error=pythonError();NSData *d=[NSJSONSerialization dataWithJSONObject:@{@"error":error} options:0 error:nil];text=strdup([[NSString alloc]initWithData:d encoding:NSUTF8StringEncoding].UTF8String);}PyGILState_Release(gil);return text;
}}
void CPFree(void *value){free(value);}

// Read-only query for this app's registered extensions. It never activates one.
char *CPDriverStatusJSON(void){@autoreleasepool{
 NSMutableDictionary *result=[@{@"supported":@NO} mutableCopy];
 io_service_t service=IOServiceGetMatchingService(kIOMainPortDefault,IOServiceNameMatching("CortexUSBDriver"));
 result[@"driverServicePresent"]=@(service!=IO_OBJECT_NULL);if(service)IOObjectRelease(service);
 NSMutableDictionary *usbMatch=[(__bridge_transfer NSMutableDictionary*)IOServiceMatching("IOUSBHostDevice") mutableCopy];
 if(usbMatch){usbMatch[@"IOPropertyMatch"]=@{@"idVendor":@5418,@"idProduct":@34826};io_iterator_t devices=IO_OBJECT_NULL;kern_return_t status=IOServiceGetMatchingServices(kIOMainPortDefault,(__bridge_retained CFDictionaryRef)usbMatch,&devices);result[@"usbRegistryStatus"]=@(status);NSUInteger count=0;NSMutableArray *topology=[NSMutableArray array];if(status==KERN_SUCCESS){io_object_t device;while((device=IOIteratorNext(devices))){count++;
 io_iterator_t children=IO_OBJECT_NULL;
 if(IORegistryEntryCreateIterator(device,kIOServicePlane,kIORegistryIterateRecursively,&children)==KERN_SUCCESS){io_object_t child;NSUInteger bounded=0;while((child=IOIteratorNext(children))){
  if(bounded++<128){io_name_t name={},kind={};IORegistryEntryGetName(child,name);IOObjectGetClass(child,kind);NSMutableDictionary *row=[@{@"entryName":@(name),@"class":@(kind)} mutableCopy];
   for(NSString *key in @[@"bInterfaceNumber",@"bInterfaceClass",@"bInterfaceSubClass",@"bInterfaceProtocol",@"IOUserClass",@"IOUserServerName",@"CFBundleIdentifier",@"IOProbeScore"]){id value=CFBridgingRelease(IORegistryEntryCreateCFProperty(child,(__bridge CFStringRef)key,kCFAllocatorDefault,0));if([value isKindOfClass:NSString.class]||[value isKindOfClass:NSNumber.class])row[key]=value;}
   [topology addObject:row];
  }IOObjectRelease(child);
 }IOObjectRelease(children);}
 IOObjectRelease(device);}IOObjectRelease(devices);}result[@"quadUSBDeviceCount"]=@(count);result[@"quadUSBTopology"]=topology;}
 NSMutableArray *midi=[NSMutableArray array];for(ItemCount i=0;i<MIDIGetNumberOfDestinations();i++){MIDIEndpointRef endpoint=MIDIGetDestination(i);CFStringRef name=NULL;MIDIObjectGetStringProperty(endpoint,kMIDIPropertyDisplayName,&name);if(name){if([(__bridge NSString*)name localizedCaseInsensitiveContainsString:@"Quad Cortex"]){SInt32 offline=0;MIDIObjectGetIntegerProperty(endpoint,kMIDIPropertyOffline,&offline);[midi addObject:@{@"name":(__bridge NSString*)name,@"online":@(offline==0)}];}CFRelease(name);}}result[@"quadMIDIDestinations"]=midi;

 if(@available(iOS 18.4,*)){
  NSError *error=nil;NSSet<OSSystemExtensionProperties*> *extensions=[[OSSystemExtensionsWorkspace sharedWorkspace] systemExtensionsForApplicationWithBundleID:NSBundle.mainBundle.bundleIdentifier error:&error];
  result[@"supported"]=@YES;result[@"reliabilityNote"]=@"Apple documents registration-query bugs before iPadOS 27; compare with install and Settings evidence.";
  if(error){result[@"errorDomain"]=error.domain;result[@"errorCode"]=@(error.code);result[@"error"]=error.localizedDescription;}
  if(extensions){NSMutableArray *items=[NSMutableArray array];for(OSSystemExtensionProperties *p in extensions){[items addObject:@{@"identifier":p.bundleIdentifier,@"version":p.bundleVersion,@"enabled":@(p.isEnabled)}];}result[@"extensions"]=items;result[@"count"]=@(items.count);}
 }
 NSData *data=[NSJSONSerialization dataWithJSONObject:result options:0 error:nil];return strdup([[NSString alloc]initWithData:data encoding:NSUTF8StringEncoding].UTF8String);
}}
