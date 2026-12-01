import Foundation
import Network
import Security
import CryptoKit

struct Pairing:Codable {
 let host:String;let port:UInt16;let pin:String;let token:String
 var bluetooth:Bool{UUID(uuidString:host) != nil}
 init(host:String,port:UInt16,pin:String,token:String){self.host=host;self.port=port;self.pin=pin;self.token=token}
 init(link:String)throws {
  guard let u=URLComponents(string:link.trimmingCharacters(in:.whitespacesAndNewlines)),u.scheme=="pedalbridge",u.host=="pair",let items=u.queryItems else{throw CPError("Paste the private pairing link from PedalBridge.")}
  var values:[String:String]=[:];for item in items {guard values[item.name]==nil,let value=item.value else{throw CPError("Invalid pairing link.")};values[item.name]=value}
  guard let host=values["host"],!host.isEmpty,host.count<=253,host.range(of:"^[A-Za-z0-9.:-]+$",options:.regularExpression) != nil,let p=values["port"].flatMap(UInt16.init),p>0,let pin=values["pin"],pin.range(of:"^[a-f0-9]{64}$",options:.regularExpression) != nil,let token=values["token"],token.range(of:"^[A-Za-z0-9_-]{40,128}$",options:.regularExpression) != nil else{throw CPError("Incomplete PedalBridge pairing link.")}
  self.host=host;port=p;self.pin=pin;self.token=token
 }
}
struct CPError:LocalizedError {let text:String;init(_ text:String){self.text=text};var errorDescription:String?{text}}
final class Once<T>:@unchecked Sendable {
 let lock=NSLock();var completed=false
 func finish(_ body:()->T)->T?{lock.lock();defer{lock.unlock()};guard !completed else{return nil};completed=true;return body()}
}
final class NetworkDiagnostic:@unchecked Sendable {
 let lock=NSLock();var values:[String:String]=[:]
 func capture(_ c:NWConnection,state:NWConnection.State?=nil){let p=c.currentPath;var v=["pathStatus":String(describing:p?.status),"unsatisfiedReason":String(describing:p?.unsatisfiedReason),"interfaces":p?.availableInterfaces.map{String(describing:$0.type)}.joined(separator:",") ?? ""];if let state{v["connectionState"]=String(describing:state)};lock.lock();if p != nil || state != nil{values.merge(v){_,new in new}};lock.unlock()}
 func read()->[String:String]{lock.lock();defer{lock.unlock()};return values}
}
actor BridgeClient {
 var pair:Pairing;var deviceIdentity:String?;var bluetoothStream:BluetoothEditorStream?;var connection:NWConnection?;var pending=Data();var cachedState:[String:Any]?;var connectionID=UUID().uuidString;var number=0;var lastFailure:[String:String]=[:];var invalidated=false;var busy=false;var waiters:[CheckedContinuation<Void,Never>]=[]
 let queue=DispatchQueue(label:"QCPad.PedalBridge");let networkReport=NetworkDiagnostic()
 private var bluetoothOpening:(UUID,Task<BluetoothEditorStream,Error>)?
 let expectedDeviceIdentity:String?
 init(_ pair:Pairing,expectedDevice:String?=nil){self.pair=pair;expectedDeviceIdentity=expectedDevice}
 func acquire()async{if !busy{busy=true;return};await withCheckedContinuation{waiters.append($0)}}
 func release(){if waiters.isEmpty{busy=false}else{waiters.removeFirst().resume()}}
 func diagnostics()->[String:String]{lastFailure}
 func stop()async{invalidated=true;bluetoothOpening?.1.cancel();await disconnect()}
 func disconnect()async{connection?.cancel();connection=nil;if let stream=bluetoothStream{await stream.close()};bluetoothStream=nil;pending.removeAll();cachedState=nil}
 func send(_ value:[String:Any])async throws {
  guard !invalidated else{throw CPError("Connection changed. Nothing was resent.")}
  var data=try JSONSerialization.data(withJSONObject:value);guard data.count<=65536 else{throw CPError("Request too large.")};data.append(10)
  if let stream=bluetoothStream{try await stream.send(data);return}
  guard let c=connection else{throw CPError("Connect PedalBridge first.")}
  try await withCheckedThrowingContinuation{(continuation:CheckedContinuation<Void,Error>) in let once=Once<Void>();c.send(content:data,completion:.contentProcessed{error in _=once.finish{if let error{continuation.resume(throwing:error)}else{continuation.resume()}}});queue.asyncAfter(deadline:.now()+20){_=once.finish{c.cancel();continuation.resume(throwing:CPError("PedalBridge timed out. Nothing was retried."))}}}
 }
 func line()async throws->[String:Any] {
  while true {
   guard !invalidated else{throw CPError("Connection changed. Nothing was resent.")}
   if let index=pending.firstIndex(of:10){let data=pending.prefix(upTo:index);pending.removeSubrange(...index);guard let result=try JSONSerialization.jsonObject(with:data) as? [String:Any] else{throw CPError("Invalid PedalBridge reply.")};return result}
   guard pending.count<4*1024*1024 else{throw CPError("PedalBridge reply too large.")}
   if let stream=bluetoothStream{pending.append(try await stream.receive(maximum:65536,timeout:25));continue}
   guard let c=connection else{throw CPError("PedalBridge reply unavailable.")}
   let data:Data=try await withCheckedThrowingContinuation{continuation in let once=Once<Void>();c.receive(minimumIncompleteLength:1,maximumLength:65536){data,_,done,error in _=once.finish{if let error{continuation.resume(throwing:error)}else if let data,!data.isEmpty{continuation.resume(returning:data)}else{continuation.resume(throwing:CPError("PedalBridge disconnected. Nothing was retried."))}}};queue.asyncAfter(deadline:.now()+25){_=once.finish{c.cancel();continuation.resume(throwing:CPError("PedalBridge timed out. Nothing was retried."))}}};pending.append(data)
  }
 }
 func openSocket()async throws {
  guard !invalidated else{throw CPError("Connection changed. Nothing was resent.")}
  if pair.bluetooth,let id=UUID(uuidString:pair.host){
   try Task.checkCancellation()
   let key=UUID(),port=pair.port,pin=pair.pin
   let opening=Task{try await BluetoothEditorHub.shared.open(id,psm:port,pin:pin)}
   bluetoothOpening=(key,opening)
   defer{if bluetoothOpening?.0==key{bluetoothOpening=nil}}
   let stream=try await withTaskCancellationHandler(operation:{try await opening.value},onCancel:{opening.cancel()})
   guard !invalidated else{await stream.close();throw CPError("Connection changed. Nothing was resent.")};bluetoothStream=stream;pending.removeAll();return}
  let tls=NWProtocolTLS.Options();let expected=pair.pin
  sec_protocol_options_set_verify_block(tls.securityProtocolOptions,{_,trust,complete in let value=sec_trust_copy_ref(trust).takeRetainedValue();guard let chain=SecTrustCopyCertificateChain(value) as? [SecCertificate],let cert=chain.first else{complete(false);return};let hash=SHA256.hash(data:SecCertificateCopyData(cert) as Data).map{String(format:"%02x",$0)}.joined();complete(hash==expected)},queue)
  let tcp=NWProtocolTCP.Options();tcp.noDelay=true;let c=NWConnection(host:NWEndpoint.Host(pair.host),port:NWEndpoint.Port(rawValue:pair.port)!,using:NWParameters(tls:tls,tcp:tcp));connection=c;pending.removeAll()
  try await withCheckedThrowingContinuation{(continuation:CheckedContinuation<Void,Error>) in let once=Once<Void>();let report=networkReport;c.stateUpdateHandler={state in report.capture(c,state:state);switch state{case .ready:_=once.finish{continuation.resume()};case .failed(let e):_=once.finish{continuation.resume(throwing:e)};case .cancelled:_=once.finish{continuation.resume(throwing:CPError("PedalBridge connection closed."))};default:break}};c.start(queue:queue);queue.asyncAfter(deadline:.now()+6){_=once.finish{report.capture(c);c.cancel();continuation.resume(throwing:CPError("PedalBridge is unavailable. Check the helper and local network."))}}}
 }
 func establish()async throws {
  try await refreshToken()
  // A just-closed BLE logical stream can release its lease a few ticks later.
  // Only handshake acquisition waits; no editor action is ever resent.
  for attempt in 0..<8 {
   try await openSocket();try await send(["protocol":1,"token":pair.token,"channel":"qcstatus"]);let status=try await line();await disconnect()
   guard status["ok"] as? Bool==true,status["connected"] as? Bool==true,let device=status["device"] as? String,let generation=status["generation"] as? String else{throw CPError(status["message"] as? String ?? status["error"] as? String ?? "PedalBridge is waiting for Quad Cortex USB.")}
   guard expectedDeviceIdentity==nil || device==expectedDeviceIdentity else{throw CPError("Quad Cortex changed during automatic recovery. Choose the pedal connection in Preferences before editing.")}
   try await openSocket();try await send(["protocol":1,"token":pair.token,"channel":"qc","compactState":true,"session":UUID().uuidString,"device":device,"generation":generation]);let hello=try await line()
   if hello["ok"] as? Bool==true{deviceIdentity=device;connectionID=UUID().uuidString;return}
   let message=hello["error"] as? String ?? "Quad Cortex connection refused."
   await disconnect()
   if message=="Another tablet owns Quad Cortex; disconnect it first",attempt<7{try await Task.sleep(nanoseconds:200_000_000);continue}
   throw CPError(message)
  }
 }

 func refreshToken()async throws {
  guard pair.bluetooth else{return}
  try await openSocket()
  do {try await send(["protocol":1,"channel":"pair"]);let reply=try await line();await disconnect()
   guard reply["pin"] as? String==pair.pin,let token=reply["token"] as? String,token.range(of:"^[A-Za-z0-9_-]{40,128}$",options:.regularExpression) != nil else{throw CPError("PedalBridge identity changed. Choose the helper again.")}
   pair=Pairing(host:pair.host,port:pair.port,pin:pair.pin,token:token)
  }catch{await disconnect();throw error}
 }
 func settings(_ body:[String:Any])async throws->[String:Any] {
  // A separate logical stream keeps appliance settings out of the editor queue.
  let client=BridgeClient(pair)
  do {try await client.refreshToken();try await client.openSocket();let p=await client.pair
   var request:[String:Any]=["protocol":1,"channel":"settings","token":p.token,"action":body["action"] as? String ?? "status"]
   for key in ["ssid","password","enabled","name","username","sshPassword","country"]{if let value=body[key]{request[key]=value}}
   try await client.send(request);let reply=try await client.line();await client.disconnect()
   guard reply["ok"] as? Bool==true else{throw CPError(reply["error"] as? String ?? "PedalBridge setting failed.")};return reply
  }catch{await client.disconnect();throw error}
 }
 func request(_ action:String,_ body:[String:Any])async throws->Any {
  await acquire();defer{release()}
  do {
   guard !invalidated else{throw CPError("Connection changed. Nothing was resent.")}
   if connection==nil && bluetoothStream==nil{try await establish()}
   if action=="command",let operation=body["action"] as? String,!["refresh","select","midiSettings","slots","io","tunerState","globalEQ","physicalIO","clipboard","performanceInfo","libraryBatchPreview","libraryBatchState","libraryBatchCancel","libraryBrowse","calibrationState","looperState","librarySpecial","libraryLocate","captureLibrary","captureFolders","irLibrary","twoTrackState","presetExport","irFileExport"].contains(operation),!(operation=="tuner"&&body["shown"] as? Bool==false){guard let context=body["context"] as? [String:Any],context["connection"] as? String==connectionID else{throw CPError("The connection changed. Refresh before editing; nothing was resent.")}}
   number+=1;let id=number;try await send(["id":id,"action":action,"body":body]);let reply=try await line()
   guard reply["id"] as? Int==id else{throw CPError("PedalBridge reply identity changed. Nothing was retried.")}
   guard reply["ok"] as? Bool==true else{throw CPError(reply["error"] as? String ?? "Quad Cortex operation was not confirmed.")}
   if let unchanged=reply["result"] as? [String:Any],unchanged["_unchanged"] as? Bool==true{guard let cachedState else{throw CPError("Editor state unavailable. Refresh before editing.")};return cachedState}
   if var state=reply["result"] as? [String:Any],state["rows"] != nil{state["_connectionID"]=connectionID;cachedState=state;return state};return reply["result"] ?? NSNull()
  }catch{lastFailure=networkReport.read();lastFailure["error"]=error.localizedDescription;await disconnect();if lastFailure["unsatisfiedReason"]?.contains("localNetworkDenied")==true{throw CPError("Allow Local Network access in Settings → Apps → QCPad, then return here.")};throw error}
 }
}
