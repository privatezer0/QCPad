// App Store host intentionally excludes experimental, unqualified DriverKit USB.
#import <Foundation/Foundation.h>
#import "NativeEditor.h"
char *CPNativeJSON(const char *action,const char *payload,const char *bundle,const char *data){@autoreleasepool{
 if(!strcmp(action,"stop"))return strdup("{\"ok\":true}");
 return strdup("{\"error\":\"This TestFlight build uses PedalBridge. Experimental direct iPad USB is not included.\"}");
}}
char *CPDriverStatusJSON(void){return strdup("{\"supported\":false}");}
void CPFree(void *value){free(value);}
