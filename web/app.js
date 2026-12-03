'use strict';
const $=id=>document.getElementById(id),letters='ABCDEFGH';
// Letter palette sampled from Neural DSP's CorOS 4.1.1 manual Gig View reference.
const presetColors=['#40f860','#0874e0','#f87000','#f800c0','#80d8f8','#6854f8','#f8d030','#f82420'];
const colors={'AMP':'#ff263b','NEURAL CAPTURE':'#ff263b','CAB':'#7057ff','OVERDRIVE':'#ff7b0b','DELAY':'#39dbbd','REVERB':'#25dfc8','COMPRESSOR':'#55dc68','PITCH':'#e4c748','MODULATION':'#449bf3','EQ':'#f1da40','LOOPER':'#d86dec','UTILITY':'#aaa','FX LOOP':'#b9a5dd','WAH/FILTER':'#e6ae3a','SYNTH':'#de69ca'};
// Original equipment silhouettes, drawn for QCPad; no vendor artwork/assets.
const paths={
 AMP:'M8 6V4h8v2 M3 7h18v13H3z M3 11h18 M6 9h.1 M10 9h.1 M14 9h.1 M18 9h.1 M6 14h12 M6 17h12 M5 20v2 M19 20v2',
 'NEURAL CAPTURE':'M8 4V2h8v2 M4 5h16v17H4z M4 10h16 M7 7.5h.1 M11 7.5h.1 M16 7.5h1 M12 12a4 4 0 1 0 0 8a4 4 0 1 0 0-8 M12 14.5a1.5 1.5 0 1 0 0 3a1.5 1.5 0 1 0 0-3',
 CAB:'M3 9h4l6-5v16l-6-5H3z M16 8q4 4 0 8 M19 5q7 7 0 14',
 OVERDRIVE:'M2 10l3-7 4 18 5-18 4 18 4-10',
 DELAY:'M2 12q2-15 4 0t4 0t4 0t4 0t4 0',
 REVERB:'M4 8l8-5 8 5v10l-8 4-8-4z M4 8l8 5 8-5 M12 13v9',
 COMPRESSOR:'M3 6h18 M3 18h18 M8 3v6 M8 15v6 M16 3v6 M16 15v6 M5 12h14 M10 10l-2 2 2 2 M14 10l2 2-2 2',
 PITCH:'M3 20V3 M3 18l8-10h10',
 MODULATION:'M2 12q5-14 10 0t10 0',
 EQ:'M5 3v5 M5 12v9 M12 3v10 M12 17v4 M19 3v2 M19 9v12 M3 8h4v4H3z M10 13h4v4h-4z M17 5h4v4h-4z',
 LOOPER:'M5 9a7.5 7.5 0 0 1 13-2l2 3 M20 5v5h-5 M19 15a7.5 7.5 0 0 1-13 2l-2-3 M4 19v-5h5 M10 10l5 2-5 2z',
 'FX LOOP':'M3 7h16 M16 4l3 3-3 3 M21 17H5 M8 14l-3 3 3 3 M3 5v4 M21 15v4',
 'WAH/FILTER':'M6 20l3-17 9 3-1 14z M8 17h7 M10 6l5 2 M10 9l5 2 M9 12l6 2 M4 21h15',
 SYNTH:'M3 5h18v15H3z M7 5v15 M12 5v15 M17 5v15 M5 5v8h4V5 M10 5v8h4V5 M15 5v8h4V5',
 UTILITY:'M14 3a5 5 0 0 0-5 6l-6 8a2.5 2.5 0 0 0 4 3l7-7a5 5 0 0 0 7-6l-4 3-3-3 2-4z M5.5 18h.1'
};
function icon(cat){const e=document.createElement('span');e.className='block-icon';e.style.setProperty('--block-color',colors[cat]||'#aaa');e.innerHTML='<svg viewBox="0 0 24 24" aria-hidden="true"><path d="'+(paths[cat]||paths.UTILITY)+'"/></svg>';return e;}
let requestId=0;const pending=new Map();window.CortexNative={reply(id,r){const q=pending.get(id);if(!q)return;clearTimeout(q.timer);pending.delete(id);r.error?q.reject(new Error(r.error)):q.resolve(r);}};
function api(action,payload={}){if(window.CortexTestAPI)return window.CortexTestAPI(action,payload);return new Promise((resolve,reject)=>{const id=++requestId,timer=setTimeout(()=>{pending.delete(id);reject(new Error('The connection did not respond. Refresh before retrying.'));},45000);pending.set(id,{resolve,reject,timer});if(window.webkit?.messageHandlers?.cortex)window.webkit.messageHandlers.cortex.postMessage({id,action,payload});else if(window.QCPadAndroid)window.QCPadAndroid.postMessage(JSON.stringify({id,action,payload}));else{clearTimeout(timer);pending.delete(id);reject(new Error('Open QCPad on iPad to connect to your pedal.'));}});}
let state={connected:false,rows:[]},catalog=[],captures=[],selection=null,category=null,paramPage=0,folder=null,gigMode='scenes',polling=false,tunerOn=false,chain=Promise.resolve(),editing=0,gestures=0,lastViewHash="",directoryHash="",commandFailure=0,dragging=false,remoteGigClose=false;
// Initial discovery is a pending state, not a connection error.
const startup={settled:false,until:performance.now()+30000};let startupTimer;
function searchingForDevice(){return !startup.settled&&performance.now()<startup.until;}
function renderConnectionSearch(){
 const searching=!state.connected&&!reconnectRequired&&searchingForDevice();
 $('device-search').hidden=!searching;
 $('usb-editor-notice').hidden=!!state.connected||searching||reconnectRequired;
 if(searching){$('connection-status').textContent='Searching…';$('connection-symbol').innerHTML='<span class="device-search-spinner search-status-spinner"></span>';$('footer-status').textContent='Searching for device…';}
}
function beginConnectionSearch(){startup.settled=false;startup.until=performance.now()+30000;clearTimeout(startupTimer);startupTimer=setTimeout(()=>{lastViewHash='';repaint();},30000);lastViewHash='';repaint();}
// Opt-in owner diagnostics: bounded UI event metadata, never parameter values.
const panelEvents=[];
function tracePanel(reason,extra={}){if(!window.CortexPanelDiagnostics)return;panelEvents.push({time:Math.round(performance.now()),reason,selection:selection&&{row:selection.row,col:selection.col},gestures,editing,...extra});if(panelEvents.length>100)panelEvents.shift();}
for(const type of ['pointerdown','pointerup','pointercancel','click'])document.addEventListener(type,e=>{const cell=e.target?.closest?.('.cell'),button=e.target?.closest?.('button');tracePanel(type,{target:e.target?.id||e.target?.classList?.value||e.target?.tagName,button:button?.id,detail:e.detail,pointer:e.pointerType,x:Math.round(e.clientX||0),y:Math.round(e.clientY||0),cell:cell&&[cell.dataset.row,cell.dataset.col]});},true);
function toast(text){$('toast').textContent=text;$('toast').hidden=false;clearTimeout(toast.timer);toast.timer=setTimeout(()=>$('toast').hidden=true,6500);}
const presentation=new PendingPresentation();let presentationEpoch=0,acknowledgments=0,commandInFlight=0;
function waitingForTone(){return presentation.pending.some(p=>['recall','scene','model','capture'].includes(p.data.action));}
function repaint(){renderState(presentation.project());}
let reconnectRequired=false,automaticRecovery=false,automaticReconnectStarted=false,releaseConnection=Promise.resolve();
function connectionInterrupted(message,recover=false){
 if(reconnectRequired){if(!recover){automaticRecovery=false;$('editor-disconnected-message').textContent=message;}return;}
 reconnectRequired=true;
 automaticRecovery=recover;automaticReconnectStarted=false;
 $('editor-disconnected-message').textContent=message;
 $('editor-disconnected').showModal();
 // Release the native session/bridge lease; never replay an interrupted edit.
 releaseConnection=api('disconnect').catch(()=>{}).then(async()=>{if(recover){await api('reconnect');automaticReconnectStarted=true;}}).catch(()=>{});
}
$('editor-disconnected').addEventListener('cancel',e=>e.preventDefault());
$('editor-reconnect').onclick=async()=>{const button=$('editor-reconnect');button.disabled=true;automaticRecovery=false;try{await releaseConnection;if(!automaticReconnectStarted)await api('reconnect');catalog=[];selection=null;lastViewHash='';$('editor-disconnected').close();reconnectRequired=false;beginConnectionSearch();await poll();}catch(e){$('editor-disconnected-message').textContent=e.message;}finally{button.disabled=false;}};
function accept(s){
 const previous=presentation.confirmed;
 if(s.connected||s.officialEditor||s.directEditor){startup.settled=true;clearTimeout(startupTimer);}
 if(s._routeChanged){catalog=[];captures=[];selection=null;lastViewHash='';}
 const editorBusy=s.officialEditor||s.directEditor||/^Another editor is using Quad Cortex/.test(s.message||'')||/Cortex Control is open|Another tablet owns Quad Cortex/.test(s.message||'');
 if(editorBusy)s={...s,message:'Another editor is using Quad Cortex. Close any other editors on this system or other devices connected to the pedal, then tap OK to reconnect. Interrupted edits will not be resent.'};
 if(editorBusy)connectionInterrupted(s.message);
 else if(previous.connected&&!s.connected&&!s._routeChanged){const recover=!commandInFlight&&!presentation.pending.length;connectionInterrupted(recover?'The pedal connection ended. Reconnecting automatically… Check the USB cable and that your PedalBridge is powered on. You can also tap OK to search again. Interrupted edits will not be resent.':'The pedal connection ended during an edit. Check the pedal and cable, then tap OK to reconnect and review its current settings. Interrupted edits will not be resent.',recover);}
 if(s.connected&&automaticRecovery){automaticRecovery=false;automaticReconnectStarted=false;reconnectRequired=false;$('editor-disconnected').close();catalog=[];captures=[];selection=null;}
 if(!s.connected||previous.connected&&previous._connectionID!==s._connectionID){presentation.clear();presentation.cache.clear();presentationEpoch++;commandFailure++;}
 presentation.confirmed=s;presentation.remember(s);repaint();
}
function command(data){
 if(state.writesBlocked&&!['refresh','select','slots','midiSettings'].includes(data.action)&&!(data.action==='tuner'&&data.shown===false)){const e=new Error('Refresh required: review the pedal before editing again.');toast(e.message);const failed=Promise.reject(e);failed.catch(()=>{});return failed;}
 // Finish the latest old-control intent before a scene/model/preset transition.
 if(['scene','recall','libraryCopy','presetFileImport','model','capture','remove','undo','redo'].includes(data.action))for(const job of edits.values())if(job.value!==null){const value=job.value;job.value=null;command({action:'parameter',row:job.row,col:job.col,index:job.index,value,context:job.context}).catch(()=>{});}
 if(presentation.pending.some(p=>['recall','scene'].includes(p.data.action))&&['parameter','bypass','move','remove','assign','routing','save','capture','model'].includes(data.action)||waitingForTone()&&['parameter','assign','save'].includes(data.action)){const e=new Error('The new preset, scene or model is still loading.');toast(e.message);const failed=Promise.reject(e);failed.catch(()=>{});return failed;}
 const token=commandFailure,epoch=presentationEpoch,scope={connection:presentation.confirmed._connectionID,folder:state.folder,position:state.position};
 const expected=state.rows.flatMap(r=>r.cells||[]).find(b=>b.row===data.row&&b.col===data.col);if(Number.isInteger(data.row)&&Number.isInteger(data.col))scope.model=expected?.id||0;if(data.action==='move')scope.targetModel=state.rows.flatMap(r=>r.cells||[]).find(b=>b.row===data.toRow&&b.col===data.toCol)?.id||0;
 const visual={...data};if(['model','capture'].includes(data.action))visual._preview=(data.key?captures.find(m=>m.key===data.key):catalog.find(m=>m.id===data.model));
 const before=data.action==='move'?{row:data.row,col:data.col,occupied:true}:selection;
 const op=presentation.begin(visual,scope,before);
 if(data.action==='recall'){selection=null;paramPage=0;}repaint();
 const work=async()=>{
  if(epoch!==presentationEpoch||token!==commandFailure)throw new Error('An earlier edit or connection changed. This queued edit was canceled.');
  const actual=presentation.confirmed;
  if(scope.connection!==actual._connectionID||data.action!=='recall'&&(scope.folder!==actual.folder||scope.position!==actual.position))throw new Error('The preset or connection changed. Edit canceled.');
  if(data.context&&(data.context.folder!==actual.folder||data.context.position!==actual.position||data.context.scene!==actual.scene||data.context.connection!==actual._connectionID||data.context.model!==actual.rows.flatMap(r=>r.cells||[]).find(b=>b.row===data.row&&b.col===data.col)?.id))throw new Error('The preset, scene or model changed. Edit canceled.');
  if(data.gestureContext&&(data.gestureContext.folder!==actual.folder||data.gestureContext.position!==actual.position||data.gestureContext.scene!==actual.scene||actual.rows.flatMap(r=>r.cells||[]).find(b=>b.row===data.row&&b.col===data.col)?.id!==data.gestureContext.model))throw new Error('The preset or dragged block changed. Move canceled.');
  if(scope.model!==undefined&&scope.model!==(actual.rows.flatMap(r=>r.cells||[]).find(b=>b.row===data.row&&b.col===data.col)?.id||0))throw new Error('The block changed before this edit. Edit canceled.');
  if(scope.targetModel!==undefined&&scope.targetModel!==(actual.rows.flatMap(r=>r.cells||[]).find(b=>b.row===data.toRow&&b.col===data.toCol)?.id||0))throw new Error('The destination changed. Move canceled.');
  if(data.branchContext){const c=data.branchContext,r=actual.rows.find(r=>r.row===data.row);if(c.connection!==actual._connectionID||c.folder!==actual.folder||c.position!==actual.position||c.scene!==actual.scene||JSON.stringify(c.branch)!==JSON.stringify(r?.branch))throw new Error('The preset, scene or split changed during the drag. Move canceled.');}
  const current={folder:actual.folder,position:actual.position,scene:actual.scene,connection:actual._connectionID};
  if(Number.isInteger(data.row)&&Number.isInteger(data.col)){const block=actual.rows.flatMap(r=>r.cells||[]).find(b=>b.row===data.row&&b.col===data.col);current.model=block?.id||0;if(['parameter','sceneMode','expression'].includes(data.action)){const param=block?.parameters.find(p=>p.index===data.index);current.value=param?.wire;current.sceneMode=param?.sceneMode||false;current.expression=param?.expression||0;current.expressionMinimum=param?.expressionMinimum||0;current.expressionMaximum=param?.expressionMaximum||0;}if(data.action==='move')current.targetModel=actual.rows.flatMap(r=>r.cells||[]).find(b=>b.row===data.toRow&&b.col===data.toCol)?.id||0;}
  if(['laneParameter','split','routing'].includes(data.action)){const r=actual.rows.find(r=>r.row===data.row);current.controlSignature=r?.controls?.[data.control]?.signature;current.branch=r?.branch;current.rowInput=r?.input;current.rowOutput=r?.output;}
  commandInFlight++;try{return await api('command',{...data,context:current});}finally{commandInFlight--;}
 };
 const result=chain.catch(()=>{}).then(work).then(s=>{
  presentation.finish(op);if(epoch!==presentationEpoch)return s;
  acknowledgments++;if(s.rows)accept(s);else repaint();return s;
 },e=>{
  const current=epoch===presentationEpoch&&token===commandFailure;presentation.finish(op);
  if(current){if(/Refresh before|Use Refresh/.test(e.message))presentation.confirmed={...presentation.confirmed,writesBlocked:true};commandFailure++;presentation.clear();selection=op.selection;lastViewHash='';repaint();toast(e.message);}throw e;
 });chain=result;result.catch(()=>{});return result;
}
function text(title,content){$('text-title').textContent=title;$('text-content').replaceChildren();if(content instanceof Node)$('text-content').append(content);else $('text-content').textContent=content;$('text-dialog').showModal();}
function selected(){return state.rows.flatMap(r=>r.cells||[]).find(b=>b.row===selection?.row&&b.col===selection?.col);}
const inputs=['None','Input 1','Input 2','Inputs 1/2','Return 1','Return 2','Returns 1/2','Previous row','USB 5','USB 6','USB 7','USB 8','USB 5/6','USB 7/8','Sidechain'];
const outputs=['None','Output 1/2','Output 3/4','Send 1/2','Output 1','Output 2','Output 3','Output 4','Send 1','Send 2','USB 5','USB 6','USB 7','USB 8','USB 5/6','USB 7/8','Row 3','Row 4','Rows 3/4','Multi Out','USB 3','USB 4','USB 3/4'];
function routeName(value,input){return (input?inputs:outputs)[value]||'Port '+value;}

function renderPresetHeading(s){
 const button=$('preset-name');button.replaceChildren();const slot=/^(\d+)([A-H])$/.exec(s.slot||'');
 if(slot){const bank=document.createElement('span');bank.className='preset-bank';bank.textContent=slot[1];const letter=document.createElement('span');letter.className='preset-letter';letter.textContent=slot[2];letter.style.color=presetColors[letters.indexOf(slot[2])];button.append(bank,letter,document.createTextNode(' '));}
 const title=document.createElement('span');title.className='preset-title';title.textContent=s.name||(!s.connected&&searchingForDevice()?'Searching for device…':'Connect Quad Cortex');button.append(title);if(s.dirty){const mark=document.createElement('span');mark.className='preset-dirty';mark.textContent=' *';button.append(mark);}button.title=(s.slot?s.slot+' ':'')+(s.name||'Connect Quad Cortex');
}
function routeButton(info,row,input){
 const value=info[input?'input':'output']||0,parent=row%2?state.rows.find(r=>r.row===row-1):null;
 const reserved=!value&&parent?.branch?.split>=0&&(input||parent.branch.mix>=0);
 const button=document.createElement('button');button.className='route';button.dataset.row=row;button.dataset.direction=input?'input':'output';button.disabled=!state.connected||reserved;
 const label=value?routeName(value,input):'Add '+(input?'input':'output');button.setAttribute('aria-label',`Row ${row+1}: ${label}`);button.title=reserved?(input?'Input supplied by split from Row ':'Output returns to Row ')+row:label;
 if(!value){button.classList.add('route-add');button.textContent='+';}else{
 const names={'Input':'In','Inputs':'In','Output':'Out','Returns':'Return'};
 const full=routeName(value,input),parts=(full==='Previous row'?'Prev. Row':full).split(' '),word=parts.shift(),first=names[word]||word;
 const top=document.createElement('span'),bottom=document.createElement('strong');top.textContent=first;bottom.textContent=parts.join(' ');button.append(top,bottom);
 }
 button.onclick=()=>routing(row,input?'gate':'output');return button;
}

function blockToneKey(b){return JSON.stringify([b.id,b.name,b.bypassed,(b.parameters||[]).map(p=>[p.index,p.options?.length?p.display:p.wire])]);}
function renderState(s){if(s.transport==='midi'&&catalog.length){catalog=[];captures=[];category=null;renderBrowser();}const h=JSON.stringify({...s,revision:0});if(h===lastViewHash)return;lastViewHash=h;const old=selected(),previous=state;state=s;const samePreset=previous._connectionID===s._connectionID&&previous.folder===s.folder&&previous.position===s.position,sameScene=samePreset&&previous.scene===s.scene;if(!samePreset&&previous.connected){tracePanel('context-clears-selection',{connectionChanged:previous._connectionID!==s._connectionID,presetChanged:previous.folder!==s.folder||previous.position!==s.position});selection=null;paramPage=0;}if(sameScene&&!editing&&!gestures&&!presentation.pending.length){const previousCells=previous.rows.flatMap(r=>r.cells||[]),changed=s.rows.flatMap(r=>r.cells||[]).filter(b=>{const before=previousCells.find(a=>a.row===b.row&&a.col===b.col);return !before||blockToneKey(before)!==blockToneKey(b);});if(changed.length===1&&(!selection||selection.row!==changed[0].row||selection.col!==changed[0].col)){selection={row:changed[0].row,col:changed[0].col,occupied:true};category=changed[0].category;paramPage=0;}}const chosen=selected();if(chosen&&(old?.id!==chosen.id||old?.name!==chosen.name)){category=chosen.category;renderBrowser();}$('device-name').textContent=s.connected?(s.transport==='midi'?'Quad Cortex · MIDI':'Neural DSP Quad Cortex'):'QCPad';$('connection-symbol').innerHTML='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="'+(s.connected?(s.transport==='usb'?'M12 20V3m-3 3 3-3 3 3M12 16l-5-3V9m5 5 5-3V7M5 7h4v3H5zM15 4h4v3h-4z':'M4 17h16M6 17V8h12v9M3 20h18M8 5h8M9 11h6'):'M4 4l16 16M5 13v4h14v-4M8 8h8')+'"/></svg>';$('connection-status').textContent=s.writesBlocked?'Refresh required':s.connected?(s.transport==='usb'?'USB · Direct':'PedalBridge · USB'):'No connection';$('footer-status').textContent=s.writesBlocked?'Last edit unconfirmed · tap Refresh to review the pedal':s._pending?'Syncing with Quad Cortex…':s.message||(s.transport==='midi'?'USB MIDI · no editor readback':'QCPad · CorOS '+(s.firmware||'—'));renderPresetHeading(s);
 const b=selection&&s.rows.flatMap(r=>r.cells||[]).find(x=>x.row===selection.row&&x.col===selection.col);if(selection&&!b&&selection.occupied){tracePanel('missing-block-clears-selection');selection=null;}
 $('signal-grid').hidden=!s.connected;const connectionAdvice=s.transport==='usb'?'Check that Quad Cortex is powered on, the USB data cable is connected, and any required USB permission or driver is enabled.':'Check that PedalBridge and Bluetooth are on, and that Quad Cortex is connected to the selected helper.';$('usb-editor-message').textContent=s.message&&!/^(Waiting|Searching|Connecting|Trying saved)/i.test(s.message)?s.message:connectionAdvice;renderConnectionSearch();
 for(const id of ['save','io','tempo','bypass-scenes','block-tools','tools','library-tools','bypass','remove','assign','edit-scenes'])$(id).disabled=!s.connected||s.transport==='midi'||waitingForTone()||s.writesBlocked;for(const id of ['previous','next','tap','tuner','gig-footer','stomp-mode','scene-mode'])$(id).disabled=!s.connected;
 $('undo').disabled=!s.connected||!s.canUndo||s._pending||s.writesBlocked;$('redo').disabled=!s.connected||!s.canRedo||s._pending||s.writesBlocked;$('stomp-mode').classList.toggle('active',s.mode===2);$('scene-mode').classList.toggle('active',s.mode===1);$('bpm').textContent=Number.isFinite(s.tempo)?s.tempo.toFixed(1):'—';renderScenes();if(!gestures){renderGrid();renderParameters(editing>0&&sameScene&&old?.id===chosen?.id);}renderDirectory();if(routingSession&&!laneJobs.size&&!commandInFlight&&!gestures&&!$('text-dialog').contains(document.activeElement))renderRouting();if(s.gigView===true&&previous.gigView!==true){gigMode=s.mode===2?'stomps':s.mode===0?'presets':'scenes';openGig();}else if(s.gigView!==true&&previous.gigView===true&&$('gig-dialog').open){remoteGigClose=true;$('gig-dialog').close();}if(s.tuner===true&&!$('tuner-dialog').open)$('tuner-dialog').showModal();else if(s.tuner!==true&&previous.tuner===true)$('tuner-dialog').close();tunerOn=!!s.tuner;if($('gig-dialog').open&&!stompHeld){if(s.mode!==previous.mode)gigMode=s.mode===2?'stomps':s.mode===0?'presets':'scenes';renderGig();}}
function renderScenes(){$('scenes').replaceChildren(...[...letters].map((letter,i)=>{const b=document.createElement('button');b.textContent=letter;b.title=state.sceneNames?.[i]||'Scene '+letter;b.classList.toggle('active',state.scene===i);b.disabled=!state.connected||!!state._pendingPreset;b.onclick=()=>command({action:'scene',scene:i});return b;}));}
// A consumed grid pointer can produce a delayed click after the grid reflows.
// Capture it before it reaches a replacement cell, port or newly shown control.
// A fresh pointerdown clears this guard, preserving intentional rapid second taps.
let gridRelease=null;
function consumeGridRelease(e){const cell=e.currentTarget?.closest?.('.cell');gridRelease={x:e.clientX,y:e.clientY,row:cell?.dataset.row,col:cell?.dataset.col,until:performance.now()+750};}
function isConsumedGridClick(e){
 if(!gridRelease||performance.now()>=gridRelease.until)return false;
 // WebKit can emit detail=0 and no coordinates for a touch compatibility click.
 // Match the logical cell as well: opening controls may have moved its DOM node.
 const cell=e.target?.closest?.('.cell');
 return !!cell&&cell.dataset.row===gridRelease.row&&cell.dataset.col===gridRelease.col||e.detail>0&&Math.hypot(e.clientX-gridRelease.x,e.clientY-gridRelease.y)<16;
}
document.addEventListener('pointerdown',()=>{gridRelease=null;},true);
document.addEventListener('keydown',e=>{if(e.key==='Enter'||e.key===' '||e.key==='Spacebar')gridRelease=null;},true);
document.addEventListener('click',e=>{if(isConsumedGridClick(e)){e.preventDefault();e.stopImmediatePropagation();}},true);
function selectCell(row,col,toggle=false){tracePanel('select-cell',{row,col,toggle});if(toggle&&selection?.row===row&&selection?.col===col&&selected()){selection=null;paramPage=0;renderGrid();renderParameters();return;}selection={row,col};paramPage=0;const b=selected();selection.occupied=!!b;if(b)category=b.category;renderBrowser();renderGrid();renderParameters();command({action:'select',row,col}).catch(()=>{});}
function renderGrid(){$('editor').classList.toggle('browser-collapsed',!selection);$('browser').hidden=!selection;const grid=$('signal-grid');grid.replaceChildren();for(let row=0;row<4;row++){const info=state.rows.find(r=>r.row===row)||{input:0,output:0,cells:[]};const line=document.createElement('div');line.className='grid-row'+(!info.cells.length?' empty':'');line.append(routeButton(info,row,true));
 for(let col=0;col<8;col++){const b=info.cells.find(b=>b.col===col),cell=document.createElement('button');cell.className='cell';cell.dataset.row=row;cell.dataset.col=col;cell.title=b?b.name:'Add block';cell.setAttribute('aria-label',`Row ${row+1}, position ${col+1}: ${b?.name||'empty'}`);cell.classList.toggle('selected',selection?.row===row&&selection?.col===col);cell.classList.toggle('bypassed',!!b?.bypassed);cell.classList.toggle('move-pending',presentation.pending.some(p=>p.data.action==='move'&&p.data.toRow===row&&p.data.toCol===col));if(b){cell.append(icon(b.category));const label=document.createElement("span");label.className="label";label.textContent=b.name;cell.append(label);}// Pointer release already handles selection; Android may send a later compatibility click.
 cell.onclick=e=>{if(isConsumedGridClick(e)){e.preventDefault();return;}if(e.detail===0)selectCell(row,col,true);};cell.disabled=!state.connected;drag(cell,b);line.append(cell);}
 line.append(routeButton(info,row,false));if(row%2===0){const branch=document.createElement('button');branch.className='branch-button';branch.textContent=info.branch?.split>=0?'SPLIT / MIX':'＋ SPLIT';branch.setAttribute('aria-label','Row '+(row+1)+' splitter and mixer');branch.disabled=!state.connected;splitSource(branch,row,info);line.append(branch);}grid.append(line);}renderBranches();}
function drag(cell,block){if(window.QCPadPhone && window.QCPadPhoneCell){window.QCPadPhoneCell(cell,block);return;}if(!block){emptyCellTouch(cell);return;}let start=null,timer,active=false,target=null,ghost=null,suppressClick=false,menuShown=false;
 const clearTarget=()=>{target?.classList.remove('drop-target');target=null;};
 const begin=e=>{if(active||!start)return;clearTimeout(timer);active=true;dragging=true;suppressClick=true;cell.setPointerCapture(start.id);cell.classList.add('drag-source');ghost=document.createElement('div');ghost.className='drag-ghost';ghost.append(icon(block.category));document.body.append(ghost);move(e);};
 const move=e=>{if(!active)return;ghost.style.left=e.clientX+'px';ghost.style.top=e.clientY+'px';const next=document.elementFromPoint(e.clientX,e.clientY)?.closest('.cell');if(next!==target){clearTarget();if(next&&next!==cell){target=next;target.classList.add('drop-target');}}};
 cell.addEventListener('contextmenu',e=>{e.preventDefault();if(!start)openBlockMenu(block,e.clientX,e.clientY);});cell.addEventListener('selectstart',e=>e.preventDefault());
 cell.addEventListener('pointerdown',e=>{if(state.writesBlocked||waitingForTone()||!e.isPrimary||e.button!==0)return;e.preventDefault();start={x:e.clientX,y:e.clientY,id:e.pointerId,folder:state.folder,position:state.position,scene:state.scene,model:block.id};gestures++;menuShown=false;cell.setPointerCapture(start.id);timer=setTimeout(()=>{if(!start||active)return;menuShown=true;suppressClick=true;openBlockMenu(block,e.clientX,e.clientY);},450);});
 cell.addEventListener('pointermove',e=>{if(!start)return;e.preventDefault();if(!active&&Math.hypot(e.clientX-start.x,e.clientY-start.y)>7){if(menuShown){closeBlockMenu();menuShown=false;}clearTimeout(timer);begin(e);}move(e);});
 const end=e=>{if(!start)return;clearTimeout(timer);const wasActive=active,drop=target&&{row:+target.dataset.row,col:+target.dataset.col},origin=start;ghost?.remove();ghost=null;clearTarget();cell.classList.remove('drag-source');start=null;try{if(cell.hasPointerCapture(origin.id))cell.releasePointerCapture(origin.id);}catch{};start=null;active=false;dragging=false;gestures=Math.max(0,gestures-1);
 if(e.type==='pointerup')consumeGridRelease(e);
 if(menuShown){menuShown=false;setTimeout(()=>{suppressClick=false;},0);return;}
 if(wasActive&&drop&&e.type!=='pointercancel'){
 selection={...drop,occupied:true};command({action:'move',row:block.row,col:block.col,toRow:drop.row,toCol:drop.col,gestureContext:origin}).catch(()=>{});
 }else{renderGrid();renderParameters();if(!wasActive&&e.type!=='pointercancel'){suppressClick=true;selectCell(block.row,block.col,true);}}
 setTimeout(()=>{suppressClick=false;},0);};
 cell.addEventListener('pointerup',end);cell.addEventListener('pointercancel',end);cell.addEventListener('lostpointercapture',e=>{if(start)end({...e,type:'pointercancel'});});cell.addEventListener('click',e=>{if(suppressClick){e.preventDefault();e.stopImmediatePropagation();}},true);
}
function renderBrowser(){
 $('all-categories').textContent=category?'‹':'☷';$('all-categories').title=category?'Back to effect types':'Effect types';$('all-categories').setAttribute('aria-label',category?'Back to effect types':'Effect types');$('categories').hidden=!!category;$('models').hidden=!category;$('category-title').textContent=category||'DEVICE BLOCKS';
 if(category==='NEURAL CAPTURE'){renderCaptureBrowser();return;}
const cats=[...new Set(catalog.map(m=>m.category))];$('categories').hidden=!!category;$('models').hidden=!category;$('category-title').textContent=category||'DEVICE BLOCKS';$('categories').replaceChildren(...cats.map(c=>{const b=document.createElement('button');b.append(icon(c),document.createTextNode(c));b.onclick=()=>{category=c;renderBrowser();};return b;}));if(!category)return;
 const needle=$('search-models').value.toLowerCase();const items=category==='NEURAL CAPTURE'&&captures.length?captures:catalog.filter(m=>category==='SEARCH'||m.category===category);$('models').replaceChildren(...items.filter(m=>m.name.toLowerCase().includes(needle)).map(m=>{const b=document.createElement('button');b.textContent=m.name;b.classList.toggle('selected',m.id?selected()?.id===m.id:selected()?.name===m.name);b.onclick=()=>{if(!selection){toast('Select a block or empty grid position first.');return;}command({action:m.key?'capture':'model',...selection,model:m.id,key:m.key});};return b;}));const chosen=$('models').querySelector('.selected');chosen?.scrollIntoView({block:'nearest'});
 if(category==='NEURAL CAPTURE'&&!captures.length){const b=document.createElement('button');b.textContent='Browse Neural Capture library…';b.onclick=()=>openCaptureLibrary(true).catch(e=>toast(e.message));$('models').prepend(b);}}
let controlView='knobs';try{controlView=localStorage.getItem('qcpad.controlView')==='sliders'?'sliders':'knobs';}catch{}
function setControlView(view){if(gestures)return;controlView=view==='sliders'?'sliders':'knobs';try{localStorage.setItem('qcpad.controlView',controlView);}catch{}renderParameters();}
// Explicit pointer taps also work on hosts which suppress compatibility clicks.
// These actions are local and idempotent; native editing buttons keep their guards.
function panelTap(id,action){const button=$(id);let start=null;button.onpointerdown=e=>{if(!e.isPrimary||e.button!==0)return;e.preventDefault();start={id:e.pointerId,x:e.clientX,y:e.clientY};button.setPointerCapture(e.pointerId);};button.onpointerup=e=>{if(!start||e.pointerId!==start.id)return;const tap=Math.hypot(e.clientX-start.x,e.clientY-start.y)<10;start=null;e.preventDefault();if(tap)action();};button.onpointercancel=button.onlostpointercapture=()=>{start=null;};button.onclick=e=>{if(e.detail===0)action();else e.preventDefault();};}
panelTap('view-knobs',()=>setControlView('knobs'));panelTap('view-sliders',()=>setControlView('sliders'));
// The light stays anchored at the sweep's lower-left start; only its tip and marker move.
function paintKnob(knob,param,value){const span=param.maximum-param.minimum;const raw=span?(value-param.minimum)/span:0;const level=Number.isFinite(raw)?Math.max(0,Math.min(1,raw)):0;knob.style.setProperty('--angle',(-135+270*level)+'deg');knob.style.setProperty('--sweep',(270*level)+'deg');}
const edits=new Map();function scheduleParameter(param,value,output,knob){const bar=knob.parentElement?.querySelector('input[type=range]');if(bar)bar.style.setProperty('--level',100*(value-param.minimum)/(param.maximum-param.minimum)+'%');output.textContent=parameterLabel(param,value);knob.setAttribute('aria-valuenow',String(value));knob.setAttribute('aria-valuetext',parameterLabel(param,value));paintKnob(knob,param,value);const b=selected();if(!b)return;const key=`${b.row}:${b.col}:${param.index}`;let job=edits.get(key);if(!job){job={row:b.row,col:b.col,index:param.index,busy:false,value:null,context:{folder:state.folder,position:state.position,scene:state.scene,model:b.id,connection:state._connectionID}};edits.set(key,job);}job.value=value;presentation.parameters.set(key,{...job.context,row:b.row,col:b.col,index:param.index,value});
 if(!job.busy){job.busy=true;editing++;const drain=async()=>{while(job.value!==null){const v=job.value;job.value=null;try{await command({action:'parameter',row:job.row,col:job.col,index:job.index,value:v,context:job.context});}catch{job.value=null;}}job.busy=false;editing--;edits.delete(key);presentation.parameters.delete(key);lastViewHash="";repaint();if(!editing&&!gestures){renderGrid();renderParameters();}};drain();}}
function renderParameters(preserveKnobs=false){$('parameters').dataset.controlView=controlView;$('view-knobs').setAttribute('aria-pressed',String(controlView==='knobs'));$('view-sliders').setAttribute('aria-pressed',String(controlView==='sliders'));const b=selected();const hidePanel=!b||state.transport==='midi';if($('parameters').hidden!==hidePanel)tracePanel('panel-visibility',{hidden:hidePanel,blockPresent:!!b,midi:state.transport==='midi'});$('parameters').hidden=hidePanel;if(!b)return;$('looper-open').hidden=![27000,27002].includes(b.id);$('looper-open').textContent=b.id===27002?'2-Track Looper':'Looper X';$('looper-open').disabled=state.writesBlocked||waitingForTone();$('model-name').textContent=b.category+'  '+b.name;$('model-name').style.color=colors[b.category];$('bypass').style.color=b.bypassed?'#777':'var(--green)';$('bypass').style.opacity=b.bypassed?'.4':'1';$('bypass').setAttribute('aria-pressed',String(!b.bypassed));$('bypass').setAttribute('aria-label','Block power');$('bypass').title=b.bypassed?'Turn block on':'Turn block off';$('bypass-scenes').setAttribute('aria-pressed',String(!!b.bypassFollowsScenes));$('bypass-scenes').classList.toggle('active',!!b.bypassFollowsScenes);$('bypass-scenes').disabled=state.writesBlocked||waitingForTone()||!!b.expressionBypass?.pedal;const total=Math.max(1,Math.ceil(b.parameters.length/5));paramPage=Math.min(paramPage,total-1);$('parameter-page').textContent=`${paramPage+1} / ${total}`;$('param-prev').disabled=paramPage===0;$('param-next').disabled=paramPage>=total-1;if(preserveKnobs)return;
 $('knobs').replaceChildren(...b.parameters.slice(paramPage*5,paramPage*5+5).map(p=>{
  const wrap=document.createElement('div');wrap.className='parameter';wrap.style.setProperty('--block-color',colors[b.category]);const label=document.createElement('label');label.textContent=p.name;
  const knob=document.createElement('div');knob.className='knob';paintKnob(knob,p,p.real);
  const output=document.createElement('output');output.textContent=p.display||parameterLabel(p,p.real);let control;
  if(p.options?.length){wrap.classList.add('discrete');
   if(p.options.length===2){control=document.createElement('button');control.className='parameter-switch';control.setAttribute('role','switch');control.setAttribute('aria-checked',String(Math.round(p.real)===1));control.textContent=p.options[Math.round(p.real)]||p.options[0];control.onclick=()=>{const value=control.getAttribute('aria-checked')==='true'?0:1;control.setAttribute('aria-checked',String(!!value));control.textContent=p.options[value];scheduleParameter(p,value,output,knob);};}
   else{control=document.createElement('select');control.className='parameter-choice';for(const [i,name]of p.options.entries())control.add(new Option(name,i));control.value=String(Math.round(p.real));control.onchange=()=>scheduleParameter(p,+control.value,output,knob);}
   control.disabled=!p.editable||waitingForTone()||state.writesBlocked;
  }else{
   control=document.createElement('input');const range=control;range.type='range';range.min=p.minimum??0;range.max=p.maximum??1;range.step=(p.maximum-p.minimum)/1000||.01;range.value=p.real??0;range.style.setProperty('--level',100*(+range.value-+range.min)/(+range.max-+range.min)+'%');range.disabled=!p.editable||waitingForTone()||state.writesBlocked;
   let dragging=false;const update=e=>{const r=range.getBoundingClientRect();const f=Math.max(0,Math.min(1,(e.clientX-r.left)/r.width));range.value=Number(range.min)+f*(Number(range.max)-Number(range.min));scheduleParameter(p,+range.value,output,knob);};
   range.onpointerdown=e=>{if(range.disabled)return;e.preventDefault();dragging=true;gestures++;range.setPointerCapture(e.pointerId);update(e);};range.onpointermove=e=>{if(dragging){e.preventDefault();update(e);}};
   const end=e=>{if(!dragging)return;dragging=false;if(e.type!=='pointercancel')update(e);gestures=Math.max(0,gestures-1);if(!gestures&&!editing){renderGrid();renderParameters();}};range.onpointerup=end;range.onpointercancel=end;range.oninput=()=>scheduleParameter(p,+range.value,output,knob);
   knob.tabIndex=range.disabled?-1:0;knob.setAttribute('role','slider');knob.setAttribute('aria-label',p.name);knob.setAttribute('aria-valuemin',String(range.min));knob.setAttribute('aria-valuemax',String(range.max));knob.setAttribute('aria-valuenow',String(range.value));knob.setAttribute('aria-valuetext',output.textContent);knob.setAttribute('aria-disabled',String(range.disabled));
   let turn=null;const turnValue=e=>Math.max(+range.min,Math.min(+range.max,turn.value+((turn.y-e.clientY)/180+(e.clientX-turn.x)/360)*(+range.max-+range.min)));
   const paintTurn=value=>{const before=+range.value;range.value=value;if(+range.value!==before)scheduleParameter(p,+range.value,output,knob);};
   knob.onpointerdown=e=>{if(range.disabled||e.button!==0)return;e.preventDefault();turn={x:e.clientX,y:e.clientY,value:+range.value};gestures++;knob.setPointerCapture(e.pointerId);};
   knob.onpointermove=e=>{if(turn){e.preventDefault();paintTurn(turnValue(e));}};
   const endTurn=e=>{if(!turn)return;if(e.type==='pointerup')paintTurn(turnValue(e));turn=null;gestures=Math.max(0,gestures-1);if(!gestures&&!editing){renderGrid();renderParameters();}};
   knob.onpointerup=endTurn;knob.onpointercancel=endTurn;knob.onlostpointercapture=endTurn;
   knob.onkeydown=e=>{if(range.disabled)return;let v=+range.value;const step=(+range.max-+range.min)/(e.shiftKey?1000:100);if(['ArrowUp','ArrowRight'].includes(e.key))v+=step;else if(['ArrowDown','ArrowLeft'].includes(e.key))v-=step;else if(e.key==='Home')v=+range.min;else if(e.key==='End')v=+range.max;else return;e.preventDefault();paintTurn(Math.max(+range.min,Math.min(+range.max,v)));};
   output.tabIndex=p.editable?0:-1;output.setAttribute('role','button');output.setAttribute('aria-label','Enter '+p.name);output.title='Enter an exact value';
   const enter=()=>{if(range.disabled)return;const value=prompt(p.name+' ('+p.minimum+'–'+p.maximum+(p.units?' '+p.units:'')+')',String(p.real));if(value===null)return;const n=Number(value);if(!value.trim()||!Number.isFinite(n)||n<p.minimum||n>p.maximum){toast('Enter a value from '+p.minimum+' to '+p.maximum+'.');return;}range.value=n;scheduleParameter(p,n,output,knob);};output.onclick=enter;output.onkeydown=e=>{if(['Enter',' '].includes(e.key)){e.preventDefault();enter();}};
  }
  control.setAttribute('aria-label',p.name);const tools=document.createElement('div');tools.className='parameter-tools';const scene=document.createElement('button');scene.textContent='Scene';scene.title='Use a different value in each scene';scene.classList.toggle('active',!!p.sceneMode);scene.setAttribute('aria-pressed',String(!!p.sceneMode));scene.setAttribute('aria-label','Scene assignment for '+p.name);scene.disabled=!p.editable||state.writesBlocked||waitingForTone()||!!p.expression&&!p.sceneMode;
  scene.onclick=()=>{scene.disabled=true;command({action:'sceneMode',row:b.row,col:b.col,index:p.index,enabled:!p.sceneMode}).catch(()=>{}).finally(()=>renderParameters());};
  const exp=document.createElement('button');exp.title='Assign an expression pedal and its sweep range';exp.textContent=p.expression?'EXP '+p.expression:'EXP';exp.classList.toggle('active',!!p.expression);exp.setAttribute('aria-label','Expression assignment for '+p.name);exp.disabled=!p.editable||state.writesBlocked||waitingForTone()||!!p.sceneMode&&!p.expression;exp.onclick=()=>expressionEditor(b,p);tools.append(scene,exp);wrap.append(label,knob,output,control,tools);return wrap;
 }));}
function parameterLabel(p,value){return p.options?.length?(p.options[Math.round(value)]??'—'):Number(value).toFixed(2)+(p.units?' '+p.units:'');}
function expressionEditor(block,p){
 const box=document.createElement('div');box.className='assignment-editor';const pedal=document.createElement('select');pedal.setAttribute('aria-label','Expression pedal');['None','EXP 1','EXP 2'].forEach((name,i)=>pedal.add(new Option(name,i)));pedal.value=p.expression||0;
 const range=(name,value)=>{const label=document.createElement('label');label.textContent=name;const input=document.createElement('input');input.type='number';input.min=0;input.max=100;input.step=.1;input.value=value;input.setAttribute('aria-label',name);label.append(input);box.append(label);return input;};box.append(pedal);const minimum=range('Minimum %',(p.expressionMinimum||0)*100),maximum=range('Maximum %',(p.expression?p.expressionMaximum:1)*100);
 const hint=document.createElement('p');hint.textContent='Set minimum above maximum to reverse the sweep. Unassign Scenes before assigning expression; remove expression before assigning Scenes.';const apply=document.createElement('button');apply.textContent='Apply assignment';apply.onclick=async()=>{if(!minimum.reportValidity()||!maximum.reportValidity())return;try{apply.disabled=true;await command({action:'expression',row:block.row,col:block.col,index:p.index,pedal:+pedal.value,minimum:+minimum.value/100,maximum:+maximum.value/100});$('text-dialog').close();}catch{}finally{apply.disabled=false;}};box.append(hint,apply);text(p.name+' · Expression',box);
}
function sceneEditor(){
 const box=document.createElement('div');box.className='assignment-editor';const select=document.createElement('select');select.setAttribute('aria-label','Edit scene');for(const [i,l]of [...letters].entries())select.add(new Option(l+' · '+(state.sceneNames?.[i]||'Scene '+l),i));select.value=state.scene;
 const name=document.createElement('input');name.maxLength=32;name.setAttribute('aria-label','Scene name');const color=document.createElement('input');color.type='color';color.setAttribute('aria-label','Scene color');const load=()=>{name.value=state.sceneNames?.[+select.value]||'Scene '+letters[+select.value];color.value=state.sceneColors?.[+select.value]||'#7890b0';};select.onchange=load;load();
 const button=(label,fn)=>{const b=document.createElement('button');b.textContent=label;b.onclick=async()=>{b.disabled=true;try{await fn();}catch{}finally{b.disabled=false;}};return b;};box.append(select,name,color,button('Save scene name',()=>command({action:'sceneLabel',scene:+select.value,name:name.value})),button('Save scene color',()=>command({action:'sceneColor',scene:+select.value,color:color.value})));
 const destination=document.createElement('select');destination.setAttribute('aria-label','Destination scene');for(const [i,l]of [...letters].entries())destination.add(new Option(l,i));destination.value=(state.scene+1)%8;box.append(document.createTextNode('Copy or swap with'),destination,button('Copy scene',()=>command({action:'sceneCopy',from:+select.value,to:+destination.value})),button('Swap scenes',()=>command({action:'sceneSwap',from:+select.value,to:+destination.value})));text('Scene configuration',box);
}

function renderDirectory(){const dirs=state.directory||[];const dh=JSON.stringify([dirs,folder,$('search-presets').value,state.transport,state.folder,state.position]);if(dh===directoryHash)return;if(!folder&&dirs.length)folder=dirs.find(f=>f.key===state.folder)?.key||dirs[0].key;$('folders').replaceChildren(...dirs.map(f=>{const b=document.createElement('button');b.textContent=f.name;b.classList.toggle('active',f.key===folder);b.onclick=()=>{folder=f.key;renderDirectory();};return b;}));const f=dirs.find(f=>f.key===folder);$('folder-title').textContent=f?.name||'Preset directory';const query=$('search-presets').value.toLowerCase();const hash=JSON.stringify([dirs,folder,query,state.transport,state.folder,state.position]);if(hash===directoryHash)return;directoryHash=JSON.stringify([dirs,folder,$('search-presets').value,state.transport,state.folder,state.position]);const scroll=$('presets').scrollTop;$('presets').replaceChildren(...(f?.entries||[]).filter(p=>p.name.toLowerCase().includes(query)).map(p=>{const b=document.createElement('button'),slot=document.createElement('span');slot.textContent=(Math.floor(p.index/8)+1)+letters[p.index%8];b.append(slot,document.createTextNode(p.name));b.classList.toggle('active',p.index===state.position&&f.key===state.folder);b.onclick=()=>recall(f.key,p.index,true);return b;}));$('presets').scrollTop=scroll;}
function recall(folder,position,returnToGrid=false){const discard=!state.dirty||confirm('Discard the current unsaved edits and open this preset?');if(discard)return command({action:'recall',folder,position,discard:true}).then(result=>{if(returnToGrid){if(result.folder!==folder||result.position!==position){toast('Preset load was not confirmed. Refresh before trying again.');return result;}$('grid-tab').click();}return result;}).catch(()=>{});}
function openGig(){renderGig();if(!$('gig-dialog').open)$('gig-dialog').showModal();}function showPerformance(mode){
 gigMode=mode==='stomps'?'stomps':mode==='scenes'?'scenes':state.mode===2?'stomps':state.mode===0?'presets':'scenes';
 const jobs=[];if(mode==='stomps'||mode==='scenes')jobs.push(command({action:'mode',mode:mode==='stomps'?2:1}));
 jobs.push(command({action:'gigView',shown:true}));openGig();return Promise.all(jobs).catch(()=>{});
}function renderGig(){
 $('gig-pads').dataset.mode=gigMode;
 for(const key of ['presets','scenes','stomps'])$('gig-'+key).classList.toggle('active',gigMode===key);
 $('gig-pads').replaceChildren(...[...letters].map((letter,i)=>{
  const b=document.createElement('button');b.className='gig-pad';b.dataset.kind=gigMode;
  let color=state.sceneColors?.[i]||'#879aab',title='',slot=letter,active=false,assigned=true,status='Ready';
  if(gigMode==='presets'){
   const bank=Math.floor((state.position||0)/8)*8,p=(state.directory||[]).find(f=>f.key===state.folder)?.entries.find(p=>p.index===bank+i);
   slot=(Math.floor(bank/8)+1)+letter;title=p?.name||'Empty preset';assigned=!!p;active=!!p&&p.index===state.position;color=presetColors[i];status=active?'Loaded':'Preset';
   b.onclick=()=>{if(p)recall(state.folder,p.index);};
  }else if(gigMode==='scenes'){
   title=state.sceneNames?.[i]||'Scene '+letter;active=state.scene===i;status=active?'Active':'Scene';
   b.onclick=()=>command({action:'scene',scene:i});
  }else{
   const assignments=(state.stomps||[]).filter(s=>s.footswitch===i),blocks=assignments.map(a=>state.rows.flatMap(r=>r.cells).find(c=>c.row===a.row&&c.col===a.column)).filter(Boolean);
   assigned=blocks.length>0;active=blocks.some(c=>!c.bypassed);const mixed=active&&blocks.some(c=>c.bypassed);
   title=blocks.map(c=>c.name).join(' + ')||'Unassigned';color=blocks[0]?(colors[blocks[0].category]||'#9baebd'):'#6f747b';status=!assigned?'Unassigned':mixed?'Mixed':active?'On':'Bypassed';
   title=(blocks.length===1?state.singleStompNames?.[i]:state.stompNames?.[i])||title;b.classList.toggle('mixed',mixed);b.onclick=()=>{for(const block of blocks)command({action:'bypass',row:block.row,col:block.col,bypassed:active});};if(state.stompMomentary?.[i]){status='Hold · '+status;momentaryStomp(b,blocks);}
  }
  b.style.setProperty('--pad-color',color);
  const rgb=/^#([0-9a-f]{6})$/i.exec(color),components=rgb?[0,2,4].map(offset=>parseInt(rgb[1].slice(offset,offset+2),16)/255).map(c=>c<=.04045?c/12.92:((c+.055)/1.055)**2.4):[0,0,0],bright=components.reduce((sum,c,i)=>sum+c*[.2126,.7152,.0722][i],0)>.35;
  b.style.setProperty('--active-ink',bright?'#0b1724':'#fff');b.style.setProperty('--active-shadow',bright?'0 1px 1px #fff3':'0 2px 5px #071018cc');b.classList.toggle('active',active);b.disabled=!assigned||!state.connected;b.setAttribute('aria-pressed',String(active));b.setAttribute('aria-label',(gigMode==='stomps'?'Footswitch ':gigMode==='scenes'?'Scene ':'Preset ')+slot+': '+title+' · '+status);
  const top=document.createElement('span');top.className='pad-top';const address=document.createElement('span');address.className='pad-address';
  if(gigMode==='presets'){const bank=document.createElement('span');bank.className='pad-bank';bank.textContent=slot.slice(0,-1);const suffix=document.createElement('span');suffix.className='pad-letter';suffix.textContent=letter;address.append(bank,suffix);}else address.textContent=slot;
  const led=document.createElement('span');led.className='pad-indicator';led.textContent=status;top.append(address,led);
  const name=document.createElement('span');name.className='pad-name';name.textContent=title;
  b.append(top,name);
  if(gigMode==='stomps'){
   const hardware=document.createElement('span');hardware.className='stomp-hardware';hardware.setAttribute('aria-hidden','true');hardware.innerHTML='<span class="stomp-ring"><span class="stomp-nut"><span class="stomp-cap"></span></span></span>';b.append(hardware);
  }else{const detail=document.createElement('span');detail.className='pad-detail';detail.textContent=gigMode==='presets'?'PRESET MEMORY':'SCENE '+letter;b.append(detail);}
  return b;
 }));
}
let routingSession=null,laneJobs=new Map(),branchGesture=null,splitPlacement=null;
// Native indices place the fork before its cell and the return after its cell.
// Both legs wrap around the whole parallel row, including equal split/mix indices.
function renderBranches(){
 if(branchGesture)return;
 const grid=$('signal-grid'),rect=grid.getBoundingClientRect();grid.querySelector('.routing-overlay')?.remove();grid.querySelector('.branch-interactions')?.remove();if(!rect.width||!rect.height||grid.hidden)return;
 const branchRows=state.rows.map(r=>splitPlacement?.row===r.row&&splitPlacement.col!==null?{...r,branch:{split:splitPlacement.col,mix:splitPlacement.col}}:r);
 const ns='http://www.w3.org/2000/svg',svg=document.createElementNS(ns,'svg');svg.classList.add('routing-overlay');svg.setAttribute('viewBox',`0 0 ${rect.width} ${rect.height}`);svg.setAttribute('aria-hidden','true');
 const touch=document.createElementNS(ns,'svg');touch.classList.add('branch-interactions');if(splitPlacement)touch.classList.add('placement-preview');touch.setAttribute('viewBox',`0 0 ${rect.width} ${rect.height}`);
 const bounds=e=>{const b=e.getBoundingClientRect();return{x:b.left-rect.left,y:b.top-rect.top,w:b.width,h:b.height,cx:b.left-rect.left+b.width/2,cy:b.top-rect.top+b.height/2};};
 const rows=[...grid.querySelectorAll('.grid-row')].map(e=>({input:bounds(e.querySelector('.route')),output:bounds(e.querySelectorAll('.route')[1]),cells:[...e.querySelectorAll('.cell')].map(bounds)}));
 const path=(d,kind)=>{const p=document.createElementNS(ns,'path');p.setAttribute('d',d);p.setAttribute('class',kind);svg.append(p);return p;};
 for(let row=0;row<rows.length;row++){
  const r=rows[row],info=branchRows.find(r=>r.row===row),parent=row%2?branchRows.find(r=>r.row===row-1):null;
  if(info?.cells?.length||info?.input||info?.output||parent?.branch?.split>=0)path(`M${r.input.x+r.input.w} ${r.cells[0].cy} H${r.output.x}`,'signal-line');
 }
 for(const info of branchRows){if(info.row%2||!(info.branch?.split>=0))continue;const a=rows[info.row],b=rows[info.row+1];if(!a||!b)continue;
  const before=i=>i===0?(a.input.x+a.input.w+a.cells[0].cx)/2:(a.cells[i-1].cx+a.cells[i].cx)/2;
  const after=i=>i===7?(a.cells[7].cx+a.output.x)/2:(a.cells[i].cx+a.cells[i+1].cx)/2;
  const split=Math.max(0,Math.min(7,info.branch.split)),mix=info.branch.mix,x=before(split),y=a.cells[0].cy,y2=b.cells[0].cy,left=b.input.x+b.input.w,right=b.output.x;
  // Route through free space between rows; keep the split and return legs distinct.
  const bend=y+(y2-y)*.30,back=y+(y2-y)*.62,radius=Math.min(9,(y2-y)*.08,(x-left)/3);
  const fork=path(`M${x} ${y} V${bend-radius} Q${x} ${bend} ${x-radius} ${bend} H${left+radius} Q${left} ${bend} ${left} ${bend+radius} V${y2}`,'branch-path split-wire');
  branchTouch(touch,fork,info,'split',Array.from({length:8},(_,i)=>before(i)),y,{left,right,y,y2,bend,back},ns);
  if(mix>=0){const join=after(Math.min(7,mix)),r=Math.min(9,(y2-y)*.08,(right-join)/3);const merge=path(`M${right} ${y2} V${back+r} Q${right} ${back} ${right-r} ${back} H${join+r} Q${join} ${back} ${join} ${back-r} V${y}`,'branch-path merge-wire');branchTouch(touch,merge,info,'mix',Array.from({length:8},(_,i)=>after(i)),y,{left,right,y,y2,bend,back},ns);}
 }
 grid.append(svg,touch);
}
// Drag a split from its row onto a block: preview first, one guarded write on drop.
function splitSource(button,row,info){
 let start=null,active=false,target=null,ghost=null,suppressUntil=0;
 button.title=info.branch?.split>=0?'Split and mixer settings':'Drag onto a block to add a split before it and a merge after it';
 button.setAttribute('aria-description',button.title);
 const available=()=>state.connected&&!state.writesBlocked&&!waitingForTone()&&!branchGesture&&!splitPlacement&&!presentation.pending.some(p=>p.data.action==='split'&&p.data.row===row);
 const clearTarget=()=>{target?.classList.remove('split-drop');target=null;};
 const move=e=>{
  if(!active)return;ghost.style.left=e.clientX+'px';ghost.style.top=e.clientY+'px';
  const next=[...$('signal-grid').querySelectorAll(`.cell[data-row="${row}"]`)].find(cell=>{const r=cell.getBoundingClientRect();return e.clientX>=r.left&&e.clientX<=r.right&&e.clientY>=r.top&&e.clientY<=r.bottom;});clearTarget();
  if(next){target=next;target.classList.add('split-drop');}
  splitPlacement={row,col:target?+target.dataset.col:null};ghost.textContent=target?'Split around block '+(+target.dataset.col+1):'Drop on a block in this row';renderBranches();
 };
 button.onpointerdown=e=>{
  if(!e.isPrimary||e.button!==0||!available())return;
  e.preventDefault();start={id:e.pointerId,x:e.clientX,y:e.clientY,context:{folder:state.folder,position:state.position,scene:state.scene,connection:state._connectionID,branch:structuredClone(info.branch)}};gestures++;button.setPointerCapture(e.pointerId);
 };
 button.onpointermove=e=>{
  if(!start||e.pointerId!==start.id)return;e.preventDefault();
  if(!active&&Math.hypot(e.clientX-start.x,e.clientY-start.y)>7){
   const lower=state.rows.find(r=>r.row===row+1);
   if(info.branch?.split>=0||lower?.cells?.length||lower?.input){return;}
   active=true;ghost=document.createElement('div');ghost.className='split-placement-ghost';document.body.append(ghost);button.classList.add('placing-split');
  }move(e);
 };
 const finish=e=>{
  if(!start||e.pointerId!==start.id)return;e.preventDefault();const origin=start,wasActive=active,col=target?+target.dataset.col:null,moved=Math.hypot((e.clientX??origin.x)-origin.x,(e.clientY??origin.y)-origin.y)>7;
  start=null;active=false;splitPlacement=null;ghost?.remove();ghost=null;clearTarget();button.classList.remove('placing-split');gestures=Math.max(0,gestures-1);suppressUntil=performance.now()+750;
  try{if(button.hasPointerCapture(origin.id))button.releasePointerCapture(origin.id);}catch{}
  if(e.type==='pointerup'&&wasActive&&col!==null){command({action:'split',row,split:col,mix:col,branchContext:origin.context}).catch(()=>{});}
  else{renderGrid();if(e.type==='pointerup'&&!moved)routing(row,'splitter');else if(e.type==='pointerup'&&moved&&!wasActive)toast(info.branch?.split>=0?'Drag the existing split or merge handle to move it.':'The lower row is in use. Use an empty parallel row to add a split.');}
 };
 button.onpointerup=finish;button.onpointercancel=finish;button.onlostpointercapture=e=>{if(start)finish({pointerId:e.pointerId,type:'pointercancel',preventDefault(){}});};
 button.onclick=e=>{e.preventDefault();if(performance.now()>=suppressUntil&&e.detail===0)routing(row,'splitter');};button.oncontextmenu=e=>e.preventDefault();
}
// Wide transparent stroke catches a finger anywhere on either leg. Only the
// released, snapped intention reaches the existing guarded native split action.
function branchTouch(svg,wire,info,kind,positions,y,g,ns){
 const original=structuredClone(info.branch),value=original[kind],min=kind==='mix'?original.split:0,max=kind==='split'&&original.mix>=0?original.mix:7;
 const context={folder:state.folder,position:state.position,scene:state.scene,connection:state._connectionID,branch:original};
 const group=document.createElementNS(ns,'g'),hit=document.createElementNS(ns,'path'),handle=document.createElementNS(ns,'rect'),mark=document.createElementNS(ns,'path'),grab=document.createElementNS(ns,'rect');group.dataset.row=info.row;group.dataset.kind=kind;
 hit.classList.add('branch-hit');hit.setAttribute('d',wire.getAttribute('d'));hit.setAttribute('tabindex','0');hit.setAttribute('role','slider');hit.setAttribute('aria-label',`Row ${info.row+1} ${kind==='split'?'split':'merge'} position`);hit.setAttribute('aria-valuemin',min+1);hit.setAttribute('aria-valuemax',max+1);hit.setAttribute('aria-valuenow',value+1);hit.setAttribute('aria-valuetext',`${kind==='split'?'Before':'After'} block ${value+1}`);
 const title=document.createElementNS(ns,'title');title.textContent='Drag to move '+(kind==='split'?'split':'merge')+' point';hit.append(title);
 handle.classList.add('branch-handle');handle.setAttribute('x',positions[value]-15);handle.setAttribute('y',y-15);handle.setAttribute('width',30);handle.setAttribute('height',30);handle.setAttribute('rx',6);
 mark.classList.add('branch-mark');mark.setAttribute('d',kind==='split'?'M-7 0H-2M-2 0V-6H6M-2 0V6H6':'M7 0H2M2 0V-6H-6M2 0V6H-6');mark.setAttribute('transform',`translate(${positions[value]} ${y})`);
 grab.classList.add('branch-grab');grab.setAttribute('x',positions[value]-22);grab.setAttribute('y',y-22);grab.setAttribute('width',44);grab.setAttribute('height',44);grab.setAttribute('aria-hidden','true');group.append(hit,handle,mark,grab);svg.append(group);
 const blocked=()=>!state.connected||state.writesBlocked||waitingForTone()||presentation.pending.some(p=>p.data.action==='split'&&p.data.row===info.row);
 hit.setAttribute('aria-disabled',blocked()?'true':'false');if(blocked())hit.setAttribute('tabindex','-1');
 let start=null,target=value,holdTimer;
 const draw=x=>{const {left,right,y,y2,bend,back}=g,r=Math.max(0,Math.min(9,(y2-y)*.08,(kind==='split'?x-left:right-x)/3));const d=kind==='split'?`M${x} ${y} V${bend-r} Q${x} ${bend} ${x-r} ${bend} H${left+r} Q${left} ${bend} ${left} ${bend+r} V${y2}`:`M${right} ${y2} V${back+r} Q${right} ${back} ${right-r} ${back} H${x+r} Q${x} ${back} ${x} ${back-r} V${y}`;wire.setAttribute('d',d);hit.setAttribute('d',d);handle.setAttribute('x',x-15);mark.setAttribute('transform',`translate(${x} ${y})`);grab.setAttribute('x',x-22);};
 const submit=next=>{if(next===value){renderGrid();return;}command({action:'split',row:info.row,split:kind==='split'?next:original.split,mix:kind==='mix'?next:original.mix,branchContext:context}).catch(()=>{});};
 hit.onpointerdown=e=>{if(branchGesture||blocked()||!e.isPrimary||e.button!==0)return;e.preventDefault();e.stopPropagation();start={id:e.pointerId,x:e.clientX,y:e.clientY,moved:false,offset:e.clientX-svg.getBoundingClientRect().left-positions[value]};target=value;branchGesture={row:info.row,kind};gestures++;group.classList.add('dragging');hit.setPointerCapture(e.pointerId);holdTimer=setTimeout(()=>{if(!start||start.moved)return;const point=start;finish({pointerId:point.id,type:'pointercancel',preventDefault(){}});openSplitMenu(info.row,context,point.x,point.y);},450);};
 hit.onpointermove=e=>{if(!start||e.pointerId!==start.id)return;e.preventDefault();if(Math.hypot(e.clientX-start.x,e.clientY-start.y)>7){start.moved=true;clearTimeout(holdTimer);}const x=Math.max(positions[min],Math.min(positions[max],e.clientX-svg.getBoundingClientRect().left-start.offset));target=min;for(let i=min+1;i<=max;i++)if(Math.abs(positions[i]-x)<Math.abs(positions[target]-x))target=i;draw(x);hit.setAttribute('aria-valuenow',target+1);};
 const finish=e=>{if(!start||e.pointerId!==start.id)return;e.preventDefault();clearTimeout(holdTimer);const id=start.id;start=null;branchGesture=null;gestures=Math.max(0,gestures-1);try{if(hit.hasPointerCapture(id))hit.releasePointerCapture(id);}catch{}if(e.type==='pointerup')submit(target);else renderGrid();};
 hit.onpointerup=finish;hit.onpointercancel=finish;hit.onlostpointercapture=e=>{if(start)finish({pointerId:e.pointerId,type:'pointercancel',preventDefault(){}});};const menu=e=>{e.preventDefault();if(blocked()||start?.moved)return;if(start)finish({pointerId:start.id,type:'pointercancel',preventDefault(){}});openSplitMenu(info.row,context,e.clientX,e.clientY);};hit.oncontextmenu=menu;hit.onclick=e=>{e.preventDefault();e.stopPropagation();};
 grab.onpointerdown=e=>hit.onpointerdown(e);grab.oncontextmenu=menu;grab.onclick=e=>{e.preventDefault();e.stopPropagation();};
 hit.onkeydown=e=>{if(blocked()||branchGesture)return;if(['Enter',' ','ContextMenu'].includes(e.key)||(e.shiftKey&&e.key==='F10')){e.preventDefault();const r=grab.getBoundingClientRect();openSplitMenu(info.row,context,r.x+r.width/2,r.y+r.height/2);return;}const delta=e.key==='ArrowLeft'?-1:e.key==='ArrowRight'?1:0;if(delta){e.preventDefault();submit(Math.max(min,Math.min(max,value+delta)));}};
}
function openSplitMenu(row,context,x,y){
 closeBlockMenu();const valid=()=>{const s=presentation.confirmed,r=s.rows.find(r=>r.row===row);return s.connected&&!s.writesBlocked&&s._connectionID===context.connection&&s.folder===context.folder&&s.position===context.position&&s.scene===context.scene&&r?.branch?.split>=0&&JSON.stringify(r.branch)===JSON.stringify(context.branch);};
 if(!valid()||waitingForTone())return;
 const shield=document.createElement('div');shield.className='block-menu-shield';const menu=document.createElement('div');menu.className='block-context-menu';menu.setAttribute('role','menu');menu.setAttribute('aria-label','Split actions');const title=document.createElement('strong');title.textContent='Split path';const hint=document.createElement('p');hint.className='split-menu-hint';hint.textContent='Keeps all blocks and settings.';const remove=document.createElement('button');remove.setAttribute('role','menuitem');remove.textContent='Delete split';remove.onclick=()=>{closeBlockMenu();if(!valid()){toast('The split changed. Open its menu again.');return;}command({action:'split',row,split:-1,mix:-1,branchContext:context}).catch(()=>{});};menu.append(title,hint,remove);shield.append(menu);document.body.append(shield);blockMenu=shield;
 const r=menu.getBoundingClientRect();menu.style.left=Math.max(10,Math.min(x,innerWidth-r.width-10))+'px';menu.style.top=Math.max(10,Math.min(y,innerHeight-r.height-10))+'px';shield.onpointerdown=e=>{if(e.target===shield)dismissBlockMenu(e);};remove.focus({preventScroll:true});
}
let branchFrame=0;new ResizeObserver(()=>{cancelAnimationFrame(branchFrame);branchFrame=requestAnimationFrame(renderBranches);}).observe($('signal-grid'));
function scheduleLane(row,kind,p,value){const key=`${row}:${kind}:${p.index}`;let job=laneJobs.get(key);if(!job){job={value:null};laneJobs.set(key,job);}job.value=value;if(job.busy)return;job.busy=true;
 (async()=>{while(job.value!==null){const v=job.value;job.value=null;try{await command({action:'laneParameter',row,control:kind,index:p.index,value:v});}catch{job.value=null;}}laneJobs.delete(key);if(routingSession&&!gestures)renderRouting();})();
}
function routing(row,kind='gate'){routingSession={row,kind,folder:state.folder,position:state.position};renderRouting();$('text-dialog').addEventListener('close',()=>routingSession=null,{once:true});}
function renderRouting(){
 if(!routingSession)return;if(routingSession.folder!==state.folder||routingSession.position!==state.position){$('text-dialog').close();routingSession=null;return;}const {row,kind}=routingSession,info=state.rows.find(r=>r.row===row);if(!info)return;const box=document.createElement('div');box.className='routing-editor';
 const tabs=document.createElement('div');tabs.className='tabs';for(const [key,label]of [['gate','INPUT / GATE'],['output','OUTPUT'],...(row%2===0?[['splitter','SPLITTER'],['mixer','MIXER']]:[])]){const b=document.createElement('button');b.textContent=label;b.classList.toggle('active',key===kind);b.onclick=()=>{routingSession.kind=key;renderRouting();};tabs.append(b);}box.append(tabs);
 if(kind==='gate'||kind==='output'){const key=kind==='gate'?'input':'output',label=document.createElement('label'),select=document.createElement('select');label.textContent=kind==='gate'?'Input source':'Output destination';select.setAttribute('aria-label',label.textContent);for(const [i,name]of (key==='input'?inputs:outputs).entries())select.add(new Option(name.replace('\n',' '),i));select.value=info[key];select.disabled=!!state.writesBlocked||waitingForTone();select.onchange=()=>command({action:'routing',row,[key]:+select.value}).catch(()=>{});label.append(select);box.append(label);}
 if(kind==='splitter'){
  const field=document.createElement('div');field.className='io-row';const split=document.createElement('select'),mix=document.createElement('select');split.setAttribute('aria-label','Split position');mix.setAttribute('aria-label','Merge position');split.add(new Option('No parallel branch',-1));mix.add(new Option('Separate output',-1));for(let i=0;i<8;i++){split.add(new Option('Split before '+(i+1),i));mix.add(new Option('Merge after '+(i+1),i));}split.value=info.branch?.split??-1;mix.value=info.branch?.mix??-1;const apply=document.createElement('button');apply.textContent='Apply branch';apply.disabled=!!state.writesBlocked||waitingForTone();apply.onclick=()=>command({action:'split',row,split:+split.value,mix:+split.value<0?-1:+mix.value}).catch(()=>{});field.append(split,mix,apply);box.append(field);
 }
 const controls=document.createElement('div');controls.className='lane-controls';for(const p of info.controls?.[kind]?.parameters||[]){const wrap=document.createElement('label');wrap.textContent=p.name;const value=document.createElement('output');value.textContent=p.display;let input;
  if(p.options?.length){input=document.createElement('select');for(const [i,name]of p.options.entries())input.add(new Option(name,i));input.value=Math.round(p.real);input.onchange=()=>{value.textContent=p.options[+input.value];scheduleLane(row,kind,p,+input.value);};}
  else{input=document.createElement('input');input.type='range';input.min=p.minimum;input.max=p.maximum;input.step='any';input.value=p.real;input.oninput=()=>{value.textContent=Number(input.value).toFixed(2)+(p.units?' '+p.units:'');scheduleLane(row,kind,p,+input.value);};value.title='Tap to enter a value';value.setAttribute('role','button');value.setAttribute('aria-label','Enter row '+p.name);value.tabIndex=0;value.onclick=()=>{const answer=prompt(p.name,p.real);if(answer===null||!answer.trim())return;const v=Number(answer);if(!Number.isFinite(v)||v<p.minimum||v>p.maximum){toast('Enter a value from '+p.minimum+' to '+p.maximum);return;}scheduleLane(row,kind,p,v);};}
  input.onpointerdown=()=>gestures++;const end=()=>{gestures=Math.max(0,gestures-1);};input.onpointerup=end;input.onpointercancel=end;input.setAttribute('aria-label',p.name);input.title=p.readOnlyReason||'';input.disabled=!p.editable||!!state.writesBlocked||waitingForTone();wrap.append(value,input);controls.append(wrap);
 }box.append(controls);text('Row '+(row+1)+' · '+({gate:'Input / Gate',output:'Output',splitter:'Splitter',mixer:'Mixer'}[kind]),box);
}

function about(){text('About QCPad','Independent, unofficial Quad Cortex controller. Not affiliated with or endorsed by Neural DSP. Desktop layout inspired by Cortex Control. USB protocol work builds on Stokes’ MIT-licensed pyquadcortex project; thank you for documenting it. Choose PedalBridge over Bluetooth or experimental direct USB. Direct full editing needs an M-series iPad and the enabled USB driver; hardware qualification is still pending for that route. PedalBridge supports Mac and Raspberry Pi helpers. No Neural DSP account, cloud downloads, capture creation, firmware update or plugin licensing is provided. Existing Neural DSP software and trademarks belong to their owners.');}
$('about').onclick=about;$('help').onclick=about;$('all-categories').onclick=()=>{category=null;$('search-models').value='';renderBrowser();};$('search-models').oninput=()=>{if(!category){category='SEARCH';}renderBrowser();};$('search-presets').oninput=renderDirectory;$('browser').addEventListener('scroll',()=>{if(category==='NEURAL CAPTURE'&&$('browser').scrollTop+$('browser').clientHeight>=$('browser').scrollHeight-240)loadCaptureBrowserPage();});
for(const [id,view]of [['grid-tab','grid'],['directory-tab','directory']])$(id).onclick=()=>{$('editor').hidden=view!=='grid';$('directory').hidden=view!=='directory';$('grid-tab').classList.toggle('active',view==='grid');$('directory-tab').classList.toggle('active',view==='directory');};
$('refresh').onclick=()=>command({action:'refresh'});panelTap('close-parameters',()=>{tracePanel('close-control-activation');selection=null;renderGrid();renderParameters();});$('param-prev').onclick=()=>{paramPage--;renderParameters();};$('param-next').onclick=()=>{paramPage++;renderParameters();};$('bypass').onclick=()=>{const b=selected();if(b)command({action:'bypass',row:b.row,col:b.col,bypassed:!b.bypassed});};$('remove').onclick=()=>{const b=selected();if(b&&confirm('Remove '+b.name+' from this preset?'))command({action:'remove',row:b.row,col:b.col});};$('assign').onclick=()=>{const b=selected();if(!b)return;const letter=prompt('Assign to footswitch A–H:','A')?.toUpperCase();if(letter&&letters.includes(letter))command({action:'assign',row:b.row,col:b.col,switch:letters.indexOf(letter)});};
for(const [id,delta]of [['previous',-1],['next',1]])$(id).onclick=()=>{if(state.transport==='midi'){toast('Use Directory to choose the exact preset in USB MIDI mode.');return;}const list=state.directory?.find(f=>f.key===state.folder)?.entries||[],ix=list.findIndex(p=>p.index===state.position),p=list[ix+delta];if(p)recall(state.folder,p.index);};
$('preset-name').onclick=()=>$('directory-tab').click();$('save').onclick=()=>{const dirs=(state.directory||[]).filter(f=>!f.factory&&f.key.includes('/media/'));if(!dirs.length){toast('No writable user setlist is available.');return;}$('save-folder').replaceChildren(...dirs.map(f=>new Option(f.name,f.key)));$('save-folder').value=dirs.some(f=>f.key===state.folder)?state.folder:dirs[0].key;$('save-name').value=state.name;$('overwrite').checked=false;$('save-slot').value='';$('save-dialog').showModal();chooseSaveSlot();};$('save-confirm').onclick=async()=>{const match=/^(\d{1,2})([A-H])$/i.exec($('save-slot').value.trim());if(!match||+match[1]<1||+match[1]>32){toast('Choose a slot from 1A to 32H.');return;}try{await command({action:'save',folder:$('save-folder').value,position:(+match[1]-1)*8+letters.indexOf(match[2].toUpperCase()),name:$('save-name').value,overwrite:$('overwrite').checked});$('save-dialog').close();toast('Preset saved and confirmed by Quad Cortex.');}catch{}};
$('gig-footer').onclick=()=>showPerformance('gig');$('stomp-mode').onclick=()=>showPerformance('stomps');$('scene-mode').onclick=()=>showPerformance('scenes');$('gig-dialog').addEventListener('close',()=>{if(remoteGigClose){remoteGigClose=false;return;}command({action:'gigView',shown:false}).catch(()=>{});});$('gig-presets').onclick=async()=>{gigMode='presets';renderGig();try{await command({action:'mode',mode:0});}catch{}};$('gig-scenes').onclick=()=>showPerformance('scenes');$('gig-stomps').onclick=()=>showPerformance('stomps');$('tap').onclick=()=>command({action:'tap'});$('tempo').onclick=()=>openMetronome().catch(e=>toast(e.message));$('set-tempo').onclick=async()=>{try{await command({action:'tempo',bpm:+$('tempo-value').value});$('tempo-dialog').close();}catch{}};
$('tuner').onclick=()=>command({action:'tuner',shown:true});function closeTuner(){return command({action:'tuner',shown:false});}$('tuner-off').onclick=closeTuner;$('tuner-dialog').addEventListener('cancel',e=>{e.preventDefault();closeTuner();});
$('io').onclick=()=>{const box=document.createElement('div');for(const r of state.rows){const b=document.createElement('button');b.textContent=`Row ${r.row+1}: ${routeName(r.input,true).replace('\n',' ')} → ${routeName(r.output,false).replace('\n',' ')}`;b.style.display='block';b.onclick=()=>{$('text-dialog').close();routing(r.row);};box.append(b);}const p=document.createElement('p');p.textContent='Grid input/output routing is editable here. Row gates, outputs, splitters and mixers are editable. Use Physical I/O for hardware ports, or Global EQ for the global output equalizer.';box.append(p);const physical=document.createElement('button');physical.textContent='PHYSICAL I/O';physical.onclick=openPhysicalIO;box.append(physical);const eq=document.createElement('button');eq.textContent='GLOBAL EQ';eq.onclick=openGlobalEQ;box.append(eq);text('I/O settings',box);};
async function connection(){if($('gig-dialog').open){remoteGigClose=true;$('gig-dialog').close();}try{const c=await api('configuration');if(c.platform==='macos'||c.platform==='android'){$('direct-setup').replaceChildren();const p=document.createElement('p');p.textContent=c.platform==='macos'?'Connect Quad Cortex directly to this Mac by USB. Close any other editors using the pedal before connecting.':'Connect Quad Cortex directly by USB and allow the Android USB permission. Direct Android editing is experimental until verified with your tablet and pedal. Close any other editor using the pedal.';$('direct-setup').append(p);}const usbOption=$('transport-mode').querySelector('[value=usb]');if(usbOption)usbOption.disabled=c.directAvailable===false;$('direct-setup').hidden=c.directAvailable===false;$('transport-mode').dataset.activeMode=c.mode||'bridge';$('transport-mode').value=c.preference||c.mode||'auto';showTransport();$('connection-detail').textContent=c.paired?(c.helper||'Saved PedalBridge')+' reconnects automatically.':'';}catch(e){$('connection-detail').textContent=e.message;}$('connect-dialog').showModal();connectionTab(false);if($('transport-mode').value==='bridge')findBridges();}
$('gig-preferences').onclick=connection;$('connection').onclick=connection;$('usb-editor-settings').onclick=connection;$('midi-settings').onclick=connection;
function showTransport(){const usb=$('transport-mode').value==='usb'||$('transport-mode').value==='auto'&&($('transport-mode').dataset.activeMode==='usb'||state.transport==='usb');$('bridge-setup').hidden=usb;$('direct-setup').hidden=!usb;}
$('transport-mode').onchange=async()=>{try{await api('transport',{mode:$('transport-mode').value});const current=await api('configuration');$('transport-mode').dataset.activeMode=current.mode||'bridge';$('transport-mode').value=current.preference||current.mode||'auto';showTransport();catalog=[];selection=null;lastViewHash='';await poll();}catch(e){$('connection-detail').textContent=e.message;}};
function connectionTab(helper){$('editor-setup').hidden=helper;$('pedalbridge-settings').hidden=!helper;$('connection-tab').classList.toggle('active',!helper);$('pedalbridge-tab').classList.toggle('active',helper);if(helper)refreshHelper();}
$('connection-tab').onclick=()=>connectionTab(false);$('pedalbridge-tab').onclick=()=>connectionTab(true);
async function helperRequest(body={}){return api('bridgeSettings',body);}
async function refreshHelper(){try{const s=await helperRequest();$('helper-status').textContent=(s.name||'PedalBridge')+' · '+(s.kind==='pi'?'Raspberry Pi':'Mac');$('pedal-status').replaceChildren(...[['Stadium',s.stadium],['Quad Cortex',s.quadCortex]].map(([name,p])=>{const line=document.createElement('p');line.textContent=name+' · '+(p?.connected?'Online · '+(p.upstream||'USB'):p?.message||'Offline');return line;}));$('pi-settings').hidden=s.kind!=='pi';$('dashboard-enabled').checked=!!s.network?.dashboard; $('pi-naming').hidden=!(s.kind==='pi'&&s.network?.canName);if(document.activeElement!==$('helper-name'))$('helper-name').value=s.name||'';$('pi-ssh-setup').hidden=!s.network?.sshSetupAvailable;$('pi-ssh-status').textContent=s.network?.sshConfigured?'Ethernet SSH: '+s.network.sshUser+'@'+(s.network.lanAddresses?.[0]||'the Pi’s LAN address'):s.network?.sshSetupAvailable?'SSH is enabled on Ethernet. Set your own login below.':''; $('helper-message').textContent='';}catch(e){$('helper-message').textContent=e.message;}}
$('helper-refresh').onclick=refreshHelper;$('helper-restart').onclick=async()=>{try{await helperRequest({action:'restart'});$('helper-message').textContent='Restarting PedalBridge; the editor will reconnect.';}catch(e){$('helper-message').textContent=e.message;}};
$('wifi-scan').onclick=async()=>{try{const s=await helperRequest({action:'scan'});const rows=s.network?.networks||[];$('wifi-network').replaceChildren(...rows.map(n=>new Option(n.ssid,n.ssid)));}catch(e){$('helper-message').textContent=e.message;}};
$('wifi-connect').onclick=async()=>{try{const password=$('wifi-password').value;$('wifi-password').value='';await helperRequest({action:'connect',ssid:$('wifi-network').value,password,country:$('wifi-country').value.trim().toUpperCase()});$('helper-message').textContent='Wi-Fi settings updated.';}catch(e){$('helper-message').textContent=e.message;}};
$('dashboard-enabled').onchange=async()=>{try{await helperRequest({action:'dashboard',enabled:$('dashboard-enabled').checked});}catch(e){$('helper-message').textContent=e.message;}};
async function poll(){if(reconnectRequired&&!automaticRecovery||polling||commandInFlight||presentation.pending.length||editing)return;polling=true;const version=acknowledgments,epoch=presentationEpoch;try{if(automaticRecovery)await releaseConnection;const s=await api('state');if(version!==acknowledgments||epoch!==presentationEpoch)return;accept(s);if(s.connected&&s.transport!=='midi'&&!catalog.length){catalog=await api('catalog');renderBrowser();}}catch(e){if(version===acknowledgments&&epoch===presentationEpoch)accept({connected:false,transport:'bridge',rows:[],message:e.message});}finally{polling=false;}}
setInterval(poll,250);beginConnectionSearch();poll();renderGrid();renderScenes();window.addEventListener('load',async()=>{try{await api('configuration');}catch{}});window.CortexUI={get panelEvents(){return panelEvents;},get state(){return state;},get selection(){return selection;},get confirmed(){return presentation.confirmed;},get pending(){return presentation.pending.length;},accept,icon};

async function findBridges(){const button=$('find-bridges'),box=$('found-bridges');button.disabled=true;box.textContent='Searching nearby Bluetooth helpers…';try{const rows=await api('bluetoothHelpers');box.replaceChildren();if(!rows.length)box.textContent='No nearby PedalBridge found. Check that the helper and Bluetooth are on.';for(const r of rows){const b=document.createElement('button');b.textContent=r.name;b.setAttribute('aria-label','Connect to '+r.name);b.onclick=async()=>{b.disabled=true;$('connection-detail').textContent='Connecting to '+r.name+'…';try{await api('chooseBluetooth',{id:r.id});catalog=[];selection=null;lastViewHash='';$('connect-dialog').close();await poll();const setup=await helperRequest();if(setup.setupRequired){await connection();connectionTab(true);}}catch(e){$('connection-detail').textContent=e.message;}finally{b.disabled=false;}};box.append(b);}}catch(e){box.textContent=e.message;}finally{button.disabled=false;}}
$('find-bridges').onclick=findBridges;
$('helper-name-save').onclick=async()=>{try{await helperRequest({action:'rename',name:$('helper-name').value});$('helper-message').textContent='Name saved. PedalBridge is reconnecting…';beginConnectionSearch();}catch(e){$('helper-message').textContent=e.message;}};
$('pi-ssh-save').onclick=async()=>{const password=$('pi-ssh-password').value;$('pi-ssh-password').value='';try{await helperRequest({action:'sshSetup',username:$('pi-ssh-user').value,sshPassword:password});await refreshHelper();$('helper-message').textContent='SSH login ready. Use the Ethernet address shown above.';}catch(e){$('helper-message').textContent=e.message;}};


$('connection-retry').onclick=async()=>{beginConnectionSearch();try{await api('reconnect');await poll();}catch(e){startup.settled=true;clearTimeout(startupTimer);$('usb-editor-message').textContent=e.message;renderConnectionSearch();}};

$('connect-dialog').addEventListener('close',()=>{if(state.connected&&state.gigView===true)openGig();});

$('gig-refresh').onclick=e=>{e.preventDefault();command({action:'refresh'}).catch(()=>{});};

$('undo').onclick=()=>command({action:'undo'}).catch(()=>{});$('redo').onclick=()=>command({action:'redo'}).catch(()=>{});$('edit-scenes').onclick=sceneEditor;
document.addEventListener('keydown',e=>{if(!(e.metaKey||e.ctrlKey)||e.key.toLowerCase()!=='z'||['INPUT','SELECT','TEXTAREA'].includes(e.target.tagName))return;e.preventDefault();const id=e.shiftKey?'redo':'undo';if(!$(id).disabled)$(id).click();});

let saveSlotRequest=0;
async function chooseSaveSlot(){const request=++saveSlotRequest,folder=$('save-folder').value;const current=folder===state.folder;$('overwrite').disabled=!current;if(!current)$('overwrite').checked=false;if($('overwrite').checked){$('save-slot').value=state.slot;$('save-confirm').disabled=false;return;}$('save-confirm').disabled=true;$('save-slot').value='';try{const slots=await command({action:'slots',folder});if(request!==saveSlotRequest||folder!==$('save-folder').value)return;const empty=slots.filter(s=>!s.name&&Number.isInteger(s.index)&&s.index>=0&&s.index<256).sort((a,b)=>Math.abs(a.index-state.position)-Math.abs(b.index-state.position)||a.index-b.index);if(!empty.length){toast('This setlist has no empty slots. Choose another setlist or explicitly save over the loaded preset.');return;}const n=empty[0].index;$('save-slot').value=(Math.floor(n/8)+1)+letters[n%8];$('save-confirm').disabled=false;}catch(e){toast(e.message);}}
$('save-folder').onchange=chooseSaveSlot;$('overwrite').onchange=chooseSaveSlot;

$('looper-open').onclick=()=>Promise.resolve(selected()?.id===27002?openTwoTrack():openLooper()).catch(e=>toast(e.message));$('tools').onclick=advancedTools;$('block-tools').onclick=advancedTools;$('library-tools').onclick=()=>openLibrarian();$('bypass-scenes').onclick=()=>{const b=selected();if(b)command({action:'blockScene',row:b.row,col:b.col,enabled:!b.bypassFollowsScenes}).catch(()=>{});};
