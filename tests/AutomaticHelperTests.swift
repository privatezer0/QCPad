import Foundation
@main struct AutomaticHelperTests {
 static func main(){
  typealias A=AutomaticHelperChoice.Availability
  let mac=A(identity:"mac",connected:true,blocked:false,device:"qc"),pi=A(identity:"pi",connected:true,blocked:false,device:"qc")
  precondition(AutomaticHelperChoice.pick(automatic:true,preferred:"mac",expectedDevice:"qc",available:[mac,pi])=="mac")
  precondition(AutomaticHelperChoice.pick(automatic:true,preferred:"mac",expectedDevice:"qc",available:[A(identity:"mac",connected:false,blocked:false,device:"qc"),pi])=="pi")
  precondition(AutomaticHelperChoice.pick(automatic:true,preferred:nil,expectedDevice:"qc",available:[mac,pi])==nil)
  precondition(AutomaticHelperChoice.pick(automatic:false,preferred:"mac",expectedDevice:"qc",available:[pi])==nil)
  precondition(AutomaticHelperChoice.pick(automatic:true,preferred:nil,expectedDevice:"qc",available:[A(identity:"pi",connected:true,blocked:true,device:"qc")])==nil)
  precondition(AutomaticHelperChoice.pick(automatic:true,preferred:nil,expectedDevice:"qc",available:[pi,pi])=="pi")
  precondition(AutomaticHelperChoice.pick(automatic:true,preferred:nil,expectedDevice:"qc",available:[])==nil)
  precondition(AutomaticHelperChoice.pick(automatic:true,preferred:"mac",expectedDevice:"qc",available:[A(identity:"pi",connected:true,blocked:false,device:"other")])==nil)
  precondition(AutomaticHelperChoice.pick(automatic:true,preferred:"mac",expectedDevice:nil,available:[pi])==nil)
  print("Automatic helpers: preferred ready identity wins; unique QC-ready fallback; manual, ambiguous, blocked and offline cases do not switch.")
 }
}
