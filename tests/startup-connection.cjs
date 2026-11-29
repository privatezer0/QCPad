const {chromium}=require('@playwright/test'),assert=require('node:assert/strict'),path=require('node:path');
(async()=>{const browser=await chromium.launch({headless:true,executablePath:process.env.CORTEXPAD_CHROME||'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'});try{
for(const mode of ['usb','bridge']){
 const page=await browser.newPage({viewport:{width:1180,height:820}});await page.clock.install();
 await page.addInitScript(({mode,f})=>{window.fixture={connected:false,transport:mode,rows:[],message:'Waiting for editor connection'};window.commands=[];window.live=f;window.CortexTestAPI=async(a,p)=>{commands.push({a,p});if(a==='state')return structuredClone(fixture);if(a==='configuration')return{mode,paired:false};if(a==='catalog')return[];return{ok:true};};},{mode,f:require('./fixture.cjs')});
 await page.goto('file://'+path.resolve('web/index.html'));await page.waitForFunction(()=>window.CortexUI);
 assert(await page.locator('#device-search').isVisible());assert(await page.locator('.search-status-spinner').isVisible());assert(await page.locator('#usb-editor-notice').isHidden());assert.equal(await page.locator('#connect-dialog').evaluate(e=>e.open),false,'no failure/setup dialog while initial discovery is pending');
 await page.clock.runFor(15000);assert(await page.locator('#device-search').isVisible());assert.match(await page.locator('#footer-status').textContent(),/Searching/);
 if(mode==='usb'){
  await page.evaluate(()=>{fixture={...live,_connectionID:'startup-usb'};CortexUI.accept(structuredClone(fixture));});
  await page.clock.runFor(30000);assert(await page.locator('#device-search').isHidden());assert(await page.locator('#usb-editor-notice').isHidden(),'expired startup timer cannot replace connected grid');
 }else{
  await page.clock.runFor(16000);assert(await page.locator('#device-search').isHidden());assert(await page.locator('#usb-editor-notice').isVisible());assert.match(await page.locator('#usb-editor-message').textContent(),/PedalBridge and Bluetooth/);assert.doesNotMatch(await page.locator('#usb-editor-message').textContent(),/Waiting/);
  await page.screenshot({path:'work/PanelDismiss46/startup-unavailable.png'});
  await page.locator('#connection-retry').click();assert(await page.locator('#device-search').isVisible());assert(await page.locator('#usb-editor-notice').isHidden());
  await page.screenshot({path:'work/PanelDismiss46/startup-searching.png'});
  await page.evaluate(()=>{fixture={...live,transport:'bridge',_connectionID:'startup-helper'};CortexUI.accept(structuredClone(fixture));});assert(await page.locator('#device-search').isHidden());assert(await page.locator('#usb-editor-notice').isHidden());
 }
 assert.equal(await page.evaluate(()=>commands.some(c=>c.a==='command')),false,'startup and retry never edit the pedal');await page.close();
}
console.log('Startup: USB/helper discovery stays pending, 15-second wait is not an error, bounded failure shows help, retry restarts search, late success wins, no preset writes.');
}finally{await browser.close();}})().catch(e=>{console.error(e);process.exitCode=1;});
