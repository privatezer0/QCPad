import Foundation

// Identity selection only. Probing, storage and editor leases stay with the host.
enum AutomaticHelperChoice {
 struct Availability {
  let identity:String
  let connected:Bool
  let blocked:Bool
  let device:String
 }
 static func pick(automatic:Bool,preferred:String?,expectedDevice:String?,available:[Availability])->String? {
  guard automatic else{return nil}
  let ready=Set(available.filter{$0.connected && !$0.blocked && !$0.device.isEmpty && (expectedDevice==nil || $0.device==expectedDevice)}.map(\.identity))
  if let preferred,ready.contains(preferred){return preferred}
  if preferred != nil && expectedDevice==nil{return nil}
  return ready.count==1 ? ready.first:nil
 }
}
