const {chromium}=require('@playwright/test');
const assert=require('node:assert/strict'),path=require('node:path');
(async()=>{
 const browser=await chromium.launch({headless:true,executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'});
 const page=await browser.newPage({viewport:{width:1180,height:820}});
 const fixture=structuredClone(require('./fixture.cjs')),block=fixture.rows[0].cells[0];
 block.bypassed=false;
 block.parameters=[{index:0,name:'Gain',real:5,wire:.5,minimum:0,maximum:10,editable:true,options:[],units:'',sceneMode:false,expression:0}];
 await page.addInitScript(f=>{
  window.f=f;window.sent=[];window.hold=false;window.rejectEdit=false;
  window.CortexTestAPI=async(a,p)=>{
   if(a==='configuration')return{paired:true,mode:'bridge'};
   if(a==='state')return structuredClone(f);
   if(a==='catalog')return[];
   if(a==='command'){
    sent.push(p);
    if(p.action==='parameter'){
     if(window.hold)await new Promise(resolve=>window.release=resolve);
     if(window.rejectEdit){window.rejectEdit=false;throw Error('Test edit rejected');}
     const v=f.rows[0].cells[0].parameters[0];v.real=p.value;v.wire=p.value/10;v.display=String(p.value);
    }
    if(p.action==='bypass')f.rows[0].cells[0].bypassed=p.bypassed;
    return structuredClone(f);
   }
   return[];
  };
 },fixture);
 await page.goto('file://'+path.resolve('web/index.html'));
 await page.locator('.cell[data-row="0"][data-col="1"]').click();
 const knob=page.locator('#knobs .knob');
 async function visual(){return knob.evaluate(el=>({sweep:parseFloat(el.style.getPropertyValue('--sweep')),angle:parseFloat(el.style.getPropertyValue('--angle')),body:getComputedStyle(el).transform,marker:getComputedStyle(el,'::before').transform,ring:getComputedStyle(el,'::after').backgroundImage}));}
 let v=await visual();assert.equal(v.sweep,135);assert.equal(v.angle,0);assert.equal(v.body,'none');assert.match(v.ring,/from 225deg/);assert.match(v.ring,/135deg/);
 // A held pedal response must not hold up either the illuminated arc or marker.
 await page.evaluate(()=>window.hold=true);await knob.focus();await page.keyboard.press('End');
 v=await visual();assert.equal(v.sweep,270);assert.equal(v.angle,135);assert.equal(v.body,'none');assert.notEqual(v.marker,'none');
 await page.screenshot({path:'work/KnobRing58/maximum.png'});
 await page.evaluate(()=>{window.hold=false;window.release();});await page.waitForFunction(()=>!window.release||window.f.rows[0].cells[0].parameters[0].real===10);await page.waitForTimeout(100);
 await knob.focus();await page.keyboard.press('Home');await page.waitForTimeout(100);v=await visual();assert.equal(v.sweep,0);assert.equal(v.angle,-135);assert.equal(v.body,'none');
 await page.screenshot({path:'work/KnobRing58/minimum.png'});
 // External pedal changes and rejected edits both repaint the ring from confirmed state.
 await page.evaluate(()=>{const s=structuredClone(window.f);s.rows[0].cells[0].parameters[0].real=5;s.rows[0].cells[0].parameters[0].wire=.5;s.rows[0].cells[0].parameters[0].display='5';Object.assign(window.f,s);accept(s);renderParameters();});
 v=await visual();assert.equal(v.sweep,135);await page.screenshot({path:'work/KnobRing58/midpoint.png'});
 await page.evaluate(()=>window.rejectEdit=true);await knob.focus();await page.keyboard.press('End');await page.waitForTimeout(200);assert.equal((await visual()).sweep,135);
 const power=page.locator('#bypass');assert.equal(await power.getAttribute('aria-pressed'),'true');assert.equal(await power.evaluate(e=>getComputedStyle(e).color),'rgb(84, 219, 109)');
 await power.click();await page.waitForTimeout(150);assert.equal(await power.getAttribute('aria-pressed'),'false');assert.equal(await power.evaluate(e=>getComputedStyle(e).opacity),'0.4');
 await power.click();await page.waitForTimeout(150);assert.equal(await power.getAttribute('aria-pressed'),'true');assert.equal(await power.evaluate(e=>getComputedStyle(e).opacity),'1');
 assert.equal(await page.evaluate(()=>window.sent.filter(p=>p.action==='bypass').length),2);
 console.log('Knob light: fixed sweep origin, minimum/midpoint/maximum, immediate pending feedback, pedal update/rejection repaint and green/dim power state pass.');
 await browser.close();
})().catch(e=>{console.error(e);process.exit(1);});
