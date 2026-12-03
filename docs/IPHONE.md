# QCPad for iPhone — 1.1 (62)

The iPhone build uses the complete QCPad editor through PedalBridge. It keeps the
same dark interface, colored equipment icons, scene colors, preset library and
editing tools as the iPad app. The separate phone target does not replace the
owner's full USB-capable iPad app or its driver/runtime.

## Using it

Connect Quad Cortex by USB to PedalBridge on a Mac or Pi. On the phone, choose that
helper in Connection & preferences. The existing Bluetooth discovery, remembered
helper, identity/pinning, reconnection and interrupted-edit protections apply.
The phone stays awake in the foreground using the existing configurable policy.

- **Grid:** all four paths and eight positions remain. Swipe the chain to reach
  positions outside the screen. Tap a block for its controls; tap an empty position
  to browse models. Hold a block for Replace/Delete.
- **Block controls:** a focused panel keeps readable knobs or sliders, numeric
  entry, paging, scene/expression assignments and power controls. Change model opens
  the model browser. Move block explicitly asks you to tap a destination; Cancel
  does not edit the pedal. Swiping the chain never starts a block move.
- **Presets:** searchable presets, horizontal setlist selection and Library tools.
- **Live:** larger scene, stomp and preset pads; two columns in portrait and four
  in landscape. Existing performance capabilities and limits remain unchanged.
- **More:** Save, Undo/Redo, I/O, performance tools, tuner, tempo and connection
  preferences. Existing experimental/unsupported features retain their warnings.

Phone layouts support portrait and landscape, safe areas, scrolling controls and
short landscape screens. Primary controls use 44-point touch targets; the scene
strip scrolls on narrower devices instead of shrinking those buttons.

## USB support

Full QC editing uses its vendor HID protocol, not ordinary USB MIDI. The existing
QCPad direct-USB implementation requires DriverKit. Apple limits that framework
to M-series iPads; it does not provide that route on iPhone. USB MIDI alone is not
full preset/block editing. The phone target therefore uses PedalBridge and does
not offer a nonworking direct USB option. The full iPad target retains USB.

Apple reference: [Creating drivers for iPadOS](https://developer.apple.com/documentation/driverkit/creating-drivers-for-ipados).

## Build and validate

```sh
QCPAD_PHONE=1 CORTEXPAD_TEAM_ID=YOUR_TEAM python3 scripts/prepare_project.py
xcodebuild -project QCPadPhone.xcodeproj -scheme CortexPad \
  -configuration Release -destination 'generic/platform=iOS' \
  -derivedDataPath build/Phone61 -allowProvisioningUpdates build
python3 scripts/validate_phone_bundle.py \
  build/Phone61/Build/Products/Release-iphoneos/CortexPad.app
python3 scripts/package_phone.py \
  --app build/Phone61/Build/Products/Release-iphoneos/CortexPad.app \
  --output-dir build/Phone61Delivery
npm run test:phone
```

The generated phone project/resources are isolated in `QCPadPhone.xcodeproj` and
`build/PhoneResources`. The signing identity/bundle ID remains the established
QCPad identity. The development installer is for provisioned devices. A separate archive of
1.1 (62) was uploaded to TestFlight and submitted to QCPad Public Beta on
December 3, 2026. Apple currently shows **Waiting for Review**; external download
availability is not yet confirmed. See [TestFlight delivery](TESTFLIGHT.md).

Validation includes seven phone viewport sizes, real touch swipe-versus-edit
checks, parameter edits, explicit moves/cancellation, controls closing/reopening,
model browsing, preset search/scroll, scene recall, Live and Preferences. The full
existing browser suite, 183 Python tests, Bluetooth lifecycle regressions and a
full iPad Release/native-driver bundle check are retained. Native iPhone Simulator
layout was inspected with an isolated local fixture; this is not hardware editing
qualification. Physical phone connection/write qualification is recorded separately
in TESTING.md, never inferred from fixtures or packaging.
