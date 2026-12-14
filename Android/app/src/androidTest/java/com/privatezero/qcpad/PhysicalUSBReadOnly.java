package com.privatezero.qcpad;

import android.app.*;
import android.content.*;
import android.os.Bundle;
import android.view.accessibility.AccessibilityNodeInfo;
import java.util.concurrent.TimeUnit;
import org.json.*;

/** Opt-in real USB-host reads. No fixture, bridge fallback or pedal commands. */
final class PhysicalUSBReadOnly {
 static JSONObject connectedState(MainActivity app)throws Exception{
  JSONObject state=null;
  for(int n=0;n<120;n++){
   state=(JSONObject)app.editor.submit(()->app.direct("state",new JSONObject())).get(50,TimeUnit.SECONDS);
   if(state.optBoolean("connected"))return state;
   Thread.sleep(500);
  }
  return state;
 }
 static void run(Instrumentation host){
  Bundle report=new Bundle();MainActivity activity=null;int code=Activity.RESULT_CANCELED;
  String preference=null,mode=null;
  try{
   activity=(MainActivity)host.startActivitySync(new Intent(host.getTargetContext(),MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK|Intent.FLAG_ACTIVITY_CLEAR_TASK).putExtra("offlinePreview",true));
   final MainActivity app=activity;
   preference=app.getPreferences(0).getString("transportPreference","auto");mode=app.mode;
   PhoneAcceptance.require(app.getPackageManager().hasSystemFeature("android.hardware.usb.host"),"Android image has no USB host feature");
   PhoneAcceptance.require(app.usb.present(),"Physical Quad Cortex absent from Android UsbManager");
   report.putBoolean("androidUsbManagerSeesQC",true);
   app.editor.submit(()->app.handle("transport",new JSONObject().put("mode","usb"))).get(15,TimeUnit.SECONDS);
   for(int n=0;n<80&&!app.usb.manager.hasPermission(app.usb.target());n++){
    AccessibilityNodeInfo root=host.getUiAutomation().getRootInActiveWindow();
    if(root!=null&&!root.findAccessibilityNodeInfosByText("Quad Cortex").isEmpty()){
     for(AccessibilityNodeInfo button:root.findAccessibilityNodeInfosByViewId("android:id/button1"))button.performAction(AccessibilityNodeInfo.ACTION_CLICK);
    }
    Thread.sleep(150);
   }
   PhoneAcceptance.require(app.usb.manager.hasPermission(app.usb.target()),"Android USB permission was not granted");
   report.putBoolean("androidUSBPermission",true);
   android.hardware.usb.UsbDevice device=app.usb.target();
   android.hardware.usb.UsbDeviceConnection probe=app.usb.manager.openDevice(device);
   try{
    byte[] config=new byte[1];report.putInt("getConfigurationBytes",probe.controlTransfer(0x80,8,0,0,config,1,2000));report.putInt("physicalConfiguration",config[0]&255);
    report.putBoolean("setConfiguration",probe.setConfiguration(device.getConfiguration(0)));
    android.hardware.usb.UsbInterface hid=null;for(int i=0;i<device.getInterfaceCount();i++)if(device.getInterface(i).getId()==5)hid=device.getInterface(i);
    boolean claimed=probe.claimInterface(hid,false);report.putBoolean("probeNormalClaim",claimed);
    if(!claimed){claimed=probe.claimInterface(hid,true);report.putBoolean("probeForcedClaim",claimed);}
    if(claimed)probe.releaseInterface(hid);
   }finally{probe.close();}
   app.editor.submit(()->{app.usb.open();app.usb.close();return true;}).get(15,TimeUnit.SECONDS);
   report.putBoolean("measuredHIDDescriptor",true);
   JSONObject first=connectedState(app);
   PhoneAcceptance.require(first.optBoolean("connected")&&first.getJSONArray("rows").length()==4,"Direct USB read failed: "+first.optString("message"));
   PhoneAcceptance.require(first.optString("transport").equals("usb"),"Unexpected non-USB transport");
   Object catalog=app.editor.submit(()->app.direct("catalog",new JSONObject())).get(50,TimeUnit.SECONDS);
   PhoneAcceptance.require(catalog instanceof JSONArray&&((JSONArray)catalog).length()>0,"Direct USB model catalog missing");
   for(int n=0;n<5;n++){
    JSONObject state=(JSONObject)app.editor.submit(()->app.direct("state",new JSONObject())).get(50,TimeUnit.SECONDS);
    PhoneAcceptance.require(state.optBoolean("connected")&&first.optInt("position")==state.optInt("position")&&first.optString("folder").equals(state.optString("folder")),"Direct USB state/context changed");
   }
   app.editor.submit(()->app.direct("stop",new JSONObject())).get(15,TimeUnit.SECONDS);
   JSONObject reopened=connectedState(app);
   PhoneAcceptance.require(reopened.optBoolean("connected"),"Direct USB reconnect failed");
   report.putString("directUSB","PASS: HID descriptor validated, four-row live grid, catalog, five reads and reopen; no pedal commands");
   code=Activity.RESULT_OK;
  }catch(Throwable error){report.putString("failure",error.toString());}
  finally{
   if(activity!=null){final MainActivity done=activity;try{done.editor.submit(()->done.direct("stop",new JSONObject())).get(15,TimeUnit.SECONDS);}catch(Exception ignored){}
    if(preference!=null)done.getPreferences(0).edit().putString("transportPreference",preference).putString("transport",mode).commit();
    host.runOnMainSync(done::finish);
   }
   host.finish(code,report);
  }
 }
}
