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
