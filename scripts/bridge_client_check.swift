// Read-only native transport check. Pairing file must be private and stay outside Git.
import Foundation
@main struct Check {
 static func main()async throws {
  guard CommandLine.arguments.count==2 else{throw CPError("Supply a private local pairing file.")}
  let link=try String(contentsOfFile:CommandLine.arguments[1],encoding:.utf8),pair=try Pairing(link:link)
  for invalid in ["",link+"&pin="+pair.pin,link.replacingOccurrences(of:"pedalbridge://",with:"https://")] {
   do{_=try Pairing(link:invalid);fatalError("Invalid pairing accepted")}catch{}
  }
  let wrong=try Pairing(link:link.replacingOccurrences(of:pair.pin,with:String(repeating:"0",count:64)))
  let bad=BridgeClient(wrong)
  do{_=try await bad.request("state",[:]);fatalError("Unpinned helper accepted")}catch{print("Changed TLS certificate pin refused")}
  let client=BridgeClient(pair)
  let first=try await client.request("state",[:]) as! [String:Any]
  let catalog=try await client.request("catalog",[:]) as! [[String:Any]]
  let second=try await client.request("state",[:]) as! [String:Any]
  guard first["connected"] as? Bool==true,(first["rows"] as? [Any])?.count==4,catalog.count>500,first["folder"] as? String==second["folder"] as? String,first["position"] as? Int==second["position"] as? Int,first["scene"] as? Int==second["scene"] as? Int else{throw CPError("Read-only live context did not remain stable.")}
  await client.disconnect();print("Native pinned bridge client: live grid/catalog/stable preset and scene passed; no writes")
 }
}
