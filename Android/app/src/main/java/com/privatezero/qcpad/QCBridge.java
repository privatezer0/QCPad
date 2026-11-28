package com.privatezero.qcpad;
import java.io.*;import java.net.*;import java.util.*;import org.json.*;
/** Same request identities, no-replay rule and native context as the Apple host. */
final class QCBridge {
 final PedalBridge.Store store;Socket socket;JSONObject cached;String connectionID;int sequence;
 QCBridge(PedalBridge.Store s){store=s;}
 static final Set<String> READS=new HashSet<>(Arrays.asList("refresh","select","midiSettings","slots","io","tunerState","globalEQ","physicalIO","clipboard","performanceInfo","libraryBatchPreview","libraryBatchState","libraryBatchCancel","libraryBrowse","calibrationState","looperState","librarySpecial","libraryLocate","captureLibrary","captureFolders","irLibrary","twoTrackState","presetExport","irFileExport"));
 void close(){if(socket!=null)try{socket.close();}catch(Exception ignored){}socket=null;cached=null;}
 static JSONObject line(Socket s,int maximum)throws Exception{ByteArrayOutputStream data=new ByteArrayOutputStream();InputStream in=new BufferedInputStream(s.getInputStream(),16384);while(data.size()<maximum){int c=in.read();if(c<0)throw new IOException("PedalBridge disconnected. Nothing was retried.");if(c==10)return new JSONObject(data.toString("UTF-8"));data.write(c);}throw new IOException("PedalBridge reply too large.");}
 static void send(Socket s,JSONObject body)throws Exception{byte[] bytes=(body.toString()+"\n").getBytes("UTF-8");if(bytes.length>65537)throw new IOException("Request too large");s.getOutputStream().write(bytes);s.getOutputStream().flush();}
 synchronized Object request(String action,JSONObject body)throws Exception{
  try{
   if(socket==null){if(store.pair==null)throw new IOException("Choose a nearby PedalBridge in Preferences.");PedalBridge.Pair p=PedalBridge.refreshed(store.pair);JSONObject status;try(Socket s=PedalBridge.socket(p)){status=PedalBridge.authenticate(s,new JSONObject().put("protocol",1).put("token",p.token).put("channel","qcstatus"));}
    PedalBridge.require(status.optBoolean("connected"),status.optString("message","PedalBridge is waiting for Quad Cortex USB"));socket=PedalBridge.socket(p);socket.setSoTimeout(40000);send(socket,new JSONObject().put("protocol",1).put("token",p.token).put("channel","qc").put("compactState",true).put("session",UUID.randomUUID().toString()).put("device",status.getString("device")).put("generation",status.getString("generation")));JSONObject hello=line(socket,8192);PedalBridge.require(hello.optBoolean("ok"),hello.optString("error","Quad Cortex session refused"));connectionID=UUID.randomUUID().toString();
   }
   String operation=body.optString("action");if(action.equals("command")&&!READS.contains(operation)&&!(operation.equals("tuner")&&!body.optBoolean("shown"))){JSONObject context=body.optJSONObject("context");PedalBridge.require(context!=null&&connectionID.equals(context.optString("connection")),"Connection changed. Refresh before editing; nothing was resent.");}
   int id=++sequence;send(socket,new JSONObject().put("id",id).put("action",action).put("body",body));JSONObject reply=line(socket,4*1024*1024);PedalBridge.require(reply.optInt("id")==id,"Reply identity changed; nothing was retried");PedalBridge.require(reply.optBoolean("ok"),reply.optString("error","Operation was not confirmed"));Object value=reply.opt("result");if(value instanceof JSONObject){JSONObject state=(JSONObject)value;if(state.optBoolean("_unchanged")){PedalBridge.require(cached!=null,"Refresh before editing");return new JSONObject(cached.toString());}if(state.has("rows")){state.put("_connectionID",connectionID);cached=new JSONObject(state.toString());}}return value==null?JSONObject.NULL:value;
  }catch(Exception e){close();throw e;}
 }
}
