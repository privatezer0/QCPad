import UIKit
import WebKit
import Security
import Network

final class Controller:UIViewController,WKScriptMessageHandler,WKNavigationDelegate,WKUIDelegate {
 var web:WKWebView!;var pairing:Pairing?;var bridge:BridgeClient?;var tunerActive=false
 var diagnosticTimer:Timer?;let discovery=BridgeDiscovery()
 override var supportedInterfaceOrientations:UIInterfaceOrientationMask{.landscape}
 override var prefersStatusBarHidden:Bool{true}
 override func viewDidLoad(){
  super.viewDidLoad();applyIdlePolicy();view.backgroundColor = .black
  let config=WKWebViewConfiguration();config.userContentController.add(self,name:"cortex");web=WKWebView(frame:.zero,configuration:config);web.allowsLinkPreview=false;web.scrollView.delaysContentTouches=false;web.navigationDelegate=self;web.uiDelegate=self;web.isOpaque=false;web.backgroundColor = .black;web.scrollView.isScrollEnabled=false;web.translatesAutoresizingMaskIntoConstraints=false;view.addSubview(web)
  NSLayoutConstraint.activate([web.leadingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.leadingAnchor),web.trailingAnchor.constraint(equalTo:view.safeAreaLayoutGuide.trailingAnchor),web.topAnchor.constraint(equalTo:view.safeAreaLayoutGuide.topAnchor),web.bottomAnchor.constraint(equalTo:view.safeAreaLayoutGuide.bottomAnchor)])
  let query:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"CortexPad.Connection",kSecAttrAccount as String:"bridge",kSecReturnData as String:true]
  var item:CFTypeRef?;if SecItemCopyMatching(query as CFDictionary,&item)==errSecSuccess,let data=item as? Data {pairing=try? JSONDecoder().decode(Pairing.self,from:data);if let pairing{bridge=BridgeClient(pairing)}}


  NotificationCenter.default.addObserver(self,selector:#selector(applyIdlePolicy),name:UIApplication.willEnterForegroundNotification,object:nil)
  NotificationCenter.default.addObserver(self,selector:#selector(background),name:UIApplication.didEnterBackgroundNotification,object:nil)
  #if DEBUG
  let privatePair=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("PedalBridgePairing.txt")
  if CommandLine.arguments.contains("--pair-local-file"),let link=try? String(contentsOf:privatePair,encoding:.utf8),let p=try? Pairing(link:link){try? store(p);pairing=p;bridge=BridgeClient(p);try? FileManager.default.removeItem(at:privatePair)}
  #endif
  let index=Bundle.main.url(forResource:"index",withExtension:"html",subdirectory:"web")!;web.loadFileURL(index,allowingReadAccessTo:index.deletingLastPathComponent())
 }
 func webView(_ webView:WKWebView,didFinish navigation:WKNavigation!){
  #if DEBUG
  guard CommandLine.arguments.contains("--verify") else{return}
  Task{@MainActor in
   let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Verification")
   do{
    try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
    for _ in 0..<40 {if (try? await web.evaluateJavaScript("window.CortexUI?.state.connected")) as? Bool == true {break};try await Task.sleep(nanoseconds:500_000_000)}
    _=try await web.evaluateJavaScript("document.querySelector('.cell:not(:empty)')?.click()")
    try await Task.sleep(nanoseconds:500_000_000)
    let result=try await web.callAsyncJavaScript("return {connected:window.CortexUI.state.connected,message:window.CortexUI.state.message,engine:window.CortexUI.state.engine,runtimePlatform:window.CortexUI.state.runtimePlatform,networkRequired:window.CortexUI.state.networkRequired,footer:document.getElementById('footer-status').textContent,transport:window.CortexUI.state.transport,width:innerWidth,height:innerHeight,bodyWidth:document.body.scrollWidth,bodyHeight:document.body.scrollHeight,gridCells:document.querySelectorAll('.cell').length,selected:document.getElementById('model-name').textContent,knobs:document.querySelectorAll('#knobs .parameter').length,parametersBottom:document.getElementById('parameters').getBoundingClientRect().bottom,native:!!window.webkit.messageHandlers.cortex,modeButtons:['stomp-mode','scene-mode','gig-footer','tuner'].map(id=>document.getElementById(id)?.textContent.trim()),gridUserSelect:getComputedStyle(document.getElementById('signal-grid')).webkitUserSelect,gridCallout:getComputedStyle(document.getElementById('signal-grid')).webkitTouchCallout};",arguments:[:],in:nil,contentWorld:.page)
    var report=result as? [String:Any] ?? [:];report["bridgeOnly"]=true;report["bridgeDiagnostics"]=await bridge?.diagnostics();report["appBuild"]=Bundle.main.object(forInfoDictionaryKey:"CFBundleVersion");report["idleTimerDisabled"]=UIApplication.shared.isIdleTimerDisabled;report["driverBundled"]=FileManager.default.fileExists(atPath:Bundle.main.bundlePath+"/SystemExtensions/com.privatezero.cortexpad.usbdriver.dext/com.privatezero.cortexpad.usbdriver");try JSONSerialization.data(withJSONObject:report,options:.prettyPrinted).write(to:folder.appendingPathComponent("layout.json"))
    let image=UIGraphicsImageRenderer(bounds:view.bounds).image{_ in view.drawHierarchy(in:view.bounds,afterScreenUpdates:true)};try image.pngData()?.write(to:folder.appendingPathComponent("grid.png"))
    _=try await web.evaluateJavaScript("document.getElementById('directory-tab').click()")
    try await Task.sleep(nanoseconds:200_000_000)
    let dir=UIGraphicsImageRenderer(bounds:view.bounds).image{_ in view.drawHierarchy(in:view.bounds,afterScreenUpdates:true)};try dir.pngData()?.write(to:folder.appendingPathComponent("directory.png"))
    _=try await web.evaluateJavaScript("document.getElementById('grid-tab').click()")
   }catch{try? error.localizedDescription.write(to:folder.appendingPathComponent("error.txt"),atomically:true,encoding:.utf8)}
  }
  #endif
 }
 @objc func applyIdlePolicy(){UIApplication.shared.isIdleTimerDisabled=UserDefaults.standard.object(forKey:"KeepScreenAwake") as? Bool ?? true}
 func store(_ p:Pairing)throws{let data=try JSONEncoder().encode(p);let query:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"CortexPad.Connection",kSecAttrAccount as String:"bridge"];let status=SecItemUpdate(query as CFDictionary,[kSecValueData as String:data] as CFDictionary);if status==errSecItemNotFound{var add=query;add[kSecValueData as String]=data;add[kSecAttrAccessible as String]=kSecAttrAccessibleWhenUnlockedThisDeviceOnly;guard SecItemAdd(add as CFDictionary,nil)==errSecSuccess else{throw CPError("Could not save pairing securely.")}}else if status != errSecSuccess{throw CPError("Could not save pairing securely.")}}
 func handle(_ action:String,_ body:[String:Any]) async throws -> Any {
  switch action {
  case "configuration":return ["paired":pairing != nil,"mode":"bridge","host":pairing?.host ?? ""] as [String:Any]
  case "discover":return await discovery.search()
  case "dashboard":
   guard let id=body["id"] as? String,let row=discovery.rows.first(where:{$0["id"] as? String==id}),let host=row["host"] as? String,let port=row["dashboard"] as? Int else{throw CPError("Find this helper again before opening its dashboard.")}
   var u=URLComponents();u.scheme="https";u.host=host;u.port=port;guard let url=u.url else{throw CPError("Invalid helper address.")};await UIApplication.shared.open(url);return ["ok":true]
  case "configure":
   guard let link=body["link"] as? String else{throw CPError("Paste your private PedalBridge pairing link.")};let p=try Pairing(link:link);try store(p);if let bridge{await bridge.disconnect()};pairing=p;bridge=BridgeClient(p);return ["ok":true]
  case "disconnect":if let bridge{await bridge.disconnect()};return ["ok":true]
  case "state","catalog","captures","command":
   guard let bridge else{if action=="state"{return ["connected":false,"transport":"bridge","rows":[],"message":"Pair QCPad with PedalBridge on your Mac or Raspberry Pi."] as [String:Any]};throw CPError("Pair with PedalBridge first.")}
   let result=try await bridge.request(action,body);guard self.bridge === bridge else{throw CPError("PedalBridge connection changed. Refresh before editing.")};if action=="command",body["action"] as? String=="tuner"{tunerActive=body["shown"] as? Bool ?? false};return result
  default:throw CPError("Unsupported request.")
  }
 }
 func userContentController(_ userContentController:WKUserContentController,didReceive message:WKScriptMessage){
  guard message.frameInfo.isMainFrame,message.frameInfo.request.url?.isFileURL == true,let b=message.body as? [String:Any],let id=b["id"] as? Int,let action=b["action"] as? String else{return}
  Task{@MainActor in var result:Any;do{result=try await handle(action,b["payload"] as? [String:Any] ?? [:])}catch{result=["error":error.localizedDescription]};if let data=try? JSONSerialization.data(withJSONObject:result,options:[.fragmentsAllowed]),let json=String(data:data,encoding:.utf8){web.evaluateJavaScript("window.CortexNative.reply(\(id),\(json))",completionHandler:nil)}}
 }
 @objc func background(){guard tunerActive else{return};Task{_ = try? await handle("command",["action":"tuner","shown":false])}}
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
