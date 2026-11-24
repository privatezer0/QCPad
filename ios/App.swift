import UIKit
import WebKit
import CoreMIDI
import CryptoKit
import Security

struct Pairing: Codable {
 var mode = "bridge"
 var url = ""
 var token = ""
 var pin = ""
 var midiDevice = ""
 var midiChannel = 1
 func validated() throws -> Pairing {
  guard (1...16).contains(midiChannel) else { throw CPError("Choose MIDI channel 1–16.") }
  guard mode == "bridge" || mode == "midi" else { throw CPError("Unknown connection mode.") }
  if mode == "bridge" {
   guard let u = URL(string:url), u.scheme == "https", u.host != nil, u.user == nil, u.password == nil, u.query == nil, u.fragment == nil, (u.path.isEmpty || u.path == "/"), token.count >= 32, pin.count == 64, pin.allSatisfy({$0.isHexDigit}) else { throw CPError("Paste the complete pairing details from CortexPad Bridge.") }
  }
  return self
 }
}
struct CPError: LocalizedError {let text:String;init(_ text:String){self.text=text};var errorDescription:String?{text}}
final class PinnedSession: NSObject, URLSessionDelegate, URLSessionTaskDelegate {
 let pairing: Pairing
 lazy var session:URLSession = {let c=URLSessionConfiguration.ephemeral;c.timeoutIntervalForRequest=40;c.requestCachePolicy = .reloadIgnoringLocalCacheData;return URLSession(configuration:c,delegate:self,delegateQueue:nil)}()
 init(_ pairing:Pairing){self.pairing=pairing}
 func urlSession(_ session:URLSession,didReceive challenge:URLAuthenticationChallenge,completionHandler:@escaping(URLSession.AuthChallengeDisposition,URLCredential?)->Void){
  guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust, challenge.protectionSpace.host == URL(string:pairing.url)?.host, let trust=challenge.protectionSpace.serverTrust, let cert=SecTrustGetCertificateAtIndex(trust,0) else {completionHandler(.cancelAuthenticationChallenge,nil);return}
  let pin=SHA256.hash(data:SecCertificateCopyData(cert) as Data).map{String(format:"%02x",$0)}.joined()
  if pin == pairing.pin.lowercased(){completionHandler(.useCredential,URLCredential(trust:trust))}else{completionHandler(.cancelAuthenticationChallenge,nil)}
 }
 func urlSession(_ session:URLSession,task:URLSessionTask,willPerformHTTPRedirection response:HTTPURLResponse,newRequest request:URLRequest,completionHandler:@escaping(URLRequest?)->Void){completionHandler(nil)}
 func request(_ path:String,body:[String:Any]?=nil) async throws -> Any {
  guard let u=URL(string:pairing.url.trimmingCharacters(in:CharacterSet(charactersIn:"/"))+"/"+path) else{throw CPError("Invalid bridge address.")}
  var r=URLRequest(url:u);r.setValue(pairing.token,forHTTPHeaderField:"X-CortexPad-Token")
  if let body{r.httpMethod="POST";r.setValue("application/json",forHTTPHeaderField:"Content-Type");r.httpBody=try JSONSerialization.data(withJSONObject:body)}
  let (data,response)=try await session.data(for:r)
  guard data.count<16_000_000 else{throw CPError("The bridge response is too large.")}
  let value=try JSONSerialization.jsonObject(with:data)
  guard (response as? HTTPURLResponse)?.statusCode == 200 else{throw CPError((value as? [String:Any])?["error"] as? String ?? "Bridge request failed.")}
  return value
 }
}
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
  default:throw CPError("This requires the Mac USB editor bridge.")
  }
 }
}
final class Controller:UIViewController,WKScriptMessageHandler,WKNavigationDelegate,WKUIDelegate {
 var web:WKWebView!;var pairing:Pairing?;var bridge:PinnedSession?;let midi=MIDIController();var tunerActive=false
 override var supportedInterfaceOrientations:UIInterfaceOrientationMask{.landscape}
 override var prefersStatusBarHidden:Bool{true}
 override func viewDidLoad(){
  super.viewDidLoad();view.backgroundColor = .black
  let config=WKWebViewConfiguration();config.userContentController.add(self,name:"cortex");web=WKWebView(frame:.zero,configuration:config);web.navigationDelegate=self;web.uiDelegate=self;web.isOpaque=false;web.backgroundColor = .black;web.scrollView.isScrollEnabled=false;web.translatesAutoresizingMaskIntoConstraints=false;view.addSubview(web)
  NSLayoutConstraint.activate([web.leadingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.leadingAnchor),web.trailingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.trailingAnchor),web.topAnchor.constraint(equalTo:view.safeAreaLayoutGuide.topAnchor),web.bottomAnchor.constraint(equalTo:view.safeAreaLayoutGuide.bottomAnchor)])
  let query:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"CortexPad.Connection",kSecAttrAccount as String:"bridge",kSecReturnData as String:true]
  var item:CFTypeRef?;if SecItemCopyMatching(query as CFDictionary,&item)==errSecSuccess,let data=item as? Data {pairing=try? JSONDecoder().decode(Pairing.self,from:data).validated()}
  #if DEBUG
  let file=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("BridgePairing.json")
  if let data=try? Data(contentsOf:file),let p=try? JSONDecoder().decode(Pairing.self,from:data).validated(){pairing=p;try? store(p);try? FileManager.default.removeItem(at:file)}
  #endif
  if let p=pairing,p.mode=="bridge"{bridge=PinnedSession(p)}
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
    let result=try await web.callAsyncJavaScript("return {connected:window.CortexUI.state.connected,transport:window.CortexUI.state.transport,width:innerWidth,height:innerHeight,bodyWidth:document.body.scrollWidth,bodyHeight:document.body.scrollHeight,gridCells:document.querySelectorAll('.cell').length,selected:document.getElementById('model-name').textContent,knobs:document.querySelectorAll('#knobs .parameter').length,parametersBottom:document.getElementById('parameters').getBoundingClientRect().bottom,native:!!window.webkit.messageHandlers.cortex};",arguments:[:],in:nil,contentWorld:.page)
    try JSONSerialization.data(withJSONObject:result,options:.prettyPrinted).write(to:folder.appendingPathComponent("layout.json"))
    let image=UIGraphicsImageRenderer(bounds:view.bounds).image{_ in view.drawHierarchy(in:view.bounds,afterScreenUpdates:true)};try image.pngData()?.write(to:folder.appendingPathComponent("grid.png"))
    _=try await web.evaluateJavaScript("document.getElementById('directory-tab').click()")
    try await Task.sleep(nanoseconds:200_000_000)
    let dir=UIGraphicsImageRenderer(bounds:view.bounds).image{_ in view.drawHierarchy(in:view.bounds,afterScreenUpdates:true)};try dir.pngData()?.write(to:folder.appendingPathComponent("directory.png"))
    _=try await web.evaluateJavaScript("document.getElementById('grid-tab').click()")
   }catch{try? error.localizedDescription.write(to:folder.appendingPathComponent("error.txt"),atomically:true,encoding:.utf8)}
  }
  #endif
 }

 func store(_ p:Pairing)throws{let data=try JSONEncoder().encode(p);let query:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"CortexPad.Connection",kSecAttrAccount as String:"bridge"];let status=SecItemUpdate(query as CFDictionary,[kSecValueData as String:data] as CFDictionary);if status==errSecItemNotFound{var add=query;add[kSecValueData as String]=data;add[kSecAttrAccessible as String]=kSecAttrAccessibleWhenUnlockedThisDeviceOnly;guard SecItemAdd(add as CFDictionary,nil)==errSecSuccess else{throw CPError("Could not save pairing securely.")}}else if status != errSecSuccess{throw CPError("Could not save pairing securely.")}}
 func midiState()->[String:Any]{["connected":pairing.map{midi.endpoint($0) != nil} ?? false,"transport":"midi","rows":[],"message":"USB MIDI sends performance commands. Presets, current scene and parameter values are not read back."]}
 func handle(_ action:String,_ body:[String:Any]) async throws -> Any {
  switch action {
  case "configuration":return ["paired":pairing != nil,"mode":pairing?.mode ?? "bridge","midiChannel":pairing?.midiChannel ?? 1,"midiDevices":midi.destinations().map{["id":$0.0,"name":$0.1]}] as [String:Any]
  case "configure":let data=try JSONSerialization.data(withJSONObject:body);let mode=body["mode"] as? String ?? "bridge";let p:Pairing
   if mode=="midi"{p=Pairing(mode:mode,midiDevice:body["midiDevice"] as? String ?? "",midiChannel:body["midiChannel"] as? Int ?? 1)}else{p=try JSONDecoder().decode(Pairing.self,from:try JSONSerialization.data(withJSONObject:["mode":mode,"url":body["url"] ?? "","token":body["token"] ?? "","pin":body["pin"] ?? "","midiDevice":"","midiChannel":1]))};_ = data
   _=try p.validated();if p.mode=="bridge"{let candidate=PinnedSession(p);_ = try await candidate.request("state");bridge=candidate}else{guard midi.endpoint(p) != nil else{throw CPError("The selected Quad Cortex USB MIDI port is unavailable.")};bridge=nil};try store(p);pairing=p;return ["ok":true]
  case "state":if pairing?.mode=="midi"{return midiState()};guard let bridge else{return ["connected":false,"rows":[],"message":"Pair CortexPad Bridge or connect Quad Cortex by USB MIDI."]};return try await bridge.request("state")
  case "catalog","captures":guard let bridge else{return []};return try await bridge.request(action)
  case "command":
   let result:Any;if pairing?.mode=="midi",let p=pairing{try midi.command(body,pairing:p);result=midiState()}else{guard let bridge else{throw CPError("Connect Quad Cortex first.")};result=try await bridge.request("command",body:body)}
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
