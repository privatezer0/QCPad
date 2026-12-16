package com.privatezero.qcpad;
import android.app.*;import android.content.*;import android.os.*;import java.io.*;import java.util.concurrent.*;import org.json.*;

/** Real Android lifecycle/WebView/Keystore regression; optional live read-only TLS. */
final class WakeAcceptance {
 static void check(boolean value,String message){if(!value)throw new AssertionError(message);}
 static void ready(Instrumentation host,MainActivity a,boolean live)throws Exception{
  for(int n=0;n<900;n++){
   if("true".equals(PhoneAcceptance.js(host,a,"!!window.CortexUI&&document.readyState==='complete'"+(live?"&&CortexUI.state.connected":""))))return;
   Thread.sleep(100);
  }throw new AssertionError("Wake did not reconnect: "+PhoneAcceptance.js(host,a,"JSON.stringify({ready:document.readyState,state:window.CortexUI?.state?.message,connected:!!window.CortexUI?.state?.connected,dialog:document.getElementById('editor-disconnected')?.open})"));
 }
 static void cycle(Instrumentation host,MainActivity a,boolean file)throws Exception{
  host.runOnMainSync(()->{if(file)a.fileRequest=new JSONObject();host.callActivityOnPause(a);host.callActivityOnStop(a);});
  a.editor.submit(()->{}).get(50,TimeUnit.SECONDS);
  host.runOnMainSync(()->{host.callActivityOnRestart(a);host.callActivityOnStart(a);host.callActivityOnResume(a);});
  a.editor.submit(()->{}).get(50,TimeUnit.SECONDS);
 }
 static void run(Instrumentation host,Bundle args){
  Bundle report=new Bundle();MainActivity app=null;int code=Activity.RESULT_CANCELED;
  try{
   check(Build.HARDWARE.equals("ranchu")||Build.HARDWARE.equals("goldfish"),"Disposable emulator only");
   boolean live="true".equals(args.getString("bridge"));
   Intent intent=new Intent(host.getTargetContext(),MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK|Intent.FLAG_ACTIVITY_CLEAR_TASK);
   if(!live)intent.putExtra("offlinePreview",true);
   app=(MainActivity)host.startActivitySync(intent);final MainActivity a=app;ready(host,a,false);
   if(live){File pairing=new File(a.getExternalFilesDir(null),"phone-pairing.txt");
    if(pairing.exists()){a.editor.submit(()->{try{a.store.configure(PhoneAcceptance.text(new FileInputStream(pairing)).trim());}catch(Exception e){throw new RuntimeException(e);}}).get(10,TimeUnit.SECONDS);check(pairing.delete(),"Private test input not removed");}
    a.editor.submit(()->{try{return a.handle("transport",new JSONObject().put("mode","bridge"));}catch(Exception e){throw new RuntimeException(e);}}).get(15,TimeUnit.SECONDS);
    cycle(host,a,false);
    JSONObject initial=(JSONObject)a.editor.submit(()->a.handle("state",new JSONObject())).get(50,TimeUnit.SECONDS);check(initial.optBoolean("connected"),"Live bridge preflight: "+initial.optString("message"));
    ready(host,a,true);
   }else a.store.configure(BluetoothBridge.link("00:11:22:33:44:55",129,String.join("",java.util.Collections.nCopies(64,"a")),String.join("",java.util.Collections.nCopies(40,"b"))));
   String encrypted=a.store.preferences.getString("pair","");check(!encrypted.isEmpty(),"No encrypted pairing");
   for(int n=0;n<3;n++){
    String before=PhoneAcceptance.js(host,a,"window.wakeMarker='old';CortexUI.state._connectionID||'offline'");
    final int oldEpoch=a.epoch.get();cycle(host,a,false);PhoneAcceptance.waitJS(host,a,"typeof wakeMarker==='undefined'");ready(host,a,live);
    check("true".equals(PhoneAcceptance.js(host,a,"typeof wakeMarker==='undefined'&&!document.getElementById('connect-dialog').open&&!document.getElementById('editor-disconnected').open")),"Frozen page or manual chooser survived wake");
    check(a.epoch.get()>oldEpoch,"Lifecycle generation unchanged");
    check(encrypted.equals(a.store.preferences.getString("pair","")),"Saved identity changed on wake");
    if(live)check(!before.equals(PhoneAcceptance.js(host,a,"CortexUI.state._connectionID")),"Old session reused");
    PhoneAcceptance.js(host,a,"window.lateReply=false;window.wakeOriginalReply=window.CortexNative.reply;window.CortexNative.reply=(id,r)=>{if(id===900000000)lateReply=true;else wakeOriginalReply(id,r);}");
    a.reply(900000000,new JSONObject().put("connected",true),oldEpoch);
    check("false".equals(PhoneAcceptance.js(host,a,"lateReply")),"Old epoch reply reached new page");
    PhoneAcceptance.js(host,a,"window.CortexNative.reply=wakeOriginalReply;delete window.wakeOriginalReply;delete window.lateReply;");
   }
   // Normal file-picker returns must keep the pending JS request/page intact.
   PhoneAcceptance.js(host,a,"window.fileMarker='keep'");cycle(host,a,true);
   check("true".equals(PhoneAcceptance.js(host,a,"fileMarker==='keep'")),"File picker page lost");a.fileRequest=null;
   check(new PedalBridge.Store(a).pair!=null,"Keystore pairing cannot be restored");
   report.putString("wakeCycles","PASS: three real stop/resume cycles; saved pairing unchanged; no chooser");
   report.putString("staleReplies","PASS: old epoch cannot reply to new page request IDs");
   report.putString("filePicker","PASS: page preserved across file picker round trip");
   report.putString("connection",live?"PINNED TLS to configured test helper; new session each wake; read-only (fixture/live distinction in run record)":"OFFLINE fixture; Bluetooth radio not qualified");
   report.putString("result","PASS");code=Activity.RESULT_OK;
  }catch(Throwable e){report.putString("result","FAIL");report.putString("failure",e.toString());}
  finally{if(app!=null){final MainActivity a=app;host.runOnMainSync(a::finish);}host.finish(code,report);}
 }
}
