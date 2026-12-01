import AppKit
import WebKit
import Security
import Network
import UniformTypeIdentifiers
import CryptoKit

@MainActor final class Controller:NSViewController,WKScriptMessageHandler,WKNavigationDelegate,WKUIDelegate {
 var shareSession:ShareSession?;var web:WKWebView!;var pairing:Pairing?;var bridge:BridgeClient?;var tunerActive=false
 let discovery=BridgeDiscovery(),direct=DirectEditor()
 var mode=UserDefaults.standard.string(forKey:"QCPad.Transport") ?? "bridge"
 var activeCommands=0
 var lastUSBCheck=Date.distantPast
 var preferredRouteTask:Task<Void,Never>?
 var reportedTransport:String?
 func preferAttachedUSB()async {
  guard activeCommands==0 else{return}
  guard (UserDefaults.standard.string(forKey:"QCPad.TransportPreference") ?? "auto")=="auto" else{return}
  if let pending=preferredRouteTask{await pending.value;return}
  guard Date().timeIntervalSince(lastUSBCheck)>1 else{return};lastUSBCheck=Date()
  let pending=Task{@MainActor in
   guard let presence=try? await native("usbPresence",[:]) as? [String:Any],let present=presence["present"] as? Bool else{return}
   let next=present ? "usb":"bridge";guard mode != next else{return}
   do {if mode=="usb"{_ = try await native("stop",[:])};if let bridge{await bridge.stop()};bridge=pairing.map{BridgeClient($0)};mode=next}catch{}
  }
  preferredRouteTask=pending;await pending.value;preferredRouteTask=nil
 }
 func native(_ action:String,_ body:[String:Any])async throws->Any {try await direct.request(action,body)}
 override func loadView(){view=NSView(frame:NSRect(x:0,y:0,width:1366,height:950))}
 override func viewDidLoad(){
  super.viewDidLoad();let config=WKWebViewConfiguration();config.userContentController.add(self,name:"cortex");web=WKWebView(frame:view.bounds,configuration:config);web.autoresizingMask=[.width,.height];web.navigationDelegate=self;web.uiDelegate=self;web.allowsBackForwardNavigationGestures=false;view.addSubview(web)
  let query:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"QCPad.Mac.Connection",kSecAttrAccount as String:"bridge",kSecReturnData as String:true];var item:CFTypeRef?;if SecItemCopyMatching(query as CFDictionary,&item)==errSecSuccess,let data=item as? Data {pairing=try? JSONDecoder().decode(Pairing.self,from:data);if let pairing{bridge=BridgeClient(pairing)}}
  if CommandLine.arguments.contains("--offline-preview") {let script=WKUserScript(source:"window.CortexTestAPI=async(a,p)=>a==='configuration'?{paired:true,mode:'bridge'}:a==='state'?{connected:false,rows:[],message:'Offline preview — no pedal connection opened.'}:[]",injectionTime:.atDocumentStart,forMainFrameOnly:true);config.userContentController.addUserScript(script)}
  if CommandLine.arguments.contains("--offline-preview"),let path=Bundle.main.url(forResource:"PreviewFixture",withExtension:"json"),let data=try? Data(contentsOf:path),data.count<512*1024,let json=String(data:data,encoding:.utf8){
   let source="const fixture="+json+";window.CortexTestAPI=async(a,p)=>a==='configuration'?{paired:true,mode:'bridge'}:a==='state'?structuredClone(fixture):a==='catalog'?[]:a==='command'?structuredClone(fixture):[]";config.userContentController.addUserScript(WKUserScript(source:source,injectionTime:.atDocumentStart,forMainFrameOnly:true))
  }
  let index=Bundle.main.url(forResource:"index",withExtension:"html",subdirectory:"web")!;web.loadFileURL(index,allowingReadAccessTo:index.deletingLastPathComponent())
 }
 func webView(_ webView:WKWebView,didFinish navigation:WKNavigation!){
  guard CommandLine.arguments.contains("--offline-preview"),ProcessInfo.processInfo.environment["QCPAD_QA_OUTPUT"] != nil else{return}
  Task{@MainActor in do{let root=FileManager.default.urls(for:.cachesDirectory,in:.userDomainMask)[0].appendingPathComponent("QCPad-Layout-QA");try FileManager.default.createDirectory(at:root,withIntermediateDirectories:true);try await Task.sleep(nanoseconds:1_000_000_000)
   for width in [1024,1366]{view.window?.setContentSize(NSSize(width:width,height:width==1024 ? 768:950));try await Task.sleep(nanoseconds:200_000_000);let report=try await web.callAsyncJavaScript("return {width:innerWidth,bodyWidth:document.body.scrollWidth,cells:document.querySelectorAll('.cell').length,toolbar:document.querySelector('#performance-toolbar').getBoundingClientRect().bottom,heading:document.querySelector('#preset-name').getBoundingClientRect().top};",arguments:[:],in:nil,contentWorld:.page);try JSONSerialization.data(withJSONObject:report,options:.prettyPrinted).write(to:root.appendingPathComponent("layout-\(width).json"));let image=try await web.takeSnapshot(configuration:nil);if let tiff=image.tiffRepresentation,let bitmap=NSBitmapImageRep(data:tiff),let png=bitmap.representation(using:.png,properties:[:]){try png.write(to:root.appendingPathComponent("layout-\(width).png"))}}
  }catch{try? String(describing:error).write(to:FileManager.default.urls(for:.cachesDirectory,in:.userDomainMask)[0].appendingPathComponent("QCPad-Layout-QA/error.txt"),atomically:true,encoding:.utf8)}}
 }
 func userContentController(_ controller:WKUserContentController,didReceive message:WKScriptMessage){
  guard message.frameInfo.isMainFrame,message.frameInfo.request.url?.isFileURL==true,let b=message.body as? [String:Any],let id=b["id"] as? Int,let action=b["action"] as? String else{return}
  Task{@MainActor in let result:Any;do{result=try await handle(action,b["payload"] as? [String:Any] ?? [:])}catch{result=["error":error.localizedDescription]};if let data=try? JSONSerialization.data(withJSONObject:result,options:.fragmentsAllowed),let json=String(data:data,encoding:.utf8){try? await web.evaluateJavaScript("window.CortexNative.reply(\(id),\(json))")}}
 }
 func webView(_ webView:WKWebView,decidePolicyFor action:WKNavigationAction,decisionHandler:@escaping(WKNavigationActionPolicy)->Void){decisionHandler(action.request.url?.isFileURL==true ? .allow:.cancel)}
 func webView(_ webView:WKWebView,runJavaScriptConfirmPanelWithMessage message:String,initiatedByFrame frame:WKFrameInfo,completionHandler:@escaping(Bool)->Void){let alert=NSAlert();alert.messageText="QCPad";alert.informativeText=message;alert.addButton(withTitle:"Continue");alert.addButton(withTitle:"Cancel");guard let window=view.window else{completionHandler(false);return};alert.beginSheetModal(for:window){completionHandler($0 == .alertFirstButtonReturn)}}
 func webView(_ webView:WKWebView,runJavaScriptTextInputPanelWithPrompt prompt:String,defaultText:String?,initiatedByFrame frame:WKFrameInfo,completionHandler:@escaping(String?)->Void){let alert=NSAlert();alert.messageText=prompt;let field=NSTextField(string:defaultText ?? "");field.frame=NSRect(x:0,y:0,width:330,height:26);alert.accessoryView=field;alert.addButton(withTitle:"OK");alert.addButton(withTitle:"Cancel");guard let window=view.window else{completionHandler(nil);return};alert.beginSheetModal(for:window){completionHandler($0 == .alertFirstButtonReturn ? field.stringValue:nil)}}
 func store(_ p:Pairing)throws{let data=try JSONEncoder().encode(p);let query:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"QCPad.Mac.Connection",kSecAttrAccount as String:"bridge"];let status=SecItemUpdate(query as CFDictionary,[kSecValueData as String:data] as CFDictionary);if status==errSecItemNotFound{var add=query;add[kSecValueData as String]=data;add[kSecAttrAccessible as String]=kSecAttrAccessibleWhenUnlockedThisDeviceOnly;guard SecItemAdd(add as CFDictionary,nil)==errSecSuccess else{throw CPError("Could not save pairing securely.")}}else if status != errSecSuccess{throw CPError("Could not save pairing securely.")}}
 func handle(_ action:String,_ body:[String:Any]) async throws -> Any {
  if ["transport","chooseBluetooth"].contains(action),activeCommands>0 {throw CPError("Finish the current edit before changing connections.")}
  if action=="command"{activeCommands+=1}
  defer{if action=="command"{activeCommands-=1}}

  switch action {
  case "presetDependencyExport":return try await exportDependencyDocument(body)
  case "irFilePick":
   return try await pickPresetDocument(ir:true)
  case "irFileSave":
   return try await exportPresetDocument(body,ir:true)
  case "presetFilePick":
   return try await pickPresetDocument()
  case "presetFileExport":
   return try await exportPresetDocument(body)
  case "configuration":await preferAttachedUSB();return ["platform":"macos","paired":pairing != nil,"mode":mode,"preference":UserDefaults.standard.string(forKey:"QCPad.TransportPreference") ?? "auto","host":pairing?.host ?? "","helper":pairing.map{"PedalBridge · "+String($0.pin.prefix(4))} ?? ""] as [String:Any]
  case "transport":
   guard let value=body["mode"] as? String,["auto","usb","bridge"].contains(value) else{throw CPError("Choose USB or PedalBridge.")}
   UserDefaults.standard.set(value,forKey:"QCPad.TransportPreference")
   if value=="auto"{lastUSBCheck = .distantPast;await preferAttachedUSB();return ["ok":true]}
   if mode=="usb",value != mode{_ = try await native("stop",[:])}
   if let bridge{await bridge.stop()};bridge=pairing.map{BridgeClient($0)};mode=value;UserDefaults.standard.set(value,forKey:"QCPad.Transport");return ["ok":true]
  case "bluetoothHelpers":
   BluetoothEditorHub.shared.search();try await Task.sleep(nanoseconds:3_000_000_000)
   return BluetoothEditorHub.shared.helpers.map{["id":$0.id.uuidString,"name":$0.name]}
  case "chooseBluetooth":
   guard let text=body["id"] as? String,let id=UUID(uuidString:text) else{throw CPError("Choose a nearby PedalBridge.")}
   if let old=bridge{await old.stop()}
   do {
   let info=try await BluetoothEditorHub.shared.information(id)
   let p=Pairing(host:id.uuidString,port:info.psm,pin:info.pin,token:String(repeating:"0",count:40))
   let client=BridgeClient(p);try await client.refreshToken();let saved=await client.pair;try store(saved)
   if mode=="usb"{_ = try await native("stop",[:])};if let bridge{await bridge.stop()}
   pairing=saved;bridge=client;mode="bridge";UserDefaults.standard.set("bridge",forKey:"QCPad.TransportPreference");UserDefaults.standard.set(mode,forKey:"QCPad.Transport");BluetoothEditorHub.shared.stopSearch();return ["ok":true]
   }catch{bridge=pairing.map{BridgeClient($0)};throw error}
  case "bridgeSettings":
   guard let bridge else{throw CPError("Choose PedalBridge first.")};return try await bridge.settings(body)
  case "discover":return await discovery.search()
  case "dashboard":
   guard let id=body["id"] as? String,let row=discovery.rows.first(where:{$0["id"] as? String==id}),let host=row["host"] as? String,let port=row["dashboard"] as? Int else{throw CPError("Find this helper again before opening its dashboard.")}
   var u=URLComponents();u.scheme="https";u.host=host;u.port=port;guard let url=u.url else{throw CPError("Invalid helper address.")};NSWorkspace.shared.open(url);return ["ok":true]
  case "configure":
   guard let link=body["link"] as? String else{throw CPError("Paste your private PedalBridge pairing link.")};let p=try Pairing(link:link);try store(p);if let bridge{await bridge.stop()};pairing=p;bridge=BridgeClient(p);return ["ok":true]
  case "reconnect":lastUSBCheck = .distantPast;await preferAttachedUSB();bridge=pairing.map{BridgeClient($0)};return ["ok":true]
  case "disconnect":if mode=="usb"{_ = try await native("stop",[:])};if let bridge{await bridge.stop()};return ["ok":true]
  case "state","catalog","captures","command":
   if action=="state"{await preferAttachedUSB()}
   if action=="command",body["action"] as? String=="tuner"{tunerActive=body["shown"] as? Bool ?? false}
   if mode=="usb"{let result=try await native(action,body);guard mode=="usb" else{throw CPError("Transport changed. Refresh before editing.")};if action=="state",var snapshot=result as? [String:Any]{snapshot["_routeChanged"]=reportedTransport != nil && reportedTransport != mode;reportedTransport=mode;return snapshot};return result}
   guard let bridge else{if action=="state"{let changed=reportedTransport != nil && reportedTransport != mode;reportedTransport=mode;return ["connected":false,"transport":"bridge","rows":[],"_routeChanged":changed,"message":"Choose a nearby PedalBridge in Connection settings."] as [String:Any]};throw CPError("Choose PedalBridge first.")}
   let result=try await bridge.request(action,body)
   guard mode=="bridge",self.bridge === bridge else{throw CPError("PedalBridge connection changed. Refresh before editing.")}
   if action=="state",var snapshot=result as? [String:Any]{snapshot["_routeChanged"]=reportedTransport != nil && reportedTransport != mode;reportedTransport=mode;return snapshot}
   return result
  default:throw CPError("Unsupported request.")
  }
 }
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
  try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true);let url=directory.appendingPathComponent(name);try data.write(to:url,options:.atomic);return url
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
  try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true);let url=directory.appendingPathComponent(name);try data.write(to:url,options:.atomic);return url
 }

 func pickPresetDocument(ir:Bool=false)async throws->[String:Any]{
  let panel=NSOpenPanel();panel.allowsMultipleSelection=false;panel.canChooseDirectories=false;panel.allowedContentTypes=ir ? [.wav]:[UTType(exportedAs:"com.privatezero.qcpreset",conformingTo:.json),.json]
  guard let window=view.window else{throw CPError("Open the editor window first.")}
  let response=await panel.beginSheetModal(for:window);guard response == .OK,let url=panel.url else{return ["cancelled":true]};return try ir ? readIRDocument(url):readPresetDocument(url)
 }
 func exportDependencyDocument(_ body:[String:Any])async throws->[String:Any]{
  let source=try makeDependencyDocument(body),panel=NSSavePanel();panel.nameFieldStringValue=source.lastPathComponent;panel.allowedContentTypes=[.plainText];guard let window=view.window else{throw CPError("Open the editor window first.")};guard await panel.beginSheetModal(for:window) == .OK,let url=panel.url else{return ["cancelled":true]};try Data(contentsOf:source).write(to:url,options:.atomic);return ["exported":true]
 }
 func exportPresetDocument(_ body:[String:Any],ir:Bool=false)async throws->[String:Any]{
  let source=try ir ? makeIRDocument(body):makePresetDocument(body)
  if body["share"] as? Bool==true{var urls=[source];if let note=body["dependencyText"] as? String{urls.append(try makeDependencyDocument(["filename":body["dependencyFilename"] ?? "Sounds needed.txt","text":note]))};let session=ShareSession();shareSession=session;defer{shareSession=nil};return try await session.present(urls,from:view)}
  let panel=NSSavePanel();panel.nameFieldStringValue=source.lastPathComponent;panel.allowedContentTypes=ir ? [.wav]:[UTType(exportedAs:"com.privatezero.qcpreset",conformingTo:.json)];panel.canCreateDirectories=true
  guard let window=view.window else{throw CPError("Open the editor window first.")}
  let response=await panel.beginSheetModal(for:window);guard response == .OK,let url=panel.url else{return ["cancelled":true]};try Data(contentsOf:source).write(to:url,options:.atomic)
  if let note=body["dependencyText"] as? String{let stem=url.deletingPathExtension().lastPathComponent+" - Sounds needed";var name=stem+".txt",n=2;while FileManager.default.fileExists(atPath:url.deletingLastPathComponent().appendingPathComponent(name).path){name=stem+" \(n).txt";n+=1};let file=try makeDependencyDocument(["filename":name,"text":note]);try FileManager.default.copyItem(at:file,to:url.deletingLastPathComponent().appendingPathComponent(name))};return ["exported":true]
 }
}
@main @MainActor final class App:NSObject,NSApplicationDelegate,NSWindowDelegate {
 var window:NSWindow!,controller:Controller!
 static func main(){let app=NSApplication.shared,delegate=App();app.delegate=delegate;app.setActivationPolicy(.regular);app.run();withExtendedLifetime(delegate){}}
 func applicationDidFinishLaunching(_ notification:Notification){
  let menu=NSMenu(),item=NSMenuItem(),appMenu=NSMenu();appMenu.addItem(withTitle:"About QCPad",action:#selector(NSApplication.orderFrontStandardAboutPanel(_:)),keyEquivalent:"");appMenu.addItem(.separator());appMenu.addItem(withTitle:"Quit QCPad",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q");item.submenu=appMenu;menu.addItem(item)
  let edit=NSMenuItem(),editMenu=NSMenu(title:"Edit");for(title,action,key) in [("Cut",Selector(("cut:")),"x"),("Copy",Selector(("copy:")),"c"),("Paste",Selector(("paste:")),"v"),("Select All",Selector(("selectAll:")),"a")] {editMenu.addItem(withTitle:title,action:action,keyEquivalent:key)};edit.submenu=editMenu;menu.addItem(edit);NSApp.mainMenu=menu
  controller=Controller();window=NSWindow(contentRect:NSRect(x:0,y:0,width:1366,height:950),styleMask:[.titled,.closable,.miniaturizable,.resizable],backing:.buffered,defer:false);window.title="QCPad";window.contentViewController=controller;window.minSize=NSSize(width:1024,height:720);window.delegate=self;window.center();window.makeKeyAndOrderFront(nil)
  if !CommandLine.arguments.contains("--offline-preview"){NSApp.activate(ignoringOtherApps:true)}
 }
 func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool{true}
 func applicationWillTerminate(_ notification:Notification){controller?.direct.shutdown();if let bridge=controller?.bridge{Task{await bridge.stop()}}}
}
final class BridgeDiscovery:NSObject,@preconcurrency NetServiceBrowserDelegate,@preconcurrency NetServiceDelegate {
 let browser=NetServiceBrowser();var services:[NetService]=[];var rows:[[String:Any]]=[];var generation=UUID()
 override init(){super.init();browser.delegate=self}
 func search()async->[[String:Any]] {generation=UUID();let run=generation;browser.stop();services.forEach{$0.stop()};services=[];rows=[];browser.searchForServices(ofType:"_pedalbridge._tcp.",inDomain:"local.");try? await Task.sleep(nanoseconds:3_000_000_000);guard run==generation else{return []};browser.stop();services.forEach{$0.stop()};return rows}
 func netServiceBrowser(_ browser:NetServiceBrowser,didFind service:NetService,moreComing:Bool){services.append(service);service.delegate=self;service.resolve(withTimeout:2)}
 func netServiceDidResolveAddress(_ s:NetService){guard let host=s.hostName,host.range(of:"^[A-Za-z0-9.-]+$",options:.regularExpression) != nil,s.port>0,s.port<65536 else{return};let id=s.name+"|"+host+"|"+String(s.port);guard !rows.contains(where:{$0["id"] as? String==id}) else{return};var row:[String:Any]=["id":id,"name":s.name,"host":host,"port":s.port];if let data=s.txtRecordData(),let raw=NetService.dictionary(fromTXTRecord:data)["dashboard"],let text=String(data:raw,encoding:.utf8),let port=Int(text),1...65535 ~= port{row["dashboard"]=port};rows.append(row)}
}
