package com.privatezero.qcpad;

import android.app.Activity;
import android.app.Instrumentation;
import android.content.Intent;
import android.os.Bundle;
import org.json.JSONObject;

/** Opt-in physical BLE qualification. Reads only; never sends a pedal command. */
public final class PhysicalBridgeReadOnly {
 static void run(Instrumentation host){
  Bundle report=new Bundle();MainActivity activity=null;QCBridge editor=null;int code=Activity.RESULT_CANCELED;
  try{
   activity=(MainActivity)host.startActivitySync(new Intent(host.getTargetContext(),MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK|Intent.FLAG_ACTIVITY_CLEAR_TASK).putExtra("offlinePreview",true));
   if(activity.store.pair==null||!BluetoothBridge.bluetooth(activity.store.pair))throw new AssertionError("First select the intended Bluetooth helper normally");
   if(!BluetoothBridge.granted(activity))throw new AssertionError("Bluetooth permission must already be granted");
   long began=android.os.SystemClock.elapsedRealtime();
   JSONObject helper=PedalBridge.settings(activity.store.pair,"status",null,null,null);
   report.putBoolean("helperStatusRead",helper.optBoolean("ok"));
   editor=new QCBridge(activity.store);
   JSONObject first=(JSONObject)editor.request("state",new JSONObject());
   if(!first.optBoolean("connected")||first.getJSONArray("rows").length()!=4)throw new AssertionError("Expected the actual connected four-row grid");
   report.putLong("initialStateMillis",android.os.SystemClock.elapsedRealtime()-began);
   Object catalog=editor.request("catalog",new JSONObject());
   report.putBoolean("catalogRead",catalog instanceof org.json.JSONArray&&((org.json.JSONArray)catalog).length()>0);
   for(int n=0;n<5;n++){
    Thread.sleep(500);JSONObject next=(JSONObject)editor.request("state",new JSONObject());
    if(!next.optBoolean("connected")||next.optInt("position")!=first.optInt("position")||!next.optString("folder").equals(first.optString("folder")))throw new AssertionError("Connected preset context changed during reads");
   }
   report.putBoolean("fiveStateReads",true);report.putBoolean("noPedalCommands",true);code=Activity.RESULT_OK;
  }catch(Throwable error){report.putString("errorClass",error.getClass().getSimpleName());report.putString("error",error.getMessage());}
  finally{
   if(editor!=null)editor.close();
   if(activity!=null){final MainActivity done=activity;host.runOnMainSync(done::finish);}
   host.finish(code,report);
  }
 }
}
