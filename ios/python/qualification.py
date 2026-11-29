"""Opt-in DEBUG qualification; only native-captured states authorize restoration."""
import json,time,math,hashlib,uuid
from pathlib import Path
from companion.edit_history import State,apply,meaning

class ControlQualification:
 def __init__(self,editor):self.editor=editor;self.session=None
 def engine(self):
  self.editor.dispatch('state',{})
  b=self.editor.backend
  if b is None or not b.snapshot.get('connected'):raise RuntimeError('Direct USB is not connected.')
  with b.lock:b.refresh()
  if self.session and (b.native_id,b.history_device)!=(self.session['connection'],self.session['device']):raise RuntimeError('USB identity changed; no test write was sent.')
  return b
 def command(self,b,action,**body):
  s=b.snapshot;context={k:s[k] for k in ('folder','position','scene')};context['connection']=s['_connectionID']
  if type(body.get('row')) is int and type(body.get('col')) is int:
   cell=next((c for r in s['rows'] for c in r['cells'] if (c['row'],c['col'])==(body['row'],body['col'])),None)
   context['model']=(cell or {}).get('id',0)
   if 'index' in body:
    param=next((p for p in (cell or {}).get('parameters',[]) if p['index']==body['index']),None)
    context['value']=(param or {}).get('wire')
   if action=='move':context['targetModel']=next((c['id'] for r in s['rows'] for c in r['cells'] if (c['row'],c['col'])==(body.get('toRow'),body.get('toCol'))),0)
  return self.editor.dispatch('command',dict(action=action,context=context,**body))
 def record(self,b,value):
  p=b.private/'direct-controls-qualification.json';p.write_text(json.dumps(value));p.chmod(0o600)
 def dispatch(self,body):
  operation=body.get('operation');b=self.engine()
  with b.lock:
   if operation=='regression':
    from regression import run
    return run(self,b)
   if operation=='recover':return self.recover(b)
   if operation=='begin':
    ledger=b.private/'direct-controls-session.json'
    if ledger.exists() and not json.loads(ledger.read_text()).get('restored'):raise RuntimeError('An earlier test needs recovery; no new spare was created.')
    if self.session:raise RuntimeError('Qualification already started; preserve the original session.')
    from companion.looper_features import read as read_looper
    if any(c['id']==27000 for r in b.snapshot['rows'] for c in r['cells']):
     looper=read_looper(b)
     if looper['state']!=1 or looper['waiting']:raise RuntimeError('Looper is active; no preset changed.')
    original=State.capture(b);scope={k:b.snapshot[k] for k in ('folder','position','scene','dirty')}
    folder=next((d['key'] for d in b.snapshot['directory'] if d['key']==scope['folder'] and not d['factory'] and '/media/' in d['key']),None)
    if folder is None:raise RuntimeError('No writable current user setlist; no preset changed.')
    slots=self.command(b,'slots',folder=folder);occupied={s['index']:s['name'] for s in slots if s['name']};empty=[s['index'] for s in slots if not s['name'] and 0<=s['index']<256]
    if not empty:raise RuntimeError('No empty test spare; no preset changed.')
    # Choose an amp tone control, avoiding output/volume and discrete controls.
    candidates=[(c,p) for row in b.snapshot['rows'] for c in row['cells'] if c.get('category')=='AMP' for p in c.get('parameters',[]) if p.get('editable') and p.get('name','').lower() in ('gain','drive','bass','mid','treble','presence') and all(isinstance(p.get(k),(int,float)) and math.isfinite(p[k]) for k in ('minimum','maximum','real')) and p['maximum']>p['minimum'] and p['real']>p['minimum']+.15*(p['maximum']-p['minimum'])]
    if not candidates:raise RuntimeError('No suitable continuous amp tone control; no preset changed.')
    cell,param=candidates[0];spare=max(empty);name='QC USB '+uuid.uuid4().hex[:8]
    self.session=dict(original=original,scope=scope,folder=folder,spare=spare,name=name,occupied=occupied,connection=b.native_id,device=b.history_device,cell=(cell['row'],cell['col'],cell['id']),index=param['index'],observations=[])
    (b.private/'direct-controls-original.preset').write_bytes(original.raw);(b.private/'direct-controls-original.preset').chmod(0o600)
    self.persist_session(b)
    self.record(b,{'stage':'backed-up','scope':scope,'spare':spare,'fingerprint':original.fingerprint})
    self.command(b,'save',folder=folder,position=spare,name=name,overwrite=False)
    # Save As changes the current location on QC. Persist its native state before
    # any later listing assertion, so a failed setup remains recoverable.
    b.refresh()
    if (b.snapshot['folder'],b.snapshot['position'])==(folder,spare):
     self.session['spareState']=State.capture(b);self.persist_session(b)
    after=self.command(b,'slots',folder=folder);actual={s['index']:s['name'] for s in after if s['name']}
    if actual!={**occupied,spare:name}:raise RuntimeError('Spare directory readback differs; stop.')
    self.command(b,'recall',folder=folder,position=spare,discard=True);b.refresh()
    if b.snapshot['scene']!=scope['scene']:b.q.switch_scene(scope['scene']);b.refresh()
    if (b.snapshot['folder'],b.snapshot['position'])!=(folder,spare):raise RuntimeError('Spare did not load.')
    self.session['spareState']=State.capture(b)
    spare_file=b.private/'direct-controls-spare.preset';spare_file.write_bytes(self.session['spareState'].raw);spare_file.chmod(0o600)
    self.persist_session(b)
    self.session['remainder']=self.remainder(b,b.preset)
    value=self.observe(b,'baseline');self.session['baseline']=value['wire']
    info=dict(stage='spare-ready',row=cell['row'],col=cell['col'],index=param['index'],name=param['name'],real=value['real'],minimum=param['minimum'],maximum=param['maximum'],page=param['index']//5)
    self.record(b,info);return info
   if not self.session:raise RuntimeError('No native qualification session.')
   if operation=='observe':return self.observe(b,str(body.get('view')))
   if operation=='finish':return self.finish(b)
   raise RuntimeError('Unsupported qualification operation.')
 def persist_session(self,b,restored=False):
  s=self.session;v={k:s[k] for k in ['scope','folder','spare','name','occupied','device','cell','index']}
  v.update(originalSHA256=hashlib.sha256(s['original'].raw).hexdigest(),originalFingerprint=s['original'].fingerprint,restored=restored)
  if 'spareState' in s:v['spareFingerprint']=s['spareState'].fingerprint
  p=b.private/'direct-controls-session.json';p.write_text(json.dumps(v));p.chmod(0o600)
 def recover(self,b):
  if self.session:raise RuntimeError('Use the active session cleanup; no recovery was replayed.')
  p=b.private/'direct-controls-session.json';v=json.loads(p.read_text())
  if v.get('restored'):raise RuntimeError('This test was already restored; nothing was resent.')
  if v['device']!=b.history_device:raise RuntimeError('Different pedal; recovery refused.')
  raw=(b.private/'direct-controls-original.preset').read_bytes()
  if hashlib.sha256(raw).hexdigest()!=v['originalSHA256']:raise RuntimeError('Original native backup changed.')
  from pyquadcortex.protocol.proto import Preset_pb2 as bp
  original=State(raw,meaning(b,bp.BinaryPreset.FromString(raw)),v['scope']['scene'])
  if original.fingerprint!=v['originalFingerprint']:raise RuntimeError('Original native fingerprint changed.')
  # The only first recovery allowed is from the exact unchanged allocated spare.
  if (b.snapshot['folder'],b.snapshot['position'])!=(v['folder'],v['spare']):raise RuntimeError('Recovery requires the recorded test spare; inspect before any write.')
  current=State.capture(b)
  if current.fingerprint!=v['spareFingerprint']:raise RuntimeError('Test spare changed; recovery did not write.')
  slots=self.command(b,'slots',folder=v['folder'])
  if not any(x['index']==v['spare'] and x['name']==v['name'] for x in slots):raise RuntimeError('Test spare identity changed.')
  self.session=dict(original=original,scope=v['scope'],folder=v['folder'],spare=v['spare'],name=v['name'],occupied={int(k):name for k,name in v['occupied'].items()},device=v['device'],connection=b.native_id,cell=tuple(v['cell']),index=v['index'],observations=[],spareState=current)
  return self.finish(b)
 def spare_guard(self,b):
  s=self.session;b.refresh()
  if (b.snapshot['folder'],b.snapshot['position'])!=(s['folder'],s['spare']):raise RuntimeError('Not on the allocated test spare; no write was sent.')
 def remainder(self,b,preset):
  from pyquadcortex.protocol.proto import Preset_pb2 as bp
  masked=bp.BinaryPreset();masked.CopyFrom(preset);row,col,_=self.session['cell']
  model=b.model_at(masked,row,col)
  param=next((p for i,p in enumerate(model.params) if (p.index if p.HasField('index') else i)==self.session['index']),None)
  if param is None:raise RuntimeError('Native parameter is missing.')
  scene=b.snapshot['scene'] if param.scene_mode else 0
  if scene>=len(param.param_values):raise RuntimeError('Native parameter scene is missing.')
  if param.scene_mode:param.param_values[scene].ClearField('float_value')
  else:
   # With scene following off, QC mirrors this one control into every scene.
   # Require coherent mirrors before masking them; do not hide a stray value.
   mirrors=list(param.param_values)
   if any(v.WhichOneof('value')!='float_value' or abs(v.float_value-mirrors[0].float_value)>1e-7 for v in mirrors):raise RuntimeError('Unlinked scene mirror differs; stop.')
   for value in mirrors:value.ClearField('float_value')
  return meaning(b,masked)
 def observe(self,b,view):
  self.spare_guard(b);s=self.session;row,col,model=s['cell']
  c=next((c for r in b.snapshot['rows'] for c in r['cells'] if (c['row'],c['col'],c['id'])==(row,col,model)),None)
  p=next((p for p in (c or {}).get('parameters',[]) if p['index']==s['index']),None)
  if not p:raise RuntimeError('Test parameter identity changed.')
  if self.remainder(b,b.preset)!=s['remainder']:raise RuntimeError('USB test paused: the test was checking '+p['name']+', but a different control or setting changed. Tap Finish USB test to restore your original tone. Your backups are preserved.')
  previous=s['observations'][-1] if s['observations'] else None
  value=dict(view=view,wire=p['wire'],real=p['real'],fingerprint=State.capture(b).fingerprint,otherSettingsPreserved=True,changed=previous is not None and abs(p['wire']-previous['wire'])>1e-7)
  s['observations'].append(value);self.record(b,dict(stage='observed',observations=s['observations']));return value
 def finish(self,b):
  self.spare_guard(b);s=self.session
  self.record(b,dict(stage='restoring-spare'))
  self.command(b,'refresh') # Read first; discard only the allocated test spare.
  self.command(b,'recall',folder=s['folder'],position=s['spare'],discard=True);b.refresh()
  if State.capture(b).fingerprint!=s['spareState'].fingerprint:raise RuntimeError('Saved spare did not restore; original location untouched.')
  self.record(b,dict(stage='spare-restored'))
  # Restore the original location without saving it, then its native-captured edits.
  self.command(b,'recall',folder=s['scope']['folder'],position=s['scope']['position'],discard=True);b.refresh()
  self.record(b,dict(stage='original-loaded'))
  if b.snapshot['scene']!=s['scope']['scene']:b.q.switch_scene(s['scope']['scene']);b.refresh()
  if State.capture(b).fingerprint!=s['original'].fingerprint:
   apply(b,s['original'].preset())
  until=time.monotonic()+8
  while True:
   b.refresh();same=State.capture(b).fingerprint==s['original'].fingerprint
   if same:break
   if time.monotonic()>until:raise RuntimeError('Original unsaved tone restoration not confirmed. No write retried.')
   time.sleep(.08)
  slots=self.command(b,'slots',folder=s['folder']);occupied={v['index']:v['name'] for v in slots if v['name']}
  result=dict(stage='restored',toneRestored=same,locationRestored=all(b.snapshot[k]==s['scope'][k] for k in ('folder','position','scene')),dirtyPreserved=b.snapshot.get('dirty')==s['scope']['dirty'],savedPresetsPreserved=occupied=={**s['occupied'],s['spare']:s['name']},observations=s['observations'])
  self.record(b,result)
  if all(result[k] for k in ['toneRestored','locationRestored','dirtyPreserved','savedPresetsPreserved']):self.persist_session(b,restored=True)
  return result
