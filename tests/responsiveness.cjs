const {chromium}=require('@playwright/test');
const assert=require('node:assert/strict'),path=require('node:path');
const PendingPresentation=require('../web/presentation.js');
for(const action of ['model','move']){
 const p=new PendingPresentation();p.confirmed={connected:true,_connectionID:'test',folder:'test',position:0,rows:[{row:0,cells:[{row:0,col:1,id:101,parameters:[]}]}]};
 const data=action==='model'?{action,row:3,col:2,model:201,_preview:{name:'New',category:'AMP'}}:{action,row:0,col:1,toRow:3,toCol:2};
 p.begin(data,{connection:'test',folder:'test',position:0});assert.equal(p.project().rows.find(r=>r.row===3).cells[0].col,2);assert.equal(p.confirmed.rows.length,1);
}
(async()=>{
 const browser=await chromium.launch({headless:true,executablePath:process.env.CORTEXPAD_CHROME||'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'});
 const page=await browser.newPage({viewport:{width:1180,height:820}}),errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 const fixture=structuredClone(require('./fixture.cjs'));fixture.transport='bridge';fixture._connectionID='latency-test';fixture.mode=0;
 fixture.stomps=[{footswitch:0,row:0,column:1}];
 await page.addInitScript(f=>{
  window.fixture=f;window.gates=[];window.sent=[];
  window.CortexTestAPI=async(a,p)=>{
   if(a==='configuration')return{paired:true,mode:'bridge'};
   if(a==='state')return structuredClone(f);
   if(a==='catalog')return[{id:101,name:'Test Amp',category:'AMP'},{id:201,name:'New Amp',category:'AMP'},{id:301,name:'Third Amp',category:'AMP'}];
   if(a==='command'){
    sent.push(structuredClone(p));
    if(p.action==='select'||p.action==='refresh')return structuredClone(f);
    return new Promise((resolve,reject)=>gates.push({p,resolve,reject}));
   }
   return[];
  };
  window.release=success=>{
   const g=gates.shift();if(!g)throw Error('No queued wire command');
   if(!success){g.reject(Error('Synthetic pedal did not confirm'));return;}
   const p=g.p,b=f.rows.flatMap(r=>r.cells).find(b=>b.row===p.row&&b.col===p.col);
   if(p.action==='scene')f.scene=p.scene;
   if(p.action==='mode')f.mode=p.mode;
   if(p.action==='gigView')f.gigView=p.shown;
   if(p.action==='bypass')b.bypassed=p.bypassed;
   if(p.action==='model'){b.id=p.model;b.name=p.model===201?'New Amp':'Third Amp';}
   if(p.action==='parameter'){const param=b.parameters.find(v=>v.index===p.index);param.real=p.value;param.wire=p.value/10;param.display=String(p.value);}
   if(p.action==='move'){const target=f.rows.flatMap(r=>r.cells).find(b=>b.row===p.toRow&&b.col===p.toCol);for(const r of f.rows)r.cells=r.cells.filter(c=>c!==b&&c!==target);if(target){target.row=p.row;target.col=p.col;f.rows[p.row].cells.push(target);}b.row=p.toRow;b.col=p.toCol;f.rows[p.toRow].cells.push(b);}
   if(p.action==='recall'){f.folder=p.folder;f.position=p.position;f.name=f.directory.find(d=>d.key===p.folder).entries.find(v=>v.index===p.position).name;f.slot=(Math.floor(p.position/8)+1)+'ABCDEFGH'[p.position%8];}
   g.resolve(structuredClone(f));
  };
 },fixture);
 await page.goto('file://'+path.resolve('web/index.html'));
 const gate=()=>page.waitForFunction(()=>gates.length===1);
 async function release(success=true){await gate();await page.evaluate(success=>window.release(success),success);await page.waitForTimeout(30);}
 // The wire is deliberately held indefinitely: UI assertions happen before replies.
 await page.locator('#scenes button').nth(2).click();await gate();
 assert.equal(await page.locator('#scenes .active').textContent(),'C');
 await page.locator('#scenes button').nth(3).click();
 assert.equal(await page.locator('#scenes .active').textContent(),'D');
 assert.equal(await page.evaluate(()=>fixture.scene),0);
 await release();assert.equal(await page.locator('#scenes .active').textContent(),'D');
 await release();assert.equal(await page.evaluate(()=>CortexUI.confirmed.scene),3);
 await page.locator('#scene-mode').click();await gate();await page.locator('#gig-stomps').click();
 assert(await page.locator('#gig-dialog').evaluate(e=>e.open));
 assert.equal(await page.locator('#gig-stomps').getAttribute('class'),'active');
 assert.equal(await page.evaluate(()=>fixture.mode),0);
 for(let i=0;i<4;i++){await release();assert.equal(await page.locator('#gig-stomps').getAttribute('class'),'active');}
 await page.locator('.gig-pad').first().click();await gate();
 assert.equal(await page.locator('.gig-pad').first().getAttribute('aria-pressed'),'false');
 await page.locator('.gig-pad').first().click();
 assert.equal(await page.locator('.gig-pad').first().getAttribute('aria-pressed'),'true');
 await release();assert.equal(await page.locator('.gig-pad').first().getAttribute('aria-pressed'),'true');await release();
 await page.locator('#gig-dialog .dialog-close').click();await release();
 async function move(from,to){const a=await page.locator(`.cell[data-row="0"][data-col="${from}"]`).boundingBox(),b=await page.locator(`.cell[data-row="0"][data-col="${to}"]`).boundingBox();await page.mouse.move(a.x+a.width/2,a.y+a.height/2);await page.mouse.down();await page.mouse.move(b.x+b.width/2,b.y+b.height/2,{steps:6});await page.mouse.up();}
 await move(1,2);await gate();assert.equal(await page.evaluate(()=>CortexUI.state.rows[0].cells[0].col),2);
 await move(2,4);assert.equal(await page.evaluate(()=>CortexUI.state.rows[0].cells[0].col),4);
 assert.equal(await page.evaluate(()=>fixture.rows[0].cells[0].col),1);
 await release();assert.equal(await page.evaluate(()=>CortexUI.state.rows[0].cells[0].col),4);await release();
 assert.equal(await page.locator('#parameters').isVisible(),true);
 await page.locator('#knobs input').first().evaluate(e=>{e.value=7;e.dispatchEvent(new Event('input'));});await gate();
 await page.locator('#knobs input').first().evaluate(e=>{e.value=9;e.dispatchEvent(new Event('input'));});
 assert.match(await page.locator('#knobs output').first().textContent(),/^9/);
 await release();assert.match(await page.locator('#knobs output').first().textContent(),/^9/);
 await gate();assert.equal(await page.evaluate(()=>gates[0].p.context.value),.7);await release();
 await page.locator('#knobs input').first().evaluate(e=>{e.value=6;e.dispatchEvent(new Event('input'));});await gate();
 await page.locator('#knobs input').first().evaluate(e=>{e.value=8;e.dispatchEvent(new Event('input'));});
 await page.locator('#models button').filter({hasText:'New Amp'}).click();
 assert.match(await page.locator('#model-name').textContent(),/New Amp/);
 await release();await gate();assert.equal(await page.evaluate(()=>gates[0].p.action),'parameter');assert.equal(await page.evaluate(()=>gates[0].p.value),8);await release();await gate();
 assert.match(await page.locator('#model-name').textContent(),/New Amp/);
 await page.locator('#models button').filter({hasText:'Third Amp'}).click();
 assert.match(await page.locator('#model-name').textContent(),/Third Amp/);
 await release(false);await page.waitForTimeout(70);
 assert.match(await page.locator('#model-name').textContent(),/Test Amp/);
 assert.equal(await page.evaluate(()=>gates.length),0,'Failed edit must cancel queued successors');
 await page.locator('#refresh').click();await page.waitForTimeout(30);
 await page.locator('#directory-tab').click();await page.locator('#presets button').nth(1).click();await gate();
 assert.match(await page.locator('#preset-name').textContent(),/Synthetic preset 1/);
 assert.equal(await page.evaluate(()=>fixture.position),255);
 await release();
 await page.locator('#directory-tab').click();await page.locator('#presets button').nth(2).click();await gate();
 assert.match(await page.locator('#preset-name').textContent(),/Synthetic preset 2/);
 await release();
 await page.locator('#directory-tab').click();await page.locator('#presets button').nth(1).click();await gate();assert.equal(await page.evaluate(()=>CortexUI.state._pendingPreset),true);assert.equal(await page.evaluate(()=>CortexUI.state.rows[0].cells[0].name),'Test Amp');await release();
 await page.locator('#directory-tab').click();await page.locator('#presets button').nth(3).click();await gate();
 await page.evaluate(()=>CortexUI.accept({connected:false,rows:[],message:'Disconnected'}));
 await release();assert.equal(await page.evaluate(()=>CortexUI.pending),0);
 await page.evaluate(()=>{fixture.writesBlocked=true;CortexUI.accept(structuredClone(fixture));});
 await page.getByRole('button',{name:'OK — Reconnect'}).click();
 assert.equal(await page.locator('#connection-status').textContent(),'Refresh required');
 assert.equal(await page.locator('#save').isDisabled(),true);
 const sentBefore=await page.evaluate(()=>sent.length);
 await page.locator('#scenes button').first().evaluate(b=>b.click());await page.waitForTimeout(30);
 assert.equal(await page.evaluate(()=>sent.length),sentBefore,'Blocked writes must never reach transport');
 await page.evaluate(()=>{fixture.writesBlocked=false;});await page.locator('#refresh').click();await page.waitForTimeout(30);
 assert.equal(await page.locator('#connection-status').textContent(),'PedalBridge · USB');
 assert.deepEqual(errors,[]);await browser.close();
 console.log('Held-reply checks pass: immediate scenes/modes/stomps, queued moves, newest knob value, confirmed wire context, model rollback/cancel, preset title and disconnect invalidation.');
})();
