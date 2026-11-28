'use strict';
/** Presentation-only intentions. Wire commands must always use confirmed state. */
class PendingPresentation {
 constructor(){this.confirmed={connected:false,rows:[]};this.pending=[];this.parameters=new Map();this.cache=new Map();this.next=0;}
 key(s){return JSON.stringify([s.folder,s.position]);}
 remember(s){if(!s.connected)return;const key=this.key(s);this.cache.delete(key);this.cache.set(key,structuredClone(s));while(this.cache.size>32)this.cache.delete(this.cache.keys().next().value);}
 begin(data,scope,selection){const op={id:++this.next,data:structuredClone(data),scope:{...scope},selection:selection&&{...selection}};this.pending.push(op);return op;}
 finish(op){this.pending=this.pending.filter(p=>p!==op);}
 clear(){this.pending=[];this.parameters.clear();}
 project(){
  let s=structuredClone(this.confirmed);const cell=(r,c)=>s.rows.flatMap(r=>r.cells||[]).find(b=>b.row===r&&b.col===c);
  const row=index=>{let r=s.rows.find(r=>r.row===index);if(!r){r={row:index,input:0,output:0,cells:[]};s.rows.push(r);}return r;};
  for(const op of this.pending){const d=op.data;if(op.scope.connection!==s._connectionID)continue;
   if(d.action==='recall'){
    const cached=this.cache.get(this.key({folder:d.folder,position:d.position}));const entry=s.directory?.find(f=>f.key===d.folder)?.entries.find(p=>p.index===d.position);
    const retained={connected:s.connected,transport:s.transport,_connectionID:s._connectionID,directory:s.directory};
    s={...(cached?structuredClone(cached):s),...retained,folder:d.folder,position:d.position,slot:(Math.floor(d.position/8)+1)+'ABCDEFGH'[d.position%8],name:entry?.name||'Loading preset',dirty:false,rows:cached?structuredClone(cached.rows):[],_pendingPreset:true};continue;
   }
   if(op.scope.folder!==s.folder||op.scope.position!==s.position)continue;
   const b=cell(d.row,d.col);
   if(d.action==='scene')s.scene=d.scene;
   if(d.action==='mode')s.mode=d.mode;
   if(d.action==='gigView')s.gigView=d.shown;
   if(d.action==='tuner')s.tuner=d.shown;
   if(d.action==='tempo')s.tempo=d.bpm;
   if(d.action==='parameter'&&b){const p=b.parameters.find(p=>p.index===d.index);if(p){p.real=d.value;p.display=p.options?.length?(p.options[Math.round(d.value)]??'—'):Number(d.value).toFixed(2)+(p.units?' '+p.units:'');}}
   if(d.action==='blockScene'&&b)b.bypassFollowsScenes=d.enabled;
   if(d.action==='bypass'&&b)b.bypassed=d.bypassed;
   if(d.action==='remove')for(const r of s.rows)r.cells=r.cells.filter(c=>c!==b);
   if(d.action==='model'&&b){Object.assign(b,{id:d.model,name:d._preview?.name||'Applying model',category:d._preview?.category||b.category,parameters:[]});}
   if(d.action==='model'&&!b){const targetRow=row(d.row);targetRow.cells.push({row:d.row,col:d.col,id:d.model,name:d._preview?.name||'Applying model',category:d._preview?.category||'UTILITY',parameters:[],bypassed:false});}
   if(d.action==='capture'&&b){b.name=d._preview?.name||'Applying capture';b.category='NEURAL CAPTURE';b.parameters=[];}
   if(d.action==='capture'&&!b)row(d.row).cells.push({row:d.row,col:d.col,id:14000,name:d._preview?.name||'Applying capture',category:'NEURAL CAPTURE',parameters:[],bypassed:false});
   if(d.action==='split')row(d.row).branch={split:d.split,mix:d.mix};
   if(d.action==='routing'){const row=s.rows.find(r=>r.row===d.row);if(row)for(const k of ['input','output'])if(d[k]!==undefined)row[k]=d[k];}
   if(d.action==='move'&&b){const target=cell(d.toRow,d.toCol);for(const r of s.rows)r.cells=r.cells.filter(c=>c!==b&&c!==target);if(target){target.row=d.row;target.col=d.col;row(d.row).cells.push(target);}b.row=d.toRow;b.col=d.toCol;row(d.toRow).cells.push(b);}
  }
  for(const p of this.parameters.values()){
   if(p.connection!==s._connectionID||p.folder!==s.folder||p.position!==s.position||p.scene!==s.scene)continue;
   const b=cell(p.row,p.col),param=b?.id===p.model?b.parameters.find(v=>v.index===p.index):null;
   if(param){param.real=p.value;param.display=param.options?.length?(param.options[Math.round(p.value)]??'—'):Number(p.value).toFixed(2)+(param.units?' '+param.units:'');}
  }
  s._pending=this.pending.length>0||this.parameters.size>0;return s;
 }
}
if(typeof module!=='undefined')module.exports=PendingPresentation;
