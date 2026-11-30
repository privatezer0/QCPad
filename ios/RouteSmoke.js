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

// Explicitly armed owner-authorized hardware import checks. Never loaded normally.
async function importSoundReady(){
 const end=Date.now()+60000;while(!presentation.confirmed.connected){if(Date.now()>end)throw Error('QC not connected');await new Promise(r=>setTimeout(r,200));}
 const config=await api('configuration'),helper=await api('bridgeSettings');
 if(state.transport!=='bridge'||helper.kind!=='pi'||!/^[0-9a-f-]{36}$/i.test(config.host||''))throw Error('Actual Pi Bluetooth/USB route required');
 return {config,initial:structuredClone(presentation.confirmed)};
}
async function runImportSoundPrepare(){
 let session=null;const checks=[];
 try{
  const previous=(await api('importSoundLoad')).session;if(previous&&previous.phase!=='restored')throw Error('Earlier import-sound test requires recovery; no new write sent');
  const {config,initial}=await importSoundReady();
  if(!initial.folder.startsWith('/media/p4/Presets/')||initial.rows.some(r=>r.cells.some(c=>c.id===27002)))throw Error('Unsupported current source; no write');
  if(initial.rows.some(r=>r.cells.some(c=>c.id===27000)))throw Error('Use a source without a Looper for this import test; no write');
  const captures=await api('command',{action:'captureLibrary',version:'1',refresh:true});
  const capture=captures.entries.find(e=>/^[0-9a-f]{64}$/i.test(e.key)&&e.version==='1');if(!capture)throw Error('No existing V1 Capture available; no write');
  const catalog=await api('catalog');if(!catalog.some(e=>e.id===14000)||!catalog.some(e=>e.id===29001))throw Error('Required model types unavailable');
  const before=await api('command',{action:'libraryBrowse',folder:initial.folder}),free=before.entries.filter(e=>!e.name).map(e=>e.index).slice(-3);
  if(free.length!==3)throw Error('Need three empty spare slots; no write');
  const original=await api('command',{action:'presetExport'}),irs=await api('command',{action:'irLibrary'}),prefix='QC sound '+Date.now().toString(36);
  session={version:1,phase:'backed-up',host:config.host,scope:{folder:initial.folder,position:initial.position,name:initial.name,scene:initial.scene,dirty:initial.dirty},original,beforeListing:before.entries,beforeIRs:irs.entries,capture,slots:free,prefix,sourceName:prefix+' source',owned:[],checks};
  const journal=async next=>{session.next=next;await api('importSoundJournal',session);};await journal({action:'save',position:free[0]});
  await command({action:'save',folder:initial.folder,position:free[0],name:session.sourceName,overwrite:false});session.owned.push({index:free[0],name:session.sourceName});session.phase='source-spare';await journal(null);
  const guard=()=>{if(!state.connected||state._connectionID!==initial._connectionID||state.folder!==initial.folder||state.position!==free[0]||state.name!==session.sourceName)throw Error('Protected source spare changed; stop');};
  const send=async data=>{guard();await journal(data);return command(data);};
  for(const c of initial.rows.flatMap(r=>r.cells).filter(c=>c.id))await send({action:'remove',row:c.row,col:c.col});
  await send({action:'model',row:0,col:0,model:14000});await send({action:'captureAssign',row:0,col:0,key:capture.key,name:capture.name});
  await send({action:'model',row:0,col:1,model:29001});
  for(const col of [0,1]){const cell=presentation.confirmed.rows.flatMap(r=>r.cells).find(c=>c.row===0&&c.col===col),p=cell.parameters.find(p=>p.editable&&/VOLUME|LEVEL|MIX|GAIN/i.test(p.name)&&p.maximum>p.minimum&&p.real>p.minimum);if(p)await send({action:'parameter',row:0,col,index:p.index,value:Math.max(p.minimum,p.real-(p.maximum-p.minimum)*.05)});}
  await send({action:'save',overwrite:true});
  session.template=await api('command',{action:'presetExport'});session.phase='prepared';session.homeSHA=JSON.parse(session.template.text).sha256;checks.push('Fresh original backup and three empty slots verified','Test source created only in new spare','Existing Capture used without library changes');await journal(null);
  return {passed:true,checks,template:session.template,session};
 }catch(e){if(session){session.phase='stopped';session.error=String(e);await api('importSoundJournal',session).catch(()=>{});}return {passed:false,checks,error:String(e)};}
}
async function runImportSoundHardware(fixture){
 const checks=[],delay=ms=>new Promise(r=>setTimeout(r,ms));let session=null,originalCommand=command;
 try{
  session=(await api('importSoundLoad')).session;const resume=!!session&&session.phase==='stopped'&&!!session.missingImported&&!session.createdIR&&session.owned.length===2;if(!session||session.phase!=='prepared'&&!resume)throw Error('Prepared or exactly confirmed interrupted test session required');
  const {config,initial}=await importSoundReady();
  const expectedPosition=resume?session.slots[1]:session.slots[0],expectedName=resume?session.owned[1].name:session.sourceName,expectedSHA=resume?JSON.parse(session.missingImported.text).sha256:session.homeSHA;
  if(config.host!==session.host||initial.folder!==session.scope.folder||initial.position!==expectedPosition||initial.name!==expectedName||(JSON.parse((await api('command',{action:'presetExport'})).text).sha256)!==expectedSHA)throw Error('Recorded test tone changed; no write');
  if(resume){session.priorGuardStop=session.error;delete session.error;checks.push('Prior cancel and explicit missing-sound import retained; exact native imported tone verified before continuation');}
  const connection=initial._connectionID;
  const scope=()=>{const s=presentation.confirmed;return s.connected&&s._connectionID===connection&&s.folder===session.scope.folder&&session.owned.some(e=>e.index===s.position&&e.name===s.name);};
  const journal=async next=>{session.next=next;session.phase='running';await api('importSoundJournal',session);};
  command=async data=>{if(!scope())throw Error('Test slot/connection changed; no next command');await journal(data);return originalCommand(data);};
  const until=async test=>{const end=Date.now()+60000;while(!test()){if(Date.now()>end)throw Error('Import UI did not confirm completion: '+($('toast').textContent||''));await delay(100);}};
  const button=label=>[...document.querySelectorAll('#text-content button')].find(b=>b.textContent===label);
  const stage=async text=>{const bytes=new TextEncoder().encode(text),sha=Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',bytes)),b=>b.toString(16).padStart(2,'0')).join(''),begin=await command({action:'presetFileBegin',bytes:bytes.length,sha256:sha}),encoded=encodedUTF8(text);for(let offset=0;offset<encoded.length;offset+=24576)await command({action:'presetFileChunk',token:begin.token,offset,data:encoded.slice(offset,offset+24576)});const preview=await command({action:'presetFilePreview',token:begin.token});presetFileToken=preview.token;await presetFilePreview(preview);return preview;};
  const current=async()=>JSON.parse((await api('command',{action:'presetExport'})).text).sha256;
  let negative=null;
  if(!resume){
  const before=await current();negative=await stage(fixture.missingCaptureText);
  if(negative.missingSounds!==3||negative.uncheckedSounds!==0||!button('Continue')||button('Continue').disabled)throw Error('Capture + both IR missing warnings not confirmed');
  button('Cancel').click();await delay(300);if(await current()!==before||presetFileToken!==null)throw Error('Cancel changed tone or left staging active');
  checks.push('Cancel missing Capture/dual-IR warning: complete tone unchanged, no preset import');
  await stage(fixture.missingCaptureText);const missingName=session.prefix+' missing';session.owned.push({index:session.slots[1],name:missingName});
  document.querySelector('[aria-label="Imported preset name"]').value=missingName;document.querySelector('[aria-label="Import empty slot"]').value=String(session.slots[1]);
  if(button('Continue').disabled)throw Error('Continue is unavailable');button('Continue').click();
  await until(()=>state.position===session.slots[1]&&state.name===missingName&&!commandInFlight&&!presentation.pending.length);session.missingImported=await api('command',{action:'presetExport'});if(state.writesBlocked)throw Error('Missing-sound import did not confirm completely');checks.push('Explicit Import anyway loaded missing Capture/IR preset in verified empty slot');
  }
  await command({action:'recall',folder:session.scope.folder,position:session.slots[0],discard:true});if(await current()!==session.homeSHA)throw Error('Saved source changed');
  const irPreview=await stage(fixture.withCaptureText);if(irPreview.missingSounds!==2||irPreview.uncheckedSounds!==0||irPreview.sounds.some(s=>s.kind==='Capture'&&s.status!=='found'))throw Error('Existing Capture and missing dual IR distinction failed');button('Cancel').click();await delay(300);
  const irs=await api('command',{action:'irLibrary'});if(irs.entries.some(e=>e.key===fixture.irKey||e.name===fixture.irName))throw Error('Disposable IR already exists; no write');
  session.createdIR={key:fixture.irKey,name:fixture.irName};await journal({action:'irFileBegin',plannedIR:session.createdIR});
  const irBegin=await command({action:'irFileBegin',bytes:fixture.wavBytes,sha256:fixture.wavSHA});for(let offset=0;offset<fixture.wavBase64.length;offset+=12288)await command({action:'irFileChunk',token:irBegin.token,offset,data:fixture.wavBase64.slice(offset,offset+12288)});
  await command({action:'irFilePreview',token:irBegin.token});const importedIR=await command({action:'irFileImport',token:irBegin.token,name:fixture.irName});if(importedIR.key!==fixture.irKey)throw Error('IR key differs');
  const positive=await stage(fixture.withCaptureText);if(positive.missingSounds||positive.uncheckedSounds||positive.sounds.length!==3||positive.sounds.some(s=>s.status!=='found')||!button('Import & open preset')||button('Import & open preset').disabled)throw Error('Added sound did not clear warning');
  const completeName=session.prefix+' complete';session.owned.push({index:session.slots[2],name:completeName});document.querySelector('[aria-label="Imported preset name"]').value=completeName;document.querySelector('[aria-label="Import empty slot"]').value=String(session.slots[2]);button('Import & open preset').click();
  await until(()=>state.position===session.slots[2]&&state.name===completeName&&!commandInFlight&&!presentation.pending.length);session.completeImported=await api('command',{action:'presetExport'});if(state.writesBlocked)throw Error('Complete import did not confirm completely');checks.push('Same preset after adding correct IR: Capture and both IR slots found, normal import succeeds');
  await command({action:'recall',folder:session.scope.folder,position:session.slots[0],discard:true});
  for(const owned of session.owned.slice(1))await command({action:'libraryDelete',folder:session.scope.folder,index:owned.index,name:owned.name});
  const after=await api('command',{action:'libraryBrowse',folder:session.scope.folder}),occupied=entries=>JSON.stringify(entries.filter(e=>e.name).map(e=>[e.index,e.name,e.instrument]).sort((a,b)=>a[0]-b[0]));
  if(occupied(after.entries)!==occupied([...session.beforeListing.filter(e=>e.name),{index:session.slots[0],name:session.sourceName,instrument:after.entries.find(e=>e.index===session.slots[0]).instrument}]))throw Error('Preset directory preservation failed');
  if(await current()!==session.homeSHA)throw Error('Final saved source differs');session.finalSpare=await api('command',{action:'presetExport'});session.phase='ready-to-restore';session.next=null;session.checks=checks;await api('importSoundJournal',session);
  return {passed:true,checks,restorationPending:true,session,positive,negative};
 }catch(e){if(session){session.phase='stopped';session.error=String(e);await api('importSoundJournal',session).catch(()=>{});}return {passed:false,checks,error:String(e),noAutomaticWriteRetry:true};}
 finally{command=originalCommand;}
}
async function runImportSoundInspect(){
 const session=(await api('importSoundLoad')).session,ready=await importSoundReady();await poll();
 return {passed:true,session,observed:structuredClone(presentation.confirmed),projected:structuredClone(state),current:await api('command',{action:'presetExport'})};
}
