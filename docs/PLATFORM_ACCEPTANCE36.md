# Build 36 platform acceptance and beta submission

November 27, 2026. Apple hosts0.12.1 (36), Android 0.12.1 (code 2).

## iPad automatic reconnect and tone preservation

The physical iPad Pro was unlocked and its installed app metadata confirmed
0.12.1/build 36. With Mac QCPad closed, the Pi reported an active QC editor client.
Closing iPad QCPad released that lease without stopping PedalBridge. Two normal
relaunch cycles automatically reclaimed the QC USB editor through Bluetooth,
without selecting a helper or supplying launch-time pairing instructions.

An independent read-only native preset export before and after those cycles
matched the complete normalized native fingerprint, all 15 effect models/settings,
preset folder/position, active scene, pedal mode and unsaved-state flag. No preset,
parameter, save, routing, Looper, calibration or global-setting write was sent.
The final normal iPad launch connected successfully and was left open with the
existing foreground screen-awake policy. Pi service remained active, Bluetooth
healthy, and the power/throttle status remained 0x0. Private receipts are retained
off the Pi; credentials, locations and native data are excluded from this repo.

Physical iPad **touch gestures are still unqualified**. The prior XCTest runner
failed while enabling automation mode, before any test gesture. We did not
repeat an unchanged failed runner or weaken device protection. Apple's
[UI testing prerequisite note](https://developer.apple.com/documentation/SiriEvaluations/evaluating-your-apps-integration-with-siri)
lists Enable UI Automation under Settings > Developer; the actual toggle/approval
state on this iPad has not been established. Developer Mode and an unlocked screen
alone did not prove that XCTest could acquire automation. Existing browser touch
simulation and the earlier live Mac/Pi split qualification remain separate evidence.

## Actual Android WebView and native host

No physical Android tablet was connected: adb listed only the task emulator.
A separately signed, opt-in instrumentation APK exercised the delivered Android
app's actual WebView, native bridge and embedded Python. No replacement release
APK or production feature change was needed.

| Emulator display setting | WebView viewport | Document width | Grid cells | Result |
| --- | --- | --- | --- | --- |
| Small tablet:1280x800,213dpi | 962x602 | 962 | 32 | Pass |
| Large tablet:2000x1200,200dpi | 1600x960 | 1600 | 32 | Pass |

These are logical layout profiles for smaller and larger tablets, not measurements
of a physical8-inch/TCL12-inch panel. Both runs verified native-host exposure,
complete startup of the disconnected grid, no horizontal page overflow, selected
USB transport persistence after Activity recreation, actual Android Python
`android-usb` disconnected state and clean worker stop. No live pedal was attached,
so this does not qualify physical USB permissions/framing, Bluetooth, connected
model editing, file-picker/share receipts, touch feel or latency on a real tablet.

The runner refuses non-emulator hardware. It restores the emulator's previous
transport preference; the display overrides were restored exactly, the test APK
removed and normal QCPad launched afterward. Production Android remains code2;
its public installer and Apple build 36 release binaries were not changed by tests.

### Reproduce on a disposable emulator

Build the release app and instrumentation with the same signing setup described
in MAC_ANDROID.md. Do not use a physical pedal or owner device for this runner.
Set SDK/JDK/cache/signing paths for your own environment; no account is hardcoded.

```sh
python3 scripts/build_android.py
bash Android/gradlew -p Android assembleReleaseAndroidTest
adb -s EMULATOR_SERIAL install -r Android/app/build/outputs/apk/release/app-release.apk
adb -s EMULATOR_SERIAL install -r Android/app/build/outputs/apk/androidTest/release/app-release-androidTest.apk
adb -s EMULATOR_SERIAL shell am instrument -w \
  com.privatezero.qcpad.test/com.privatezero.qcpad.NativeAcceptanceInstrumentation
adb -s EMULATOR_SERIAL uninstall com.privatezero.qcpad.test
```

Expect `result=PASS`, `rememberedTransport=PASS`, `engine=android-usb` and
`INSTRUMENTATION_CODE: -1`. Save and restore any emulator display settings you
change. The test changes only the disposable emulator's local transport preference,
not a pedal setting. It is not a physical device acceptance replacement.

## TestFlight36

Build 36 finished processing and was submitted to **QCPad Public Beta**. The live
App Store Connect build list showed **36: Waiting for Review** and **35: Ready to
Submit** after removing35 from its superseded review. Build 36 notes cover remembered
helper reconnect, split/merge wire dragging, spare-preset testing and current
file/asset/2-Track/cloud limits. Automatic tester notifications were disabled;
no invitations or public tester link were created. Approval is not claimed.
