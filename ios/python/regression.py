"""Owner-opted native transport regression, confined to a fresh spare.

No arbitrary restoration input or existing saved preset write is accepted.
Physical calibration, active loops and shared global writes are excluded.
"""
import json,base64,hashlib
from companion.edit_history import State,meaning

def run(q,b):
 checks=[];failure=None;restored=None;info=None
 def check(ok,name):
  if not ok:raise RuntimeError(name+' did not confirm; stopped without retry.')
  checks.append(name)
 def fingerprint():b.refresh();return State.capture(b).fingerprint
 def unchanged(name):check(fingerprint()==baseline,name)
 def command(action,**body):q.spare_guard(b);return q.command(b,action,**body)
 original_clipboard=getattr(b,'clipboard',None)
 try:
  info=q.dispatch({'operation':'begin'});baseline=fingerprint();row,col,_=q.session['cell'];index=q.session['index'];cell=dict(row=row,col=col)
  check(b.snapshot.get('transport')=='usb','Direct USB native engine')
  # Read-only library/runtime surfaces must leave the complete native tone alone.
  for action,body in [('performanceInfo',{}),('calibrationState',{}),('looperState',{}),('twoTrackState',{}),('irLibrary',{}),('captureFolders',{}),('libraryBrowse',{'folder':q.session['folder']})]:
   command(action,**body);unchanged(action+' read preserves tone')
  exported=command('presetExport');document=json.loads(exported['text']);payload=base64.b64decode(document['payload'],validate=True)
  check(hashlib.sha256(payload).hexdigest()==document['sha256'],'Preset export native checksum')
  from companion.preset_files import decode
  decoded,summary=decode(exported['text'],b.firmware,{m['id'] for m in b.catalog})
  check(meaning(b,decoded)==baseline,'Preset export/decode preserves complete tone')
  check(bool(exported.get('dependencyText')),'Preset dependency note included')
  unchanged('Read-only export preserves tone')
  target=next(c for r in b.snapshot['rows'] for c in r['cells'] if (c['row'],c['col'])==(row,col))
  command('bypass',**cell,bypassed=not target['bypassed']);changed=fingerprint();check(changed!=baseline,'Block bypass native readback')
  command('undo');unchanged('Bypass undo to complete baseline')
  command('redo');check(fingerprint()==changed,'Bypass redo to exact state')
  command('undo');unchanged('Bypass final restoration')
  command('sceneMode',**cell,index=index,enabled=True)
  model=b.model_at(b.preset,row,col);param=next(p for i,p in enumerate(model.params) if (p.index if p.HasField('index') else i)==index)
  check(param.scene_mode,'Parameter follows Scenes')
  command('undo');unchanged('Scene assignment undo')
  command('expression',**cell,index=index,pedal=2,minimum=.2,maximum=.8)
  model=b.model_at(b.preset,row,col);param=next(p for i,p in enumerate(model.params) if (p.index if p.HasField('index') else i)==index)
  check(param.expression==2 and abs(param.expression_min-.2)<.0001 and abs(param.expression_max-.8)<.0001,'Expression assignment native readback')
  command('undo');unchanged('Expression assignment undo')
  scene=b.snapshot['scene'];command('sceneLabel',scene=scene,name='USB check')
  check(b.preset.scene_labels[scene]=='USB check','Scene label readback');command('undo');unchanged('Scene label undo')
  command('sceneColor',scene=scene,color='#32C8FF');check(b.preset.scene_colors[scene]&0xffffff==0x32c8ff,'Scene color readback');command('undo');unchanged('Scene color undo')
  command('scene',scene=(scene+1)%8);check(b.snapshot['scene']==(scene+1)%8,'Scene activation')
  command('scene',scene=scene);check(b.snapshot['scene']==scene,'Original scene activation');unchanged('Scene navigation preserves complete tone')
  clip=command('copyBlock',**cell);check(clip.get('model')==q.session['cell'][2],'Clipboard reads selected model');unchanged('Clipboard preserves tone')
  neighbor=next((c for r in b.snapshot['rows'] for c in r['cells'] if c['row']==row and c['col']!=col and c['id'] not in (27000,27002)),None)
  if neighbor is None:raise RuntimeError('No safe occupied same-row swap destination.')
  signatures=b.model_signatures(b.preset)
  command('move',**cell,toRow=row,toCol=neighbor['col']);moved=fingerprint()
  check(b.model_signatures(b.preset)==signatures and moved!=baseline,'Occupied swap preserves every effect and setting')
  command('undo');unchanged('Structural undo to complete baseline')
  command('redo');check(fingerprint()==moved,'Structural redo to exact moved state')
  command('undo');unchanged('Structural final restoration')
  command('remove',**cell);check(b.model_at(b.preset,row,col) is None or not b.model_at(b.preset,row,col).hash,'Remove block only on spare')
  command('undo');unchanged('Delete undo restores complete effect and settings')
 except Exception as e:failure=str(e)
 finally:
  b.clipboard=original_clipboard
  if q.session is not None:
   try:
    restored=q.finish(b)
    if not all(restored.get(k) is True for k in ['toneRestored','locationRestored','dirtyPreserved','savedPresetsPreserved']):raise RuntimeError('Original restoration incomplete.')
   except Exception as e:failure=(failure+'; ' if failure else '')+'Restoration: '+str(e)
 result=dict(stage='regression-failed' if failure else 'regression-passed',checks=checks,failure=failure,restoration=restored)
 path=b.private/'direct-usb-regression.json';path.write_text(json.dumps(result));path.chmod(0o600)
 return result
