/* Android presentation adapter. Shared phone.js and all iOS assets stay intact. */
'use strict';
window.addEventListener('DOMContentLoaded',()=>{
 const el=id=>document.getElementById(id);
 if(window.QCPadPhone){
  const modes=el('transport-mode');
  if(!modes.querySelector('[value="usb"]'))modes.add(new Option('Direct USB','usb'));
  modes.querySelector('[value="auto"]').textContent='Automatic · USB, then PedalBridge';
  el('device-search').querySelector('p').textContent='Checking USB and your saved PedalBridge connection.';
 }
 // The shared host text predates Android phones. Keep the connection guidance
 // accurate whenever Preferences refreshes it, without changing iPad copy.
 const direct=el('direct-setup');
 const describeUSB=()=>{
  for(const p of direct.querySelectorAll('p'))if(p.textContent.includes('your tablet and pedal'))p.textContent=p.textContent.replace('your tablet and pedal','your Android device and pedal');
 };
 new MutationObserver(describeUSB).observe(direct,{childList:true,subtree:true});
 describeUSB();
});
