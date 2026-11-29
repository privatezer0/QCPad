const{chromium}=require('@playwright/test'),assert=require('node:assert/strict'),path=require('node:path');
(async()=>{const browser=await chromium.launch({headless:true,executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'}),page=await browser.newPage({viewport:{width:1180,height:820},hasTouch:true});
const f=structuredClone(require('./fixture.cjs'));f._connectionID='synthetic-tap';f.rows[0].cells.push({...structuredClone(f.rows[0].cells[0]),col:3,id:201,name:'Delay',category:'DELAY'});
await page.addInitScript(f=>{window.f=f;window.sent=[];window.CortexTestAPI=async(a,p)=>{if(a==='configuration')return{paired:true,mode:'bridge'};if(a==='state')return structuredClone(f);if(a==='catalog')return[];if(a==='command'){sent.push(p);return structuredClone(f);}return[];};},f);
await page.goto('file://'+path.resolve('web/index.html'));const cell=col=>page.locator(`.cell[data-row="0"][data-col="${col}"]`);
async function tap(col){const b=await cell(col).boundingBox();await page.touchscreen.tap(b.x+b.width/2,b.y+b.height/2);}
async function compatibilityClick(col,delay,detail=1,zeroCoordinates=false){await page.waitForTimeout(delay);await cell(col).evaluate((e,{detail,zeroCoordinates})=>{const r=e.getBoundingClientRect();e.dispatchEvent(new MouseEvent('click',{bubbles:true,cancelable:true,detail,clientX:zeroCoordinates?0:r.x+r.width/2,clientY:zeroCoordinates?0:r.y+r.height/2}));},{detail,zeroCoordinates});}
await tap(1);assert.equal(await page.locator('#text-dialog').evaluate(e=>e.open),false,'reflow must not activate the input port under the released finger');assert(await page.locator('#parameters').isVisible(),'first touch opens controls');await compatibilityClick(1,350);assert(await page.locator('#parameters').isVisible(),'delayed Android compatibility click must not toggle controls off');assert.equal(await page.evaluate(()=>sent.filter(p=>p.action==='select').length),1);
await tap(1);assert(await page.locator('#parameters').isHidden(),'genuine second tap hides controls');await compatibilityClick(1,50);assert(await page.locator('#parameters').isHidden(),'compatibility click must not reopen controls');
await tap(3);await compatibilityClick(3,350);assert.match(await page.locator('#model-name').textContent(),/Delay/);assert(await page.locator('#parameters').isVisible());await page.waitForTimeout(650);assert(await page.locator('#parameters').isVisible(),'polling retains selection');
await cell(3).focus();await page.keyboard.press('Enter');assert(await page.locator('#parameters').isHidden(),'keyboard activation remains available');
await tap(2);await compatibilityClick(2,350);assert.equal(await page.evaluate(()=>selection.col),2,'empty-cell browser selection survives compatibility click');assert(await page.locator('#browser').isVisible());assert.equal(await page.evaluate(()=>gestures),0);assert(await page.evaluate(()=>sent.every(p=>p.action==='select')),'no tone writes');
for(const zeroCoordinates of [false,true]){
 await cell(1).evaluate(e=>window.releasedCell=e);
 await tap(1);assert(await page.locator('#parameters').isVisible());
 await compatibilityClick(1,120,0,zeroCoordinates);
 assert(await page.locator('#parameters').isVisible(),'zero-detail touch compatibility click must not close controls after reflow');
 await page.evaluate(()=>releasedCell.click());
 assert(await page.locator('#parameters').isVisible(),'a delayed click on the detached released node must not close controls');
 await cell(1).focus();await page.keyboard.press('Enter');
 assert(await page.locator('#parameters').isHidden(),'an intentional keyboard activation immediately after touch remains usable');
}
await browser.close();console.log('Touch duplicate clicks, including zero-detail and detached-node activations, cannot close/reopen panels; genuine second taps, other blocks, keyboard, empty cells and polling pass without tone writes.');})();
