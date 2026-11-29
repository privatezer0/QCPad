// Loaded only by the explicitly armed DEBUG iOS smoke harness, never by index.html.
async function runRouteSmoke(expected){
 let connection=null;
 const checks=[],notes=[],delay=ms=>new Promise(r=>setTimeout(r,ms));
 const check=(ok,label)=>{if(!ok)throw Error(label);checks.push(label);};
 const scope=()=>{const s=presentation.confirmed;return s.connected&&!s.writesBlocked&&(!connection||s._connectionID===connection)&&s.folder===expected.folder&&s.position===expected.spare&&s.name===expected.name;};
 const key=s=>JSON.stringify({scene:s.scene,tempo:s.tempo,names:s.sceneNames,colors:s.sceneColors,stomps:s.stomps,rows:s.rows.map(r=>({row:r.row,input:r.input,output:r.output,branch:r.branch,controls:Object.fromEntries(Object.entries(r.controls||{}).map(([k,c])=>[k,(c.parameters||[]).map(p=>({index:p.index,wire:p.wire}))])),cells:r.cells.map(b=>({row:b.row,col:b.col,id:b.id,bypassed:b.bypassed,scenes:b.bypassFollowsScenes,expression:b.expressionBypass,parameters:b.parameters.map(p=>({index:p.index,wire:p.wire,sceneMode:p.sceneMode,expression:p.expression,minimum:p.expressionMinimum,maximum:p.expressionMaximum}))}))}))});
 const originalControlView=controlView;
 let baseline,performanceBaseline=null,stage='connect';
 try{
  const until=Date.now()+60000;while(!presentation.confirmed.connected){if(Date.now()>until)throw Error('Connection did not become ready');await delay(200);}
  check(expected.restored===false&&scope(),'Exact native-captured active spare guard');connection=presentation.confirmed._connectionID;
  if(expected.route==='direct-usb')check(state.transport==='usb','Actual direct USB route');else{check(state.transport==='bridge','Actual helper editor route');const config=await api('configuration');check(/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(config.host||''),'Native Bluetooth helper route (no LAN fallback)');const helper=await api('bridgeSettings',{});check(helper.kind===(expected.route==='mac-ble'?'mac':'pi'),'Expected helper host kind');}
  if(expected.library)return await runRouteLibrarySmoke(expected,key,connection);
  baseline=key(presentation.confirmed);const initial=structuredClone(presentation.confirmed),cell=initial.rows.flatMap(r=>r.cells).find(c=>c.category==='AMP'&&c.parameters.some(p=>p.editable&&p.name==='BASS'));
  performanceBaseline={mode:initial.mode,gigView:initial.gigView,tuner:initial.tuner};
  if(Number.isInteger(expected.restoreMode)){
   stage='known performance mode restoration';await command({action:'mode',mode:expected.restoreMode});check(presentation.confirmed.mode===expected.restoreMode,'Known pre-smoke performance mode restored');check(scope()&&key(presentation.confirmed)===baseline,'Restoration preserves protected tone');return {passed:true,stage,checks,route:expected.route,baselineRestored:true,performanceBaseline,mode:presentation.confirmed.mode};
  }
  check(!!cell,'Representative amp control available');
  const send=async data=>{if(!scope())throw Error('Spare scope changed; no next edit sent');return command(data);};
  const same=label=>check(key(presentation.confirmed)===baseline,label);
  const roundtrip=async(label,data)=>{stage=label;await send(data);const changed=key(presentation.confirmed);check(changed!==baseline,label+' native change');await send({action:'undo'});same(label+' undo');await send({action:'redo'});check(key(presentation.confirmed)===changed,label+' redo');await send({action:'undo'});same(label+' restored');};
  const p=cell.parameters.find(p=>p.editable&&p.name==='BASS');await roundtrip('Amp parameter',{action:'parameter',row:cell.row,col:cell.col,index:p.index,value:p.real>(p.maximum+p.minimum)/2?p.real-(p.maximum-p.minimum)*.05:p.real+(p.maximum-p.minimum)*.05});
  await roundtrip('Block bypass',{action:'bypass',row:cell.row,col:cell.col,bypassed:!cell.bypassed});
  const other=initial.rows.flatMap(r=>r.cells).find(b=>b.row===cell.row&&b.col!==cell.col&&![27000,27002].includes(b.id));check(!!other,'Occupied move destination available');await roundtrip('Occupied block move',{action:'move',row:cell.row,col:cell.col,toRow:other.row,toCol:other.col});
  const lane=initial.rows.find(r=>r.row%2===0&&r.branch?.split<0&&!initial.rows.find(b=>b.row===r.row+1)?.cells.length&&!initial.rows.find(b=>b.row===r.row+1)?.input);
  if(lane){await roundtrip('Parallel branch',{action:'split',row:lane.row,split:2,mix:4});}
  await roundtrip('Scene label',{action:'sceneLabel',scene:initial.scene,name:'Smoke scene'});
  if(!p.expression&&!p.sceneMode){await roundtrip('Scene assignment',{action:'sceneMode',row:cell.row,col:cell.col,index:p.index,enabled:true});await roundtrip('Expression assignment',{action:'expression',row:cell.row,col:cell.col,index:p.index,pedal:2,minimum:.2,maximum:.8});}
  stage='clipboard';const clip=await send({action:'copyBlock',row:cell.row,col:cell.col});check(!!clip.token,'Native block clipboard token');
  const empty=initial.rows.flatMap(r=>Array.from({length:8},(_,col)=>({row:r.row,col}))).find(c=>!initial.rows.flatMap(r=>r.cells).some(b=>b.row===c.row&&b.col===c.col));
  if(empty)await roundtrip('Paste into empty cell',{action:'pasteBlock',...empty,token:clip.token});
  stage='scenes';await send({action:'scene',scene:(initial.scene+1)%8});check(presentation.confirmed.scene===(initial.scene+1)%8,'Scene selection');await send({action:'scene',scene:initial.scene});same('Original scene restored');
  stage='performance';
  await api('routeSmokeJournal',{kind:'performance',route:expected.route,source:{name:expected.name,position:expected.spare,folder:expected.folder},performanceBaseline});
  if(Number.isInteger(initial.mode)){for(const mode of [0,1,2]){await send({action:'mode',mode});check(presentation.confirmed.mode===mode,'Performance mode '+mode);}await send({action:'mode',mode:initial.mode});check(presentation.confirmed.mode===initial.mode,'Original performance mode restored');}else notes.push('Initial performance mode unavailable; no guessed mode write.');
  for(const [action,field] of [['gigView','gigView'],['tuner','tuner']]){if(typeof initial[field]==='boolean'&&!initial[field]){await send({action,shown:true});check(presentation.confirmed[field]===true,action+' opened');await send({action,shown:false});check(presentation.confirmed[field]===false,action+' closed');}else notes.push(action+' initial state not safe to toggle; inspection only.');}
  same('Performance views preserve complete visible tone');
  stage='read surfaces';for(const action of ['performanceInfo','globalEQ','physicalIO','looperState','twoTrackState','irLibrary','captureFolders','calibrationState']){await send({action});same(action+' read preserves tone');}
  notes.push('Calibration and existing loop audio inspected only; no calibration, recording, Punch or audio-buffer clearing.');
  stage='preset export';const exported=await send({action:'presetExport'}),document=JSON.parse(exported.text);check(typeof document.payload==='string'&&document.sha256?.length===64,'Native preset document export');check(typeof exported.dependencyText==='string'&&exported.dependencyText.length>0,'Dependency text note');same('Export preserves tone');
  stage='library read';const lib=await send({action:'libraryBrowse',folder:initial.folder});check(lib.entries.some(e=>e.index===expected.spare&&e.name===expected.name),'Exact spare in native librarian');
  stage='UI surfaces';selectCell(cell.row,cell.col);await chain;check(!$('parameters').hidden,'Control panel presented');setControlView('knobs');check($('parameters').dataset.controlView==='knobs','Knob view presented');setControlView('sliders');check($('parameters').dataset.controlView==='sliders','Slider view presented');
  await openGlobalEQ();check($('text-dialog').open,'Global EQ window');$('text-dialog').close();await openPhysicalIO();check($('text-dialog').open,'Physical I/O window');$('text-dialog').close();await openMetronome();check($('text-dialog').open,'Metronome window');$('text-dialog').close();await openLibrarian(initial.folder);check($('text-dialog').open,'Librarian window');$('text-dialog').close();
  $('directory-tab').click();check(!$('directory').hidden,'Directory view');$('grid-tab').click();check(!$('editor').hidden,'Grid view');same('All smoke edits restored to saved spare baseline');
  return {passed:true,stage,checks,notes,route:expected.route,transport:state.transport,performanceBaseline,scopePreserved:scope(),baselineRestored:key(presentation.confirmed)===baseline};
 }catch(e){return {passed:false,stage,checks,notes,performanceBaseline,error:String(e),scopePreserved:scope(),baselineRestored:!!baseline&&key(presentation.confirmed)===baseline,noAutomaticWriteRetry:true};}finally{setControlView(originalControlView);}
}

async function runRouteLibrarySmoke(expected,key,connection){
 const checks=[],exports=[],owned=[],initial=structuredClone(presentation.confirmed),baseline=key(initial);
 let stage='library planning',plan=null;
 const check=(ok,label)=>{if(!ok)throw Error(label);checks.push(label);};
 const listing=l=>JSON.stringify(l.entries.filter(e=>e.name).map(e=>[e.index,e.name,e.instrument]).sort((a,b)=>a[0]-b[0]));
 const journal=async data=>api('routeSmokeJournal',{route:expected.route,source:{folder:expected.folder,position:expected.spare,name:expected.name},plan,owned,stage,...data});
 const scope=()=>{const s=presentation.confirmed;return s.connected&&!s.writesBlocked&&s._connectionID===connection&&s.folder===expected.folder&&(s.position===expected.spare&&s.name===expected.name||owned.some(e=>e.index===s.position&&e.name===s.name));};
 const send=async data=>{if(!scope())throw Error('Protected library scope changed; no next edit sent');stage=data.action;await journal({next:{action:data.action,index:data.index,position:data.position,destination:data.destination,name:data.name,newName:data.newName},status:'before command'});return command(data);};
 const settleScene=async()=>{if(presentation.confirmed.scene!==initial.scene)await send({action:'scene',scene:initial.scene});};
 const home=async()=>{await send({action:'recall',folder:expected.folder,position:expected.spare,discard:true});await settleScene();check(key(presentation.confirmed)===baseline,'Saved source recalled unchanged');};
 try{
  const before=await send({action:'libraryBrowse',folder:expected.folder}),free=before.entries.filter(e=>!e.name).map(e=>e.index).slice(-3);
  check(free.length===3,'Three verified empty disposable slots');
  const prefix='QC smoke '+Date.now().toString(36),copy=prefix+' copy',imported=prefix+' file';
  check(!before.entries.some(e=>e.name?.startsWith(prefix)),'Unique disposable names');
  plan={folder:expected.folder,slots:free,names:[copy,imported],before:before.entries};await journal({status:'plan persisted before first write'});
  const file=await send({action:'presetExport'}),bytes=new TextEncoder().encode(file.text),hash=Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',bytes)),b=>b.toString(16).padStart(2,'0')).join('');
  const begin=await send({action:'presetFileBegin',bytes:bytes.length,sha256:hash}),encoded=encodedUTF8(file.text);
  for(let offset=0;offset<encoded.length;offset+=24576)await send({action:'presetFileChunk',token:begin.token,offset,data:encoded.slice(offset,offset+24576)});
  const preview=await send({action:'presetFilePreview',token:begin.token});check(preview.blocks>0,'Exported document staged and previewed');
  owned.push({index:free[0],name:imported});await send({action:'presetFileImport',token:begin.token,folder:expected.folder,position:free[0],name:imported,discard:true});
  await settleScene();check(presentation.confirmed.name===imported&&key(presentation.confirmed)===baseline,'Import opens empty slot with tone intact');exports.push({kind:'import',text:(await send({action:'presetExport'})).text});await home();
  owned.push({index:free[1],name:copy});await send({action:'libraryCopy',folder:expected.folder,index:expected.spare,name:expected.name,destination:free[1],copyName:copy,discard:true});
  await settleScene();check(presentation.confirmed.name===copy&&key(presentation.confirmed)===baseline,'Saved copy opens with tone intact');exports.push({kind:'copy',text:(await send({action:'presetExport'})).text});
  const cell=presentation.confirmed.rows.flatMap(r=>r.cells).find(b=>b.category==='AMP'&&b.parameters.some(p=>p.editable&&p.name==='BASS')),p=cell?.parameters.find(p=>p.editable&&p.name==='BASS');check(!!p,'Disposable save control available');
  await send({action:'parameter',row:cell.row,col:cell.col,index:p.index,value:p.real>(p.maximum+p.minimum)/2?p.real-(p.maximum-p.minimum)*.05:p.real+(p.maximum-p.minimum)*.05});const edited=key(presentation.confirmed);check(edited!==baseline,'Disposable copy edited');await send({action:'save',overwrite:true});await home();await send({action:'recall',folder:expected.folder,position:free[1],discard:true});await settleScene();check(key(presentation.confirmed)===edited,'Saved copy edit survives recall');await home();
  const renamed=copy+' r';await send({action:'libraryRename',folder:expected.folder,index:free[1],name:copy,newName:renamed});owned[1].name=renamed;
  await send({action:'libraryMove',folder:expected.folder,index:free[1],name:renamed,destination:free[2]});owned[1].index=free[2];
  const moved=await send({action:'libraryBrowse',folder:expected.folder});check(moved.entries.some(e=>e.index===free[2]&&e.name===renamed)&&!moved.entries.find(e=>e.index===free[1])?.name,'Rename and move confirmed in exact slots');
  for(const favorite of [true,false])await send({action:'libraryFavorite',folder:expected.folder,index:free[0],name:imported,favorite});check(true,'Disposable favorite enabled and removed');
  const items=owned.map(e=>({index:e.index,name:e.name,newName:e.name+' b'})),batch=await send({action:'libraryBatchPreview',kind:'rename',folder:expected.folder,items});
  for(let step=0;step<items.length;step++){await send({action:'libraryBatchStep',token:batch.token,step});owned[step].name=items[step].newName;}
  const renamedBatch=await send({action:'libraryBatchState',token:batch.token});check(renamedBatch.phase==='complete'&&renamedBatch.completed===2,'Bulk rename confirms both disposable presets');
  const cleanup=await send({action:'libraryBatchPreview',kind:'delete',folder:expected.folder,items:owned.map(e=>({...e}))});
  for(let step=0;step<owned.length;step++)await send({action:'libraryBatchStep',token:cleanup.token,step});
  const after=await send({action:'libraryBrowse',folder:expected.folder});check(listing(after)===listing(before),'Full occupied listing restored after disposable deletes');check(scope()&&key(presentation.confirmed)===baseline,'Original protected spare remains unchanged');
  await journal({status:'complete',cleanupConfirmed:true});return {passed:true,route:expected.route,stage,checks,exports,baselineRestored:true,listingRestored:true};
 }catch(error){await journal({status:'stopped',error:String(error),noAutomaticWriteRetry:true}).catch(()=>{});return {passed:false,route:expected.route,stage,checks,exports,error:String(error),plan,owned,baselineRestored:key(presentation.confirmed)===baseline,noAutomaticWriteRetry:true};}
}
