import Foundation
import CoreMIDI
func name(_ endpoint: MIDIEndpointRef) -> String {var value: Unmanaged<CFString>?; MIDIObjectGetStringProperty(endpoint,kMIDIPropertyDisplayName,&value);return value?.takeRetainedValue() as String? ?? ""}
let args=Array(CommandLine.arguments.dropFirst());let channel=UInt8(max(1,min(16,Int(ProcessInfo.processInfo.environment["CORTEXPAD_MIDI_CHANNEL"] ?? "1") ?? 1))-1)
let endpoints=(0..<MIDIGetNumberOfDestinations()).map{MIDIGetDestination($0)}.filter{name($0).lowercased().contains("quad cortex")}
func fail(_ text:String)->Never{FileHandle.standardError.write(Data((text+"\n").utf8));exit(1)}
if args.first=="list"{print(endpoints.map{name($0)}.joined(separator:"\n"));exit(0)}
guard endpoints.count==1 else{fail(endpoints.isEmpty ? "Connect Quad Cortex USB MIDI and enable MIDI over USB on the pedal." : "More than one Quad Cortex MIDI endpoint is available.")}
var client=MIDIClientRef(),port=MIDIPortRef();guard MIDIClientCreate("CortexPad MIDI" as CFString,nil,nil,&client)==noErr,MIDIOutputPortCreate(client,"CortexPad Output" as CFString,&port)==noErr else{fail("Could not open MIDI.")}
defer{MIDIPortDispose(port);MIDIClientDispose(client)}
func send(_ bytes:[UInt8]){var list=MIDIPacketList();withUnsafeMutablePointer(to:&list){ptr in let packet=MIDIPacketListInit(ptr);bytes.withUnsafeBufferPointer{buffer in _=MIDIPacketListAdd(ptr,MemoryLayout<MIDIPacketList>.size,packet,0,bytes.count,buffer.baseAddress!)};if MIDISend(port,endpoints[0],ptr) != noErr{fail("MIDI transmission failed.")}}}
func cc(_ n:UInt8,_ v:UInt8){send([0xb0|channel,n,v])}
guard let action=args.first else{fail("Missing action")}
let value=args.count>1 ? Int(args[1]) ?? -1 : -1
switch action{
case "scene":guard(0...7).contains(value) else{fail("Invalid scene")};cc(43,UInt8(value))
case "stomp":guard(0...7).contains(value) else{fail("Invalid footswitch")};cc(UInt8(35+value),127)
case "tap":cc(44,127)
case "tuner":guard(0...1).contains(value) else{fail("Invalid tuner state")};cc(45,value==1 ? 127:0)
case "gig":guard(0...1).contains(value) else{fail("Invalid gig state")};cc(46,value==1 ? 127:0)
case "mode":guard(0...2).contains(value) else{fail("Invalid mode slot")};cc(47,UInt8(value))
case "looperEditor":guard(0...1).contains(value) else{fail("Invalid looper state")};cc(48,value==1 ? 127:0)
case "looperRecord","looperPlay","looperUndo","looperDuplicate","looperOneShot","looperHalf","looperPunch","looperReverse":
 let controls:[String:UInt8]=["looperRecord":53,"looperPlay":54,"looperUndo":56,"looperDuplicate":49,"looperOneShot":50,"looperHalf":51,"looperPunch":52,"looperReverse":55];cc(controls[action]!,127)
case "looperRecordRelease","looperPunchRelease":cc(action=="looperRecordRelease" ? 53:52,0)
case "preset":guard(0...255).contains(value),args.count>2,let setlist=Int(args[2]),(0...12).contains(setlist) else{fail("Invalid preset/setlist")};cc(32,UInt8(setlist));cc(0,UInt8(value/128));send([0xc0|channel,UInt8(value%128)])
default:fail("Unsupported MIDI command")
}
print("sent")
