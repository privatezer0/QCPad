package com.privatezero.qcpad;

import android.app.Activity;
import android.app.Instrumentation;
import android.content.Intent;
import android.os.Bundle;
import android.os.Build;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicReference;
import org.json.JSONObject;
import org.json.JSONTokener;

/** Opt-in emulator acceptance: real WebView/Python, without pedal transactions. */
public final class NativeAcceptanceInstrumentation extends Instrumentation {
    private boolean physicalReadOnly;
    private Bundle testArguments;
    @Override public void onCreate(Bundle arguments) { super.onCreate(arguments); testArguments=arguments; physicalReadOnly=arguments!=null&&"true".equals(arguments.getString("readOnlyBridge")); start(); }

    private String inspect(MainActivity activity) throws Exception {
        CountDownLatch done = new CountDownLatch(1);
        AtomicReference<String> result = new AtomicReference<>();
        runOnMainSync(() -> activity.web.evaluateJavascript(
            "JSON.stringify({ready:document.readyState==='complete'&&!!window.CortexUI,width:innerWidth,height:innerHeight," +
            "bodyWidth:document.body.scrollWidth,cells:document.querySelectorAll('.cell').length," +
            "nativeHost:!!window.QCPadAndroid,connected:!!window.CortexUI?.state?.connected," +
            "dialogs:[...document.querySelectorAll('dialog[open]')].map(d=>({width:d.getBoundingClientRect().width," +
            "scrollWidth:d.scrollWidth,clientWidth:d.clientWidth}))})",
            value -> { result.set(value); done.countDown(); }));
        if (!done.await(10, TimeUnit.SECONDS)) throw new AssertionError("WebView inspection timed out");
        return (String)new JSONTokener(result.get()).nextValue();
    }

    @Override public void onStart() {
        if(testArguments!=null&&"true".equals(testArguments.getString("wake"))){WakeAcceptance.run(this,testArguments);return;}
        if(testArguments!=null&&"true".equals(testArguments.getString("readOnlyUSB"))){PhysicalUSBReadOnly.run(this);return;}
        if(testArguments!=null&&"true".equals(testArguments.getString("phone"))){PhoneAcceptance.run(this,testArguments);return;}
        if(testArguments!=null&&"true".equals(testArguments.getString("spareHistory"))){PhysicalHistory.run(this,testArguments);return;}
        if(physicalReadOnly){PhysicalBridgeReadOnly.run(this);return;}
        Bundle report = new Bundle();
        MainActivity activity = null;
        String originalMode = null;
        int resultCode = Activity.RESULT_CANCELED;
        try {
            if (!Build.HARDWARE.equals("ranchu") && !Build.HARDWARE.equals("goldfish"))
                throw new AssertionError("Run only on a disposable Android emulator");
            Intent intent = new Intent(getTargetContext(), MainActivity.class)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TASK);
            activity = (MainActivity)startActivitySync(intent);
            JSONObject layout = null;
            for (int n = 0; n < 100; n++) {
                layout = new JSONObject(inspect(activity));
                if (layout.optBoolean("ready") && layout.optInt("cells") == 32) break;
                Thread.sleep(100);
            }
            if (layout == null || !layout.optBoolean("ready") || layout.optInt("cells") != 32)
                throw new AssertionError("Native editor did not initialize all 32 cells");
            if (!layout.optBoolean("nativeHost") || layout.optBoolean("connected"))
                throw new AssertionError("Use an unpaired emulator without a connected pedal");
            if (layout.getInt("bodyWidth") > layout.getInt("width"))
                throw new AssertionError("Horizontal page overflow: " + layout);
            for (int n = 0; n < layout.getJSONArray("dialogs").length(); n++) {
                JSONObject dialog = layout.getJSONArray("dialogs").getJSONObject(n);
                if (dialog.getInt("scrollWidth") > dialog.getInt("clientWidth") + 1)
                    throw new AssertionError("Horizontal dialog overflow: " + dialog);
            }
            originalMode = activity.mode;
            final MainActivity first = activity;
            first.editor.submit(() -> first.handle("transport", new JSONObject().put("mode", "usb")))
                .get(15, TimeUnit.SECONDS);
            runOnMainSync(first::finish);
            waitForIdleSync();
            first.editor.awaitTermination(15, TimeUnit.SECONDS);
            activity = (MainActivity)startActivitySync(intent);
            final MainActivity reopened = activity;
            JSONObject configuration = (JSONObject)reopened.editor.submit(
                () -> reopened.handle("configuration", new JSONObject())).get(15, TimeUnit.SECONDS);
            if (!configuration.getString("mode").equals("usb"))
                throw new AssertionError("Selected transport did not survive activity recreation");
            report.putString("rememberedTransport", "PASS");
            JSONObject state = (JSONObject)reopened.editor.submit(
                () -> reopened.direct("state", new JSONObject())).get(20, TimeUnit.SECONDS);
            if (state.optBoolean("connected")) throw new AssertionError("No live USB device permitted");
            JSONObject stopped = (JSONObject)reopened.editor.submit(
                () -> reopened.direct("stop", new JSONObject())).get(15, TimeUnit.SECONDS);
            if (!stopped.optBoolean("ok")) throw new AssertionError("USB worker did not stop cleanly");
            report.putString("layout", layout.toString());
            report.putString("engine", state.optString("engine"));
            report.putString("result", "PASS");
            resultCode = Activity.RESULT_OK;
        } catch (Throwable error) {
            report.putString("result", "FAIL");
            report.putString("failure", error.toString());
        } finally {
            if (activity != null) {
                // This is the emulator's local preference, not a pedal setting.
                if (originalMode != null)
                    activity.getPreferences(0).edit().putString("transport", originalMode).commit();
                final MainActivity closing = activity;
                runOnMainSync(closing::finish);
            }
        }
        finish(resultCode, report);
    }
}
