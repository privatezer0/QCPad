#ifndef CP_NATIVE_EDITOR_H
#define CP_NATIVE_EDITOR_H
// All calls run off the main UI thread. Returned JSON must be freed with CPFree.
char *CPNativeJSON(const char *action,const char *payload,const char *bundle,const char *data);
char *CPDriverStatusJSON(void);
void CPFree(void *value);
#endif
