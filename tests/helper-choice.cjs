const {chromium}=require('@playwright/test'),assert=require('node:assert/strict'),path=require('node:path');
(async()=>{const browser=await chromium.launch({headless:true,executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'});try{
 const page=await browser.newPage({viewport:{width:1024,height:768}});
 await page.addInitScript(()=>{window.commands=[];window.CortexTestAPI=async(action,body={})=>{
  if(action==='configuration')return{paired:true,mode:'bridge'};
  if(action==='state')return{connected:false,transport:'bridge',rows:[]};
  if(action==='bluetoothHelpers')return[{id:'test-pi',name:'Travel Pi'}];
  if(action==='bridgeSettings')return{kind:'pi',name:'Travel Pi',network:{},stadium:{},quadCortex:{}};
  if(action==='chooseBluetooth')return await new Promise((resolve,reject)=>{window.finishChoice=resolve;window.failChoice=()=>reject(new Error('Bluetooth connection timed out.'));});
  if(action==='command')commands.push(body);return{ok:true};
 };});
 await page.goto('file://'+path.resolve('web/index.html'));await page.locator('#connection').click();
 const helper=page.getByRole('button',{name:'Connect to Travel Pi'});await helper.waitFor();
 await helper.click();await page.waitForFunction(()=>typeof failChoice==='function');await page.evaluate(()=>failChoice());
 await page.waitForFunction(()=>document.getElementById('connection-detail').textContent==='Bluetooth connection timed out.');
 await helper.click();assert.equal(await page.locator('#connection-detail').textContent(),'Connecting to Travel Pi…');assert(await helper.isDisabled());
 await page.evaluate(()=>failChoice());await page.waitForFunction(()=>document.getElementById('connection-detail').textContent==='Bluetooth connection timed out.');
 await helper.click();assert.equal(await page.locator('#connection-detail').textContent(),'Connecting to Travel Pi…');
 await page.evaluate(()=>finishChoice({ok:true}));await page.waitForFunction(()=>!document.getElementById('connect-dialog').open);
 assert.equal(await page.evaluate(()=>commands.length),0);console.log('Helper retry clears stale timeout immediately, shows pending state, waits for actual result and never writes a pedal.');
}finally{await browser.close();}})();
