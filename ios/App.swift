import UIKit
import WebKit
import Security
import Network
import UniformTypeIdentifiers
import CryptoKit

final class Controller:UIViewController,WKScriptMessageHandler,WKNavigationDelegate,WKUIDelegate {
 var web:WKWebView!;var pairing:Pairing?;var bridge:BridgeClient?;var tunerActive=false
 var qaLabel:UILabel?
 #if DEBUG
 var qaFinishButton:UIButton?;var qaFinishing=false
 var qaObservationPaused=false
 var qaDirectInfo:[String:Any]?;var qaDirectKnobs=0;var qaDirectSliders=0;var qaDirectName:UILabel?;var qaDirectGeometry:UILabel?
 var qaPresetDocumentURL:URL?
 var qaIRDocumentURL:URL?
 var qaMoveLabel:UILabel?;var qaMoveCount=0;var qaControlLabel:UILabel?;var qaControlCount=0
 #endif
 var documentCompletion:CheckedContinuation<[String:Any],Error>?;var documentKind=""
 var diagnosticTimer:Timer?;let discovery=BridgeDiscovery()
 var mode=UserDefaults.standard.string(forKey:"QCPad.Transport") ?? "bridge"
 var preferredRouteTask:Task<Void,Never>?
 var reportedTransport:String?
 var activeCommands=0
 var lastUSBCheck=Date.distantPast
 var choosingHelper=false
 var helperRecovery:Task<Void,Never>?
 var lastHelperSearch=Date.distantPast
 var connectionChoiceRevision=0
 func findReadyHelperIfAutomatic(){
  guard mode=="bridge",activeCommands==0,!choosingHelper,helperRecovery==nil,
   (UserDefaults.standard.string(forKey:"QCPad.TransportPreference") ?? "auto")=="auto",
   Date().timeIntervalSince(lastHelperSearch)>10 else{return}
  lastHelperSearch=Date();let revision=connectionChoiceRevision,preferred=pairing?.pin,expectedDevice=UserDefaults.standard.string(forKey:"QCPad.QCDeviceIdentity")
  helperRecovery=Task{@MainActor in
   defer{helperRecovery=nil}
   let hub=BluetoothEditorHub.shared;hub.search()
   try? await Task.sleep(nanoseconds:2_000_000_000)
   var choices:[String:Pairing]=[:],available:[AutomaticHelperChoice.Availability]=[]
   for helper in hub.helpers.prefix(4){
    guard !Task.isCancelled else{return}
    guard connectionChoiceRevision==revision,mode=="bridge",activeCommands==0 else{hub.stopSearch();return}
    guard let info=try? await hub.information(helper.id) else{continue}
    guard !Task.isCancelled,connectionChoiceRevision==revision,!choosingHelper else{return}
    let p=Pairing(host:helper.id.uuidString,port:info.psm,pin:info.pin,token:String(repeating:"0",count:40))
    let probe=BridgeClient(p)
    if let status=try? await probe.settings([:]),let qc=status["quadCortex"] as? [String:Any]{
     choices[info.pin]=p
     available.append(.init(identity:info.pin,connected:qc["connected"] as? Bool==true,blocked:qc["blocked"] as? Bool==true,device:qc["device"] as? String ?? ""))
    }
    await probe.stop()
   }
   hub.stopSearch()
   guard connectionChoiceRevision==revision,mode=="bridge",activeCommands==0,
    (UserDefaults.standard.string(forKey:"QCPad.TransportPreference") ?? "auto")=="auto",
    let identity=AutomaticHelperChoice.pick(automatic:true,preferred:preferred,expectedDevice:expectedDevice,available:available),let p=choices[identity] else{return}
   let next=BridgeClient(p,expectedDevice:expectedDevice)
   do{
    try await next.refreshToken()
    guard connectionChoiceRevision==revision,mode=="bridge",activeCommands==0 else{await next.stop();return}
    let saved=await next.pair
    if let bridge{await bridge.stop()}
    guard connectionChoiceRevision==revision,mode=="bridge",activeCommands==0,
     (UserDefaults.standard.string(forKey:"QCPad.TransportPreference") ?? "auto")=="auto" else{await next.stop();return}
    try store(saved)
    pairing=saved;bridge=next
   }catch{await next.stop()}
  }
 }
 // Called only by idle state/configuration reads, never by a write or its retry.
 func preferAttachedUSB() async {
  guard activeCommands==0 else{return}
  guard (UserDefaults.standard.string(forKey:"QCPad.TransportPreference") ?? "auto")=="auto" else{return}
  #if !QCPAD_STORE
  if let pending=preferredRouteTask {await pending.value;return}
  guard Date().timeIntervalSince(lastUSBCheck)>1 else{return}
  lastUSBCheck=Date()
  let pending=Task{@MainActor in
   guard let raw=CPDriverStatusJSON() else{return}
   let data=Data(String(cString:raw).utf8);CPFree(raw)
   guard let status=try? JSONSerialization.jsonObject(with:data) as? [String:Any] else{return}
   let midi=(status["quadMIDIDestinations"] as? [[String:Any]] ?? []).contains{$0["online"] as? Bool==true}
   // Presence is not proof of editor readiness: USB errors still explain driver enablement.
   let attached=(status["quadUSBDeviceCount"] as? Int ?? 0)>0 || status["driverServicePresent"] as? Bool==true || midi
   let next=attached ? "usb":"bridge"
   guard next != mode else{return}
   do {
    if mode=="usb"{_ = try await native("stop",[:])}
    if let bridge{await bridge.stop()}
    bridge=pairing.map{BridgeClient($0)};mode=next
   } catch { /* Do not leave a USB worker that is still stopping for another route. */ }
  }
  preferredRouteTask=pending;await pending.value;preferredRouteTask=nil
  #endif
 }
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
 override var supportedInterfaceOrientations:UIInterfaceOrientationMask{UIDevice.current.userInterfaceIdiom == .phone ? .allButUpsideDown:.landscape}
 override var prefersStatusBarHidden:Bool{UIDevice.current.userInterfaceIdiom != .phone}
 override var preferredStatusBarStyle:UIStatusBarStyle{.lightContent}
 override func viewDidLoad(){
  super.viewDidLoad();
  #if QCPAD_STORE
  mode="bridge"
  #endif
  #if DEBUG && !QCPAD_STORE
  if ["--verify-direct-usb","--verify-direct-controls","--recover-direct-controls"].contains(where:CommandLine.arguments.contains) {mode="usb"}
  #endif
  applyIdlePolicy();view.backgroundColor = .black
  let config=WKWebViewConfiguration();config.userContentController.add(self,name:"cortex")
  if UIDevice.current.userInterfaceIdiom == .phone {config.userContentController.addUserScript(WKUserScript(source:"window.QCPadPhone=true;document.documentElement?.classList.add(\"qcpad-phone\");",injectionTime:.atDocumentStart,forMainFrameOnly:true))}
  #if DEBUG
  if CommandLine.arguments.contains("--observe-panel") {
   config.userContentController.addUserScript(WKUserScript(source:"window.CortexPanelDiagnostics=true;",injectionTime:.atDocumentStart,forMainFrameOnly:true))
  }
  if CommandLine.arguments.contains("--verify-local-controls") {
   let script="""
   const fixtureSetItem=Storage.prototype.setItem;Storage.prototype.setItem=function(k,v){if(k!=="qcpad.controlView")return fixtureSetItem.call(this,k,v);};
   window.localControlFixture={connected:true,transport:'usb',firmware:'4.1.1',folder:'/synthetic/user',position:255,slot:'32H',name:'Local Controls Fixture',dirty:false,scene:0,rows:Array.from({length:4},(_,row)=>({row,input:row===0?1:0,output:row===0?3:0,cells:row===0?[{row,col:1,id:101,name:'Test Amp',category:'AMP',bypassed:false,parameters:[{index:0,name:'Gain',minimum:0,maximum:10,real:5,wire:.5,display:'5',editable:true}]}]:[]})),directory:[],stomps:[]};
   window.CortexTestAPI=async(action,payload)=>{
    const f=window.localControlFixture;
    if(action==='configuration')return {paired:true,mode:'usb',directAvailable:true};
    if(action==='state')return structuredClone(f);
    if(action==='catalog')return [];
    if(action==='command'){
     if(payload.action!=='parameter')throw Error('Only local fixture parameters allowed');
     const p=f.rows[0].cells[0].parameters[0];p.real=payload.value;p.wire=payload.value/10;p.display=payload.value.toFixed(3);
     window.webkit.messageHandlers.cortex.postMessage({id:-1,action:'localControlValue',payload:{value:p.real}});
     return structuredClone(f);
    }
    return [];
   };
   """
   config.userContentController.addUserScript(WKUserScript(source:script,injectionTime:.atDocumentStart,forMainFrameOnly:true))
  }
  #endif
  web=WKWebView(frame:.zero,configuration:config);web.allowsLinkPreview=false;web.scrollView.delaysContentTouches=false;web.navigationDelegate=self;web.uiDelegate=self;web.isOpaque=false;web.backgroundColor = .black;web.scrollView.isScrollEnabled=false;web.translatesAutoresizingMaskIntoConstraints=false;view.addSubview(web)
  NSLayoutConstraint.activate([web.leadingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.leadingAnchor),web.trailingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.trailingAnchor),web.topAnchor.constraint(equalTo:view.safeAreaLayoutGuide.topAnchor),web.bottomAnchor.constraint(equalTo:view.safeAreaLayoutGuide.bottomAnchor)])
  #if DEBUG
  if CommandLine.arguments.contains("--verify-direct-controls") {
   let stage=UILabel(frame:CGRect(x:12,y:4,width:240,height:20));stage.text="Preparing USB spare";stage.accessibilityIdentifier="qcpad-direct-stage";stage.textColor = .white;stage.backgroundColor = .black;view.addSubview(stage);qaLabel=stage
   let value=UILabel(frame:CGRect(x:255,y:4,width:200,height:20));value.text="0/0";value.accessibilityIdentifier="qcpad-direct-confirmed";value.textColor = .white;value.backgroundColor = .black;view.addSubview(value);qaControlLabel=value
   let name=UILabel(frame:CGRect(x:460,y:4,width:170,height:20));name.accessibilityIdentifier="qcpad-direct-name";name.textColor = .white;name.backgroundColor = .black;view.addSubview(name);qaDirectName=name
   let geometry=UILabel(frame:CGRect(x:860,y:4,width:120,height:20));geometry.accessibilityIdentifier="qcpad-direct-geometry";geometry.textColor = .white;geometry.backgroundColor = .black;view.addSubview(geometry);qaDirectGeometry=geometry
   let finish=UIButton(type:.system);finish.frame=CGRect(x:650,y:0,width:200,height:28);finish.setTitle("Finish USB test",for:.normal);finish.accessibilityIdentifier="qcpad-direct-finish";finish.addAction(UIAction{[weak self] _ in Task{@MainActor in await self?.finishDirectControls()}},for:.touchUpInside);view.addSubview(finish);qaFinishButton=finish
  }
  if CommandLine.arguments.contains("--verify-local-controls") {
   let label=UILabel(frame:CGRect(x:12,y:4,width:240,height:20));label.text="5.000";label.accessibilityIdentifier="qcpad-local-value";label.backgroundColor = .black;label.textColor = .white;view.addSubview(label);qaControlLabel=label
  }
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
  if CommandLine.arguments.contains("--observe-panel") {
   Task{@MainActor [weak self] in
    guard let self else{return}
    let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
    try? FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
    for _ in 0..<2400 {
     if let value=try? await self.web.evaluateJavaScript("({events:window.CortexUI?.panelEvents||[],selected:window.CortexUI?.selection||null,connected:!!window.CortexUI?.state.connected,panelHidden:document.getElementById('parameters').hidden})"),let data=try? JSONSerialization.data(withJSONObject:value) {
      try? data.write(to:folder.appendingPathComponent("panel-events.json"),options:.atomic)
     }
     try? await Task.sleep(nanoseconds:250_000_000)
    }
   }
  }
  if CommandLine.arguments.contains("--verify-auto-helper-recovery") {Task{@MainActor in await self.verifyAutoHelperRecovery()};return}
  if CommandLine.arguments.contains("--verify-route-smoke") {Task{@MainActor in
   if CommandLine.arguments.contains("--verify-direct-controls"){await self.prepareDirectControls()}
   await self.verifyRouteSmoke()
  };return}
  if CommandLine.arguments.contains("--verify-direct-regression") {Task{@MainActor in await self.verifyDirectRegression()};return}
  if CommandLine.arguments.contains("--recover-direct-controls") {Task{@MainActor in await self.recoverDirectControls()};return}
  if CommandLine.arguments.contains("--verify-direct-controls") {Task{@MainActor in await self.prepareDirectControls()};return}
  if CommandLine.arguments.contains("--verify-direct-usb") {Task{@MainActor in await self.verifyDirectUSB()};return}
  if CommandLine.arguments.contains("--verify-ir-files") {Task{@MainActor in await self.verifyIRFiles()};return}
  if CommandLine.arguments.contains("--verify-file-pickers") {Task{@MainActor in await self.verifyFilePickers()};return}
  if CommandLine.arguments.contains("--verify-import-sounds") {Task{@MainActor in await self.verifyImportSounds()};return}
  if CommandLine.arguments.contains("--verify-dependency-note") {Task{@MainActor in await self.verifyDependencyNote()};return}
  if CommandLine.arguments.contains("--verify-block-menu") {Task{@MainActor in await self.verifyBlockMenu()};return}
  if CommandLine.arguments.contains("--verify-captures-spare") {Task{@MainActor in await self.verifyCapturesSpare()};return}
  if CommandLine.arguments.contains("--verify-bulk-spare") {Task{@MainActor in await self.verifyBulkSpare()};return}
  if CommandLine.arguments.contains("--verify-librarian-spare") {Task{@MainActor in await self.verifyLibrarianSpare()};return}
  if CommandLine.arguments.contains("--verify-file-spare") {Task{@MainActor in await self.verifyFileSpare()};return}
  if CommandLine.arguments.contains("--verify-two-track-spare") {Task{@MainActor in await self.verifyTwoTrackSpare()};return}
  if CommandLine.arguments.contains("--verify-punch-spare") {Task{@MainActor in await self.verifyPunchSpare()};return}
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
 func saveFeatureReport(_ file:String,_ body:String) async {
  let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
  try? FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
  do{
   let result=try await web.callAsyncJavaScript(body,arguments:[:],in:nil,contentWorld:.page)
   var report=result as? [String:Any] ?? [:];report["build"]=Bundle.main.object(forInfoDictionaryKey:"CFBundleVersion");report["date"]=ISO8601DateFormatter().string(from:Date())
   if file=="ir-files",let url=qaIRDocumentURL{
    let local=try readIRDocument(url);let pick=Task{try await self.pickPresetDocument(ir:true)};try await Task.sleep(nanoseconds:1_000_000_000);report["systemWAVPickerPresented"]=presentedViewController is UIDocumentPickerViewController
    if let picker=presentedViewController as? UIDocumentPickerViewController{documentPicker(picker,didPickDocumentsAt:[url]);dismiss(animated:false)}else{finishDocument(.success(["cancelled":true]))};let picked=try await pick.value;report["systemWAVPickerChecksumMatches"]=(picked["sha256"] as? String)==(local["sha256"] as? String)
    let exp=Task{try await self.exportPresetDocument(local,ir:true)};try await Task.sleep(nanoseconds:1_000_000_000);report["systemWAVExportPickerPresented"]=presentedViewController is UIDocumentPickerViewController
    if let picker=presentedViewController as? UIDocumentPickerViewController{documentPickerWasCancelled(picker);dismiss(animated:false)}else{finishDocument(.success(["cancelled":true]))};_ = try await exp.value
    let share=Task{try await self.exportPresetDocument(local.merging(["share":true]){_,new in new},ir:true)};try await Task.sleep(nanoseconds:1_000_000_000);report["systemWAVSharePresented"]=presentedViewController is UIActivityViewController
    dismiss(animated:false);finishDocument(.success(["cancelled":true]));_ = try await share.value
   }
   if ["preset-files","preset-files-picker"].contains(file),let url=qaPresetDocumentURL{
    let local=try readPresetDocument(url);report["localNativeFileBytes"]=local["bytes"]
    let pickerTask=Task{try await self.pickPresetDocument()};try await Task.sleep(nanoseconds:1_000_000_000)
    report["nativeAppState"]=UIApplication.shared.applicationState.rawValue;report["nativeViewInWindow"]=view.window != nil;report["nativePresentedClass"]=presentedViewController.map{String(describing:type(of:$0))} ?? "none";report["documentKind"]=documentKind
    report["systemPickerPresented"]=presentedViewController is UIDocumentPickerViewController
    if let picker=presentedViewController as? UIDocumentPickerViewController{documentPicker(picker,didPickDocumentsAt:[url]);dismiss(animated:false)}else{dismiss(animated:false);finishDocument(.success(["cancelled":true]))}
    let picked=try await pickerTask.value;report["nativePickerDelegateReadMatches"]=(picked["sha256"] as? String)==(local["sha256"] as? String)
    try await Task.sleep(nanoseconds:400_000_000)
    let shareTask=Task{try await self.exportPresetDocument(["text":local["text"]!,"filename":"QCPad Native Share Test.qcpreset","share":true])};try await Task.sleep(nanoseconds:1_000_000_000)
    report["nativeShareClass"]=presentedViewController.map{String(describing:type(of:$0))} ?? "none"
    report["shareSheetPresented"]=presentedViewController is UIActivityViewController;dismiss(animated:false);finishDocument(.success(["cancelled":true]));_ = try await shareTask.value
    try await Task.sleep(nanoseconds:400_000_000)
    let exportTask=Task{try await self.exportPresetDocument(["text":local["text"]!,"filename":"QCPad Native Files Test.qcpreset","share":false])};try await Task.sleep(nanoseconds:1_000_000_000)
    report["systemExportPickerPresented"]=presentedViewController is UIDocumentPickerViewController
    if let picker=presentedViewController as? UIDocumentPickerViewController{documentPickerWasCancelled(picker)}else{finishDocument(.success(["cancelled":true]))};dismiss(animated:false);_ = try await exportTask.value
   }
   try JSONSerialization.data(withJSONObject:report,options:.prettyPrinted).write(to:folder.appendingPathComponent(file+".json"))
  }catch{let e=error as NSError;let detail="\(e.localizedDescription)\n\(e.userInfo)";try? detail.write(to:folder.appendingPathComponent(file+"-error.txt"),atomically:true,encoding:.utf8)}
 }
 func verifyFilePickers() async {
  do{
   let deadline=Date().addingTimeInterval(60)
   var ready=false
   while Date()<deadline {
    if let state=try? await handle("state",[:]) as? [String:Any],state["connected"] as? Bool==true{ready=true;break}
    try await Task.sleep(nanoseconds:200_000_000)
   }
   guard ready else{throw CPError("Connection did not become ready for file-picker checks.")}
   guard let file=try await handle("command",["action":"presetExport"]) as? [String:Any] else{throw CPError("No export")}
   qaPresetDocumentURL=try makePresetDocument(file)
   await saveFeatureReport("preset-files-picker","return {passed:true,checks:['native preset exporter read']};")
  }catch{recordQualificationStatus(["operation":"file-pickers","error":error.localizedDescription])}
 }
 func verifyIRFiles() async {await saveFeatureReport("ir-files","""
 const checks=[];try{
 const delay=ms=>new Promise(r=>setTimeout(r,ms));for(let i=0;i<180&&!state.connected;i++)await delay(150);if(!state.connected)throw Error('Not connected');
 const before=JSON.parse((await api('command',{action:'presetExport'})).text).sha256,old=await api('command',{action:'irLibrary'});
 await importIRFile();const name=document.querySelector('input[aria-label="Imported IR name"]');if(!name)throw Error('No preview');const expected=name.value;
 const go=[...document.querySelectorAll('#text-content button')].find(b=>b.textContent==='Import IR');go.click();let entry;
 for(let i=0;i<240;i++){await delay(150);if(document.querySelector('#text-title').textContent==='IR LIBRARY'&&!commandInFlight){const r=await api('command',{action:'irLibrary'});entry=r.entries.find(e=>e.name===expected);if(entry)break;}}
 if(!entry?.exportAvailable)throw Error('IR import/source retention not confirmed');checks.push('native Files WAV reader → preview/chunks → Pi USB import and library readback');
 const file=await api('command',{action:'irFileExport',key:entry.key,name:entry.name}),saved=await api('irFileSave',file);if(!saved.exported||saved.sha256!==file.sha256)throw Error('Native export differs');checks.push('export retained original WAV → native checksum and byte comparison');
 const after=JSON.parse((await api('command',{action:'presetExport'})).text).sha256;if(before!==after)throw Error('Live preset changed');checks.push('complete live preset SHA unchanged');
 await openIRLibrary();if(document.body.scrollWidth>innerWidth)throw Error('Overflow');checks.push('IR library layout fits actual iPad');return {passed:true,checks,created:entry,priorCount:old.entries.length,width:innerWidth,bodyWidth:document.body.scrollWidth};
 }catch(e){return {passed:false,error:String(e),stack:String(e.stack)}}
 """)}
 func verifyBlockMenu() async {await saveFeatureReport("block-menu","""
  try {const delay=ms=>new Promise(r=>setTimeout(r,ms));const end=Date.now()+60000;while(!window.CortexUI?.state.connected){if(Date.now()>end)throw Error('Not connected');await delay(80);}const checks=[],before=JSON.parse((await api('command',{action:'presetExport'})).text).sha256,block=state.rows.flatMap(r=>r.cells).find(Boolean);if(!block)throw Error('No occupied block to inspect');selection=null;renderGrid();renderParameters();if(!document.getElementById('browser').hidden)throw Error('Browser did not collapse');selectCell(block.row,block.col,true);if(document.getElementById('parameters').hidden)throw Error('Controls missing');selectCell(block.row,block.col,true);if(!document.getElementById('parameters').hidden||!document.getElementById('browser').hidden)throw Error('Second tap did not close');checks.push('toggle controls/browser; no hardware parameter write');openBlockMenu(block,innerWidth-30,innerHeight-30);if(document.querySelectorAll('[role=menuitem]').length!==2)throw Error('Menu missing');const menu=document.querySelector('[role=menu]').getBoundingClientRect();if(menu.right>innerWidth||menu.bottom>innerHeight)throw Error('Menu overflow');checks.push('Delete/Replace menu fits');[...document.querySelectorAll('[role=menuitem]')].find(e=>e.textContent==='Replace model').click();if(document.getElementById('categories').hidden)throw Error('Replace did not open effect types');category=block.category;renderBrowser();if(document.getElementById('all-categories').textContent!=='‹')throw Error('Back arrow missing');document.getElementById('all-categories').click();checks.push('replacement category navigation/back arrow; no replacement executed');if(document.querySelector('#save svg').getBoundingClientRect().width<29)throw Error('Save disk too small');checks.push('larger save disk');const downloads=await api('command',{action:'captureLibrary',folder:'cloud-2-1'});if(!downloads.total)throw Error('Downloaded captures missing');category='NEURAL CAPTURE';renderBrowser();while(!captureBrowser.started||captureBrowser.loading){if(Date.now()>end)throw Error('Capture browser timed out');await delay(80);}if(captureBrowser.entries.length<2)throw Error('Inline Capture list missing');checks.push('inline complete Capture library and local Downloads: '+downloads.total);const after=JSON.parse((await api('command',{action:'presetExport'})).text).sha256;if(before!==after)throw Error('Live tone changed');checks.push('complete live preset export SHA unchanged');return{passed:true,checks,dirty:state.dirty,width:innerWidth,bodyWidth:document.body.scrollWidth};}catch(e){return{passed:false,error:String(e)}}
 """)}
 func verifyCapturesSpare() async {await saveFeatureReport("captures","""
  try {
   const checks=[],delay=ms=>new Promise(r=>setTimeout(r,ms));async function until(test){const end=Date.now()+60000;while(!test()){if(Date.now()>end)throw Error('Check timed out');await delay(80);}}
   await until(()=>window.CortexUI?.state.connected);const start=structuredClone(presentation.confirmed);if(start.name!=='QCPad Looper Test')throw Error('Refusing owner tone outside authorized test baseline');
   try {
    const slots=await api('command',{action:'slots',folder:start.folder}),spare=slots.find(e=>e.name==='QCPad Capture Assign Test');if(!spare)throw Error('Prepared Capture spare missing');await command({action:'recall',folder:start.folder,position:spare.index,discard:true});await poll();
    const cell=state.rows.flatMap(r=>r.cells).find(b=>b.row===0&&b.col===0&&b.id===14000);if(!cell)throw Error('Prepared V1 Capture block missing');document.querySelector('.cell[data-row="0"][data-col="0"]').click();await openCaptureLibrary(true);await until(()=>document.querySelector('.capture-item'));
    const page=await api('command',{action:'captureLibrary',version:'1'}),entry=page.entries.find(e=>e.name!==cell.name);if(!entry)throw Error('No alternate existing Capture');const before=structuredClone(selected());await command({action:'captureAssign',row:0,col:0,key:entry.key,name:entry.name});await poll();if(selected().name!==entry.name)throw Error('Capture name not confirmed');if(JSON.stringify(selected().parameters)!==JSON.stringify(before.parameters))throw Error('Capture controls changed');checks.push('actual iPad BLE/Pi/USB existing V1 Capture load; visible controls preserved');
    captureQuery={folder:'1_q',query:'',version:'all',origin:'all',instrument:'all',offset:0};await renderCaptureLibrary();checks.push('native My Captures hierarchy and browser');
    const original=await api('command',{action:'captureLibrary',folder:'1_q'}),a=captureFolders.find(f=>f.key==='4_q'),b=captureFolders.find(f=>f.key==='5_q');if(!a||!b||original.entries.length!==1)throw Error('Private folder fixtures missing: '+JSON.stringify({a:!!a,b:!!b,entries:original.entries.length,keys:captureFolders.filter(f=>f.key.endsWith('_q')).map(f=>f.key)}));const e=original.entries[0];
    await command({action:'captureMove',folder:a.key,destinationFolder:b.key,key:e.key,name:e.name});await command({action:'captureMove',folder:b.key,destinationFolder:a.key,key:e.key,name:e.name});checks.push('actual copied capture reference moved there/back; original file unchanged');
    await renderCaptureLibrary();if(document.getElementById('text-dialog').scrollWidth>document.getElementById('text-dialog').clientWidth||document.body.scrollWidth>innerWidth)throw Error('Capture layout overflows');checks.push('on-iPad Capture layout fits');
    return {passed:true,checks,width:innerWidth,bodyWidth:document.body.scrollWidth,folderCount:captureFolders.length};
   } finally {await command({action:'recall',folder:start.folder,position:start.position,discard:true});}
  } catch(e){return {passed:false,error:String(e),stack:String(e.stack)}}
 """)}
 func verifyBulkSpare() async {await saveFeatureReport("bulk-library","""
  const checks=[];try{
   const delay=ms=>new Promise(r=>setTimeout(r,ms));async function until(f){const end=Date.now()+60000;while(!f()){if(Date.now()>end)throw Error('Timed out');await delay(80);}}
   const button=label=>[...document.querySelectorAll('#text-content button')].find(b=>b.textContent===label),aria=label=>[...document.querySelectorAll('#text-content button')].find(b=>b.getAttribute('aria-label')===label);const change=(element,value)=>{element.value=value;element.dispatchEvent(new Event('input'));element.dispatchEvent(new Event('change'));};
   await until(()=>window.CortexUI?.state.connected);const start=structuredClone(presentation.confirmed);if(start.name!=='QCPad Looper Test')throw Error('Refusing a tone outside the authorized spare');
   try{
    await openLibrarian(start.folder);const sources=libraryData.entries.filter(e=>e.name.startsWith('QCPad Bulk Source '));if(sources.length!==2)throw Error('Need exactly two prepared source spares');sources.sort((a,b)=>a.index-b.index);
    async function renameOne(oldName,newName){aria('Rename '+oldName).click();await until(()=>document.querySelector('[aria-label="New preset name"]'));change(document.querySelector('[aria-label="New preset name"]'),newName);button('Save preset name').click();await until(()=>libraryData.entries.some(e=>e.name===newName)&&aria('Rename '+newName)&&!commandInFlight);}
    const temporary='QCPad iPad Rename '+String(Date.now()).slice(-6);await renameOne(sources[0].name,temporary);await renameOne(temporary,sources[0].name);checks.push('actual iPad stored rename and rename-back');
    async function select(names){librarySelection.clear();await openLibrarian(start.folder);for(const name of names){const input=[...document.querySelectorAll('.library-check')].find(e=>e.getAttribute('aria-label')==='Select '+name);if(!input)throw Error('Missing prepared source');input.click();}}
    async function renameBatch(names,method,values){await select(names);button('Rename selected').click();await until(()=>document.querySelector('[aria-label="Rename method"]'));change(document.querySelector('[aria-label="Rename method"]'),method);for(const [label,value]of values)change(document.querySelector('[aria-label="'+label+'"]'),value);button('Preview changes').click();await until(()=>document.querySelector('.batch-preview-list')&&button('Apply to 2 presets'));if(document.querySelectorAll('.batch-preview-list li').length!==2)throw Error('Wrong preview count');button('Apply to 2 presets').click();await until(()=>button('Done')&&!button('Done').hidden);if(document.querySelector('[aria-label="Bulk progress"]').value!==2)throw Error(document.querySelector('.library-batch-plan [role="status"]').textContent);button('Done').click();await until(()=>document.querySelector('.library-items')&&!commandInFlight);}
    await renameBatch(sources.map(e=>e.name),'affix',[['Prefix','TEST ']]);checks.push('actual multi-select prefix rename, preview and two confirmed steps');
    await renameBatch(sources.map(e=>'TEST '+e.name),'replace',[['Find text','TEST '],['Replace with','']]);checks.push('actual find/replace batch restored original names');
    await select(sources.map(e=>e.name));button('Delete selected').click();await until(()=>button('Preview changes'));button('Preview changes').click();await until(()=>button('Delete 2 presets'));const token=libraryBatchFlow.token;$('text-dialog').close();await delay(300);const cancelled=await api('command',{action:'libraryBatchState',token});if(cancelled.phase!=='cancelled'||cancelled.completed!==0)throw Error('Preview cancel not clean');checks.push('closing Delete preview sent no deletion');
    return {passed:true,checks,width:innerWidth,bodyWidth:document.body.scrollWidth};
   }finally{await chain.catch(()=>{});await command({action:'recall',folder:start.folder,position:start.position,discard:true});}
  }catch(e){return {passed:false,checks,error:String(e),stack:String(e.stack)}}
  """)}
 func verifyLibrarianSpare() async {await saveFeatureReport("librarian-copy","""
  const checks=[];try{
   const delay=ms=>new Promise(r=>setTimeout(r,ms));async function until(f){const end=Date.now()+45000;while(!f()){if(Date.now()>end)throw Error('Timed out');await delay(80);}}
   await until(()=>window.CortexUI?.state.connected);const start=structuredClone(presentation.confirmed);if(start.name!=='QCPad Looper Test')throw Error('Refusing a tone outside the authorized spare');
   try{
    await openLibrarian(start.folder);const sources=libraryData.entries.filter(e=>e.name.startsWith('QCPad Library Source '));if(sources.length!==1)throw Error('Need exactly one prepared source spare');const source=sources[0];
    [...document.querySelectorAll('.library-item button')].find(b=>b.getAttribute('aria-label')==='Copy '+source.name).click();await until(()=>document.querySelector('.library-destination>button')&&!document.querySelector('.library-destination>button').disabled);
    const name='QCPad iPad Library '+String(Date.now()).slice(-6),input=document.querySelector('[aria-label="Copy preset name"]');input.value=name;input.dispatchEvent(new Event('input'));document.querySelector('.library-destination>button').click();
    await until(()=>presentation.confirmed.name===name&&!commandInFlight&&!presentation.pending.length&&document.querySelector('.library-item'));
    await openLibrarian(start.folder);checks.push('actual iPad saved copy/open through BLE/Pi/USB');
    const row=()=>[...document.querySelectorAll('.library-item')].find(e=>e.querySelector('.library-load').textContent.includes(name));if(![...row().querySelectorAll('button')].find(e=>e.textContent==='Move').disabled)throw Error('Loaded move not protected');checks.push('loaded preset move protected');
    row().querySelector('.library-favorite').click();await until(()=>libraryFavorites.some(e=>e.name===name)&&!commandInFlight);row().querySelector('.library-favorite').click();await until(()=>!libraryFavorites.some(e=>e.name===name)&&!commandInFlight);checks.push('actual favorite toggle on/off restored');
    await command({action:'recall',folder:start.folder,position:start.position,discard:true});await openLibrarian(start.folder);[...row().querySelectorAll('button')].find(e=>e.textContent==='Move').click();await until(()=>document.querySelector('.library-destination>button')&&!document.querySelector('.library-destination>button').disabled);const destination=+document.querySelector('[aria-label="Destination empty slot"]').value;document.querySelector('.library-destination>button').click();await until(()=>libraryData.entries.some(e=>e.name===name&&e.index===destination)&&!commandInFlight);checks.push('actual empty-slot move, original tone stayed loaded');
    return {passed:true,checks,source:source.index,copyName:name,copyIndex:destination,copyFolder:start.folder,width:innerWidth,bodyWidth:document.body.scrollWidth};
   }finally{await chain.catch(()=>{});await command({action:'recall',folder:start.folder,position:start.position,discard:true});}
  }catch(e){return {passed:false,checks,error:String(e),stack:String(e.stack)}}
  """)}
 func verifyFileSpare() async {await saveFeatureReport("preset-files","""
  const checks=[];try{
   const delay=ms=>new Promise(r=>setTimeout(r,ms));async function until(f){const end=Date.now()+45000;while(!f()){if(Date.now()>end)throw Error('Timed out');await delay(70);}}
   await until(()=>window.CortexUI?.state.connected);const start=structuredClone(presentation.confirmed);if(start.name!=='QCPad Looper Test')throw Error('Refusing a preset outside the authorized spare');
   try{
    await exportPresetFile();const save=[...document.querySelectorAll('#text-content button')].find(b=>b.textContent==='Save to Files');save.click();await until(()=>!document.getElementById('toast').hidden&&document.getElementById('toast').textContent==='Preset file exported.');checks.push('native individual preset file written');document.getElementById('text-dialog').close();
    await importPresetFile();await until(()=>[...document.querySelectorAll('.preset-import button')].some(b=>b.textContent==='Import & open preset'&&!b.disabled));const name=document.querySelector('input[aria-label="Imported preset name"]');name.value='QCPad iPad File '+String(Date.now()).slice(-6);name.dispatchEvent(new Event('input'));const expected=name.value;
    [...document.querySelectorAll('.preset-import button')].find(b=>b.textContent==='Import & open preset').click();await until(()=>presentation.confirmed.name===expected&&!commandInFlight&&!presentation.pending.length);checks.push('native file read/UTF8/checksum/chunk staging/preview');checks.push('actual iPad import to empty slot, complete native content confirmed');
    return {passed:true,checks,width:innerWidth,bodyWidth:document.body.scrollWidth};
   }finally{await chain.catch(()=>{});await command({action:'recall',folder:start.folder,position:start.position,discard:true});}
  }catch(e){return {passed:false,checks,error:String(e),stack:String(e.stack)}}
  """)}
 func verifyTwoTrackSpare() async {await saveFeatureReport("two-track","""
  const value=await api('command',{action:'twoTrackState'});return {passed:!value.available&&!value.supported&&value.tracks.length===0,checks:['unsupported 2-Track capability is read-only and unavailable']};
  """)}
 func verifyPunchSpare() async {await saveFeatureReport("punch","""
  const checks=[];try{
   const delay=ms=>new Promise(r=>setTimeout(r,ms));async function until(f){const end=Date.now()+20000;while(!f()){if(Date.now()>end)throw Error('Timed out');await delay(70);}}
   await until(()=>window.CortexUI?.state.connected);const start=structuredClone(presentation.confirmed);if(start.name!=='QCPad Looper Test')throw Error('Refusing a preset outside the authorized spare');
   const button=name=>[...document.querySelectorAll('.looper-switch')].find(b=>b.textContent===name);
   try{
    await openLooper();if(looperValue.state!==1||!looperValue.length||looperValue.punchMomentary)throw Error('Unexpected stopped Toggle punch baseline');
    button('Play').click();await until(()=>!looperBusy&&looperValue.state===2);button('Punch In').click();await until(()=>!looperBusy&&looperValue.punch);checks.push('actual Punch In state10');button('Punch Out').click();await until(()=>!looperBusy&&!looperValue.punch&&looperValue.state===2);checks.push('actual Punch Out state2');button('Stop').click();await until(()=>!looperBusy&&looperValue.state===1);checks.push('test loop stopped');
    return {passed:true,checks,width:innerWidth,bodyWidth:document.body.scrollWidth};
   }finally{stopLooper();await chain.catch(()=>{});const live=await api('command',{action:'looperState'});if([2,9,10].includes(live.state))await command({action:'looperControl',control:'play',row:live.row,col:live.col,loopSignature:live.signature});await command({action:'recall',folder:start.folder,position:start.position,discard:true});}
  }catch(e){return {passed:false,checks,error:String(e),stack:String(e.stack)}}
  """)}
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
  if ["transport","chooseBluetooth"].contains(action),activeCommands>0 {throw CPError("Finish the current edit before changing connections.")}
  if action=="command"{activeCommands+=1}
  defer{if action=="command"{activeCommands-=1}}

  switch action {
  #if DEBUG
  case "importSoundJournal","importSoundLoad":
   guard CommandLine.arguments.contains("--verify-import-sounds") else{throw CPError("Import qualification is not armed.")}
   let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
   let path=folder.appendingPathComponent("import-sound-session.json")
   if action=="importSoundLoad"{guard FileManager.default.fileExists(atPath:path.path) else{return ["session":NSNull()]};return ["session":try JSONSerialization.jsonObject(with:Data(contentsOf:path))]}
   guard let bridge,let device=await bridge.deviceIdentity else{throw CPError("Verified QC identity missing; no test write authorized.")}
   var journal=body;journal["nativeDevice"]=device;journal["nativeBuild"]=Bundle.main.object(forInfoDictionaryKey:"CFBundleVersion")
   let data=try JSONSerialization.data(withJSONObject:journal,options:.sortedKeys);guard data.count<2*1024*1024 else{throw CPError("Test journal too large.")}
   try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true);try data.write(to:path,options:.atomic);try FileManager.default.setAttributes([.posixPermissions:0o600],ofItemAtPath:path.path);return ["recorded":true]
  case "routeSmokeJournal":
   guard CommandLine.arguments.contains("--verify-route-smoke") else{throw CPError("Smoke journal is available only in the armed qualification run.")}
   let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
   try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
   let path=folder.appendingPathComponent(body["kind"] as? String=="performance" ? "route-performance-journal.json":"route-library-journal.json")
   try JSONSerialization.data(withJSONObject:body,options:.sortedKeys).write(to:path,options:.atomic)
   try FileManager.default.setAttributes([.posixPermissions:0o600],ofItemAtPath:path.path)
   return ["recorded":true]
  #endif
  case "presetDependencyExport":return try await exportDependencyDocument(body)
  case "irFilePick":
   #if DEBUG
   if CommandLine.arguments.contains("--verify-ir-files"){
    var data=Data("RIFF".utf8);func u32(_ value:UInt32){var v=value.littleEndian;withUnsafeBytes(of:&v){data.append(contentsOf:$0)}};func u16(_ value:UInt16){var v=value.littleEndian;withUnsafeBytes(of:&v){data.append(contentsOf:$0)}}
    u32(2084);data.append(Data("WAVEfmt ".utf8));u32(16);u16(1);u16(1);u32(48000);u32(96000);u16(2);u16(16);data.append(Data("data".utf8));u32(2048);u16(23000);for _ in 1..<1024{u16(0)}
    let url=FileManager.default.temporaryDirectory.appendingPathComponent("QCPad iPad IR Test \(Int(Date().timeIntervalSince1970)).wav");try data.write(to:url);qaIRDocumentURL=url;return try readIRDocument(url)
   }
   #endif
   return try await pickPresetDocument(ir:true)
  case "irFileSave":
   #if DEBUG
   if CommandLine.arguments.contains("--verify-ir-files"){let url=try makeIRDocument(body);let result=try readIRDocument(url);guard let original=qaIRDocumentURL,try Data(contentsOf:url)==Data(contentsOf:original) else{throw CPError("Exported WAV differs")};return ["exported":true,"testOnlyLocalFile":true,"sha256":result["sha256"]!]}
   #endif
   return try await exportPresetDocument(body,ir:true)
  case "presetFilePick":
   #if DEBUG
   if CommandLine.arguments.contains("--verify-file-spare"),let url=qaPresetDocumentURL{return try readPresetDocument(url)}
   #endif
   return try await pickPresetDocument()
  case "presetFileExport":
   #if DEBUG
   if CommandLine.arguments.contains("--verify-file-spare"){qaPresetDocumentURL=try makePresetDocument(body);return ["exported":true,"testOnlyLocalFile":true]}
   #endif
   return try await exportPresetDocument(body)
  case "configuration":
   await preferAttachedUSB()
   #if QCPAD_STORE
   return ["paired":pairing != nil,"mode":"bridge","directAvailable":false,"helper":pairing.map{"PedalBridge · "+String($0.pin.prefix(4))} ?? ""] as [String:Any]
   #else
   return ["paired":pairing != nil,"mode":mode,"preference":UserDefaults.standard.string(forKey:"QCPad.TransportPreference") ?? "auto","host":pairing?.host ?? "","helper":pairing.map{"PedalBridge · "+String($0.pin.prefix(4))} ?? ""] as [String:Any]
  #endif
  case "transport":
   #if QCPAD_PHONE
   guard body["mode"] as? String != "usb" else{throw CPError("Use PedalBridge for full editing on iPhone.")}
   #endif
   guard let value=body["mode"] as? String,["auto","usb","bridge"].contains(value) else{throw CPError("Choose USB or PedalBridge.")}
   connectionChoiceRevision+=1
   UserDefaults.standard.set(value,forKey:"QCPad.TransportPreference")
   if value=="auto"{lastUSBCheck = .distantPast;await preferAttachedUSB();return ["ok":true]}
   if mode=="usb",value != mode{_ = try await native("stop",[:])}
   if let bridge{await bridge.stop()};bridge=pairing.map{BridgeClient($0)};mode=value;UserDefaults.standard.set(value,forKey:"QCPad.Transport");return ["ok":true]
  case "bluetoothHelpers":
   BluetoothEditorHub.shared.search();try await Task.sleep(nanoseconds:3_000_000_000)
   return BluetoothEditorHub.shared.helpers.map{["id":$0.id.uuidString,"name":$0.name]}
  case "chooseBluetooth":
   connectionChoiceRevision+=1
   guard let text=body["id"] as? String,let id=UUID(uuidString:text) else{throw CPError("Choose a nearby PedalBridge.")}
   choosingHelper=true;defer{choosingHelper=false}
   helperRecovery?.cancel()
   if let old=bridge{await old.stop()}
   do {
   let info=try await BluetoothEditorHub.shared.information(id)
   let p=Pairing(host:id.uuidString,port:info.psm,pin:info.pin,token:String(repeating:"0",count:40))
   let client=BridgeClient(p);try await client.refreshToken();let saved=await client.pair;try store(saved)
   if mode=="usb"{_ = try await native("stop",[:])};if let bridge{await bridge.stop()}
   pairing=saved;bridge=client;mode="bridge";if (UserDefaults.standard.string(forKey:"QCPad.TransportPreference") ?? "auto") != "auto"{UserDefaults.standard.set("bridge",forKey:"QCPad.TransportPreference")};UserDefaults.standard.set(mode,forKey:"QCPad.Transport");BluetoothEditorHub.shared.stopSearch();return ["ok":true]
   }catch{bridge=pairing.map{BridgeClient($0)};throw error}
  case "bridgeSettings":
   guard let bridge else{throw CPError("Choose PedalBridge first.")};return try await bridge.settings(body)
  case "discover":return await discovery.search()
  case "dashboard":
   guard let id=body["id"] as? String,let row=discovery.rows.first(where:{$0["id"] as? String==id}),let host=row["host"] as? String,let port=row["dashboard"] as? Int else{throw CPError("Find this helper again before opening its dashboard.")}
   var u=URLComponents();u.scheme="https";u.host=host;u.port=port;guard let url=u.url else{throw CPError("Invalid helper address.")};await UIApplication.shared.open(url);return ["ok":true]
  case "configure":
   connectionChoiceRevision+=1
   guard let link=body["link"] as? String else{throw CPError("Paste your private PedalBridge pairing link.")};let p=try Pairing(link:link);try store(p);if let bridge{await bridge.stop()};pairing=p;bridge=BridgeClient(p);return ["ok":true]
  case "reconnect":lastUSBCheck = .distantPast;await preferAttachedUSB();bridge=pairing.map{BridgeClient($0)};return ["ok":true]
  case "disconnect":if mode=="usb"{_ = try await native("stop",[:])};if let bridge{await bridge.stop()};return ["ok":true]
  case "state","catalog","captures","command":
   if action=="state"{await preferAttachedUSB()}
   if action=="command",body["action"] as? String=="tuner"{tunerActive=body["shown"] as? Bool ?? false}
   if mode=="usb"{let result=try await native(action,body);guard mode=="usb" else{throw CPError("Transport changed. Refresh before editing.")}
    #if DEBUG
    if qaDirectInfo != nil,!qaObservationPaused,action=="command",body["action"] as? String=="parameter" {
     let style=(try? await web.evaluateJavaScript("controlView")) as? String ?? "unknown"
     do {
      let proof=try await native("qualification",["operation":"observe","view":style]) as? [String:Any]
      if proof?["changed"] as? Bool==true {if style=="knobs"{qaDirectKnobs+=1}else if style=="sliders"{qaDirectSliders+=1}}
      qaControlLabel?.text="\(qaDirectKnobs)/\(qaDirectSliders)"
     } catch {
      // The edit already succeeded. A test-observation failure must not turn
      // that acknowledged edit into a UI rollback or an invitation to retry.
      qaObservationPaused=true;qaLabel?.text="Test paused · Finish USB test"
      recordQualificationStatus(["operation":"observe","error":error.localizedDescription])
      _=try? await web.callAsyncJavaScript("toast(message)",arguments:["message":error.localizedDescription],in:nil,contentWorld:.page)
     }
    }
    #endif
    if action=="state",var snapshot=result as? [String:Any]{snapshot["_routeChanged"]=reportedTransport != nil && reportedTransport != mode;reportedTransport=mode;return snapshot}
    return result}

   guard let bridge else{if action=="state"{findReadyHelperIfAutomatic();let changed=reportedTransport != nil && reportedTransport != mode;reportedTransport=mode;return ["connected":false,"transport":"bridge","rows":[],"_routeChanged":changed,"message":"Searching for a nearby PedalBridge with Quad Cortex. You can also choose one in Preferences."] as [String:Any]};throw CPError("Choose PedalBridge first.")}
   let result:Any
   do{result=try await bridge.request(action,body)}catch{
    if action=="state",self.bridge === bridge,!error.localizedDescription.contains("Another tablet"),!error.localizedDescription.contains("Another editor"),!error.localizedDescription.contains("identity changed"){findReadyHelperIfAutomatic()}
    throw error
   }
   if let snapshot=result as? [String:Any],snapshot["rows"] != nil{qaLabel?.text=snapshot["connected"] as? Bool==true ? "Connected via PedalBridge":"Disconnected"}
   guard mode=="bridge",self.bridge === bridge else{throw CPError("PedalBridge connection changed. Refresh before editing.")}
   if let snapshot=result as? [String:Any],snapshot["connected"] as? Bool==true,let device=await bridge.deviceIdentity{UserDefaults.standard.set(device,forKey:"QCPad.QCDeviceIdentity")}
   #if DEBUG
   if action=="command",body["action"] as? String=="move",let snapshot=result as? [String:Any],snapshot["rows"] != nil,qaMoveLabel != nil{qaMoveCount+=1;qaMoveLabel?.text="Confirmed moves \(qaMoveCount)"}
   if action=="command",let operation=body["action"] as? String,["laneParameter","globalEQSet"].contains(operation),qaControlLabel != nil{qaControlCount+=1;qaControlLabel?.text="Confirmed controls \(qaControlCount)"}
   #endif
   if action=="state",var snapshot=result as? [String:Any]{let route=mode+":"+(pairing?.pin ?? "");snapshot["_routeChanged"]=reportedTransport != nil && reportedTransport != route;reportedTransport=route;return snapshot}
   return result
  default:throw CPError("Unsupported request.")
  }
 }
 func userContentController(_ userContentController:WKUserContentController,didReceive message:WKScriptMessage){
  guard message.frameInfo.isMainFrame,message.frameInfo.request.url?.isFileURL == true,let b=message.body as? [String:Any],let id=b["id"] as? Int,let action=b["action"] as? String else{return}
  #if DEBUG
  if CommandLine.arguments.contains("--verify-local-controls") {
   if action=="localControlValue",let value=(b["payload"] as? [String:Any])?["value"] as? Double {qaControlLabel?.text=String(format:"%.3f",value)}
   return // A local UI qualification must never reach a physical backend.
  }
  #endif
  Task{@MainActor in var result:Any;do{result=try await handle(action,b["payload"] as? [String:Any] ?? [:])}catch{
   if action=="state"{qaLabel?.text="Disconnected"}
   #if DEBUG
   if CommandLine.arguments.contains("--verify") {
    let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0],url=folder.appendingPathComponent("qualification-errors.json")
    var errors=(try? JSONSerialization.jsonObject(with:Data(contentsOf:url))) as? [[String:String]] ?? []
    errors.append(["action":action,"operation":((b["payload"] as? [String:Any])?["action"] as? String) ?? "","error":error.localizedDescription])
    try? JSONSerialization.data(withJSONObject:Array(errors.suffix(20)),options:.prettyPrinted).write(to:url,options:.atomic)
   }
   #endif
   result=["error":error.localizedDescription]
  };if let data=try? JSONSerialization.data(withJSONObject:result,options:[.fragmentsAllowed]),let json=String(data:data,encoding:.utf8){web.evaluateJavaScript("window.CortexNative.reply(\(id),\(json))",completionHandler:nil)}}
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

#if DEBUG
extension Controller {
 func verifyImportSounds() async {
  do{
   guard let url=Bundle.main.url(forResource:"RouteSmoke",withExtension:"js") else{throw CPError("Import test resource missing.")}
   let script=try String(contentsOf:url,encoding:.utf8)
   let phase=CommandLine.arguments.contains("--import-sounds-inspect") ? "inspect":(CommandLine.arguments.contains("--import-sounds-run") ? "run":"prepare")
   if phase=="run"{
    let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
    let fixture=try JSONSerialization.jsonObject(with:Data(contentsOf:folder.appendingPathComponent("import-sound-fixture.json")))
    _ = try await web.callAsyncJavaScript("window.importSoundFixture=fixture;",arguments:["fixture":fixture],in:nil,contentWorld:.page)
   }
   await saveFeatureReport("import-sounds-"+phase,script+"\nreturn await "+(phase=="inspect" ? "runImportSoundInspect();":(phase=="run" ? "runImportSoundHardware(window.importSoundFixture);":"runImportSoundPrepare();")))
  }catch{recordQualificationStatus(["operation":"import-sounds","error":error.localizedDescription])}
 }
 func verifyDependencyNote() async {
  let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
  var checkStep="connect"
  do{
   let ledgerURL=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("QCPad/Live Backups/direct-controls-session.json")
   guard let ledger=try JSONSerialization.jsonObject(with:Data(contentsOf:ledgerURL)) as? [String:Any],ledger["restored"] as? Bool==true,let scope=ledger["scope"] as? [String:Any] else{throw CPError("Original tone must be restored before this read-only check.")}
   let deadline=Date().addingTimeInterval(60);var before:[String:Any]=[:]
   while Date()<deadline{
    if let s=try? await handle("state",[:]) as? [String:Any],s["connected"] as? Bool==true{before=s;break}
    try await Task.sleep(nanoseconds:300_000_000)
   }
   guard before["connected"] as? Bool==true,mode=="bridge",let bridge,
    before["folder"] as? String==scope["folder"] as? String,before["position"] as? Int==scope["position"] as? Int,
    let device=await bridge.deviceIdentity,device==ledger["device"] as? String,
    let host=pairing?.host,UUID(uuidString:host) != nil else{throw CPError("Connect the original Quad Cortex through Pi Bluetooth before this check.")}
   guard let status=try await handle("bridgeSettings",[:]) as? [String:Any],status["kind"] as? String=="pi" else{throw CPError("Pi helper required.")}
   checkStep="export"
   guard let file=try await handle("command",["action":"presetExport"]) as? [String:Any],let text=file["text"] as? String,
    let note=file["dependencyText"] as? String,!note.isEmpty,let name=file["dependencyFilename"] as? String,name.hasSuffix(".txt"),
    let document=try JSONSerialization.jsonObject(with:Data(text.utf8)) as? [String:Any],document["dependencyNote"] as? String==note else{throw CPError("Pi did not return the embedded note and matching text sidecar.")}
   let visible=try await web.callAsyncJavaScript("await exportPresetFile();return document.querySelector('.dependency-note')?.textContent;",arguments:[:],in:nil,contentWorld:.page) as? String
   guard visible==note else{throw CPError("Dependency note did not render in the export panel.")}
   let presetURL=try makePresetDocument(file),noteURL=try makeDependencyDocument(["filename":name,"text":note])
   guard try Data(contentsOf:presetURL)==Data(text.utf8),try Data(contentsOf:noteURL)==Data(note.utf8) else{throw CPError("Native export file bytes differ.")}
   let oldTemporary=Set((try? FileManager.default.contentsOfDirectory(at:FileManager.default.temporaryDirectory,includingPropertiesForKeys:nil)) ?? [])
   let exportTask=Task{try await self.exportPresetDocument(file)}
   try await Task.sleep(nanoseconds:1_000_000_000)
   let shown=presentedViewController is UIDocumentPickerViewController
   if let picker=presentedViewController as? UIDocumentPickerViewController{documentPickerWasCancelled(picker)}else{finishDocument(.success(["cancelled":true]))}
   dismiss(animated:false);_ = try await exportTask.value
   let created=((try? FileManager.default.contentsOfDirectory(at:FileManager.default.temporaryDirectory,includingPropertiesForKeys:nil)) ?? []).filter{!oldTemporary.contains($0)&&$0.lastPathComponent.hasPrefix("QCPad Export ")}
   let exportedNotes=created.flatMap{(try? FileManager.default.contentsOfDirectory(at:$0,includingPropertiesForKeys:nil)) ?? []}
   guard shown,exportedNotes.contains(where:{(try? Data(contentsOf:$0))==Data(note.utf8)}) else{throw CPError("Files export did not prepare the accompanying text note.")}
   // Read-only import preflight: deliberately absent synthetic sounds; never import.
   checkStep="sample"
   let samplePayload="EiBRQ1BhZCBzb3VuZCBjaGVjayAtIG5vdCBpbXBvcnRlZFquAQgAEAAqZgiwbRJfKlsaWTAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDBRQ1BhZCBhYnNlbnQgdGVzdCBjYXB0dXJlMAUoACo+CMniARIaKhYaFFFDUGFkLWFic2VudC10ZXN0LUlSMAISGioWGhRRQ1BhZCBhYnNlbnQgdGVzdCBJUjAWKAFwAA=="
   guard let sampleRaw=Data(base64Encoded:samplePayload) else{throw CPError("Sound check fixture is invalid.")}
   let sample:[String:Any] = ["format":"QCPadPreset","version":1,"firmware":document["firmware"] ?? "","name":"QCPad sound check - not imported","payload":samplePayload,"sha256":SHA256.hash(data:sampleRaw).map{String(format:"%02x",$0)}.joined()]
   let sampleContext:[String:Any] = ["connection":before["_connectionID"] ?? "","folder":before["folder"] ?? "","position":before["position"] ?? 0,"scene":before["scene"] ?? 0]
   let sampleData=try JSONSerialization.data(withJSONObject:sample)
   checkStep="begin"
   guard let begin=try await handle("command",["action":"presetFileBegin","context":sampleContext,"bytes":sampleData.count,"sha256":SHA256.hash(data:sampleData).map{String(format:"%02x",$0)}.joined()]) as? [String:Any],let token=begin["token"] as? String else{throw CPError("Sound check staging failed.")}
   checkStep="chunk"
   _ = try await handle("command",["action":"presetFileChunk","context":sampleContext,"token":token,"offset":0,"data":sampleData.base64EncodedString()])
   checkStep="preview"
   guard let preview=try await handle("command",["action":"presetFilePreview","context":sampleContext,"token":token]) as? [String:Any],let sounds=preview["sounds"] as? [[String:Any]],sounds.count==2,sounds.allSatisfy({$0["status"] as? String != "found"}) else{throw CPError("Absent sounds were not clearly identified before import.")}
   _ = try await web.callAsyncJavaScript("document.getElementById('text-dialog').close();return true;",arguments:[:],in:nil,contentWorld:.page)
   try await Task.sleep(nanoseconds:200_000_000)
   checkStep="warning-ui"
   let preflightUI=try await web.callAsyncJavaScript("presetFileToken=preview.token;await presetFilePreview(preview);const box=document.querySelector('.preset-import');const go=[...box.querySelectorAll('button')].find(b=>b.textContent==='Continue');return !!go&&!go.disabled&&box.querySelectorAll('.import-sound-list li').length===2&&!![...box.querySelectorAll('button')].find(b=>b.textContent==='Cancel');",arguments:["preview":preview],in:nil,contentWorld:.page) as? Bool
   guard preflightUI==true else{throw CPError("Import sound warning and explicit choices did not render.")}
   checkStep="cancel"
   _ = try await handle("command",["action":"presetFileCancel","context":sampleContext,"token":token])
   _ = try await web.callAsyncJavaScript("presetFileToken=null;document.getElementById('text-dialog').close();return true;",arguments:[:],in:nil,contentWorld:.page)
   checkStep="preservation"
   guard let afterFile=try await handle("command",["action":"presetExport"]) as? [String:Any],let afterText=afterFile["text"] as? String,
    let afterDocument=try JSONSerialization.jsonObject(with:Data(afterText.utf8)) as? [String:Any],document["payload"] as? String==afterDocument["payload"] as? String,
    let after=try await handle("state",[:]) as? [String:Any],before["folder"] as? String==after["folder"] as? String,before["position"] as? Int==after["position"] as? Int,before["scene"] as? Int==after["scene"] as? Int,before["dirty"] as? Bool==after["dirty"] as? Bool else{throw CPError("Read-only export preservation check failed.")}
   try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
   try text.write(to:folder.appendingPathComponent("dependency-note-snapshot.qcpreset"),atomically:true,encoding:.utf8)
   try note.write(to:folder.appendingPathComponent("dependency-note-sidecar.txt"),atomically:true,encoding:.utf8)
   let report:[String:Any]=["passed":true,"capturedAt":ISO8601DateFormatter().string(from:Date()),"build":Bundle.main.object(forInfoDictionaryKey:"CFBundleVersion") ?? "","route":"pi-bluetooth-usb","embeddedNoteMatchesSidecar":true,"uiNoteRendered":true,"nativeFilesMatch":true,"filesPickerWithNotePrepared":true,"pickerCancelled":true,"nativeToneUnchanged":true,"locationSceneDirtyUnchanged":true,"editorWrites":0,"noteBytes":note.utf8.count,"importSoundPreflight":true,"missingSoundWarningRendered":true,"importCancelled":true]
   try JSONSerialization.data(withJSONObject:report).write(to:folder.appendingPathComponent("dependency-note-check.json"),options:.atomic)
   for n in ["dependency-note-snapshot.qcpreset","dependency-note-sidecar.txt","dependency-note-check.json"]{try FileManager.default.setAttributes([.posixPermissions:0o600],ofItemAtPath:folder.appendingPathComponent(n).path)}
  }catch{recordQualificationStatus(["operation":"dependency-note","step":checkStep,"capturedAt":ISO8601DateFormatter().string(from:Date()),"error":error.localizedDescription])}
 }
 func verifyAutoHelperRecovery() async {
  let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
  do{
   let file=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("QCPad/Live Backups/direct-controls-session.json")
   guard let expected=try JSONSerialization.jsonObject(with:Data(contentsOf:file)) as? [String:Any],expected["restored"] as? Bool==false else{throw CPError("Protected active spare required.")}
   guard let at=CommandLine.arguments.firstIndex(of:"--recovery-source-pin"),CommandLine.arguments.count>at+1 else{throw CPError("Explicit source helper identity required.")}
   let pin=CommandLine.arguments[at+1],hub=BluetoothEditorHub.shared
   guard let initial=try await handle("state",[:]) as? [String:Any],initial["connected"] as? Bool==true,initial["folder"] as? String==expected["folder"] as? String,initial["position"] as? Int==expected["spare"] as? Int,initial["name"] as? String==expected["name"] as? String else{throw CPError("Start on the unchanged protected spare before recovery testing.")}
   hub.search();try await Task.sleep(nanoseconds:2_000_000_000)
   var source:UUID?
   for helper in hub.helpers{if let info=try? await hub.information(helper.id),info.pin==pin{source=helper.id;break}}
   hub.stopSearch();guard let source else{throw CPError("Source helper not nearby.")}
   _=try await handle("chooseBluetooth",["id":source.uuidString])
   guard let status=try await handle("bridgeSettings",[:]) as? [String:Any],status["kind"] as? String=="mac",let qc=status["quadCortex"] as? [String:Any],qc["connected"] as? Bool==false else{throw CPError("Recovery source must be the Mac helper without QC attached.")}
   _=try await handle("transport",["mode":"auto"])
   let deadline=Date().addingTimeInterval(90)
   while Date()<deadline{
    if let s=try? await handle("state",[:]) as? [String:Any],s["connected"] as? Bool==true{
     guard mode=="bridge",s["folder"] as? String==expected["folder"] as? String,s["position"] as? Int==expected["spare"] as? Int,s["name"] as? String==expected["name"] as? String else{throw CPError("Recovered connection did not match the protected spare.")}
     guard let ready=try await handle("bridgeSettings",[:]) as? [String:Any],ready["kind"] as? String=="pi" else{throw CPError("Recovery did not select the Pi.")}
     guard let snapshot=try await handle("command",["action":"presetExport"]) as? [String:Any],let text=snapshot["text"] as? String else{throw CPError("Recovery readback missing.")}
     try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
     try text.write(to:folder.appendingPathComponent("automatic-helper-snapshot.qcpreset"),atomically:true,encoding:.utf8)
     let report:[String:Any]=["passed":true,"build":Bundle.main.object(forInfoDictionaryKey:"CFBundleVersion") ?? "","from":"mac","to":"pi","preference":"auto","scopePreserved":true,"editorWrites":0]
     try JSONSerialization.data(withJSONObject:report).write(to:folder.appendingPathComponent("automatic-helper-recovery.json"),options:.atomic)
     return
    }
    try await Task.sleep(nanoseconds:500_000_000)
   }
   throw CPError("Automatic helper recovery timed out.")
  }catch{recordQualificationStatus(["operation":"automatic-helper-recovery","error":error.localizedDescription])}
 }
 func verifyRouteSmoke() async {
  do {
   let file=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("QCPad/Live Backups/direct-controls-session.json")
   guard var expected=try JSONSerialization.jsonObject(with:Data(contentsOf:file)) as? [String:Any],expected["restored"] as? Bool==false else{throw CPError("A native-captured active spare is required.")}
   let original=file.deletingLastPathComponent().appendingPathComponent("direct-controls-original.preset")
   let bytes=try Data(contentsOf:original)
   guard bytes.count>0,bytes.count<=512*1024,SHA256.hash(data:bytes).map({String(format:"%02x",$0)}).joined()==expected["originalSHA256"] as? String else{throw CPError("Original native backup checksum differs; no smoke edit sent.")}
   let routeIndex=CommandLine.arguments.firstIndex(of:"--smoke-route")
   let route=routeIndex.flatMap{CommandLine.arguments.count>$0+1 ? CommandLine.arguments[$0+1]:nil} ?? "direct-usb"
   guard ["direct-usb","mac-ble","pi-ble"].contains(route) else{throw CPError("Unknown smoke route.")}
   expected["route"]=route
   expected["library"]=CommandLine.arguments.contains("--smoke-library")
   if let at=CommandLine.arguments.firstIndex(of:"--restore-smoke-mode"),CommandLine.arguments.count>at+1,let value=Int(CommandLine.arguments[at+1]),(0...2).contains(value){expected["restoreMode"]=value}
   guard let url=Bundle.main.url(forResource:"RouteSmoke",withExtension:"js") else{throw CPError("Smoke resource missing; prepare with QCPAD_UI_TESTS=1.")}
   let script=try String(contentsOf:url,encoding:.utf8)
   _=try await web.callAsyncJavaScript("window.routeSmokeExpected=expected;",arguments:["expected":expected],in:nil,contentWorld:.page)
   await saveFeatureReport("route-smoke-"+route+(expected["library"] as? Bool==true ? "-library":""),script+"\nreturn await runRouteSmoke(window.routeSmokeExpected);")
   if let snapshot=try await handle("command",["action":"presetExport"]) as? [String:Any],let text=snapshot["text"] as? String {
    let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
    let path=folder.appendingPathComponent("route-smoke-"+route+"-snapshot.qcpreset")
    try text.write(to:path,atomically:true,encoding:.utf8);try FileManager.default.setAttributes([.posixPermissions:0o600],ofItemAtPath:path.path)
   }

  }catch{recordQualificationStatus(["operation":"route-smoke","error":error.localizedDescription])}
 }
 func recordQualificationStatus(_ value:[String:Any]) {
  let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
  try? FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
  if let data=try? JSONSerialization.data(withJSONObject:value){try? data.write(to:folder.appendingPathComponent("qualification-status.json"),options:.atomic)}
 }
 // Qualification must not overwrite the owner's saved manual/automatic route.
 // The test remains on USB for its final read, without persisting a preference.
 func keepDirectQualificationRoute() async {
  if let bridge {await bridge.stop()}
  mode="usb"
 }

 func verifyDirectRegression() async {
  do {
   qaLabel?.text="USB regression running"
   var connected=false
   for _ in 0..<120 {let value=try await native("state",[:]) as? [String:Any] ?? [:];if value["connected"] as? Bool==true {connected=true;break};try await Task.sleep(nanoseconds:500_000_000)}
   guard connected else{throw CPError("Direct USB did not connect; no test preset changed.")}
   let result=try await native("qualification",["operation":"regression"]) as? [String:Any] ?? [:]
   let restoration=result["restoration"] as? [String:Any] ?? [:]
   guard ["toneRestored","locationRestored","dirtyPreserved","savedPresetsPreserved"].allSatisfy({restoration[$0] as? Bool==true}) else{throw CPError("Regression restoration is not fully confirmed. Preserve backups.")}
   await keepDirectQualificationRoute()
   _=try await web.callAsyncJavaScript("accept(await api('state'));selection=null;renderGrid();renderParameters();",arguments:[:],in:nil,contentWorld:.page)
   qaLabel?.text=result["failure"] is NSNull || result["failure"]==nil ? "USB regression passed":"USB regression stopped; restored"
  } catch {qaLabel?.text="USB regression stopped: \(error.localizedDescription)"}
 }
 func recoverDirectControls() async {
  do {
   var connected=false
   for _ in 0..<120 {let value=try await native("state",[:]) as? [String:Any] ?? [:];if value["connected"] as? Bool==true {connected=true;break};try await Task.sleep(nanoseconds:500_000_000)}
   guard connected else{throw CPError("Direct USB did not connect for recovery.")}
   guard let result=try await native("qualification",["operation":"recover"]) as? [String:Any],result["toneRestored"] as? Bool==true,result["locationRestored"] as? Bool==true,result["dirtyPreserved"] as? Bool==true,result["savedPresetsPreserved"] as? Bool==true else{throw CPError("Recovery readback is incomplete.")}
   await keepDirectQualificationRoute()
   _=try await web.callAsyncJavaScript("accept(await api('state'));",arguments:[:],in:nil,contentWorld:.page)
   qaLabel?.text="Original tone restored";recordQualificationStatus(["operation":"recover","restored":true])
  } catch {qaLabel?.text="Recovery stopped: \(error.localizedDescription)";recordQualificationStatus(["operation":"recover","error":error.localizedDescription])}
 }
 func prepareDirectControls() async {
  do {
   var connected=false
   for _ in 0..<120 {let value=try await native("state",[:]) as? [String:Any] ?? [:];if value["connected"] as? Bool==true {connected=true;break};try await Task.sleep(nanoseconds:500_000_000)}
   guard connected else{throw CPError("Direct USB did not connect; no preset changed.")}
   guard let info=try await native("qualification",["operation":"begin"]) as? [String:Any],let row=info["row"] as? Int,let col=info["col"] as? Int,let page=info["page"] as? Int else{throw CPError("Spare preparation did not complete.")}
   qaDirectInfo=info;qaDirectName?.text=info["name"] as? String
   qaDirectName?.accessibilityValue="Row \(row+1), position \(col+1):"
   _=try await web.callAsyncJavaScript("accept(await api('state'));selection=null;renderGrid();renderParameters();",arguments:["row":row,"col":col,"page":page],in:nil,contentWorld:.page)
   qaLabel?.text="USB spare ready"
   Task{@MainActor [weak self] in
    while let self,let info=self.qaDirectInfo {
     // Read layout only. XCTest performs the real UIKit touches; this never
     // dispatches a synthetic DOM event or writes a parameter.
     if let rect=try? await self.web.callAsyncJavaScript("""
      const b=selected();if(!b||b.row!==row||b.col!==col)return null;
      const root=[...document.querySelectorAll('#knobs .parameter')].find(e=>e.querySelector('label')?.textContent===name);
      const el=root?.querySelector(controlView==='knobs'?'.knob':'input[type=range]');
      if(!el||getComputedStyle(el).display==='none')return null;
      const r=el.getBoundingClientRect();if(r.width<20||r.height<20)return null;
      return {x:r.x,y:r.y,width:r.width,height:r.height,view:controlView};
      """,arguments:["name":info["name"] ?? "","row":info["row"] ?? -1,"col":info["col"] ?? -1],in:nil,contentWorld:.page) as? [String:Any],let bytes=try? JSONSerialization.data(withJSONObject:rect),let value=String(data:bytes,encoding:.utf8) {
      self.qaDirectGeometry?.text=rect["view"] as? String;self.qaDirectGeometry?.accessibilityValue=value
     }
     try? await Task.sleep(nanoseconds:200_000_000)
    }
   }
  } catch {qaLabel?.text="USB test stopped: \(error.localizedDescription)"}
 }
 func finishDirectControls() async {
  guard !qaFinishing else{return};qaFinishing=true;qaFinishButton?.isEnabled=false;qaLabel?.text="Restoring original tone…"
  do {
   guard let result=try await native("qualification",["operation":"finish"]) as? [String:Any],result["toneRestored"] as? Bool==true,result["locationRestored"] as? Bool==true,result["dirtyPreserved"] as? Bool==true,result["savedPresetsPreserved"] as? Bool==true else{throw CPError("Original restoration is not fully confirmed.")}
   await keepDirectQualificationRoute()
   qaDirectInfo=nil;_ = try await web.callAsyncJavaScript("accept(await api('state'));selection=null;renderGrid();renderParameters();",arguments:[:],in:nil,contentWorld:.page)
   qaLabel?.text="Original tone restored"
  } catch {qaLabel?.text="Restoration stopped: \(error.localizedDescription)"}
 }
 func verifyDirectUSB() async {
  let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
  var report:[String:Any]=["capturedAt":ISO8601DateFormatter().string(from:Date()),"appBuild":Bundle.main.object(forInfoDictionaryKey:"CFBundleVersion") ?? "", "selectedTransport":mode,"idleTimerDisabled":UIApplication.shared.isIdleTimerDisabled]
  #if QCPAD_STORE
  report["error"]="This bridge-only build cannot qualify direct USB."
  #else
  if let raw=CPDriverStatusJSON(){defer{CPFree(raw)};report["driverWorkspace"]=try? JSONSerialization.jsonObject(with:Data(String(cString:raw).utf8))}
  do {
   // State is read-only; never recall a stored preset or change a parameter.
   var value:[String:Any]=[:]
   for _ in 0..<40 {
    value=try await native("state",[:]) as? [String:Any] ?? [:]
    if value["connected"] as? Bool==true {break}
    try await Task.sleep(nanoseconds:500_000_000)
   }
   for key in ["connected","transport","runtimePlatform","networkRequired","message","engine"]{report[key]=value[key]}
   if value["connected"] as? Bool==true {
    let data=try JSONSerialization.data(withJSONObject:value,options:.sortedKeys)
    try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
    let backup=folder.appendingPathComponent("direct-usb-before.json");try data.write(to:backup,options:.atomic)
    try FileManager.default.setAttributes([.posixPermissions:0o600],ofItemAtPath:backup.path)
    report["snapshotCaptured"]=true
   }
  } catch {report["error"]=error.localizedDescription}
  #endif
  do {try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true);try JSONSerialization.data(withJSONObject:report,options:.prettyPrinted).write(to:folder.appendingPathComponent("direct-usb.json"),options:.atomic)}catch{}
 }
}
#endif

// System Files/AirDrop presentation stays local to the tablet; helpers never choose paths.
extension Controller:UIDocumentPickerDelegate {
 static let maximumPresetDocumentBytes=512*1024
 func readPresetDocument(_ url:URL)throws->[String:Any]{
  let allowed=url.startAccessingSecurityScopedResource();defer{if allowed{url.stopAccessingSecurityScopedResource()}}
  let values=try url.resourceValues(forKeys:[.fileSizeKey,.isRegularFileKey]);guard values.isRegularFile==true,let size=values.fileSize,size>0,size<=Self.maximumPresetDocumentBytes else{throw CPError("Choose a preset file smaller than 512 KB.")}
  let data=try Data(contentsOf:url);guard data.count<=Self.maximumPresetDocumentBytes,let text=String(data:data,encoding:.utf8) else{throw CPError("Preset files must contain UTF-8 text.")}
  return ["filename":url.lastPathComponent,"text":text,"bytes":data.count,"sha256":SHA256.hash(data:data).map{String(format:"%02x",$0)}.joined()]
 }
 func makeDependencyDocument(_ body:[String:Any])throws->URL{
  guard let text=body["text"] as? String,let data=text.data(using:.utf8),data.count<=128*1024 else{throw CPError("The sound list could not be saved.")}
  let supplied=body["filename"] as? String ?? "Preset - Sounds needed.txt",invalid=CharacterSet.controlCharacters.union(CharacterSet(charactersIn:"/\\:"));let name=String(supplied.components(separatedBy:invalid).joined(separator:"_").prefix(100))
  let directory=FileManager.default.temporaryDirectory.appendingPathComponent("QCPad Export "+UUID().uuidString);try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true);let url=directory.appendingPathComponent(name.hasSuffix(".txt") ? name:name+".txt");try data.write(to:url,options:.atomic);return url
 }
 func makePresetDocument(_ body:[String:Any])throws->URL{
  guard let text=body["text"] as? String,let data=text.data(using:.utf8),data.count<=Self.maximumPresetDocumentBytes,let object=try JSONSerialization.jsonObject(with:data) as? [String:Any],object["format"] as? String=="QCPadPreset" else{throw CPError("Invalid QCPad preset export.")}
  let supplied=(body["filename"] as? String ?? "Preset.qcpreset");let invalid=CharacterSet.controlCharacters.union(CharacterSet(charactersIn:"/\\:"));var name=supplied.components(separatedBy:invalid).joined(separator:"_");name=String(name.prefix(80));if !name.lowercased().hasSuffix(".qcpreset"){name+=".qcpreset"}
  let directory=FileManager.default.urls(for:.cachesDirectory,in:.userDomainMask)[0].appendingPathComponent("Preset Exports").appendingPathComponent(UUID().uuidString)
  try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true);let url=directory.appendingPathComponent(name);try data.write(to:url,options:.atomic);try FileManager.default.setAttributes([.protectionKey:FileProtectionType.completeUntilFirstUserAuthentication],ofItemAtPath:url.path);return url
 }
 func readIRDocument(_ url:URL)throws->[String:Any]{
  let allowed=url.startAccessingSecurityScopedResource();defer{if allowed{url.stopAccessingSecurityScopedResource()}}
  let values=try url.resourceValues(forKeys:[.fileSizeKey,.isRegularFileKey]);guard values.isRegularFile==true,let size=values.fileSize,size>=44,size<=Self.maximumPresetDocumentBytes else{throw CPError("Choose a WAV smaller than 512 KB.")}
  let data=try Data(contentsOf:url);guard data.count>=44,data.count<=Self.maximumPresetDocumentBytes,data.prefix(4)==Data("RIFF".utf8),data.subdata(in:8..<12)==Data("WAVE".utf8) else{throw CPError("Choose a WAV audio file.")}
  return ["filename":url.lastPathComponent,"data":data.base64EncodedString(),"bytes":data.count,"sha256":SHA256.hash(data:data).map{String(format:"%02x",$0)}.joined()]
 }
 func makeIRDocument(_ body:[String:Any])throws->URL{
  guard let encoded=body["data"] as? String,encoded.count<=700000,let data=Data(base64Encoded:encoded),data.count>=44,data.count<=Self.maximumPresetDocumentBytes,data.prefix(4)==Data("RIFF".utf8),data.subdata(in:8..<12)==Data("WAVE".utf8),let sha=body["sha256"] as? String,sha==SHA256.hash(data:data).map({String(format:"%02x",$0)}).joined() else{throw CPError("Invalid IR WAV export.")}
  let invalid=CharacterSet.controlCharacters.union(CharacterSet(charactersIn:"/\\:"));var name=(body["filename"] as? String ?? "Impulse.wav").components(separatedBy:invalid).joined(separator:"_");name=String(name.prefix(80));if !name.lowercased().hasSuffix(".wav"){name+=".wav"}
  let directory=FileManager.default.urls(for:.cachesDirectory,in:.userDomainMask)[0].appendingPathComponent("IR Exports").appendingPathComponent(UUID().uuidString)
  try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true);let url=directory.appendingPathComponent(name);try data.write(to:url,options:.atomic);try FileManager.default.setAttributes([.protectionKey:FileProtectionType.completeUntilFirstUserAuthentication],ofItemAtPath:url.path);return url
 }
 func finishDocument(_ result:Result<[String:Any],Error>){guard let continuation=documentCompletion else{return};documentCompletion=nil;documentKind="";continuation.resume(with:result)}
 func pickPresetDocument(ir:Bool=false)async throws->[String:Any]{
  guard documentCompletion==nil else{throw CPError("Finish the current file selection first.")}
  return try await withCheckedThrowingContinuation{continuation in
   documentCompletion=continuation;documentKind=ir ? "irImport":"import";let type=UTType(exportedAs:"com.privatezero.qcpreset",conformingTo:.json);let picker=UIDocumentPickerViewController(forOpeningContentTypes:ir ? [.wav]:[type,.json],asCopy:true);picker.delegate=self;picker.allowsMultipleSelection=false;present(picker,animated:true)
  }
 }
 func exportDependencyDocument(_ body:[String:Any])async throws->[String:Any]{
  guard documentCompletion==nil else{throw CPError("Finish the current file selection first.")};let url=try makeDependencyDocument(body)
  return try await withCheckedThrowingContinuation{continuation in documentCompletion=continuation;documentKind="export";let picker=UIDocumentPickerViewController(forExporting:[url],asCopy:true);picker.delegate=self;present(picker,animated:true)}
 }
 func exportPresetDocument(_ body:[String:Any],ir:Bool=false)async throws->[String:Any]{
  guard documentCompletion==nil else{throw CPError("Finish the current file selection first.")};let url=try ir ? makeIRDocument(body):makePresetDocument(body)
  return try await withCheckedThrowingContinuation{continuation in
   documentCompletion=continuation;documentKind="export"
   if body["share"] as? Bool==true{
    let extra=try? (body["dependencyText"] as? String).map{try makeDependencyDocument(["filename":body["dependencyFilename"] ?? "Sounds needed.txt","text":$0])};let urls=[url]+(extra.map{[$0]} ?? []);let activity=UIActivityViewController(activityItems:urls,applicationActivities:nil);activity.popoverPresentationController?.sourceView=view;activity.popoverPresentationController?.sourceRect=CGRect(x:view.bounds.midX,y:view.bounds.midY,width:1,height:1)
    activity.completionWithItemsHandler={_,completed,_,error in Task{@MainActor in if let error{self.finishDocument(.failure(error))}else{self.finishDocument(.success(["exported":completed,"cancelled":!completed]))}}};present(activity,animated:true)
   }else{let extra=try? (body["dependencyText"] as? String).map{try makeDependencyDocument(["filename":body["dependencyFilename"] ?? "Sounds needed.txt","text":$0])};let picker=UIDocumentPickerViewController(forExporting:[url]+(extra.map{[$0]} ?? []),asCopy:true);picker.delegate=self;present(picker,animated:true)}
  }
 }
 func documentPickerWasCancelled(_ controller:UIDocumentPickerViewController){finishDocument(.success(["cancelled":true]))}
 func documentPicker(_ controller:UIDocumentPickerViewController,didPickDocumentsAt urls:[URL]){
  guard let url=urls.first else{finishDocument(.success(["cancelled":true]));return}
  do{finishDocument(.success(documentKind=="import" ? try readPresetDocument(url):documentKind=="irImport" ? try readIRDocument(url):["exported":true]))}catch{finishDocument(.failure(error))}
 }
}
