import UIKit
import WebKit
import CoreMIDI
import Security

struct Pairing: Codable {
 var mode = "usb"
 var midiDevice = ""
 var midiChannel = 1
 func validated() throws -> Pairing {
  guard (1...16).contains(midiChannel), mode=="usb" || mode=="midi" else {throw CPError("Choose direct USB editor or USB MIDI and channel 1–16.")}
  return self
 }
}
struct CPError: LocalizedError {let text:String;init(_ text:String){self.text=text};var errorDescription:String?{text}}
final class MIDIController {
 var client=MIDIClientRef(),port=MIDIPortRef()
 init(){MIDIClientCreateWithBlock("CortexPad" as CFString,&client){_ in};MIDIOutputPortCreate(client,"CortexPad" as CFString,&port)}
 deinit{MIDIPortDispose(port);MIDIClientDispose(client)}
 func destinations()->[(String,String,MIDIEndpointRef)]{
  (0..<MIDIGetNumberOfDestinations()).compactMap{i in let e=MIDIGetDestination(i);var n:Unmanaged<CFString>?;MIDIObjectGetStringProperty(e,kMIDIPropertyDisplayName,&n);let name=n?.takeRetainedValue() as String? ?? "";var uid:Int32=0;MIDIObjectGetIntegerProperty(e,kMIDIPropertyUniqueID,&uid);return name.lowercased().contains("quad cortex") ? (String(uid),name,e):nil}
 }
 func endpoint(_ p:Pairing)->MIDIEndpointRef? {destinations().first{$0.0 == p.midiDevice}?.2}
 func command(_ b:[String:Any],pairing p:Pairing)throws{
  guard let dest=endpoint(p) else{throw CPError("Connect the selected Quad Cortex by USB and enable MIDI over USB.")}
  let ch=UInt8(p.midiChannel-1)
  func integer(_ key:String,_ bounds:ClosedRange<Int>)throws->Int{guard let n=b[key] as? Int,bounds.contains(n) else{throw CPError("Invalid MIDI command.")};return n}
  func send(_ bytes:[UInt8])throws {var list=MIDIPacketList();let status=withUnsafeMutablePointer(to:&list){ptr->OSStatus in let packet=MIDIPacketListInit(ptr);return bytes.withUnsafeBufferPointer{buffer in guard MIDIPacketListAdd(ptr,MemoryLayout<MIDIPacketList>.size,packet,0,bytes.count,buffer.baseAddress!) != nil else{return OSStatus(-1)};return MIDISend(port,dest,ptr)}};guard status == noErr else{throw CPError("MIDI transmission failed.")}}
  func cc(_ n:UInt8,_ v:UInt8)throws{try send([0xb0|ch,n,v])}
  switch b["action"] as? String {
  case "scene":try cc(43,UInt8(integer("scene",0...7)))
  case "stomp":try cc(UInt8(35+integer("switch",0...7)),127)
  case "tap":try cc(44,127)
  case "tuner":try cc(45,(b["shown"] as? Bool ?? false) ? 127:0)
  case "mode":try cc(47,UInt8(integer("mode",0...2)))
  case "preset":let n=try integer("position",0...255);try cc(32,UInt8(integer("setlist",0...12)));try cc(0,UInt8(n/128));try send([0xc0|ch,UInt8(n%128)])
  case "refresh","select":break
  default:throw CPError("Use Direct USB editor mode for model editing.")
  }
 }
}
final class Controller:UIViewController,WKScriptMessageHandler,WKNavigationDelegate,WKUIDelegate {
 var web:WKWebView!;var pairing:Pairing?;let midi=MIDIController();var tunerActive=false
 var diagnosticTimer:Timer?
 override var supportedInterfaceOrientations:UIInterfaceOrientationMask{.landscape}
 override var prefersStatusBarHidden:Bool{true}
 override func viewDidLoad(){
  super.viewDidLoad();applyIdlePolicy();view.backgroundColor = .black
  let config=WKWebViewConfiguration();config.userContentController.add(self,name:"cortex");web=WKWebView(frame:.zero,configuration:config);web.navigationDelegate=self;web.uiDelegate=self;web.isOpaque=false;web.backgroundColor = .black;web.scrollView.isScrollEnabled=false;web.translatesAutoresizingMaskIntoConstraints=false;view.addSubview(web)
  NSLayoutConstraint.activate([web.leadingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.leadingAnchor),web.trailingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.trailingAnchor),web.topAnchor.constraint(equalTo:view.safeAreaLayoutGuide.topAnchor),web.bottomAnchor.constraint(equalTo:view.safeAreaLayoutGuide.bottomAnchor)])
  let query:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"CortexPad.Connection",kSecAttrAccount as String:"bridge",kSecReturnData as String:true]
  var item:CFTypeRef?;if SecItemCopyMatching(query as CFDictionary,&item)==errSecSuccess,let data=item as? Data {pairing=try? JSONDecoder().decode(Pairing.self,from:data).validated()}


  NotificationCenter.default.addObserver(self,selector:#selector(applyIdlePolicy),name:UIApplication.willEnterForegroundNotification,object:nil)
  NotificationCenter.default.addObserver(self,selector:#selector(background),name:UIApplication.didEnterBackgroundNotification,object:nil)
  let index=Bundle.main.url(forResource:"index",withExtension:"html",subdirectory:"web")!;web.loadFileURL(index,allowingReadAccessTo:index.deletingLastPathComponent())
 }
 func webView(_ webView:WKWebView,didFinish navigation:WKNavigation!){
  #if DEBUG
  guard CommandLine.arguments.contains("--verify") else{return}
  Task{@MainActor in
   let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
   do{
    try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
    try await Task.sleep(nanoseconds:2_000_000_000)
    _=try await web.evaluateJavaScript("document.querySelector('.cell:not(:empty)')?.click()")
    try await Task.sleep(nanoseconds:500_000_000)
    let result=try await web.callAsyncJavaScript("return {connected:window.CortexUI.state.connected,message:window.CortexUI.state.message,engine:window.CortexUI.state.engine,runtimePlatform:window.CortexUI.state.runtimePlatform,networkRequired:window.CortexUI.state.networkRequired,footer:document.getElementById('footer-status').textContent,transport:window.CortexUI.state.transport,width:innerWidth,height:innerHeight,bodyWidth:document.body.scrollWidth,bodyHeight:document.body.scrollHeight,gridCells:document.querySelectorAll('.cell').length,selected:document.getElementById('model-name').textContent,knobs:document.querySelectorAll('#knobs .parameter').length,parametersBottom:document.getElementById('parameters').getBoundingClientRect().bottom,native:!!window.webkit.messageHandlers.cortex};",arguments:[:],in:nil,contentWorld:.page)
    var report=result as? [String:Any] ?? [:];report["driverWorkspace"]=driverStatus();report["appBuild"]=Bundle.main.object(forInfoDictionaryKey:"CFBundleVersion");report["idleTimerDisabled"]=UIApplication.shared.isIdleTimerDisabled;report["driverBundled"]=FileManager.default.fileExists(atPath:Bundle.main.bundlePath+"/SystemExtensions/com.privatezero.cortexpad.usbdriver.dext/com.privatezero.cortexpad.usbdriver");try JSONSerialization.data(withJSONObject:report,options:.prettyPrinted).write(to:folder.appendingPathComponent("layout.json"))
    let image=UIGraphicsImageRenderer(bounds:view.bounds).image{_ in view.drawHierarchy(in:view.bounds,afterScreenUpdates:true)};try image.pngData()?.write(to:folder.appendingPathComponent("grid.png"))
    _=try await web.evaluateJavaScript("document.getElementById('directory-tab').click()")
    try await Task.sleep(nanoseconds:200_000_000)
    let dir=UIGraphicsImageRenderer(bounds:view.bounds).image{_ in view.drawHierarchy(in:view.bounds,afterScreenUpdates:true)};try dir.pngData()?.write(to:folder.appendingPathComponent("directory.png"))
    _=try await web.evaluateJavaScript("document.getElementById('grid-tab').click()")
   }catch{try? error.localizedDescription.write(to:folder.appendingPathComponent("error.txt"),atomically:true,encoding:.utf8)}
  }
  diagnosticTimer?.invalidate()
  diagnosticTimer=Timer.scheduledTimer(withTimeInterval:5,repeats:true){[weak self] _ in
   Task{@MainActor in guard let self else{return};await self.writeUSBDiagnostic()}
  }
  #endif
 }
 @objc func applyIdlePolicy(){UIApplication.shared.isIdleTimerDisabled=UserDefaults.standard.object(forKey:"KeepScreenAwake") as? Bool ?? true}
 func driverStatus()->[String:Any]{guard let raw=CPDriverStatusJSON() else{return ["error":"Registration query returned no data."]};defer{CPFree(raw)};return (try? JSONSerialization.jsonObject(with:Data(String(cString:raw).utf8))) as? [String:Any] ?? [:]}
 func writeUSBDiagnostic() async {
  #if DEBUG
  let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
  do{try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
   let value=try await web.callAsyncJavaScript("const s=window.CortexUI.state;return {connected:s.connected,message:s.message,transport:s.transport,engine:s.engine,runtimePlatform:s.runtimePlatform,networkRequired:s.networkRequired,firmware:s.firmware,name:s.name,slot:s.slot,position:s.position,folder:s.folder,scene:s.scene,rows:s.rows};",arguments:[:],in:nil,contentWorld:.page)
   var report=value as? [String:Any] ?? [:];report["driverWorkspace"]=driverStatus();report["idleTimerDisabled"]=UIApplication.shared.isIdleTimerDisabled;report["appBuild"]=Bundle.main.object(forInfoDictionaryKey:"CFBundleVersion");report["capturedAt"]=ISO8601DateFormatter().string(from:Date())
   try JSONSerialization.data(withJSONObject:report,options:.prettyPrinted).write(to:folder.appendingPathComponent("usb-state.json"),options:.atomic)
  }catch{try? error.localizedDescription.write(to:folder.appendingPathComponent("diagnostic-error.txt"),atomically:true,encoding:.utf8)}
  #endif
 }

 func store(_ p:Pairing)throws{let data=try JSONEncoder().encode(p);let query:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"CortexPad.Connection",kSecAttrAccount as String:"bridge"];let status=SecItemUpdate(query as CFDictionary,[kSecValueData as String:data] as CFDictionary);if status==errSecItemNotFound{var add=query;add[kSecValueData as String]=data;add[kSecAttrAccessible as String]=kSecAttrAccessibleWhenUnlockedThisDeviceOnly;guard SecItemAdd(add as CFDictionary,nil)==errSecSuccess else{throw CPError("Could not save pairing securely.")}}else if status != errSecSuccess{throw CPError("Could not save pairing securely.")}}
 func midiState()->[String:Any]{["connected":pairing.map{midi.endpoint($0) != nil} ?? false,"transport":"midi","rows":[],"message":"USB MIDI sends performance commands. Presets, current scene and parameter values are not read back."]}
 let nativeQueue=DispatchQueue(label:"CortexPad.NativeEditor",qos:.userInitiated,attributes:.concurrent)
 func native(_ action:String,_ body:[String:Any]) async throws -> Any {
  let json=String(data:try JSONSerialization.data(withJSONObject:body),encoding:.utf8) ?? "{}"
  let bundle=Bundle.main.resourcePath!;let data=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("CortexPad").path
  try FileManager.default.createDirectory(atPath:data,withIntermediateDirectories:true)
  return try await withCheckedThrowingContinuation { continuation in
   nativeQueue.async {
    let result=action.withCString { a in json.withCString { p in bundle.withCString { b in data.withCString { d in CPNativeJSON(a,p,b,d) } } } }
    guard let result else{continuation.resume(throwing:CPError("Native USB editor did not return a result."));return}
    defer{CPFree(result)}
    do{let value=try JSONSerialization.jsonObject(with:Data(String(cString:result).utf8));if let e=(value as? [String:Any])?["error"] as? String{throw CPError(e)};continuation.resume(returning:value)}catch{continuation.resume(throwing:error)}
   }
  }
 }
 func handle(_ action:String,_ body:[String:Any]) async throws -> Any {
  switch action {
  case "configuration":return ["paired":true,"mode":pairing?.mode == "midi" ? "midi":"usb","midiChannel":pairing?.midiChannel ?? 1,"midiDevices":midi.destinations().map{["id":$0.0,"name":$0.1]}] as [String:Any]
  case "driverSettings":await UIApplication.shared.open(URL(string:UIApplication.openSettingsURLString)!);return ["ok":true]
  case "configure":
   let mode=body["mode"] as? String ?? "usb"
   guard mode=="usb" || mode=="midi" else{throw CPError("Choose the direct USB editor or USB MIDI performance controls.")}
   let p=Pairing(mode:mode,midiDevice:body["midiDevice"] as? String ?? "",midiChannel:body["midiChannel"] as? Int ?? 1)
   if mode=="midi"{guard midi.endpoint(p) != nil else{throw CPError("Connect Quad Cortex directly by USB and enable MIDI over USB.")}}
   try store(p);pairing=p;return ["ok":true]
  case "state":if pairing?.mode=="midi"{return midiState()};return try await native(action,body)
  case "catalog","captures":if pairing?.mode=="midi"{return []};return try await native(action,body)
  case "command":
   let result:Any;if pairing?.mode=="midi",let p=pairing{try midi.command(body,pairing:p);result=midiState()}else{result=try await native(action,body)}
   if body["action"] as? String == "tuner"{tunerActive=body["shown"] as? Bool ?? false};return result
  default:throw CPError("Unsupported request.")
  }
 }
 func userContentController(_ userContentController:WKUserContentController,didReceive message:WKScriptMessage){
  guard message.frameInfo.isMainFrame,message.frameInfo.request.url?.isFileURL == true,let b=message.body as? [String:Any],let id=b["id"] as? Int,let action=b["action"] as? String else{return}
  Task{@MainActor in var result:Any;do{result=try await handle(action,b["payload"] as? [String:Any] ?? [:])}catch{result=["error":error.localizedDescription]};if let data=try? JSONSerialization.data(withJSONObject:result,options:[.fragmentsAllowed]),let json=String(data:data,encoding:.utf8){web.evaluateJavaScript("window.CortexNative.reply(\(id),\(json))",completionHandler:nil)}}
 }
 @objc func background(){guard tunerActive else{return};Task{_ = try? await handle("command",["action":"tuner","shown":false])}}
 func webView(_ webView:WKWebView,decidePolicyFor action:WKNavigationAction,decisionHandler:@escaping(WKNavigationActionPolicy)->Void){decisionHandler(action.request.url?.isFileURL == true ? .allow:.cancel)}
 func webView(_ webView:WKWebView,runJavaScriptConfirmPanelWithMessage message:String,initiatedByFrame frame:WKFrameInfo,completionHandler:@escaping(Bool)->Void){let a=UIAlertController(title:"CortexPad",message:message,preferredStyle:.alert);a.addAction(UIAlertAction(title:"Cancel",style:.cancel){_ in completionHandler(false)});a.addAction(UIAlertAction(title:"Continue",style:.default){_ in completionHandler(true)});present(a,animated:true)}
 func webView(_ webView:WKWebView,runJavaScriptTextInputPanelWithPrompt prompt:String,defaultText:String?,initiatedByFrame frame:WKFrameInfo,completionHandler:@escaping(String?)->Void){let a=UIAlertController(title:"CortexPad",message:prompt,preferredStyle:.alert);a.addTextField{$0.text=defaultText};a.addAction(UIAlertAction(title:"Cancel",style:.cancel){_ in completionHandler(nil)});a.addAction(UIAlertAction(title:"OK",style:.default){_ in completionHandler(a.textFields?.first?.text)});present(a,animated:true)}
}
@main final class App:UIResponder,UIApplicationDelegate {
 var window:UIWindow?
 func application(_ application:UIApplication,didFinishLaunchingWithOptions:[UIApplication.LaunchOptionsKey:Any]?=nil)->Bool{window=UIWindow(frame:UIScreen.main.bounds);window?.rootViewController=Controller();window?.makeKeyAndVisible();return true}
}
