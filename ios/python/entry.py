"""On-device editor: same checked protocol engine, native DriverKit USB transport.

No listening socket, Mac process or network bridge is started by this module.
"""
import os,sys,json,pathlib,uuid,time
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent/'third_party/pyquadcortex'))
import _cortexusb
from pyquadcortex.protocol import session
from companion.backend import Backend
from companion.editor_features import FeatureRejected
class NativeHID:
 def __init__(self):_cortexusb.open()
 def write(self,report):return _cortexusb.write(bytes(report))
 def read(self,size,timeout=100):return _cortexusb.read(timeout)
 def close(self):_cortexusb.close()
session.open_device=NativeHID
class NativeBackend(Backend):
 def refresh(self,p=None):
  super().refresh(p)
  if getattr(self,'native_connection',None) is not self.q:self.native_connection=self.q;self.native_id=uuid.uuid4().hex
  self.snapshot={**self.snapshot,'transport':'usb','_connectionID':self.native_id}
 def midi(self,action,value=0):
  _cortexusb.midi(str(action),int(value),self.midi_settings.midi_channel or 1)
backend=None
def dispatch(action,payload):
 global backend
 try:
  body=json.loads(payload)
  if action=='stop':
   if backend:
    backend.stop();backend.worker.join(timeout=15)
    if backend.worker.is_alive():raise RuntimeError('USB editor is still stopping. Try again shortly.')
    backend=None
   return json.dumps({'ok':True})
  if backend is None:backend=NativeBackend(pathlib.Path(os.environ['CORTEXPAD_NATIVE_DATA'])/'Live Backups')
  if action=='state':
   result={**backend.snapshot,'transport':'usb','engine':'on-device','runtimePlatform':sys.platform,'networkRequired':False}
   if not result.get('connected'):result['message']='Waiting for direct Quad Cortex USB. Requires an M-series iPad, enabled QCPad driver, and direct USB cable. Close Cortex Control before connecting.'
  elif action=='catalog':result=backend.catalog
  elif action=='captures':result=backend.captures()
  elif action=='command':
   with backend.lock:
    operation=body.get('action');writes={'captureCreateFolder','captureMove','captureCopy','twoTrackControl','presetFileImport','captureAssign','irAssign','looperControl','libraryFavorite','calibrationStart','calibrationSave','libraryCreate','libraryDeleteFolder','libraryMove','libraryCopy','libraryRename','libraryBatchStep','libraryDelete','blockScene','pasteBlock','stompConfig','unassign','expressionBypass','tempoParameter','tempoBeat','physicalIOSet','globalEQSet','globalEQBypass','laneParameter','split','undo','redo','sceneLabel','sceneColor','sceneCopy','sceneSwap','sceneMode','expression','scene','parameter','bypass','model','remove','move','assign','capture','routing','save','recall','tap','tempo','tuner','mode','gigView'}
    if operation in writes:
     if not backend.snapshot.get('connected'):raise ValueError('Direct Quad Cortex USB is not connected.')
     if getattr(backend,'blocked',False) and not (operation=='tuner' and body.get('shown') is False):raise ValueError('An edit is unconfirmed. Refresh before editing again.')
     backend.refresh();context=body.get('context') or {};current=backend.snapshot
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
     path=backend.private/('before-edit-'+str(time.time_ns())+'.preset');path.write_bytes(backend.preset.SerializeToString());path.chmod(0o600)
    try:
     result=backend.command(body,fresh_context=operation in writes)
     if operation=='refresh':backend.blocked=False
    except FeatureRejected:raise
    except Exception:
     if operation in writes:backend.blocked=True
     raise
  else:raise ValueError('Unsupported direct USB editor request.')
  if isinstance(result,dict) and 'rows' in result:result={**result,'transport':'usb','writesBlocked':getattr(backend,'blocked',False)}
  return json.dumps(result,allow_nan=False)
 except Exception as e:return json.dumps({'error':str(e)})
