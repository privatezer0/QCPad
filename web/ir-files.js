'use strict';
let irFileToken=null;
async function importIRFile(){
 auxiliaryStop();const picked=await api('irFilePick');if(picked.cancelled)return;text('IMPORT IR','Checking WAV…');let token=null;
 try{
  const begin=await command({action:'irFileBegin',bytes:picked.bytes,sha256:picked.sha256});token=begin.token;irFileToken=token;
  for(let offset=0;offset<picked.data.length;offset+=12288)await command({action:'irFileChunk',token,offset,data:picked.data.slice(offset,offset+12288)});
  const preview=await command({action:'irFilePreview',token}),box=document.createElement('div');box.className='advanced-form';const info=document.createElement('p');info.textContent=`Mono · 48 kHz · ${preview.frames.toLocaleString()} source samples. The pedal uses 1,024 samples${preview.truncated?' (longer files are trimmed)':preview.padded?' (shorter files are padded with silence)':''}.`;box.append(info);
  const hint=document.createElement('p');hint.textContent='Adds a new library IR without changing the current preset. Existing names and processed audio are protected from replacement. The original WAV is retained on this helper for export.';box.append(hint);
  const name=document.createElement('input');name.maxLength=60;name.required=true;name.value=picked.filename.replace(/\.wav$/i,'').slice(0,60);name.setAttribute('aria-label','Imported IR name');const label=document.createElement('label');label.textContent='IR name';label.append(name);box.append(label);
  const go=advancedButton('Import IR',async()=>{if(!name.reportValidity())return;go.disabled=true;try{await command({action:'irFileImport',token,name:name.value});irFileToken=null;await openIRLibrary();toast('IR imported and library preservation confirmed.');}catch(e){go.disabled=false;throw e;}});box.append(go);text('IMPORT IR',box);
  $('text-dialog').addEventListener('close',()=>{if(irFileToken===token){irFileToken=null;command({action:'irFileCancel',token}).catch(()=>{});}},{once:true});
 }catch(e){if(token)await command({action:'irFileCancel',token}).catch(()=>{});irFileToken=null;throw e;}
}
async function exportIRFile(entry){
 text('EXPORT ORIGINAL WAV','Reading retained original…');const file=await api('command',{action:'irFileExport',key:entry.key,name:entry.name}),box=document.createElement('div');box.className='advanced-form';const hint=document.createElement('p');hint.textContent='Exports the exact original WAV imported through QCPad on this helper. This is not an extraction of the pedal’s processed audio.';box.append(hint);
 for(const [label,share]of [['Save WAV to Files',false],['Share WAV / AirDrop',true]])box.append(advancedButton(label,async()=>{const result=await api('irFileSave',{...file,share});if(!result.cancelled)toast('Original WAV exported.');}));text('EXPORT ORIGINAL WAV',box);
}
