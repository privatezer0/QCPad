package com.privatezero.qcpad;
import android.app.*;import android.media.midi.*;import android.hardware.usb.*;import android.os.*;import java.io.*;import java.util.*;import java.util.concurrent.*;
/** Explicit QC-only USB MIDI performance messages; never changes audio settings. */
public final class USBBulkMIDI {
 public static void send(Activity activity,String action,int value,int channel)throws Exception{
  if(channel<1||channel>16)throw new IOException("Invalid MIDI channel");Map<String,Integer> cc=new HashMap<>();String[] names={"tap","tuner","looperEditor","looperRecord","looperPlay","looperUndo","looperDuplicate","looperOneShot","looperHalf","looperPunch","looperReverse","looperRecordRelease","looperPunchRelease"};int[] numbers={44,45,48,53,54,56,49,50,51,52,55,53,52};for(int i=0;i<names.length;i++)cc.put(names[i],numbers[i]);if(!cc.containsKey(action))throw new IOException("Unsupported USB MIDI action");
  MidiManager manager=(MidiManager)activity.getSystemService(Activity.MIDI_SERVICE);MidiDeviceInfo target=null;
  for(MidiDeviceInfo d:manager.getDevices()){UsbDevice usb=d.getProperties().getParcelable(MidiDeviceInfo.PROPERTY_USB_DEVICE);if(d.getType()==MidiDeviceInfo.TYPE_USB&&d.getInputPortCount()>0&&usb!=null&&usb.getVendorId()==0x152a&&usb.getProductId()==0x880a){if(target!=null)throw new IOException("Connect one Quad Cortex MIDI endpoint");target=d;}}
  if(target==null)throw new IOException("Enable MIDI over USB on Quad Cortex for performance controls");CompletableFuture<MidiDevice> opened=new CompletableFuture<>();manager.openDevice(target,d->opened.complete(d),new Handler(Looper.getMainLooper()));MidiDevice d=opened.get(10,TimeUnit.SECONDS);if(d==null)throw new IOException("Could not open QC USB MIDI");try(MidiDevice device=d;MidiInputPort port=device.openInputPort(0)){if(port==null)throw new IOException("QC MIDI port unavailable");int v=action.endsWith("Release")?0:(action.equals("tuner")||action.equals("looperEditor"))?(value==0?0:127):127;port.send(new byte[]{(byte)(0xb0|channel-1),(byte)(int)cc.get(action),(byte)v},0,3);}
 }
}
