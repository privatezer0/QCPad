const {chromium}=require('@playwright/test'),assert=require('node:assert/strict'),path=require('node:path');
(async()=>{const browser=await chromium.launch({headless:true,executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'});try{
 for(const busy of [false,true]){
  const p=await browser.newPage();await p.clock.install();await p.addInitScript(f=>{window.fixture={...f,transport:'bridge',_connectionID:'old'};window.calls=[];window.CortexTestAPI=async(a,d)=>{calls.push({a,d});if(a==='state')return structuredClone(fixture);if(a==='configuration')return {paired:true,mode:'bridge',preference:'auto'};if(a==='catalog')return[];return {ok:true};};},require('./fixture.cjs'));
  await p.goto('file://'+path.resolve('web/index.html'));await p.waitForFunction(()=>CortexUI.state.connected);
  await p.evaluate(busy=>{fixture={connected:false,transport:'bridge',rows:[],message:busy?'Another tablet owns Quad Cortex; disconnect it first':'Bluetooth connection ended.'};CortexUI.accept(fixture);},busy);
  await p.clock.runFor(20000);
  assert.equal(await p.locator('#editor-disconnected').evaluate(e=>e.open),true);
  assert.equal(await p.evaluate(()=>calls.filter(c=>c.a==='reconnect').length),busy?0:1,'A competing editor never triggers automatic lease acquisition');
  await p.evaluate(f=>fixture={...f,transport:'bridge',_connectionID:'new'},require('./fixture.cjs'));await p.clock.runFor(1000);
  if(busy){assert.equal(await p.locator('#editor-disconnected').evaluate(e=>e.open),true);await p.getByRole('button',{name:'OK — Reconnect'}).click();await p.clock.runFor(500);}
  await p.waitForFunction(()=>CortexUI.state.connected);assert.equal(await p.locator('#editor-disconnected').evaluate(e=>e.open),false);
  assert.equal(await p.locator('#connect-dialog').evaluate(e=>e.open),false,'Recovery does not reopen the helper chooser');
  assert.equal(await p.evaluate(()=>calls.filter(c=>c.a==='reconnect').length),1);
  assert.equal(await p.evaluate(()=>calls.some(c=>c.a==='command')),false,'No tone edit is replayed during recovery');await p.close();
 }
 console.log('Ordinary Bluetooth loss recovers without another tap or chooser; competing editors require OK; no edit replay.');
}finally{await browser.close();}})();
