'use strict';
let libraryBatchFlow=null;
async function renameLibraryPreset(p){
 const source=libraryFolder,box=document.createElement('div');box.className='advanced-form';const label=document.createElement('label');label.textContent='Preset name';const input=document.createElement('input');input.value=p.name;input.maxLength=60;input.required=true;input.setAttribute('aria-label','New preset name');label.append(input);box.append(label);const note=document.createElement('p');note.textContent='Changes the saved name in this slot. Preset settings, instrument and Favorites reference are retained.';box.append(note);
 const go=advancedButton('Save preset name',async()=>{if(!input.reportValidity())return;go.disabled=true;try{await command({action:'libraryRename',folder:source,index:p.index,name:p.name,newName:input.value});await openLibrarian(source);toast('Preset renamed and verified.');}catch(e){note.textContent=e.message;throw e;}});box.append(go);text('RENAME PRESET',box);
}
function batchField(box,title,control){const label=document.createElement('label');label.textContent=title;control.setAttribute('aria-label',title);label.append(control);box.append(label);return control;}
function batchInput(value=''){const input=document.createElement('input');input.value=value;input.maxLength=60;return input;}
function batchSelect(values){const select=document.createElement('select');for(const [value,label]of values)select.add(new Option(label,value));return select;}
async function openLibraryBatch(kind){
 auxiliaryStop();if(libraryBatchFlow?.closeHandler)$('text-dialog').removeEventListener('close',libraryBatchFlow.closeHandler);const items=[...librarySelection.values()].sort((a,b)=>a.index-b.index).map(p=>({index:p.index,name:p.name}));if(!items.length)return;
 const flow={cancelled:false,running:false,token:null,folder:libraryFolder};libraryBatchFlow=flow;const box=document.createElement('div');box.className='library-batch-form';const hint=document.createElement('p');hint.textContent=items.length+' presets selected. Review every change before applying. Actions run one at a time; completed actions remain if you stop or a step fails.';box.append(hint);
 let mode,base,start,order,find,replace,prefix,suffix,destination,slot;
 if(kind==='rename'){
  mode=batchField(box,'Rename method',batchSelect([['number','Numbered names'],['replace','Find & replace'],['affix','Prefix / suffix']]));base=batchField(box,'Base name',batchInput('Practice'));start=batchField(box,'Starting number',batchInput('1'));start.type='number';start.min='1';start.max='9999';order=batchField(box,'Number order',batchSelect([['up','Ascending'],['down','Descending']]));find=batchField(box,'Find text',batchInput());replace=batchField(box,'Replace with',batchInput());prefix=batchField(box,'Prefix',batchInput());suffix=batchField(box,'Suffix',batchInput());
  mode.onchange=()=>{for(const c of [base,start,order])c.parentElement.hidden=mode.value!=='number';for(const c of [find,replace])c.parentElement.hidden=mode.value!=='replace';for(const c of [prefix,suffix])c.parentElement.hidden=mode.value!=='affix';};mode.onchange();
 }
 if(kind==='copy'||kind==='move'){
  destination=batchField(box,'Bulk destination setlist',batchSelect((state.directory||[]).filter(f=>!f.factory&&f.key.startsWith('/media/p4/Presets/')).map(f=>[f.key,f.name])));if([...destination.options].some(o=>o.value===flow.folder))destination.value=flow.folder;
  slot=batchField(box,'Bulk starting slot',document.createElement('select'));let request=0;
  const read=async()=>{const id=++request;preview.disabled=true;try{const entries=await api('command',{action:'slots',folder:destination.value});if(id!==request||flow.cancelled)return;slot.replaceChildren();for(const e of entries)if(!e.name)slot.add(new Option(librarySlot(e.index),e.index));hint.textContent='Empty slots at or after the starting slot are used in order; occupied slots are skipped.';preview.disabled=slot.options.length<items.length;}catch(e){hint.textContent=e.message;}};destination.onchange=read;flow.readSlots=read;
 }
 const preview=advancedButton('Preview changes',async()=>{preview.disabled=true;try{
  let selected=items.map(p=>({...p}));if(kind==='rename'){
   if(mode.value==='number'){const first=+start.value;if(!Number.isInteger(first)||first<1||first>9999||order.value==='down'&&first<items.length)throw Error('Choose a positive starting number large enough for this sequence.');selected=selected.map((p,i)=>({...p,newName:base.value.trim()+' '+String(first+(order.value==='down'?-i:i)).padStart(2,'0')}));}
   if(mode.value==='replace'){if(!find.value)throw Error('Enter the text to find.');selected=selected.map(p=>({...p,newName:p.name.split(find.value).join(replace.value)}));}
   if(mode.value==='affix')selected=selected.map(p=>({...p,newName:prefix.value+p.name+suffix.value}));
  }
  const plan=await api('command',{action:'libraryBatchPreview',kind,folder:flow.folder,items:selected,...(destination?{destinationFolder:destination.value,start:+slot.value}:{})});flow.token=plan.token;if(flow.cancelled){await api('command',{action:'libraryBatchCancel',token:flow.token});return;}showLibraryBatchPlan(flow,plan);
 }catch(e){hint.textContent=e.message;preview.disabled=false;}});box.append(preview);text('BULK '+kind.toUpperCase(),box);
 flow.closeHandler=()=>{flow.cancelled=true;if(flow.token)api('command',{action:'libraryBatchCancel',token:flow.token}).catch(()=>{});};$('text-dialog').addEventListener('close',flow.closeHandler,{once:true});if(flow.readSlots){if(destination.options.length)await flow.readSlots();else{preview.disabled=true;hint.textContent='Create a user setlist first.';}}
}
function showLibraryBatchPlan(flow,initial){
 let plan=initial;const box=document.createElement('div');box.className='library-batch-plan';const title=document.createElement('p');title.textContent=plan.kind==='delete'?'Permanently deletes these saved presets. This cannot be undone.':'Only the listed presets and empty destinations will be changed.';const list=document.createElement('ol');list.className='batch-preview-list';const progress=document.createElement('progress');progress.max=plan.total;progress.value=plan.completed;progress.setAttribute('aria-label','Bulk progress');const status=document.createElement('p');status.setAttribute('role','status');box.append(title,list,progress,status);
 const render=()=>{list.replaceChildren();for(const p of plan.items){const li=document.createElement('li');li.dataset.status=p.status;li.textContent=librarySlot(p.index)+' '+p.name+(p.newName?' → '+p.newName:'')+(p.destination!==undefined?' · '+librarySlot(p.destination):'')+' · '+p.status;list.append(li);}progress.value=plan.completed;status.textContent=plan.message||plan.completed+' of '+plan.total+' confirmed.';};render();
 const stop=advancedButton('Stop batch',async()=>{flow.cancelled=true;stop.disabled=true;if(flow.token){try{plan=await api('command',{action:'libraryBatchCancel',token:flow.token});render();}catch(e){status.textContent=e.message;}}});stop.disabled=true;
 const done=advancedButton('Done',async()=>{flow.cancelled=true;$('text-dialog').removeEventListener('close',flow.closeHandler);librarySelection.clear();await poll();await openLibrarian(flow.folder);});done.hidden=true;
 const apply=advancedButton((plan.kind==='delete'?'Delete ':'Apply to ')+plan.total+' presets',async()=>{const discard=!plan.needsDiscard||confirm('Discard current unsaved edits and load the saved presets to make these copies?');if(!discard)return;apply.disabled=true;stop.disabled=false;flow.running=true;let failureText='';
  try{for(let step=plan.completed;step<plan.total;step++){
   if(flow.cancelled)break;status.textContent='Processing '+(step+1)+' of '+plan.total+'…';const result=await command({action:'libraryBatchStep',token:plan.token,step,discard:true});plan=result.batch;if(!flow.cancelled)render();await new Promise(resolve=>setTimeout(resolve,0));
  }}catch(e){if(!flow.cancelled){try{plan=await api('command',{action:'libraryBatchState',token:plan.token});render();}catch{}failureText=(plan.message||e.message)+' Review the pedal and use Refresh before starting another batch.';status.textContent=failureText;}}
  finally{flow.running=false;stop.disabled=true;done.hidden=false;if(!flow.cancelled){render();if(failureText)status.textContent=failureText;}if(flow.cancelled&&$('text-dialog').open){try{plan=await api('command',{action:'libraryBatchState',token:plan.token});render();}catch{}}}
 });box.append(apply,stop,done);text('REVIEW BULK '+plan.kind.toUpperCase(),box);
}
