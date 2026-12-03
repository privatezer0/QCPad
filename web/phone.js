/* Phone presentation shares the complete editor and its existing guarded commands. */
'use strict';
if(window.QCPadPhone){
 document.documentElement.classList.add('qcpad-phone');
 let moveOrigin=null;
 const activateCell=(cell,block)=>{
  if(moveOrigin){
   const origin=moveOrigin;moveOrigin=null;document.documentElement.classList.remove('phone-moving');
   const row=+cell.dataset.row,col=+cell.dataset.col;
   if(row===origin.row&&col===origin.col)return;
   command({action:'move',row:origin.row,col:origin.col,toRow:row,toCol:col,gestureContext:origin.context}).catch(()=>{});return;
  }
  selectCell(+cell.dataset.row,+cell.dataset.col,false);window.QCPadPhoneUI?.revealSelection();
 };
 // Swiping the chain pans it. A tap selects; a hold opens actions, never starts
 // an accidental block move. Explicit Move uses the same guarded native action.
 window.QCPadPhoneCell=(cell,block)=>{
  let pointer=null,timer,held=false;
  const clear=()=>{clearTimeout(timer);pointer=null;};
  cell.onclick=e=>{if(e.detail===0&&!isConsumedGridClick(e))activateCell(cell,block);};
  cell.addEventListener('pointerdown',e=>{
   if(!state.connected||!e.isPrimary||e.button!==0)return;
   pointer={id:e.pointerId,x:e.clientX,y:e.clientY};held=false;
   if(block&&!moveOrigin)timer=setTimeout(()=>{if(!pointer)return;held=true;openBlockMenu(block,pointer.x,pointer.y);},450);
  });
  cell.addEventListener('pointermove',e=>{if(pointer&&Math.hypot(e.clientX-pointer.x,e.clientY-pointer.y)>8)clear();});
  cell.addEventListener('pointercancel',clear);
  cell.addEventListener('pointerup',e=>{if(!pointer)return;clear();consumeGridRelease(e);if(!held)activateCell(cell,block);});
  cell.addEventListener('contextmenu',e=>e.preventDefault());
 };
 window.addEventListener('DOMContentLoaded',()=>{
  const root=document.documentElement,el=id=>document.getElementById(id);
  let panel=false,browser=false,lastKey='',lastBlock=false,scheduled=false,lastScene=null;
  const viewport=document.createElement('div');viewport.id='phone-grid-viewport';viewport.setAttribute('aria-label','Signal chain. Swipe horizontally for all eight positions.');
  const grid=el('signal-grid');grid.before(viewport);viewport.append(grid);
  const hint=document.createElement('div');hint.id='phone-chain-hint';hint.innerHTML='<span>Signal chain</span><span>Swipe to explore →</span>';viewport.before(hint);
  const moveBar=document.createElement('div');moveBar.id='phone-move-bar';moveBar.setAttribute('role','status');moveBar.innerHTML='<span>Tap a destination for this block</span><button type="button">Cancel</button>';viewport.before(moveBar);
  moveBar.querySelector('button').onclick=()=>{moveOrigin=null;root.classList.remove('phone-moving');panel=!!selected();sync();};
  const nav=document.createElement('nav');nav.id='phone-navigation';nav.setAttribute('aria-label','Main navigation');
  const icons={grid:'<path d="M3 3h6v6H3zM15 3h6v6h-6zM3 15h6v6H3zM15 15h6v6h-6z"/>',presets:'<path d="M3 5h7l2 3h9v12H3zM7 12h10M7 16h7"/>',live:'<path d="M3 17h18v4H3zM8 17V7a4 4 0 0 1 8 0v10M9 7h6"/>',more:'<circle cx="5" cy="12" r="1"/><circle cx="12" cy="12" r="1"/><circle cx="19" cy="12" r="1"/>'};
  for(const [key,label]of [['grid','Grid'],['presets','Presets'],['live','Live'],['more','More']]){
   const b=document.createElement('button');b.id='phone-'+key;b.type='button';b.innerHTML='<svg viewBox="0 0 24 24" aria-hidden="true">'+icons[key]+'</svg><span>'+label+'</span>';nav.append(b);
  }
  document.body.append(nav);
  const more=document.createElement('dialog');more.id='phone-more-dialog';more.innerHTML='<form method="dialog"><h2>Your rig</h2><button class="dialog-close" aria-label="Close">×</button></form><div id="phone-more-actions"></div>';document.body.append(more);
  const actionItems=[['save','Save preset'],['undo','Undo'],['redo','Redo'],['io','Inputs & outputs'],['tools','Performance & tools'],['tuner','Tuner'],['tempo','Tempo & metronome'],['tap','Tap tempo'],['midi-settings','Connection & preferences'],['about','About QCPad']];
  const closePanel=()=>{panel=false;browser=false;sync();};
  el('phone-grid').onclick=()=>{closePanel();el('grid-tab').click();};
  el('phone-presets').onclick=()=>{closePanel();el('directory-tab').click();};
  el('phone-live').onclick=()=>{closePanel();el('gig-footer').click();};
  el('phone-more').onclick=()=>{
   const actions=el('phone-more-actions');actions.replaceChildren();
   for(const [id,label]of actionItems){const b=document.createElement('button');b.textContent=label;b.disabled=el(id).disabled;b.onclick=()=>{more.close();el(id).click();};actions.append(b);}
   more.showModal();
  };
  const browserClose=document.createElement('button');browserClose.id='phone-browser-close';browserClose.type='button';browserClose.textContent='Done';browserClose.onclick=()=>{browser=false;panel=!el('parameters').hidden;sync();};el('browser').querySelector('.browser-heading').append(browserClose);
  const blockActions=document.createElement('div');blockActions.id='phone-block-actions';
  for(const [id,label]of [['phone-change-model','Change model'],['phone-move-block','Move block']]){const b=document.createElement('button');b.id=id;b.textContent=label;blockActions.append(b);}
  el('parameters').querySelector('.parameter-title').after(blockActions);
  el('phone-change-model').onclick=()=>{browser=true;panel=false;sync();el('search-models').focus();};
  el('phone-move-block').onclick=()=>{
   const b=selected();if(!b||state.writesBlocked)return;
   moveOrigin={row:b.row,col:b.col,context:{folder:state.folder,position:state.position,scene:state.scene,model:b.id,connection:state._connectionID}};
   panel=false;browser=false;root.classList.add('phone-moving');sync();
  };
  // The compact landscape pane can close over the connection button. Consume
  // its release before reflow so a delayed touch click cannot open Preferences.
  el('close-parameters').addEventListener('pointerup',e=>consumeGridRelease(e),true);
  el('close-parameters').addEventListener('click',()=>{panel=false;browser=false;});
  el('models').addEventListener('click',e=>{if(e.target.closest('button')&&!e.target.closest('.capture-manage')){browser=false;panel=true;sync();}});
  document.addEventListener('click',e=>{if(e.target.closest('.block-context-menu button')?.textContent==='Replace model'){browser=true;panel=false;queueMicrotask(sync);}});
  document.addEventListener('keydown',e=>{if(e.key==='Escape'&&!document.querySelector('dialog[open]')&&(panel||browser)){e.preventDefault();closePanel();}});
  // The public phone route is PedalBridge; don't offer an unusable HID USB mode.
  el('transport-mode').querySelector('option[value="usb"]')?.remove();
  el('transport-mode').querySelector('option[value="auto"]').textContent='Automatic · PedalBridge';
  el('device-search').querySelector('p').textContent='Looking for your PedalBridge. Connect Quad Cortex to the Mac or Pi by USB.';
  el('usb-editor-notice').querySelector('h2').textContent='Connect your rig';
  function sync(){
   scheduled=false;
   const selection=window.CortexUI?.selection,key=selection?selection.row+':'+selection.col:'';
   const occupied=!!selected();
   if(key!==lastKey){panel=occupied;browser=!!selection&&!occupied;lastKey=key;}
   else if(occupied&&!lastBlock&&selection){browser=false;panel=true;}
   if(!selection){panel=false;browser=false;}
   lastBlock=occupied;
   if(lastScene!==state.scene){lastScene=state.scene;el('scenes').querySelector('.active')?.scrollIntoView({block:'nearest',inline:'nearest'});}
   const editing=!el('editor').hidden;
   root.classList.toggle('phone-panel-open',panel&&occupied&&editing);
   root.classList.toggle('phone-browser-open',browser&&!!selection&&editing);
   el('phone-grid').setAttribute('aria-current',editing?'page':'false');el('phone-presets').setAttribute('aria-current',editing?'false':'page');
   // Full-screen editors keep the preset and block identity visible in their title.
   el('parameters').setAttribute('aria-label','Block controls');
   el('phone-move-block').disabled=!!state.writesBlocked;
  }
  function schedule(){if(!scheduled){scheduled=true;requestAnimationFrame(sync);}}
  const observer=new MutationObserver(schedule);
  observer.observe(el('editor'),{subtree:true,childList:true,attributes:true,attributeFilter:['hidden','class']});
  observer.observe(el('directory'),{attributes:true,attributeFilter:['hidden']});
  // Removing a selected block clears the focused view through the same observer.
  sync();window.QCPadPhoneUI={sync,closePanel,revealSelection(){panel=!!selected();browser=!!selection&&!selected();sync();},get panelOpen(){return panel;},get browserOpen(){return browser;}};
 });
}
