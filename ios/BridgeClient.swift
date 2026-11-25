import Foundation
import Network
import Security
import CryptoKit

struct Pairing:Codable {
 let host:String;let port:UInt16;let pin:String;let token:String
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
 let pair:Pairing;var connection:NWConnection?;var pending=Data();var connectionID=UUID().uuidString;var number=0;var lastFailure:[String:String]=[:];var busy=false;var waiters:[CheckedContinuation<Void,Never>]=[]
 let queue=DispatchQueue(label:"QCPad.PedalBridge");let networkReport=NetworkDiagnostic()
 init(_ pair:Pairing){self.pair=pair}
 func acquire()async{if !busy{busy=true;return};await withCheckedContinuation{waiters.append($0)}}
 func release(){if waiters.isEmpty{busy=false}else{waiters.removeFirst().resume()}}
 func diagnostics()->[String:String]{lastFailure}
 func disconnect(){connection?.cancel();connection=nil;pending.removeAll()}
 func send(_ value:[String:Any])async throws {
  guard let c=connection else{throw CPError("Connect PedalBridge first.")};var data=try JSONSerialization.data(withJSONObject:value);guard data.count<=65536 else{throw CPError("Request too large.")};data.append(10)
  try await withCheckedThrowingContinuation{(continuation:CheckedContinuation<Void,Error>) in let once=Once<Void>();c.send(content:data,completion:.contentProcessed{error in _=once.finish{if let error{continuation.resume(throwing:error)}else{continuation.resume()}}});queue.asyncAfter(deadline:.now()+20){_=once.finish{c.cancel();continuation.resume(throwing:CPError("PedalBridge timed out. Nothing was retried."))}}}
 }
 func line()async throws->[String:Any] {
  while true {
   if let index=pending.firstIndex(of:10){let data=pending.prefix(upTo:index);pending.removeSubrange(...index);guard let result=try JSONSerialization.jsonObject(with:data) as? [String:Any] else{throw CPError("Invalid PedalBridge reply.")};return result}
   guard pending.count<4*1024*1024,let c=connection else{throw CPError("PedalBridge reply unavailable or too large.")}
   let data:Data=try await withCheckedThrowingContinuation{continuation in let once=Once<Void>();c.receive(minimumIncompleteLength:1,maximumLength:65536){data,_,done,error in _=once.finish{if let error{continuation.resume(throwing:error)}else if let data,!data.isEmpty{continuation.resume(returning:data)}else{continuation.resume(throwing:CPError("PedalBridge disconnected. Nothing was retried."))}}};queue.asyncAfter(deadline:.now()+25){_=once.finish{c.cancel();continuation.resume(throwing:CPError("PedalBridge timed out. Nothing was retried."))}}};pending.append(data)
  }
 }
 func openSocket()async throws {
  let tls=NWProtocolTLS.Options();let expected=pair.pin
  sec_protocol_options_set_verify_block(tls.securityProtocolOptions,{_,trust,complete in let value=sec_trust_copy_ref(trust).takeRetainedValue();guard let chain=SecTrustCopyCertificateChain(value) as? [SecCertificate],let cert=chain.first else{complete(false);return};let hash=SHA256.hash(data:SecCertificateCopyData(cert) as Data).map{String(format:"%02x",$0)}.joined();complete(hash==expected)},queue)
  let tcp=NWProtocolTCP.Options();tcp.noDelay=true;let c=NWConnection(host:NWEndpoint.Host(pair.host),port:NWEndpoint.Port(rawValue:pair.port)!,using:NWParameters(tls:tls,tcp:tcp));connection=c;pending.removeAll()
  try await withCheckedThrowingContinuation{(continuation:CheckedContinuation<Void,Error>) in let once=Once<Void>();let report=networkReport;c.stateUpdateHandler={state in report.capture(c,state:state);switch state{case .ready:_=once.finish{continuation.resume()};case .failed(let e):_=once.finish{continuation.resume(throwing:e)};case .cancelled:_=once.finish{continuation.resume(throwing:CPError("PedalBridge connection closed."))};default:break}};c.start(queue:queue);queue.asyncAfter(deadline:.now()+6){_=once.finish{report.capture(c);c.cancel();continuation.resume(throwing:CPError("PedalBridge is unavailable. Check the helper and local network."))}}}
 }
 func establish()async throws {
  try await openSocket();try await send(["protocol":1,"token":pair.token,"channel":"qcstatus"]);let status=try await line();disconnect()
  guard status["ok"] as? Bool==true,status["connected"] as? Bool==true,let device=status["device"] as? String,let generation=status["generation"] as? String else{throw CPError(status["message"] as? String ?? status["error"] as? String ?? "PedalBridge is waiting for Quad Cortex USB.")}
  try await openSocket();try await send(["protocol":1,"token":pair.token,"channel":"qc","session":UUID().uuidString,"device":device,"generation":generation]);let hello=try await line();connectionID=UUID().uuidString;guard hello["ok"] as? Bool==true else{throw CPError(hello["error"] as? String ?? "Quad Cortex connection refused.")}
 }
 func request(_ action:String,_ body:[String:Any])async throws->Any {
  await acquire();defer{release()}
  do {
   if connection==nil{try await establish()}
   if action=="command",let operation=body["action"] as? String,!["refresh","select","midiSettings","slots","io","tunerState"].contains(operation),!(operation=="tuner"&&body["shown"] as? Bool==false){guard let context=body["context"] as? [String:Any],context["connection"] as? String==connectionID else{throw CPError("The connection changed. Refresh before editing; nothing was resent.")}}
   number+=1;let id=number;try await send(["id":id,"action":action,"body":body]);let reply=try await line()
   guard reply["id"] as? Int==id else{throw CPError("PedalBridge reply identity changed. Nothing was retried.")}
   guard reply["ok"] as? Bool==true else{throw CPError(reply["error"] as? String ?? "Quad Cortex operation was not confirmed.")}
   if var state=reply["result"] as? [String:Any],state["rows"] != nil{state["_connectionID"]=connectionID;return state};return reply["result"] ?? NSNull()
  }catch{lastFailure=networkReport.read();lastFailure["error"]=error.localizedDescription;disconnect();if lastFailure["unsatisfiedReason"]?.contains("localNetworkDenied")==true{throw CPError("Allow Local Network access in Settings → Apps → QCPad, then return here.")};throw error}
 }
}
