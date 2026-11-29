import Foundation
import Darwin
/// One private child process, serialized requests; never a listening bridge.
final class DirectEditor:@unchecked Sendable {
 private let queue=DispatchQueue(label:"QCPad.Mac.USB")
 private var process:Process?,input:FileHandle?,output:FileHandle?
 func request(_ action:String,_ body:[String:Any])async throws->Any {
  try await withCheckedThrowingContinuation{c in queue.async {do{c.resume(returning:try self.perform(action,body))}catch{self.terminate();c.resume(throwing:error)}}}
 }
 private func perform(_ action:String,_ body:[String:Any])throws->Any {
  if action=="stop",process==nil{return ["ok":true]}
  if process?.isRunning != true {
   guard ["state","catalog","captures","usbPresence"].contains(action) else{throw CPError("Direct USB session ended. Refresh before editing. Nothing was resent.")}
   let root=Bundle.main.resourceURL!,worker=root.appendingPathComponent("DirectEngine/qcpad-usb-engine")
   guard FileManager.default.isExecutableFile(atPath:worker.path) else{throw CPError("The bundled direct USB engine is missing.")}
   let privateRoot=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("QCPad Mac",isDirectory:true)
   try FileManager.default.createDirectory(at:privateRoot,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
   let p=Process(),i=Pipe(),o=Pipe();p.executableURL=worker;p.standardInput=i;p.standardOutput=o
   let log=privateRoot.appendingPathComponent("usb-errors.log");if !FileManager.default.fileExists(atPath:log.path){FileManager.default.createFile(atPath:log.path,contents:nil,attributes:[.posixPermissions:0o600])};let err=try FileHandle(forWritingTo:log);try err.truncate(atOffset:0);p.standardError=err
   p.environment=ProcessInfo.processInfo.environment.merging(["QCPAD_PRIVATE_DATA":privateRoot.path,"CORTEXPAD_MIDI_HELPER":root.appendingPathComponent("qcpad-midi").path]){_,n in n};try p.run();process=p;input=i.fileHandleForWriting;output=o.fileHandleForReading
  }
  var data=try JSONSerialization.data(withJSONObject:["action":action,"payload":body]);guard data.count<800000 else{throw CPError("Request too large.")};data.append(10);try input!.write(contentsOf:data)
  var reply=Data();let deadline=Date().addingTimeInterval(40)
  while reply.count<4*1024*1024 {
   guard Date()<deadline,process?.isRunning==true else{throw CPError("Direct USB request ended or timed out. Nothing was retried.")}
   var fd=pollfd(fd:output!.fileDescriptor,events:Int16(POLLIN),revents:0);let n=poll(&fd,1,200)
   if n<0{if errno==EINTR{continue};throw CPError("Direct USB pipe failed.")};if n==0{continue}
   let byte=try output!.read(upToCount:1) ?? Data();guard !byte.isEmpty else{throw CPError("Direct USB worker closed. Nothing was retried.")}
   if byte.first==10{let result=try JSONSerialization.jsonObject(with:reply,options:.fragmentsAllowed);if let error=(result as? [String:Any])?["error"] as? String{throw CPError(error)};if action=="stop"{terminate()};return result};reply.append(byte)
  }
  throw CPError("Direct USB reply too large.")
 }
 private func terminate(){try? input?.close();try? output?.close();input=nil;output=nil;if process?.isRunning==true{process?.terminate()};process=nil}
 func shutdown(){process?.terminate();queue.async{self.terminate()}}
}
