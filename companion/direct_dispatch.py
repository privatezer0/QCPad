"""Platform-independent direct-editor guards; a host supplies the USB backend."""
import sys,time
from companion.editor_features import FeatureRejected
class DirectDispatcher:
 def __init__(self,factory,engine='on-device',message='Direct USB unavailable.'):
  self.factory=factory;self.backend=None;self.engine=engine;self.message=message
 def dispatch(self,action,body):
  if action=='stop':
   if self.backend:
    self.backend.stop();self.backend.worker.join(timeout=15)
    if self.backend.worker.is_alive():raise RuntimeError('USB editor is still stopping. Try again shortly.')
    self.backend=None
   return {'ok':True}
  if self.backend is None:self.backend=self.factory()
  if action=='state':
   # Refresh publishes the base grid before platform metadata/history are added.
   # Do not expose that intermediate snapshot as a different USB connection.
   with self.backend.lock:
    result={**self.backend.snapshot,'transport':'usb','engine':self.engine,'runtimePlatform':sys.platform,'networkRequired':False}
   if not result.get('connected') and not result.get('officialEditor') and not result.get('directEditor') and not result.get('connectionGuidance'):result['message']=self.message
  elif action=='catalog':result=self.backend.catalog
  elif action=='captures':result=self.backend.captures()
  elif action=='command':
   with self.backend.lock:
    operation=body.get('action');writes={'irFileImport','captureCreateFolder','captureMove','captureCopy','twoTrackControl','presetFileImport','captureAssign','irAssign','looperControl','libraryFavorite','calibrationStart','calibrationSave','libraryCreate','libraryDeleteFolder','libraryMove','libraryCopy','libraryRename','libraryBatchStep','libraryDelete','blockScene','pasteBlock','stompConfig','unassign','expressionBypass','tempoParameter','tempoBeat','physicalIOSet','globalEQSet','globalEQBypass','laneParameter','split','undo','redo','sceneLabel','sceneColor','sceneCopy','sceneSwap','sceneMode','expression','scene','parameter','bypass','model','remove','move','assign','capture','routing','save','recall','tap','tempo','tuner','mode','gigView'}
    if operation in writes:
     if not self.backend.snapshot.get('connected'):raise ValueError('Direct Quad Cortex USB is not connected.')
     if getattr(self.backend,'blocked',False) and not (operation=='tuner' and body.get('shown') is False):raise ValueError('An edit is unconfirmed. Refresh before editing again.')
     self.backend.refresh();context=body.get('context') or {};current=self.backend.snapshot
     if (context.get('connection'),context.get('folder'),context.get('position'),context.get('scene'))!=(current.get('_connectionID'),current.get('folder'),current.get('position'),current.get('scene')):raise ValueError('USB preset, scene or connection changed. Refresh before editing.')
     if operation in {'twoTrackControl','captureAssign','irAssign','looperControl','blockScene','pasteBlock','unassign','expressionBypass','sceneMode','expression','parameter','bypass','model','remove','move','assign','capture'}:
      block=next((c for r in current['rows'] for c in r['cells'] if c['row']==body.get('row') and c['col']==body.get('col')),None)
      if context.get('model')!=(block or {}).get('id',0):raise ValueError('Selected block changed. Refresh before editing.')
      if operation in ('parameter','sceneMode','expression'):
       parameter=next((p for p in (block or {}).get('parameters',[]) if p['index']==body.get('index')),None)
       if not parameter or not parameter['editable'] or context.get('value')!=parameter.get('wire'):raise ValueError('Parameter changed. Refresh before editing.')
      if operation=='move':
       target=next((c for r in current['rows'] for c in r['cells'] if c['row']==body.get('toRow') and c['col']==body.get('toCol')),None)
       if context.get('targetModel')!=(target or {}).get('id',0):raise ValueError('Destination changed. Refresh before moving.')
     path=self.backend.private/('before-edit-'+str(time.time_ns())+'.preset');path.write_bytes(self.backend.preset.SerializeToString());path.chmod(0o600)
    try:
     result=self.backend.command(body,fresh_context=operation in writes)
     if operation=='refresh':self.backend.blocked=False
    except FeatureRejected:raise
    except Exception:
     if operation in writes:self.backend.blocked=True
     raise
  else:raise ValueError('Unsupported direct USB editor request.')
  if isinstance(result,dict) and 'rows' in result:result={**result,'transport':'usb','writesBlocked':getattr(self.backend,'blocked',False)}
  return result
