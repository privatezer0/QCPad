import UIKit
import WebKit
import Security
import Network

final class Controller:UIViewController,WKScriptMessageHandler,WKNavigationDelegate,WKUIDelegate {
 var web:WKWebView!;var pairing:Pairing?;var bridge:BridgeClient?;var tunerActive=false
 var qaLabel:UILabel?
 #if DEBUG
 var qaMoveLabel:UILabel?;var qaMoveCount=0;var qaControlLabel:UILabel?;var qaControlCount=0
 #endif
 var diagnosticTimer:Timer?;let discovery=BridgeDiscovery()
 var mode=UserDefaults.standard.string(forKey:"QCPad.Transport") ?? "bridge"
 let nativeQueue=DispatchQueue(label:"QCPad.NativeEditor")
 func native(_ action:String,_ body:[String:Any])async throws->Any {
  let payload=try JSONSerialization.data(withJSONObject:body);let text=String(data:payload,encoding:.utf8)!
  let bundle=Bundle.main.bundlePath;let path=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("QCPad").path
  return try await withCheckedThrowingContinuation{continuation in nativeQueue.async{do {
   try FileManager.default.createDirectory(atPath:path,withIntermediateDirectories:true)
   guard let raw=CPNativeJSON(action,text,bundle,path) else{throw CPError("USB editor unavailable.")};defer{CPFree(raw)}
   let result=try JSONSerialization.jsonObject(with:Data(String(cString:raw).utf8))
   if let error=(result as? [String:Any])?["error"] as? String{throw CPError(error)}
   continuation.resume(returning:result)
  }catch{continuation.resume(throwing:error)}}}
 }
 override var supportedInterfaceOrientations:UIInterfaceOrientationMask{.landscape}
 override var prefersStatusBarHidden:Bool{true}
 override func viewDidLoad(){
  super.viewDidLoad();applyIdlePolicy();view.backgroundColor = .black
  let config=WKWebViewConfiguration();config.userContentController.add(self,name:"cortex");web=WKWebView(frame:.zero,configuration:config);web.allowsLinkPreview=false;web.scrollView.delaysContentTouches=false;web.navigationDelegate=self;web.uiDelegate=self;web.isOpaque=false;web.backgroundColor = .black;web.scrollView.isScrollEnabled=false;web.translatesAutoresizingMaskIntoConstraints=false;view.addSubview(web)
  NSLayoutConstraint.activate([web.leadingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.leadingAnchor),web.trailingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.trailingAnchor),web.topAnchor.constraint(equalTo:view.safeAreaLayoutGuide.topAnchor),web.bottomAnchor.constraint(equalTo:view.safeAreaLayoutGuide.bottomAnchor)])
  #if DEBUG
  if CommandLine.arguments.contains("--verify") {
   let label=UILabel(frame:CGRect(x:12,y:4,width:300,height:16));label.font = .systemFont(ofSize:10);label.textColor = .white;label.backgroundColor = .black;label.accessibilityIdentifier="qcpad-qa-connection";label.text="Waiting for live QC state";label.isUserInteractionEnabled=false;view.addSubview(label);qaLabel=label
  }
  if CommandLine.arguments.contains("--verify-spare-drag") {
   let label=UILabel(frame:CGRect(x:320,y:4,width:250,height:16));label.font = .systemFont(ofSize:10);label.textColor = .white;label.backgroundColor = .black;label.accessibilityIdentifier="qcpad-qa-move";label.text="Confirmed moves 0";label.isUserInteractionEnabled=false;view.addSubview(label);qaMoveLabel=label
  }
  if CommandLine.arguments.contains("--verify-spare-controls") {
   let label=UILabel(frame:CGRect(x:600,y:4,width:220,height:16));label.font = .systemFont(ofSize:10);label.textColor = .white;label.backgroundColor = .black;label.accessibilityIdentifier="qcpad-qa-controls";label.text="Confirmed controls 0";label.isUserInteractionEnabled=false;view.addSubview(label);qaControlLabel=label
  }
  #endif
  let query:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"CortexPad.Connection",kSecAttrAccount as String:"bridge",kSecReturnData as String:true]
  var item:CFTypeRef?;if SecItemCopyMatching(query as CFDictionary,&item)==errSecSuccess,let data=item as? Data {pairing=try? JSONDecoder().decode(Pairing.self,from:data);if let pairing{bridge=BridgeClient(pairing)}}


  NotificationCenter.default.addObserver(self,selector:#selector(applyIdlePolicy),name:UIApplication.willEnterForegroundNotification,object:nil)
  NotificationCenter.default.addObserver(self,selector:#selector(background),name:UIApplication.didEnterBackgroundNotification,object:nil)
  #if DEBUG
  let privatePair=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("PedalBridgePairing.txt")
  if CommandLine.arguments.contains("--pair-local-file"),let link=try? String(contentsOf:privatePair,encoding:.utf8),let p=try? Pairing(link:link){try? store(p);pairing=p;bridge=BridgeClient(p);try? FileManager.default.removeItem(at:privatePair)}
  #endif
  #if DEBUG
  if let at=CommandLine.arguments.firstIndex(of:"--helper-pin"),CommandLine.arguments.count>at+1 {
   let pin=CommandLine.arguments[at+1]
   Task{@MainActor in
    BluetoothEditorHub.shared.search()
    for _ in 0..<40 {
     for helper in BluetoothEditorHub.shared.helpers {
      if let info=try? await BluetoothEditorHub.shared.information(helper.id),info.pin==pin {
       _=try? await self.handle("chooseBluetooth",["id":helper.id.uuidString]);return
      }
     }
     try? await Task.sleep(nanoseconds:300_000_000)
    }
   }
  }
  #endif
  let index=Bundle.main.url(forResource:"index",withExtension:"html",subdirectory:"web")!;web.loadFileURL(index,allowingReadAccessTo:index.deletingLastPathComponent())
 }
 func webView(_ webView:WKWebView,didFinish navigation:WKNavigation!){
  #if DEBUG
  if CommandLine.arguments.contains("--verify-looper-spare") {Task{@MainActor in await self.verifyLooperSpare()};return}
  if CommandLine.arguments.contains("--verify-advanced-spare") {Task{@MainActor in await self.verifyAdvancedSpare()};return}
  if CommandLine.arguments.contains("--verify-routing-spare") {Task{@MainActor in await self.verifyRoutingSpare()};return}
  if CommandLine.arguments.contains("--verify-usb-fallback") {
   Task{@MainActor in
    let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
    var report:[String:Any]=[:]
    do {
     _=try await self.handle("transport",["mode":"usb"])
     try await Task.sleep(nanoseconds:2_000_000_000)
     let state=try await self.handle("state",[:]) as? [String:Any] ?? [:]
     report["directConnected"]=state["connected"] ?? false;report["runtimePlatform"]=state["runtimePlatform"] ?? "";report["networkRequired"]=state["networkRequired"] ?? true;report["transport"]=state["transport"] ?? "";report["message"]=state["message"] ?? ""
     _=try await self.handle("transport",["mode":"bridge"])
     let restored=try await self.handle("state",[:]) as? [String:Any] ?? [:];report["bridgeRestored"]=restored["connected"] ?? false
    }catch{report["error"]=error.localizedDescription;_ = try? await self.handle("transport",["mode":"bridge"])}
    try? FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
    try? JSONSerialization.data(withJSONObject:report,options:.prettyPrinted).write(to:folder.appendingPathComponent("usb-fallback.json"))
   }
  }
  guard CommandLine.arguments.contains("--verify") else{return}
  Task{@MainActor in
   let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
   do{
    try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
    for _ in 0..<40 {if (try? await web.evaluateJavaScript("window.CortexUI?.state.connected")) as? Bool == true {break};try await Task.sleep(nanoseconds:500_000_000)}
    _=try await web.evaluateJavaScript("document.querySelector('.cell:not(:empty)')?.click()")
    try await Task.sleep(nanoseconds:500_000_000)
    let result=try await web.callAsyncJavaScript("return {connected:window.CortexUI.state.connected,message:window.CortexUI.state.message,engine:window.CortexUI.state.engine,runtimePlatform:window.CortexUI.state.runtimePlatform,networkRequired:window.CortexUI.state.networkRequired,footer:document.getElementById('footer-status').textContent,transport:window.CortexUI.state.transport,width:innerWidth,height:innerHeight,bodyWidth:document.body.scrollWidth,bodyHeight:document.body.scrollHeight,gridCells:document.querySelectorAll('.cell').length,selected:document.getElementById('model-name').textContent,knobs:document.querySelectorAll('#knobs .parameter').length,parametersBottom:document.getElementById('parameters').getBoundingClientRect().bottom,native:!!window.webkit.messageHandlers.cortex,modeButtons:['stomp-mode','scene-mode','gig-footer','tuner'].map(id=>document.getElementById(id)?.textContent.trim()),gridUserSelect:getComputedStyle(document.getElementById('signal-grid')).webkitUserSelect,gridCallout:getComputedStyle(document.getElementById('signal-grid')).webkitTouchCallout};",arguments:[:],in:nil,contentWorld:.page)
    var report=result as? [String:Any] ?? [:];report["bridgeOnly"]=false;report["selectedTransport"]=mode;report["bridgeDiagnostics"]=await bridge?.diagnostics();report["appBuild"]=Bundle.main.object(forInfoDictionaryKey:"CFBundleVersion");report["idleTimerDisabled"]=UIApplication.shared.isIdleTimerDisabled;report["driverBundled"]=FileManager.default.fileExists(atPath:Bundle.main.bundlePath+"/SystemExtensions/com.privatezero.cortexpad.usbdriver.dext/com.privatezero.cortexpad.usbdriver");try JSONSerialization.data(withJSONObject:report,options:.prettyPrinted).write(to:folder.appendingPathComponent("layout.json"))
    let image=UIGraphicsImageRenderer(bounds:view.bounds).image{_ in view.drawHierarchy(in:view.bounds,afterScreenUpdates:true)};try image.pngData()?.write(to:folder.appendingPathComponent("grid.png"))
    _=try await web.evaluateJavaScript("document.getElementById('directory-tab').click()")
    try await Task.sleep(nanoseconds:200_000_000)
    let dir=UIGraphicsImageRenderer(bounds:view.bounds).image{_ in view.drawHierarchy(in:view.bounds,afterScreenUpdates:true)};try dir.pngData()?.write(to:folder.appendingPathComponent("directory.png"))
    _=try await web.evaluateJavaScript("document.getElementById('grid-tab').click()")
   }catch{try? error.localizedDescription.write(to:folder.appendingPathComponent("error.txt"),atomically:true,encoding:.utf8)}
  }
  #endif
 }
 #if DEBUG
 func verifyLooperSpare() async {
  let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
  try? FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
  do {
   let result=try await web.callAsyncJavaScript("""
    const checks=[];try {
     const delay=ms=>new Promise(r=>setTimeout(r,ms));
     async function until(test,seconds=40){const end=Date.now()+seconds*1000;while(!test()){if(Date.now()>end)throw Error('Check timed out');await delay(60);}}
     await until(()=>window.CortexUI?.state.connected);
     const start=structuredClone(presentation.confirmed);
     if(start.name!=='QCPad Looper Test')throw Error('Refusing a preset outside the authorized new spare');
     const block=start.rows.flatMap(r=>r.cells).find(b=>b.id===27000);if(!block)throw Error('Own spare has no Looper X');
     const settled=async()=>{await chain;await until(()=>!commandInFlight&&!presentation.pending.length&&!looperBusy);};
     const favorites=await api('command',{action:'librarySpecial',kind:'favorites'});
     if(favorites.entries.some(e=>e.folder===start.folder&&e.name===start.name))throw Error('Spare already favored; refuse to alter existing favorite');
     let original=null;
     try {
      selectCell(block.row,block.col);await settled();await openLooper();original=structuredClone(looperValue);
      if(original.state!==1||original.waiting)throw Error('Runtime is not the qualified stopped test baseline');
      const button=name=>[...document.querySelectorAll('.looper-switch')].find(b=>b.textContent===name);
      if(original.length){button('Play').click();await until(()=>!looperBusy&&looperValue.state===2,8);button('Stop').click();await until(()=>!looperBusy&&looperValue.state===1,8);checks.push('actual iPad Play/Stop on own test loop');}
      else if(!original.recordMomentary){button('Record').click();await until(()=>!looperBusy&&looperValue.state===5,8);button('Record').click();await until(()=>!looperBusy&&looperValue.state===1,8);checks.push('actual iPad Record arm/cancel');}
      button('Half Speed').click();await until(()=>!looperBusy&&looperValue.half!==original.half,8);
      button('Half Speed').click();await until(()=>!looperBusy&&looperValue.half===original.half,8);checks.push('actual Half Speed toggle and restore');
      document.getElementById('text-dialog').close();await openLibrarian(start.folder);
      const favorite=[...document.querySelectorAll('.library-item button')].find(b=>b.getAttribute('aria-label')==='Favorite '+start.name);if(!favorite)throw Error('Favorite button missing');favorite.click();await settled();
      await openLibrarySpecial('favorites');const row=[...document.querySelectorAll('.library-special-item')].find(r=>r.firstChild.textContent.includes(start.name));if(!row)throw Error('Favorite not read back');row.lastChild.click();await until(()=>document.getElementById('text-title').textContent==='FAVORITES'&&document.querySelector('.library-items')&&![...document.querySelectorAll('.library-special-item')].some(r=>r.firstChild.textContent.includes(start.name)));await settled();
      const after=await api('command',{action:'librarySpecial',kind:'favorites'});const canonical=x=>JSON.stringify(x.entries.map(e=>[e.name,e.folder,e.folderName,!!e.factory]).sort((a,b)=>JSON.stringify(a).localeCompare(JSON.stringify(b))));if(canonical(after)!==canonical(favorites))throw Error('Original favorites list differs ('+favorites.entries.length+'/'+after.entries.length+')');checks.push('actual librarian Favorite add/remove and full list restore');
      await openLibrarySpecial('recents');checks.push('actual Recents read');await openIRLibrary();checks.push('actual IR library read');
      return {passed:true,checks,width:innerWidth,bodyWidth:document.body.scrollWidth};
     }finally {
      stopLooper();const live=await api('command',{action:'looperState'});
      if(live.state===5)await command({action:'looperControl',control:'record',row:live.row,col:live.col,loopSignature:live.signature});
      if(original){const current=await api('command',{action:'looperState'});if(current.half!==original.half)await command({action:'looperControl',control:'half',row:current.row,col:current.col,loopSignature:current.signature});}
      const current=await api('command',{action:'librarySpecial',kind:'favorites'});if(current.entries.some(e=>e.folder===start.folder&&e.name===start.name))await command({action:'libraryFavorite',folder:start.folder,index:start.position,name:start.name,favorite:false});
      await command({action:'recall',folder:start.folder,position:start.position,discard:true});
     }
    }catch(e){return {passed:false,checks,error:String(e),stack:String(e.stack)}}
    """,arguments:[:],in:nil,contentWorld:.page)
   var report=result as? [String:Any] ?? [:];report["build"]=Bundle.main.object(forInfoDictionaryKey:"CFBundleVersion");report["date"]=ISO8601DateFormatter().string(from:Date())
   try JSONSerialization.data(withJSONObject:report,options:.prettyPrinted).write(to:folder.appendingPathComponent("looper-controls.json"))
  }catch{try? error.localizedDescription.write(to:folder.appendingPathComponent("looper-controls-error.txt"),atomically:true,encoding:.utf8)}
 }
 func verifyAdvancedSpare() async {
  let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
  try? FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
  do {
   let result=try await web.callAsyncJavaScript("""
    try {
     const delay=ms=>new Promise(r=>setTimeout(r,ms));
     async function until(test){const end=Date.now()+45000;while(!test()){if(Date.now()>end)throw Error('Check timed out');await delay(80);}}
     await until(()=>window.CortexUI?.state.connected);
     const start=structuredClone(presentation.confirmed),checks=[];
     if(start.name!=='QCPad Advanced Test')throw Error('Refusing a preset outside the authorized new spare');
     const settled=async()=>{await until(()=>!commandInFlight&&!presentation.pending.length);await chain;await delay(150);};
     const first=start.rows.flatMap(r=>r.cells)[0];if(!first)throw Error('Spare has no test model');
     try {
      selectCell(first.row,first.col);await settled();
      document.getElementById('bypass-scenes').click();await settled();
      if(selected().bypassFollowsScenes===first.bypassFollowsScenes)throw Error('Scene bypass did not confirm');checks.push('block Scene bypass via real DOM button');
      document.getElementById('bypass-scenes').click();await settled();
      if(selected().bypassFollowsScenes!==first.bypassFollowsScenes)throw Error('Scene bypass restore failed');
      await copySelected();await settled();if(!state.clipboard?.token)throw Error('Clipboard missing');checks.push('native deep block clipboard');
      const empty=start.rows.flatMap(r=>Array.from({length:8},(_,col)=>({row:r.row,col}))).find(c=>!start.rows.flatMap(r=>r.cells).some(b=>b.row===c.row&&b.col===c.col));
      document.getElementById('text-dialog').close();selectCell(empty.row,empty.col);await settled();await pasteSelected();await settled();
      if(selected()?.id!==first.id)throw Error('Pasted model not confirmed');checks.push('paste into empty cell with native preservation readback');
      await openMetronome();if(!metronomeInfo.parameters.length)throw Error('Metronome controls missing');checks.push('preset metronome controls read');document.getElementById('text-dialog').close();
      await openLibrarian(start.folder);if(!libraryData.entries.some(e=>e.name===start.name))throw Error('Spare missing in librarian');checks.push('targeted native librarian read');document.getElementById('text-dialog').close();
      await openCalibration(1);if(calibrationValue.plugged)throw Error('Unexpected connected expression pedal; do not calibrate unattended');if(!document.querySelector('.calibration-editor > button:last-child').disabled)throw Error('Unqualified save exposed');checks.push('absent pedal disables calibration');document.getElementById('text-dialog').close();
      return {passed:true,checks,width:innerWidth,bodyWidth:document.body.scrollWidth};
     }finally{await settled();await command({action:'recall',folder:start.folder,position:start.position,discard:true});}
    }catch(e){return {passed:false,error:String(e),stack:String(e.stack)}}
    """,arguments:[:],in:nil,contentWorld:.page)
   var report=result as? [String:Any] ?? [:];report["build"]=Bundle.main.object(forInfoDictionaryKey:"CFBundleVersion");report["date"]=ISO8601DateFormatter().string(from:Date())
   try JSONSerialization.data(withJSONObject:report,options:.prettyPrinted).write(to:folder.appendingPathComponent("advanced-controls.json"))
  }catch{try? error.localizedDescription.write(to:folder.appendingPathComponent("advanced-controls-error.txt"),atomically:true,encoding:.utf8)}
 }
 func verifyRoutingSpare() async {
  let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
  try? FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
  do {
   let result=try await web.callAsyncJavaScript("""
    try {
    const delay=ms=>new Promise(r=>setTimeout(r,ms));
    async function until(test){const end=Date.now()+45000;while(!test()){if(Date.now()>end)throw Error('Check timed out');await delay(80);}}
    await until(()=>window.CortexUI?.state.connected);
    const start=structuredClone(presentation.confirmed);
    if(start.name!=='QCPad Editor Test')throw Error('Refusing to edit a preset outside the authorized spare');
    const output=start.rows.find(r=>r.row===0)?.controls?.output?.parameters.find(p=>p.index===0);
    if(!output||Math.abs(output.real)>.001)throw Error('Refusing a different output baseline');
    let originalEQ=null,originalIO=null,checks=[];
    const settled=async()=>{await until(()=>!eqBusy&&!physicalBusy&&!physicalQueue.size&&!laneJobs.size&&!commandInFlight&&!presentation.pending.length);await delay(120);};
    async function setSlider(label,value){const element=document.querySelector(label);if(!element||element.disabled)throw Error('Control unavailable');element.value=value;element.dispatchEvent(new Event('input',{bubbles:true}));await settled();}
    try {
     routing(0,'output');await setSlider('.lane-controls input[aria-label="VOLUME"]',-.5);
     if(Math.abs(presentation.confirmed.rows.find(r=>r.row===0).controls.output.parameters.find(p=>p.index===0).real+.5)>.04)throw Error('Output attenuation not confirmed');checks.push('row volume attenuation');
     await setSlider('.lane-controls input[aria-label="VOLUME"]',0);checks.push('row volume restored');document.getElementById('text-dialog').close();
     await openGlobalEQ();await until(()=>!!eqState);originalEQ=structuredClone(eqConfirmed);
     if(Math.abs(originalEQ.bands[0].gain)>.001||!originalEQ.bypassed)throw Error('Refusing a different Global EQ baseline');
     await setSlider('#eq-value-gain',-.1);if(Math.abs(eqConfirmed.bands[0].gain+.1)>.001)throw Error('EQ gain not confirmed');checks.push('EQ gain attenuation');
     await setSlider('#eq-value-gain',0);if(eqConfirmed.signature!==originalEQ.signature)throw Error('Complete EQ restoration differs');checks.push('complete EQ restored');document.getElementById('text-dialog').close();
     await openPhysicalIO();await until(()=>!!physicalState);originalIO=structuredClone(physicalConfirmed);
     physicalPort={kind:'phones',id:0};renderPhysicalIO();const phones=originalIO.ports.find(p=>p.kind==='phones').controls.find(c=>c.field==='level');
     await setSlider('.physical-controls input[aria-label="LEVEL"]',phones.value-.2);if(Math.abs(physicalConfirmed.ports.find(p=>p.kind==='phones').controls.find(c=>c.field==='level').value-(phones.value-.2))>.001)throw Error('Phones level not confirmed');checks.push('physical headphones attenuation');
     await setSlider('.physical-controls input[aria-label="LEVEL"]',phones.value);if(physicalConfirmed.signature!==originalIO.signature)throw Error('Complete physical I/O restoration differs');checks.push('complete physical I/O restored');
     return {passed:true,checks,bodyWidth:document.body.scrollWidth,width:innerWidth,modalWidth:document.getElementById('text-dialog').clientWidth,modalScrollWidth:document.getElementById('text-dialog').scrollWidth};
    } finally {
     await settled();
     if(originalEQ&&Math.abs(originalEQ.bands[0].gain)<.001){const current=await api('command',{action:'globalEQ'});if(Math.abs(current.bands[0].gain)>.001)await command({action:'globalEQSet',band:0,field:'gain',value:0,eqSignature:current.signature});}
     if(originalIO){const current=await api('command',{action:'physicalIO'});if(current.signature!==originalIO.signature){const phones=originalIO.ports.find(p=>p.kind==='phones').controls.find(c=>c.field==='level');await command({action:'physicalIOSet',kind:'phones',port:0,field:'level',value:phones.value,ioSignature:current.signature});}}
     await poll();await command({action:'recall',folder:start.folder,position:start.position});
    }
    }catch(e){return {passed:false,error:String(e),stack:String(e.stack)}}
    """,arguments:[:],in:nil,contentWorld:.page)
   try JSONSerialization.data(withJSONObject:result,options:.prettyPrinted).write(to:folder.appendingPathComponent("routing-controls.json"))
   let image=UIGraphicsImageRenderer(bounds:view.bounds).image{_ in view.drawHierarchy(in:view.bounds,afterScreenUpdates:true)};try image.pngData()?.write(to:folder.appendingPathComponent("routing-eq-io.png"))
  }catch{let detail=(error as NSError).userInfo["WKJavaScriptExceptionMessage"] as? String ?? error.localizedDescription;try? detail.write(to:folder.appendingPathComponent("routing-controls-error.txt"),atomically:true,encoding:.utf8)}
 }
 #endif
 @objc func applyIdlePolicy(){UIApplication.shared.isIdleTimerDisabled=UserDefaults.standard.object(forKey:"KeepScreenAwake") as? Bool ?? true}
 func store(_ p:Pairing)throws{let data=try JSONEncoder().encode(p);let query:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"CortexPad.Connection",kSecAttrAccount as String:"bridge"];let status=SecItemUpdate(query as CFDictionary,[kSecValueData as String:data] as CFDictionary);if status==errSecItemNotFound{var add=query;add[kSecValueData as String]=data;add[kSecAttrAccessible as String]=kSecAttrAccessibleWhenUnlockedThisDeviceOnly;guard SecItemAdd(add as CFDictionary,nil)==errSecSuccess else{throw CPError("Could not save pairing securely.")}}else if status != errSecSuccess{throw CPError("Could not save pairing securely.")}}
 func handle(_ action:String,_ body:[String:Any]) async throws -> Any {
  switch action {
  case "configuration":return ["paired":pairing != nil,"mode":mode,"host":pairing?.host ?? "","helper":pairing.map{"PedalBridge · "+String($0.pin.prefix(4))} ?? ""] as [String:Any]
  case "transport":
   guard let value=body["mode"] as? String,["usb","bridge"].contains(value) else{throw CPError("Choose USB or PedalBridge.")}
   if mode=="usb",value != mode{_ = try await native("stop",[:])}
   if let bridge{await bridge.stop()};bridge=pairing.map{BridgeClient($0)};mode=value;UserDefaults.standard.set(value,forKey:"QCPad.Transport");return ["ok":true]
  case "bluetoothHelpers":
   BluetoothEditorHub.shared.search();try await Task.sleep(nanoseconds:3_000_000_000)
   return BluetoothEditorHub.shared.helpers.map{["id":$0.id.uuidString,"name":$0.name]}
  case "chooseBluetooth":
   guard let text=body["id"] as? String,let id=UUID(uuidString:text) else{throw CPError("Choose a nearby PedalBridge.")}
   let info=try await BluetoothEditorHub.shared.information(id)
   let p=Pairing(host:id.uuidString,port:info.psm,pin:info.pin,token:String(repeating:"0",count:40))
   let client=BridgeClient(p);try await client.refreshToken();let saved=await client.pair;try store(saved)
   if mode=="usb"{_ = try await native("stop",[:])};if let bridge{await bridge.stop()}
   pairing=saved;bridge=client;mode="bridge";UserDefaults.standard.set(mode,forKey:"QCPad.Transport");BluetoothEditorHub.shared.stopSearch();return ["ok":true]
  case "bridgeSettings":
   guard let bridge else{throw CPError("Choose PedalBridge first.")};return try await bridge.settings(body)
  case "discover":return await discovery.search()
  case "dashboard":
   guard let id=body["id"] as? String,let row=discovery.rows.first(where:{$0["id"] as? String==id}),let host=row["host"] as? String,let port=row["dashboard"] as? Int else{throw CPError("Find this helper again before opening its dashboard.")}
   var u=URLComponents();u.scheme="https";u.host=host;u.port=port;guard let url=u.url else{throw CPError("Invalid helper address.")};await UIApplication.shared.open(url);return ["ok":true]
  case "configure":
   guard let link=body["link"] as? String else{throw CPError("Paste your private PedalBridge pairing link.")};let p=try Pairing(link:link);try store(p);if let bridge{await bridge.stop()};pairing=p;bridge=BridgeClient(p);return ["ok":true]
  case "disconnect":if let bridge{await bridge.stop()};return ["ok":true]
  case "state","catalog","captures","command":
   if action=="command",body["action"] as? String=="tuner"{tunerActive=body["shown"] as? Bool ?? false}
   if mode=="usb"{let result=try await native(action,body);guard mode=="usb" else{throw CPError("Transport changed. Refresh before editing.")};return result}
   guard let bridge else{if action=="state"{return ["connected":false,"transport":"bridge","rows":[],"message":"Choose a nearby PedalBridge in Connection settings."] as [String:Any]};throw CPError("Choose PedalBridge first.")}
   let result=try await bridge.request(action,body)
   if let snapshot=result as? [String:Any],snapshot["rows"] != nil{qaLabel?.text=snapshot["connected"] as? Bool==true ? "Connected via PedalBridge":"Disconnected"}
   guard mode=="bridge",self.bridge === bridge else{throw CPError("PedalBridge connection changed. Refresh before editing.")}
   #if DEBUG
   if action=="command",body["action"] as? String=="move",let snapshot=result as? [String:Any],snapshot["rows"] != nil,qaMoveLabel != nil{qaMoveCount+=1;qaMoveLabel?.text="Confirmed moves \(qaMoveCount)"}
   if action=="command",let operation=body["action"] as? String,["laneParameter","globalEQSet"].contains(operation),qaControlLabel != nil{qaControlCount+=1;qaControlLabel?.text="Confirmed controls \(qaControlCount)"}
   #endif
   return result
  default:throw CPError("Unsupported request.")
  }
 }
 func userContentController(_ userContentController:WKUserContentController,didReceive message:WKScriptMessage){
  guard message.frameInfo.isMainFrame,message.frameInfo.request.url?.isFileURL == true,let b=message.body as? [String:Any],let id=b["id"] as? Int,let action=b["action"] as? String else{return}
  Task{@MainActor in var result:Any;do{result=try await handle(action,b["payload"] as? [String:Any] ?? [:])}catch{if action=="state"{qaLabel?.text="Disconnected"};result=["error":error.localizedDescription]};if let data=try? JSONSerialization.data(withJSONObject:result,options:[.fragmentsAllowed]),let json=String(data:data,encoding:.utf8){web.evaluateJavaScript("window.CortexNative.reply(\(id),\(json))",completionHandler:nil)}}
 }
 @objc func background(){guard tunerActive else{return};Task{
  var body:[String:Any]=["action":"tuner","shown":false]
  if mode=="usb",let snapshot=try? await native("state",[:]) as? [String:Any]{var context:[String:Any]=[:];for key in ["folder","position","scene"]{context[key]=snapshot[key]};context["connection"]=snapshot["_connectionID"];body["context"]=context}
  _ = try? await handle("command",body)
 }}
 func webView(_ webView:WKWebView,decidePolicyFor action:WKNavigationAction,decisionHandler:@escaping(WKNavigationActionPolicy)->Void){decisionHandler(action.request.url?.isFileURL == true ? .allow:.cancel)}
 func webView(_ webView:WKWebView,runJavaScriptConfirmPanelWithMessage message:String,initiatedByFrame frame:WKFrameInfo,completionHandler:@escaping(Bool)->Void){let a=UIAlertController(title:"QCPad",message:message,preferredStyle:.alert);a.addAction(UIAlertAction(title:"Cancel",style:.cancel){_ in completionHandler(false)});a.addAction(UIAlertAction(title:"Continue",style:.default){_ in completionHandler(true)});present(a,animated:true)}
 func webView(_ webView:WKWebView,runJavaScriptTextInputPanelWithPrompt prompt:String,defaultText:String?,initiatedByFrame frame:WKFrameInfo,completionHandler:@escaping(String?)->Void){let a=UIAlertController(title:"QCPad",message:prompt,preferredStyle:.alert);a.addTextField{$0.text=defaultText};a.addAction(UIAlertAction(title:"Cancel",style:.cancel){_ in completionHandler(nil)});a.addAction(UIAlertAction(title:"OK",style:.default){_ in completionHandler(a.textFields?.first?.text)});present(a,animated:true)}
}
@main final class App:UIResponder,UIApplicationDelegate {
 var window:UIWindow?
 func application(_ application:UIApplication,didFinishLaunchingWithOptions:[UIApplication.LaunchOptionsKey:Any]?=nil)->Bool{window=UIWindow(frame:UIScreen.main.bounds);window?.rootViewController=Controller();window?.makeKeyAndVisible();return true}
}

// Discovery provides locations only. Pairing still requires the private pin/token.
@MainActor final class BridgeDiscovery:NSObject,@preconcurrency NetServiceBrowserDelegate,@preconcurrency NetServiceDelegate {
 let browser=NetServiceBrowser();var services:[NetService]=[];var rows:[[String:Any]]=[];var generation=UUID()
 override init(){super.init();browser.delegate=self}
 func search()async->[[String:Any]] {generation=UUID();let run=generation;browser.stop();services.forEach{$0.stop()};services=[];rows=[];browser.searchForServices(ofType:"_pedalbridge._tcp.",inDomain:"local.");try? await Task.sleep(nanoseconds:3_000_000_000);guard run==generation else{return []};browser.stop();services.forEach{$0.stop()};return rows}
 func netServiceBrowser(_ browser:NetServiceBrowser,didFind service:NetService,moreComing:Bool){services.append(service);service.delegate=self;service.resolve(withTimeout:2)}
 func netServiceDidResolveAddress(_ s:NetService){guard let host=s.hostName,host.range(of:"^[A-Za-z0-9.-]+$",options:.regularExpression) != nil,s.port>0,s.port<65536 else{return};let id=s.name+"|"+host+"|"+String(s.port);guard !rows.contains(where:{$0["id"] as? String==id}) else{return};var row:[String:Any]=["id":id,"name":s.name,"host":host,"port":s.port];if let data=s.txtRecordData(),let raw=NetService.dictionary(fromTXTRecord:data)["dashboard"],let text=String(data:raw,encoding:.utf8),let port=Int(text),1...65535 ~= port{row["dashboard"]=port};rows.append(row)}
}
