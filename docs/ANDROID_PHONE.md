## Physical TCL installation — December 16, 2026

Owner authorized wireless ADB pairing, in-place build12 installation and wake
reconnection testing. Paired successfully with the physical TCL9445X (Android16).
Updated installed QCPad from versionCode8 to versionCode12, version0.14.1-beta.1;
ADB reported Success and package readback confirmed12. No uninstall/data clear.
Saved pairing survived: opening QCPad automatically contacted PedalBridge without
using the helper chooser, but displayed “Another editor is using Quad Cortex.”
No live grid or successful sleep/wake reconnection was reached. Physical wake
qualification is BLOCKED until the owner closes the competing editor. No lease
was stolen and no pedal edits/recalls/saves were sent. Emulator wake evidence
below remains separate. Private screenshot/logs are in work/TCLWake12 outside Git.

---

# Android wake reconnect — 0.14.1-beta.1 (12), December 16, 2026

Owner reported TCL overnight disconnects requiring a manual helper search and
requested automatic reconnection to the saved PedalBridge. Android-only change:
stop retires the active bridge/Bluetooth transport and invalidates queued request
generations; resume rebuilds the Android editor page after serialized transport
cleanup. Normal startup reads the saved encrypted pairing and reconnects without
opening the helper chooser. Returning from a system file picker preserves its
page and pending file operation. Old lifecycle replies cannot reach reused
request IDs. Bluetooth receive timeouts now retire the stale physical multiplexer,
not merely one logical channel. Explicit reconnect does the same.

No pairing schema/key, saved helper identity, application ID, signing identity,
USB route, shared web assets, iOS source/runtime/driver, helper service or pedal
presets were changed. Interrupted edits are never replayed. As before, a competing
editor's lease refusal requires user action rather than automatic takeover.

Validation: signed release build and release instrumentation compile; actual APK
source closure (16 shared assets, Android adapter,21 Python modules, both ABIs)
and same signing certificate as build11 pass. Seven phone and five tablet/desktop
browser layouts, reconnect/no-replay browser regressions and186 Python tests pass.
Android15 emulator passes three actual stop/resume cycles, unchanged encrypted
pairing, stale-reply rejection and preserved file-picker page. A separate pinned
TLS **simulated** read-only helper passes three wake reconnections with fresh
session IDs and no chooser (7 state reads,5 catalogs,6 sessions including test
preflight/file round trip,zero commands). This tests real Android/WebView/TLS,
not physical Bluetooth or Quad Cortex. A real helper preflight reached the saved
helper but correctly refused because another tablet owned Quad Cortex; that
connection was left undisturbed. TCL hardware is not attached. Overnight physical
TCL/Bluetooth wake and direct USB remain to be qualified on-device.

Private logs and isolated TLS test identity stay in work/AndroidWake12 outside Git.
Reproduce the emulator test with the existing release/test APKs installed:
`adb shell am instrument -w -e wake true com.privatezero.qcpad.test/com.privatezero.qcpad.NativeAcceptanceInstrumentation`.
Optional `-e bridge true` requires a private `phone-pairing.txt` in the emulator
app external-files folder; it is consumed/deleted and must target an explicitly
chosen test helper. Never use this harness on an owner tablet (emulator-only).

## Build12 installer delivery — December16,2026

`QCPad-Android-0.14.1-beta.1-build12.apk`,42622425bytes, SHA256
`177f8cace97a5975a7e7be810cfcbf1dfbef8f9bd7d899a6155bca8c73ff3b2e`.
Both owner Latest Version locations independently read back in full (Desktop is
an external APK link). Inventories/checksums updated; prior build11 retained in
private external rollback storage before removing superseded delivery entries.
The public GitHub prerelease uses the unchanged signed APK plus SHA256SUMS.
The existing website download now targets build12. Install over build11; do not
uninstall or clear app data. No physical TCL is connected for installation.


---

# Android phone beta download — December 16, 2026

Owner authorized publishing the Android phone download on the existing website.
Published the unchanged signed0.14.0-beta.1(11) APK as GitHub prerelease
`android-0.14.0-beta.1-build11`, with SHA256SUMS.txt. Asset42622425bytes and GitHub
SHA256 match the previously validated delivery:
`bfd33f07238bce25c3cb7b3aff6d2c7f240ef5f3c5da3f85f13e46dc9947a98d`.
Public unauthenticated asset HEAD succeeded. Phone/tablet labels and setup guide
replace the prior build10 link on Bedroom Player Studios. No rebuild or new
hardware qualification is claimed; physical Android USB/Bluetooth limitations
below remain.

---

# Android phone edition — 0.14.0-beta.1 (11)

The Android APK now selects the same compact editing presentation as the iPhone
on devices whose smallest native width is below 600 dp. Phones rotate between
portrait and landscape. Tablets keep the existing landscape editor. This is an
update to the existing Android app, with the same application ID, signing identity,
Keystore pairing, connection preferences and file access; it is not a separate
reduced editor.

Phone navigation includes Grid, Presets, Live and More. The full four-row,
eight-position chain pans horizontally; tapping opens focused block controls,
model search and explicit guarded Move. Scene pads, preset search, parameter
controls, import/export and the existing tools use the shared full editor.
Android alone adds native inset handling for system gestures, display cutouts and
the keyboard. The screen stays awake while the app is in the foreground.

## Connections and test boundaries

See the [real USB follow-up](#real-usb-passthrough-attempt--december-13-2026) below.

Android phones retain **Automatic (USB first), Direct USB and PedalBridge**.
Unlike the iPhone, Android has a USB-host editor implementation. Use an OTG/host
capable phone and cable and allow the device-specific USB permission. The adapter
claims only the measured Quad Cortex HID interface; USB audio/system routing is
not reconfigured. Direct USB remains experimental until physical Android phone
qualification. A model mismatch, missing device or unavailable interface must fail
rather than report a successful connection or replay edits.

**Tested here, December 13, 2026:**

- Signed release APK installed in an isolated Android 15 ARM64 phone emulator;
  native WebView initialized all 32 cells at 393 × 873 logical pixels. Portrait,
  landscape, focused controls, preferences and USB choices pass. The same emulator
  configured as a 1280 × 800 tablet retained the original tablet presentation.
- Real Android Java client → pinned TLS → running Mac PedalBridge → Quad Cortex
  USB: live four-row state, nonempty model catalog, five repeated state reads and
  reconnect through a reconstructed Keystore store pass. A normal app launch
  displayed the live DGT Punk Revival grid without test fixtures. No pedal
  commands, preset recalls, saves, global/audio changes or helper restart.
- The direct Android Python/Java worker starts, accurately reports no USB device,
  stops, and remembers Direct USB through activity recreation. This is a negative
  USB test, **not successful physical Android USB editing**. The current emulator
  setup has no forwarded QC USB host device. USB permission, descriptor validation,
  endpoint transfers and unplug/replug require real Android hardware.
- PedalBridge Bluetooth discovery/radio operation is **not qualified by this
  emulator's TLS test**. Normal phones still use the existing Bluetooth chooser.
  No hidden production network-pairing bypass was added; test pairing is supplied
  only to the separate instrumentation APK and absent from the release APK.
- Seven compact browser sizes pass touch panning, continuous parameter edits,
  model search, guarded move/context/cancel, directory search/scroll, scenes,
  Live and Android-specific connection options. All existing tablet browser
  suites, the iPhone phone suite and 186 Python tests pass.
- Actual APK closure verifies 16 shared web assets (only Android's staged index
  gets startup tags), its Android adapter, 21 compiled Python modules and both
  ARM64/x86_64 Python libraries. Signature matches Android build 10. No test fixture
  or pairing file is packaged in the release app.
- Existing signed iPhone 62 and full iPad 66/driver 10 bundle validators pass.
  No shared web, Python, iOS app, driver or protocol source was changed.

Cortex Control was closed normally to release its exclusive QC connection before
the read-only bridge test. Presets and the running PedalBridge service were kept.

## Reproduce

Keep SDK, JDK, Gradle, emulator/AVD homes, temporary data and build outputs on the
external development volume. Build with the existing `scripts/build_android.py`
and personal signing properties. Then run:

```sh
npm run test:android-phone
npm run test:phone
npm test
python3 -m unittest discover -s tests -p '*_test.py'
python3 scripts/validate_android_apk.py Android/app/build/outputs/apk/release/app-release.apk
```

Use Python 3.13 for the APK compiled-source check. Verify signature separately
with Android SDK `apksigner verify --print-certs`. Install both the release and
release-test APKs in a disposable emulator, then:

```sh
adb -s emulator-5560 shell am instrument -w -e phone true \
  com.privatezero.qcpad.test/com.privatezero.qcpad.NativeAcceptanceInstrumentation
```

For tablet dimensions add `-e layout tablet`. For the optional real **read-only**
TLS check add `-e bridge true` only after placing the intended helper's private
pairing link in the emulator app's external-files `phone-pairing.txt`. Use the
actual pinned certificate/token and a reachable host; never log or commit them.
The test removes that input file and retains encrypted pairing only in its
isolated emulator. It never sends pedal editing commands. UI edit fixtures live
only in the separate instrumentation package.

Private logs and native screenshots for this run are under
`work/AndroidPhone11/`, excluded from Git. Physical Android phone USB and Bluetooth
radio checks remain the release-qualification limits.

## Owner installer

`QCPad-Android-0.14.0-beta.1-build11.apk` — 42,622,425 bytes.
SHA-256: `bfd33f07238bce25c3cb7b3aff6d2c7f240ef5f3c5da3f85f13e46dc9947a98d`.
APK signature matches build 10. External Latest Version installer and the Desktop
link were independently read back in full. The superseded build 10 was retained
privately outside the delivery folder. No physical tablet installation, public
APK release, website update or iOS replacement was performed for this increment.

## Real USB passthrough attempt — December 13, 2026

Owner requested actual direct QC USB forwarding rather than the previous no-device
check. Emulator37.3.10 ARM64 was launched with the exact QC filter
`-usb-passthrough vendorid=0x152a,productid=0x880a`. The real device reached the
guest kernel (152a:880a, product Quad Cortex). This AOSP phone image lacks the
USB-host feature declaration; the disposable userdebug guest received a temporary
bind-mounted vendor permission XML, followed by an Android-framework restart.
SELinux remained Enforcing; no host security change or app permission bypass.
Android UsbManager then enumerated the real composite device and the ordinary
system USB dialog granted QCPad access.

**Direct editing connection FAILED.** With the Mac PedalBridge service stopped
through its normal UI, Android still returned false for normal and forced claims
of HID interface5. Explicit USB configuration also returned false. A standard
GET_CONFIGURATION read succeeded and reported configuration1, but the guest did
not instantiate configured interfaces. Repeating with emulator guest-reset=false
produced the same failure. Thus descriptor validation, protocol handshake and live
grid reads through Android USB were not reached. The generic app message says
editor in use; the test establishes claim/configuration failure, not its root cause.
No successful direct Android USB qualification is claimed.

A new opt-in PhysicalUSBReadOnly instrumentation path records actual UsbManager,
permission, configuration and interface-claim outcomes separately from fixtures.
Run the installed test package with `-e readOnlyUSB true` (instead of `phone true`).
It may perform ordinary USB connection setup/claim probes, but sends no preset,
scene, parameter, save, MIDI or global/audio commands. It restores local transport
preferences and closes the USB worker. Successful connection assertions require
native USB live state, catalog, repeated context-stable reads and reopen.

The emulator was shut down. PedalBridge was restarted through its UI and visibly
returned to Quad Cortex connected / USB and Bluetooth ready. Its certificate,
private identity and pairing file hashes were unchanged. Existing presets, app
release APK and audio settings were not edited. Private diagnostics remain in
work/AndroidPhone11/usb-*. Original build11 no-device statements below describe
that earlier run; this follow-up supersedes the statement that USB was never
forwarded. Physical Android phone USB remains unqualified.
