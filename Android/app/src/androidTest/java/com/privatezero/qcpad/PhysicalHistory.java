package com.privatezero.qcpad;

import android.app.Activity;
import android.app.Instrumentation;
import android.content.Intent;
import android.os.Bundle;
import org.json.JSONArray;
import org.json.JSONObject;

/** Owner opt-in native transport test. Refuses everything except the named QA spare. */
final class PhysicalHistory {
 static JSONObject context(JSONObject state){
  JSONObject c=new JSONObject();for(String key:new String[]{"folder","position","scene","_connectionID"})try{c.put(key.equals("_connectionID")?"connection":key,state.get(key));}catch(Exception e){throw new IllegalStateException(e);}return c;
 }
 static JSONObject cell(JSONObject state,int row,int col)throws Exception{
  JSONArray rows=state.getJSONArray("rows");for(int r=0;r<rows.length();r++){JSONObject line=rows.getJSONObject(r);if(line.getInt("row")!=row)continue;JSONArray cells=line.getJSONArray("cells");for(int c=0;c<cells.length();c++)if(cells.getJSONObject(c).getInt("col")==col)return cells.getJSONObject(c);}return null;
 }
 static JSONObject command(QCBridge bridge,JSONObject state,String action,int row,int col,Boolean bypass)throws Exception{
  JSONObject body=new JSONObject().put("action",action);JSONObject c=context(state);
  if(row>=0){JSONObject block=cell(state,row,col);body.put("row",row).put("col",col);c.put("model",block.getInt("id"));}
  if(bypass!=null)body.put("bypassed",bypass);body.put("context",c);return (JSONObject)bridge.request("command",body);
 }
 static JSONObject write(QCBridge bridge,JSONObject state,String action,JSONObject fields)throws Exception{
  JSONObject c=context(state);JSONObject body=new JSONObject(fields.toString()).put("action",action);
  if(fields.has("row")&&fields.has("col")){
   JSONObject selected=cell(state,fields.getInt("row"),fields.getInt("col"));c.put("model",selected==null?0:selected.getInt("id"));
   if(action.equals("move")){JSONObject target=cell(state,fields.getInt("toRow"),fields.getInt("toCol"));c.put("targetModel",target==null?0:target.getInt("id"));}
  }
  return (JSONObject)bridge.request("command",body.put("context",c));
 }
 static void run(Instrumentation host,Bundle args){
  Bundle report=new Bundle();QCBridge bridge=null;MainActivity activity=null;int code=Activity.RESULT_CANCELED;
  try{
   final int expected=Integer.parseInt(args.getString("sparePosition","-1"));String marker=args.getString("spareName","QCPad Full History QA");if(!java.util.Arrays.asList("QCPad Full History QA","QCPad History Controls QA").contains(marker))throw new AssertionError("Reserved QA marker required");if(expected<0||expected>255)throw new AssertionError("Explicit verified spare position required");
   activity=(MainActivity)host.startActivitySync(new Intent(host.getTargetContext(),MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK|Intent.FLAG_ACTIVITY_CLEAR_TASK).putExtra("offlinePreview",true));
   if(activity.store.pair==null||!BluetoothBridge.bluetooth(activity.store.pair)||!BluetoothBridge.granted(activity))throw new AssertionError("Saved Bluetooth helper and permissions required");
   bridge=new QCBridge(activity.store);JSONObject state=(JSONObject)bridge.request("state",new JSONObject());
   if(!state.optBoolean("connected")||state.optInt("position",-1)!=expected||!marker.equals(state.optString("name")))throw new AssertionError("Not the explicitly verified spare; no write sent");
   JSONArray rows=state.getJSONArray("rows");JSONObject source=null;
   for(int r=0;r<rows.length()&&source==null;r++){JSONArray cells=rows.getJSONObject(r).getJSONArray("cells");for(int n=0;n<cells.length();n++){JSONObject candidate=cells.getJSONObject(n);if(candidate.getInt("id")!=27002){source=candidate;break;}}}
   if(source==null)throw new AssertionError("QA spare has no supported block");int row=source.getInt("row"),col=source.getInt("col");boolean before=source.getBoolean("bypassed");
   state=command(bridge,state,"bypass",row,col,!before);if(cell(state,row,col).getBoolean("bypassed")==before||!state.optBoolean("canUndo"))throw new AssertionError("Edit/history not confirmed");
   state=command(bridge,state,"undo",-1,-1,null);if(cell(state,row,col).getBoolean("bypassed")!=before||!state.optBoolean("canRedo"))throw new AssertionError("Undo not confirmed");
   Thread.sleep(1400);state=command(bridge,state,"redo",-1,-1,null);if(cell(state,row,col).getBoolean("bypassed")==before)throw new AssertionError("Redo not confirmed");
   state=command(bridge,state,"undo",-1,-1,null);if(cell(state,row,col).getBoolean("bypassed")!=before)throw new AssertionError("Final restoration not confirmed");
   String baseline=state.getString("historyToken");JSONArray catalog=(JSONArray)bridge.request("catalog",new JSONObject());int gain=0;
   for(int n=0;n<catalog.length();n++){JSONObject model=catalog.getJSONObject(n);if(model.optString("category").equals("UTILITY")&&model.optString("name").toLowerCase(java.util.Locale.ROOT).contains("gain")){gain=model.getInt("id");break;}}
   if(gain==0)throw new AssertionError("No measured gain model");JSONArray firstRow=state.getJSONArray("rows").getJSONObject(0).getJSONArray("cells");
   if(firstRow.length()!=7)throw new AssertionError("Full-row test requires the prepared seven-block spare");int destination=-1,origin=-1;
   for(int n=0;n<8;n++)if(cell(state,0,n)==null){destination=n;break;}
   for(int n=0;n<firstRow.length();n++){JSONObject candidate=firstRow.getJSONObject(n);if(candidate.getInt("id")!=gain&&candidate.getInt("id")!=27002){origin=candidate.getInt("col");break;}}
   if(destination<0||origin<0)throw new AssertionError("Prepared full-row positions unavailable");
   state=write(bridge,state,"model",new JSONObject().put("row",0).put("col",destination).put("model",gain));String filled=state.getString("historyToken");
   state=write(bridge,state,"move",new JSONObject().put("row",0).put("col",origin).put("toRow",0).put("toCol",destination));String moved=state.getString("historyToken");if(filled.equals(moved))throw new AssertionError("Full-row exchange unchanged");
   state=command(bridge,state,"undo",-1,-1,null);if(!filled.equals(state.getString("historyToken")))throw new AssertionError("Full-row Undo did not preserve complete settings");
   Thread.sleep(1400);state=command(bridge,state,"redo",-1,-1,null);if(!moved.equals(state.getString("historyToken")))throw new AssertionError("Full-row Redo did not preserve complete settings");
   state=command(bridge,state,"undo",-1,-1,null);state=command(bridge,state,"undo",-1,-1,null);if(!baseline.equals(state.getString("historyToken")))throw new AssertionError("Full baseline not restored");
   report.putBoolean("fullRowExchangeUndoRedoRestored",true);
   report.putBoolean("nativeAndroidEditUndoRedoRestored",true);report.putBoolean("savedHelperPreserved",true);report.putInt("gridRows",state.getJSONArray("rows").length());code=Activity.RESULT_OK;
  }catch(Throwable e){report.putString("failure",e.getClass().getSimpleName()+": "+e.getMessage());}
  finally{if(bridge!=null)bridge.close();if(activity!=null){final MainActivity done=activity;host.runOnMainSync(done::finish);}host.finish(code,report);}
 }
}
