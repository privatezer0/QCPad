const {chromium}=require('@playwright/test'),assert=require('node:assert/strict'),path=require('node:path');
const fixture=require('./fixture.cjs');
const android=process.env.QCPAD_PHONE_PLATFORM==='android';
(async()=>{const browser=await chromium.launch({headless:true,executablePath:process.env.CORTEXPAD_CHROME||'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'});try{
 for(const size of [{width:320,height:568},{width:375,height:667},{width:390,height:760},{width:430,height:850},{width:568,height:320},{width:844,height:390},{width:932,height:430}]){
  const page=await browser.newPage({viewport:size,isMobile:true,hasTouch:true});let errors=[];page.on('pageerror',e=>errors.push(e.message));
  await page.addInitScript(({fixture,android})=>{window.QCPadPhone=true;if(android)window.QCPadAndroid={phoneLayout:()=>true};fixture.transport='bridge';fixture.rows[0].cells[0].bypassFollowsScenes=true;fixture._connectionID='phone-fixture';fixture.canUndo=true;fixture.canRedo=true;window.requests=[];window.CortexTestAPI=async(action,payload={})=>{requests.push({action,payload});if(action==='configuration')return{paired:true,mode:'bridge',platform:android?'android':'ios',directAvailable:android};if(action==='state')return structuredClone(fixture);if(action==='catalog')return[{id:101,name:'Test Amp',category:'AMP'},{id:102,name:'Another Amp',category:'AMP'}];if(action==='bluetoothHelpers')return[];if(action==='command'){
    if(payload.action==='scene')fixture.scene=payload.scene;
    if(payload.action==='parameter'){let p=fixture.rows[0].cells[0].parameters[payload.index];p.real=payload.value;p.display=String(payload.value);}
    if(payload.action==='model'){fixture.rows[payload.row].cells.push({row:payload.row,col:payload.col,id:102,name:'Another Amp',category:'AMP',bypassed:false,parameters:fixture.rows[0].cells[0].parameters});}
    if(payload.action==='move'){const from=fixture.rows[payload.row],b=from.cells.find(b=>b.col===payload.col);from.cells=from.cells.filter(c=>c!==b);b.row=payload.toRow;b.col=payload.toCol;fixture.rows[payload.toRow].cells.push(b);}
    if(payload.action==='gigView')fixture.gigView=payload.shown;
    if(payload.action==='mode')fixture.mode=payload.mode;
    return structuredClone(fixture);
   }return[];};},{fixture,android});
  await page.goto('file://'+path.resolve(android?'web-assets/web/index.html':'web/index.html'));await page.locator('#phone-grid').waitFor();
  assert.equal(await page.locator('.cell').count(),32);assert.equal(await page.locator('.grid-row').count(),4);
  assert.equal(await page.evaluate(()=>document.body.scrollWidth>innerWidth),false);
  for(const id of ['phone-grid','phone-presets','phone-live','phone-more']){const b=await page.locator('#'+id).boundingBox();assert(b.height>=44&&b.width>=44);}
  await page.locator('.cell[data-row="0"][data-col="1"]').tap();await page.waitForFunction(()=>document.documentElement.classList.contains('phone-panel-open'));
  for(const id of ['model-name','bypass','view-knobs','view-sliders','close-parameters']){const b=await page.locator('#'+id).boundingBox();assert(b.x>=0&&b.y>=0&&b.x+b.width<=size.width&&b.y+b.height<=size.height,JSON.stringify({size,id,b}));}
  const headerBoxes=await page.evaluate(()=>['close-parameters','model-name','remove','bypass-scenes','bypass','view-knobs','view-sliders'].map(id=>({id,...document.getElementById(id).getBoundingClientRect().toJSON()})));
  for(let i=0;i<headerBoxes.length;i++)for(let j=i+1;j<headerBoxes.length;j++){const a=headerBoxes[i],b=headerBoxes[j];assert(!(Math.min(a.right,b.right)-Math.max(a.left,b.left)>1&&Math.min(a.bottom,b.bottom)-Math.max(a.top,b.top)>1),'Phone header overlap '+JSON.stringify({size,a,b}));}
  await page.locator('#view-sliders').tap();const slider=page.locator('#knobs input[type=range]').first();await slider.fill('7');await slider.dispatchEvent('input');await page.waitForFunction(()=>requests.some(r=>r.payload.action==='parameter'&&r.payload.value===7));
  await page.locator('#phone-change-model').tap();await page.waitForFunction(()=>document.documentElement.classList.contains('phone-browser-open'));await page.locator('#search-models').fill('Another');await page.locator('#phone-browser-close').tap();
  await page.locator('#phone-move-block').tap();assert.equal(await page.locator('#phone-move-bar').isVisible(),true);await page.locator('#phone-move-bar button').tap();assert.equal(await page.evaluate(()=>requests.some(r=>r.payload.action==='move')),false);
  await page.locator('#close-parameters').tap();await page.waitForFunction(()=>!document.documentElement.classList.contains('phone-panel-open'));
  const viewport=page.locator('#phone-grid-viewport');await viewport.evaluate(e=>e.scrollLeft=320);assert((await viewport.evaluate(e=>e.scrollLeft))>0||size.width>=728);
  await viewport.evaluate(e=>e.scrollLeft=0);
  // Returning to Grid must let a second tap reopen the same selected block.
  await page.locator('.cell[data-row="0"][data-col="1"]').tap();await page.waitForFunction(()=>document.documentElement.classList.contains('phone-panel-open'));
  await page.locator(size.height<=360?'#close-parameters':'#phone-grid').tap();
  // Actual touch panning cannot select or move the block under the finger.
  const prior=await page.evaluate(()=>requests.filter(r=>r.action==='command').length);
  const box=await viewport.boundingBox(),cdp=await page.context().newCDPSession(page);
  await cdp.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[{x:box.x+180,y:box.y+70}]});
  for(let i=1;i<=5;i++)await cdp.send('Input.dispatchTouchEvent',{type:'touchMove',touchPoints:[{x:box.x+180-i*24,y:box.y+70}]});
  await cdp.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});await page.waitForTimeout(120);
  assert.equal(await page.evaluate(()=>requests.filter(r=>r.action==='command').length),prior);
  if(size.width<728)assert((await viewport.evaluate(e=>e.scrollLeft))>20,'Finger swipe must pan the chain');
  await cdp.detach();await viewport.evaluate(e=>e.scrollLeft=0);
  await page.locator('.cell[data-row="0"][data-col="1"]').tap();await page.locator('#phone-move-block').tap();
  await page.locator('.cell[data-row="0"][data-col="2"]').tap();await page.waitForFunction(()=>requests.some(r=>r.payload.action==='move'));
  const move=await page.evaluate(()=>requests.find(r=>r.payload.action==='move').payload);assert.equal(move.toCol,2);assert.equal(move.gestureContext.model,101);assert.equal(move.gestureContext.scene,0);assert.equal(move.gestureContext.connection,'phone-fixture');
  await page.locator('#phone-presets').tap();await page.locator('#search-presets').fill('preset 9');assert((await page.locator('#presets button').count())>0);await page.locator('#search-presets').fill('');await page.locator('#presets').evaluate(e=>e.scrollTop=700);const scroll=await page.locator('#presets').evaluate(e=>e.scrollTop);await page.waitForTimeout(500);assert.equal(await page.locator('#presets').evaluate(e=>e.scrollTop),scroll);
  await page.locator('#phone-more').tap();await page.getByRole('button',{name:'Connection & preferences',exact:true}).tap();assert.equal(await page.locator('#transport-mode option[value=usb]').count(),android?1:0);if(android){assert.equal(await page.locator('#transport-mode option[value=usb]').isDisabled(),false);assert.match(await page.locator('#direct-setup').textContent(),/Android device/);assert.doesNotMatch(await page.locator('#direct-setup').textContent(),/iPad|tablet/);}assert.equal(await page.locator('#found-bridges').count(),1);await page.locator('#connect-dialog .dialog-close').tap();
  await page.locator('#phone-grid').tap();await page.locator('#scenes button').nth(2).tap();await page.waitForFunction(()=>document.querySelector('#scenes .active').textContent==='C');
  await page.locator('#phone-live').tap();assert.equal(await page.locator('#gig-dialog').isVisible(),true);assert.equal(await page.locator('#gig-pads .gig-pad').count(),8);
  const live=await page.locator('#gig-dialog').boundingBox();assert(live.x>=0&&live.width<=size.width&&live.y>=0&&live.height<=size.height);
  await page.screenshot({path:`work/${android?'AndroidPhone11':'Phone61'}/live-${size.width}.png`});await page.locator('#gig-dialog .dialog-close').tap();
  assert.deepEqual(errors,[]);await page.close();
 }
 console.log((android?'Android: ':'iPhone: ')+'Seven phone sizes: focused controls, continuous edits, model browser, safe move cancellation, presets, preferences, scenes and Live fit; tablet UI remains separately tested.');
}finally{await browser.close();}})();
