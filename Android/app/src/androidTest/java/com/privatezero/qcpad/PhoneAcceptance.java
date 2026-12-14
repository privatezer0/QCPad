package com.privatezero.qcpad;

import android.app.*;
import android.content.*;
import android.content.pm.ActivityInfo;
import android.os.*;
import java.io.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicReference;
import org.json.*;

/** Disposable emulator only. UI fixtures are explicitly separate from real TLS reads. */
final class PhoneAcceptance {
 static String js(Instrumentation host,MainActivity app,String source)throws Exception{
  CountDownLatch done=new CountDownLatch(1);AtomicReference<String> result=new AtomicReference<>();
  host.runOnMainSync(()->app.web.evaluateJavascript(source,value->{result.set(value);done.countDown();}));
  if(!done.await(10,TimeUnit.SECONDS))throw new AssertionError("WebView timeout");
  return result.get();
 }
 static void capture(Instrumentation host,MainActivity app,String name)throws Exception{
  host.getUiAutomation().waitForIdle(1000,5000);
  android.view.accessibility.AccessibilityNodeInfo root=host.getUiAutomation().getRootInActiveWindow();
  if(root!=null)for(android.view.accessibility.AccessibilityNodeInfo node:root.findAccessibilityNodeInfosByText("Got it"))node.performAction(android.view.accessibility.AccessibilityNodeInfo.ACTION_CLICK);
  js(host,app,"window.phoneFrameReady=false;requestAnimationFrame(()=>requestAnimationFrame(()=>window.phoneFrameReady=true));");
  waitJS(host,app,"window.phoneFrameReady===true");host.waitForIdleSync();host.getUiAutomation().waitForIdle(1000,5000);
  android.graphics.Bitmap image=host.getUiAutomation().takeScreenshot();
  if(image==null)throw new AssertionError("Native screenshot unavailable");
  try(FileOutputStream out=new FileOutputStream(new File(app.getExternalFilesDir(null),name+".png"))){image.compress(android.graphics.Bitmap.CompressFormat.PNG,100,out);}finally{image.recycle();}
 }
 static void require(boolean condition,String message){if(!condition)throw new AssertionError(message);}
 static void waitJS(Instrumentation host,MainActivity app,String expression)throws Exception{
  for(int n=0;n<100;n++){if("true".equals(js(host,app,expression)))return;Thread.sleep(100);}
  throw new AssertionError("Not ready: "+expression);
 }
 static String text(InputStream source)throws Exception{try(InputStream in=source;ByteArrayOutputStream out=new ByteArrayOutputStream()){byte[] b=new byte[8192];int n;while((n=in.read(b))!=-1)out.write(b,0,n);return out.toString("UTF-8");}}
 static void run(Instrumentation host,Bundle args){
  Bundle report=new Bundle();MainActivity app=null;int code=Activity.RESULT_CANCELED;
  try{
   require(Build.HARDWARE.equals("ranchu")||Build.HARDWARE.equals("goldfish"),"Disposable emulator only");
   app=(MainActivity)host.startActivitySync(new Intent(host.getTargetContext(),MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK|Intent.FLAG_ACTIVITY_CLEAR_TASK).putExtra("offlinePreview",true));
   final MainActivity a=app;
   waitJS(host,a,"document.readyState==='complete'&&!!window.CortexUI&&document.querySelectorAll('.cell').length===32");
   boolean expectedPhone=!"tablet".equals(args.getString("layout"));
   require(a.phoneLayout==expectedPhone,"Native compact classification differs");
   require("true".equals(js(host,a,expectedPhone?"!!window.QCPadPhone&&!!document.getElementById('phone-navigation')":"!window.QCPadPhone&&!document.getElementById('phone-navigation')")),"Wrong native presentation");
   require("true".equals(js(host,a,"!!document.querySelector('#transport-mode option[value=usb]')")),"Android USB choice lost");
   JSONObject usb=(JSONObject)a.editor.submit(()->a.direct("state",new JSONObject())).get(30,TimeUnit.SECONDS);
   require(!usb.optBoolean("connected"),"No physical USB passthrough expected in this emulator");
   a.editor.submit(()->a.direct("stop",new JSONObject())).get(15,TimeUnit.SECONDS);
   report.putString("usbNoDevice",usb.optString("message"));
   a.editor.submit(()->a.handle("transport",new JSONObject().put("mode","usb"))).get(15,TimeUnit.SECONDS);
   host.runOnMainSync(a::finish);host.waitForIdleSync();a.editor.awaitTermination(15,TimeUnit.SECONDS);
   app=(MainActivity)host.startActivitySync(new Intent(host.getTargetContext(),MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK|Intent.FLAG_ACTIVITY_CLEAR_TASK).putExtra("offlinePreview",true));
   final MainActivity b=app;
   JSONObject conf=(JSONObject)b.editor.submit(()->b.handle("configuration",new JSONObject())).get(15,TimeUnit.SECONDS);
   require(conf.optString("mode").equals("usb"),"USB preference not retained on relaunch");
   b.editor.submit(()->b.handle("transport",new JSONObject().put("mode","bridge"))).get(15,TimeUnit.SECONDS);
   report.putString("nativeUSBWorkerAndPreference","PASS (no physical USB hardware)");
   if("true".equals(args.getString("bridge"))){
    File pairing=new File(b.getExternalFilesDir(null),"phone-pairing.txt");
    b.store.configure(text(new FileInputStream(pairing)).trim());
    QCBridge connection=new QCBridge(b.store);
    try{
     JSONObject first=(JSONObject)b.editor.submit(()->connection.request("state",new JSONObject())).get(50,TimeUnit.SECONDS);
     require(first.optBoolean("connected")&&first.getJSONArray("rows").length()==4,"Actual pedal not connected");
     Object catalog=b.editor.submit(()->connection.request("catalog",new JSONObject())).get(50,TimeUnit.SECONDS);
     require(catalog instanceof JSONArray&&((JSONArray)catalog).length()>0,"Catalog missing");
     for(int n=0;n<5;n++){
      JSONObject next=(JSONObject)b.editor.submit(()->connection.request("state",new JSONObject())).get(50,TimeUnit.SECONDS);
      require(next.optBoolean("connected")&&next.optInt("position")==first.optInt("position")&&next.optString("folder").equals(first.optString("folder")),"Read-only preset context changed");
     }
     report.putString("realPinnedTLSBridge","PASS: live four-row grid, catalog and five reads; no pedal commands");
    }finally{connection.close();}
    // New client reconstructs the Keystore pairing, then opens another lease.
    PedalBridge.Store restored=new PedalBridge.Store(b);require(restored.pair!=null,"Pair identity missing after reload");
    QCBridge reopened=new QCBridge(restored);try{JSONObject state=(JSONObject)b.editor.submit(()->reopened.request("state",new JSONObject())).get(50,TimeUnit.SECONDS);require(state.optBoolean("connected"),"Saved helper reconnect failed");}finally{reopened.close();}
    report.putString("rememberedBridgeReconnect","PASS");pairing.delete();
   }
   waitJS(host,b,"document.readyState==='complete'&&!!window.CortexUI");
   String fixture=text(host.getContext().getAssets().open("phone-fixture.json"));
   js(host,b,"window.phoneFixture="+fixture+";window.phoneRequests=[];window.CortexTestAPI=async(action,payload={})=>{phoneRequests.push({action,payload});if(action==='state')return structuredClone(phoneFixture);if(action==='configuration')return{platform:'android',paired:true,mode:'bridge'};if(action==='catalog')return[];return[];};CortexUI.accept(phoneFixture);");
   waitJS(host,b,"CortexUI.state.connected&&document.querySelectorAll('.cell').length===32");
   if(expectedPhone){
    require("true".equals(js(host,b,"document.body.scrollWidth<=innerWidth&&[...document.querySelectorAll('#phone-navigation button')].every(e=>e.getBoundingClientRect().height>=44)")),"Phone overflow or small tabs");
    js(host,b,"document.querySelector('.cell[data-row=\"0\"][data-col=\"1\"]').click()");
    waitJS(host,b,"document.documentElement.classList.contains('phone-panel-open')");
    require("true".equals(js(host,b,"['model-name','close-parameters','bypass'].every(id=>{const b=document.getElementById(id).getBoundingClientRect();return b.left>=0&&b.right<=innerWidth&&b.top>=0&&b.bottom<=innerHeight;})")),"Controls clipped");
    js(host,b,"document.getElementById('close-parameters').click();document.getElementById('phone-more').click()");
    waitJS(host,b,"document.getElementById('phone-more-dialog').open");
    js(host,b,"[...document.querySelectorAll('#phone-more-actions button')].find(e=>e.textContent==='Connection & preferences').click()");
    waitJS(host,b,"document.getElementById('connect-dialog').open");
    require("true".equals(js(host,b,"!!document.querySelector('#transport-mode option[value=usb]')&&!document.getElementById('direct-setup').textContent.includes('iPad')")),"Android USB preferences unavailable");
    js(host,b,"document.getElementById('connect-dialog').close()");
    host.runOnMainSync(()->b.setRequestedOrientation(ActivityInfo.SCREEN_ORIENTATION_LANDSCAPE));
    waitJS(host,b,"innerWidth>innerHeight");
    capture(host,b,"phone-landscape-fixture");
    require("true".equals(js(host,b,"document.body.scrollWidth<=innerWidth&&!!document.getElementById('phone-navigation')")),"Landscape overflow");
    host.runOnMainSync(()->b.setRequestedOrientation(ActivityInfo.SCREEN_ORIENTATION_PORTRAIT));
    waitJS(host,b,"innerHeight>innerWidth");
    capture(host,b,"phone-portrait-fixture");
   }
   report.putString("layout",js(host,b,"JSON.stringify({width:innerWidth,height:innerHeight,cells:document.querySelectorAll('.cell').length,phone:!!window.QCPadPhone})"));
   if("true".equals(args.getString("bridge"))){
    host.runOnMainSync(b::finish);host.waitForIdleSync();b.editor.awaitTermination(15,TimeUnit.SECONDS);
    app=(MainActivity)host.startActivitySync(new Intent(host.getTargetContext(),MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK|Intent.FLAG_ACTIVITY_CLEAR_TASK));
    waitJS(host,app,"!!window.CortexUI&&CortexUI.state.connected&&document.querySelectorAll('.cell').length===32&&document.getElementById('device-search').hidden&&document.querySelectorAll('.cell .label').length>0");
    require("true".equals(js(host,app,"!window.CortexTestAPI")),"Live launch must not use fixtures");
    capture(host,app,"phone-live-pedal");report.putString("normalAppLiveGrid","PASS (no fixture, normal native host)");
   }
   report.putString("result","PASS");code=Activity.RESULT_OK;
  }catch(Throwable failure){report.putString("result","FAIL");report.putString("failure",failure.toString());}
  finally{if(app!=null){final MainActivity done=app;host.runOnMainSync(done::finish);}host.finish(code,report);}
 }
}
