# QCPad

Independent iPad editor for Neural DSP Quad Cortex, inspired by Cortex Control.
**QCPad 0.3.2 (14) connects only through PedalBridge.** Your iPad stays on Wi-Fi
or its charger; Quad Cortex connects by USB to the helper Mac. No iPad driver,
embedded Python runtime or direct USB/MIDI connection is included in this build.

## Connect

1. Run [PedalBridge](https://github.com/privatezer0/PedalBridge) 0.2.1 or later.
2. Connect Quad Cortex to that Mac by USB. Close Cortex Control so the helper can
   own the USB editor connection. PedalBridge connects automatically to one QC.
3. Put the iPad on the same local network or Pi hotspot. Open QCPad → connection button.
   Find PedalBridge lists nearby helpers; Pi entries offer their dashboard for pairing.
4. Paste the helper's private `pedalbridge://pair?...` link and tap **Pair & connect**.
   The same helper pairing can be used by StadiumPad and QCPad. Keep it private.
5. Allow Local Network access if iPadOS asks. Pairing is kept in the iOS Keychain;
   later launches reconnect automatically. A changed certificate requires re-pairing.

The helper must remain running. There is one editor lease per pedal, so a second
QCPad tablet must wait until the first disconnects. StadiumPad has its own lease
and is not disconnected just because QCPad connects. Lost/changed connections never
replay an uncertain edit. Use Refresh and inspect the current values after an error.

## Editor

- Separate Stomps, Scenes, Gig View and Tuner buttons; incoming native mode updates.
- Immediate drag preview without text-selection callouts; placement waits for pedal confirmation.
- Single edited-block follow focuses its controls/model; pedal UI-only selection remains unresolved.
- Four rows of eight signal cells, categories/models, lower parameter controls,
  model highlighting, scenes A–H, preset directory and Gig View.
- Numeric model controls, bypass, model insertion/replacement/removal, movement,
  footswitch assignment, grid I/O routing and existing capture selection.
- Current-slot Save requires explicit overwrite; Save As requires an empty slot.
  Fresh device context, native backup and readback guards run in the helper.
- Tap/tuner control uses the helper's identity-checked Mac USB MIDI endpoint and
  the pedal's current USB MIDI channel. A live tuner needle is not implemented.

The protocol engine builds on Stokes' MIT-licensed pyquadcortex. CorOS **4.1.1** is
locally tested for scoped spare edits using the upstream 4.1 **EXPERIMENTAL**
profile; other firmware remains blocked. Source implementation is not proof every
edit or desktop feature has passed physical hardware testing. See [TESTING.md](TESTING.md).

Not implemented: cloud/account/firmware/plugin licensing, capture creation or file
transfer, complete global I/O/Global EQ/phantom-power, splitter/mixer/expression
editors, Undo/Redo, string cab/mic selectors or pedal-selected-block following.
Raspberry Pi helper/AP and its QC performance MIDI still need hardware qualification.
This is an independent community tool, not an official Neural DSP product.

## Build

Use external storage for builds and caches. Requires Xcode/iOS SDK and Apple
Development signing. DriverKit and Python are **not** needed by the iPad target.

```sh
npm ci
npm test
CORTEXPAD_TEAM_ID=YOUR_TEAM python3 scripts/prepare_project.py
xcrun swift -module-cache-path work/module-cache scripts/Icon.swift build/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png
xcodebuild -project CortexPad.xcodeproj -scheme CortexPad -configuration Debug \
  -destination 'generic/platform=iOS' -derivedDataPath build/BridgeOnly \
  -allowProvisioningUpdates build
python3 scripts/validate_bridge_bundle.py build/BridgeOnly/Build/Products/Debug-iphoneos/CortexPad.app
```

The historical executable, bundle ID, Xcode target and Keychain service remain
`CortexPad` for in-place update compatibility; visible branding is QCPad.
Legacy protocol/driver sources are retained for history but excluded from the app.
See [AI_HANDOFF.md](AI_HANDOFF.md), [ACKNOWLEDGEMENTS.md](ACKNOWLEDGEMENTS.md) and
[paused direct-USB history](docs/LEGACY_DIRECT_USB.md). No new TestFlight submission
is implied by this development build.
