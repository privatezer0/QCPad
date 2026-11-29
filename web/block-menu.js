'use strict';
let blockMenu=null,menuDismissal=null;
function dismissBlockMenu(e){e.preventDefault();menuDismissal={x:e.clientX,y:e.clientY,until:performance.now()+750};closeBlockMenu();}
document.addEventListener('pointerdown',()=>menuDismissal=null,true);
document.addEventListener('keydown',()=>menuDismissal=null,true);
document.addEventListener('click',e=>{if(menuDismissal&&performance.now()<menuDismissal.until&&(e.detail===0||Math.hypot(e.clientX-menuDismissal.x,e.clientY-menuDismissal.y)<16)){e.preventDefault();e.stopImmediatePropagation();}},true);
function closeBlockMenu(){blockMenu?.remove();blockMenu=null;}
function openBlockMenu(block,x,y){
 closeBlockMenu();if(!state.connected||state.writesBlocked||waitingForTone())return;
 const s=presentation.confirmed,target={row:block.row,col:block.col,model:block.id,folder:s.folder,position:s.position,scene:s.scene,connection:s._connectionID};
 const valid=()=>{const a=presentation.confirmed,m=a.rows.flatMap(r=>r.cells||[]).find(m=>m.row===target.row&&m.col===target.col);return a.connected&&a._connectionID===target.connection&&a.folder===target.folder&&a.position===target.position&&a.scene===target.scene&&m?.id===target.model;};
 const shield=document.createElement('div');shield.className='block-menu-shield';const menu=document.createElement('div');menu.className='block-context-menu';menu.setAttribute('role','menu');menu.setAttribute('aria-label','Block actions');const title=document.createElement('strong');title.textContent=block.name;menu.append(title);
 for(const [label,action]of [['Replace model',()=>{selectCell(target.row,target.col);category=null;$('search-models').value='';renderBrowser();}],['Delete block',()=>command({action:'remove',row:target.row,col:target.col,context:target})]]){const b=document.createElement('button');b.setAttribute('role','menuitem');b.textContent=label;b.onclick=()=>{closeBlockMenu();if(!valid()){toast('The block changed. Open its menu again.');return;}Promise.resolve(action()).catch(e=>toast(e.message));};menu.append(b);}
 shield.append(menu);document.body.append(shield);blockMenu=shield;const rect=menu.getBoundingClientRect();menu.style.left=Math.max(10,Math.min(x,innerWidth-rect.width-10))+'px';menu.style.top=Math.max(10,Math.min(y,innerHeight-rect.height-10))+'px';shield.addEventListener('pointerdown',e=>{if(e.target===shield){dismissBlockMenu(e);}});
}
document.addEventListener('keydown',e=>{if(e.key==='Escape'&&blockMenu){e.preventDefault();closeBlockMenu();}});
function emptyCellTouch(cell){let pointer=null;cell.addEventListener('pointerdown',e=>{if(!state.connected||!e.isPrimary||e.button!==0)return;e.preventDefault();pointer=e.pointerId;gestures++;cell.setPointerCapture(pointer);});const end=e=>{if(pointer===null)return;const id=pointer;pointer=null;gestures=Math.max(0,gestures-1);try{if(cell.hasPointerCapture(id))cell.releasePointerCapture(id);}catch{}if(e.type==='pointerup'){consumeGridRelease(e);selectCell(+cell.dataset.row,+cell.dataset.col,true);}else repaint();};cell.addEventListener('pointerup',end);cell.addEventListener('pointercancel',end);cell.addEventListener('lostpointercapture',e=>{if(pointer!==null)end({...e,type:'pointercancel'});});}
