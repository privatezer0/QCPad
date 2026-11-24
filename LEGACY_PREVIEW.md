# Superseded 0.1 preview

This document records the earlier Mac-bridge preview. The owner rejected that architecture; follow README.md for the current direct-USB project. This is historical, not the current iPad workflow.

# CortexPad

An independent iPad controller inspired by the Quad Cortex desktop editor. Early development preview, version 0.1.0. Private repository; not an official Neural DSP product.

## Important connection limit

**Full editor access currently requires a Mac USB bridge.** Quad Cortex exposes its editor over USB HID. Ordinary iPad CoreMIDI cannot access that protocol. The direct iPad USB mode sends documented MIDI performance commands, not full model editing or preset readback. Apple’s iPad DriverKit route requires an M-series iPad, Apple-approved driver entitlements and user enablement. No such driver or entitlement is supplied here. This does not yet meet a computer-free, full USB editor goal.

References: [Apple DriverKit on iPad](https://developer.apple.com/documentation/driverkit/creating-drivers-for-ipados), [Quad Cortex manual](https://neuraldsp.com/manual/quad-cortex).

## Implemented

- Landscape iPad grid with four rows of eight cells, desktop-style category/model browser, selected-model highlight, A–H scenes and lower parameter panel.
- Live device model catalog and model parameters; current-preset/scene/parameter polling. No factory DSP or capture audio is bundled.
- Model replacement, add/remove, long-press drag/move, bypass and footswitch assignment through the bridge.
- Scrollable/searchable preset directory. Recall asks before discarding unsaved edits. Explicit save to the current slot or Save As to an empty slot. Occupied non-current slots are protected.
- Existing Neural Capture library browsing and placement through the bridge.
- Grid input/output routing, tempo, performance view and documented MIDI tuner/tap commands. Tuner pitch/needle data is unavailable and is not fabricated.
- Direct USB MIDI: setlist/bank/program recall, scenes, A–H footswitch presses, tap and tuner on/off. The UI does not invent preset names, current scene or parameter acknowledgements in this mode.
- TLS certificate pinning, per-install bridge token, iPad Keychain pairing, single serialized HID session, automatic USB reconnect and private live-preset backups before connection edits.

## Run

1. Connect Quad Cortex to the Mac by a USB data cable. Quit Cortex Control: it owns the same HID interface exclusively.
2. Open CortexPad Bridge. Keep the Mac and iPad on the same trusted LAN. The bridge reports the current preset when connected.
3. In the bridge, copy iPad pairing details. In CortexPad, tap the device/connection heading, choose **Mac USB bridge**, paste and pair. The app pins the bridge certificate; no system certificate installation or browser security bypass is needed.
4. Work on a spare preset first. Long-press an occupied block, then drag it onto a grid cell to move it. Select an empty cell and choose a model to add one.
5. To use direct USB MIDI, connect the pedal to iPad, enable MIDI over USB on Quad Cortex, choose its detected MIDI port and the pedal’s MIDI channel. Use Directory for setlist/bank/slot recall and Gig View for scenes/stomps. Full grid controls are unavailable in this mode.

The iPad host targets iPadOS 18+, regular iPad and iPad Pro, landscape only. The initial Mac companion package targets this Apple-silicon Mac; it is development signed, not notarized. This is not a TestFlight or App Store release.

## Missing / unqualified

No full standalone iPad USB HID transport. No cloud/account integration, firmware updates, plugin licensing, capture creation, IR/capture file import/export, complete global I/O/phantom-power/Global EQ, splitter/mixer or expression-controller editors, Undo/Redo, or full desktop parity. Model parameters without a verified numeric mapping are omitted rather than guessed; string cab/mic/IR selection controls are not yet implemented. Selecting a block on the physical pedal does not currently change iPad selection (actual model/value changes in the displayed grid are refreshed). MIDI-only commands cannot confirm physical pedal state. Direct iPad USB performance still needs a physical cable test; the connected pedal remained on the Mac during this session.

CorOS 4.1.1 is used with the upstream 4.1 profile under **EXPERIMENTAL** support. Local checks do not promote upstream support status. Runtime editor access is restricted to QC firmware 4.1.1, the only firmware locally exercised. See [TESTING.md](TESTING.md).

## Develop

Keep caches/builds on the external SSD. Python 3.13, Xcode, Node and an existing Apple signing identity are required.

```sh
python3 -m venv work/venv
work/venv/bin/pip install -r requirements-build.txt
npm ci
work/venv/bin/python -m unittest discover -s tests -p '*_test.py'
npm test
CORTEXPAD_TEAM_ID=YOUR_TEAM python3 scripts/prepare_project.py
xcrun swift -module-cache-path work/module-cache scripts/Icon.swift build/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png
xcodebuild -project CortexPad.xcodeproj -scheme CortexPad -destination 'generic/platform=iOS' -derivedDataPath build/DerivedData -allowProvisioningUpdates build
scripts/package_bridge.sh
APPLE_SIGNING_IDENTITY='Your existing Apple Development identity' work/venv/bin/python scripts/sign_bridge.py
```

UI tests use installed Chrome (override `CORTEXPAD_CHROME`). Source tests never touch a pedal. Running the bridge requires connected hardware; it writes a private backup of the current live preset first. Runtime data is in `~/Library/Application Support/CortexPadBridge/`, excluded from Git. Do not share connection.json, bridge.key, backups or pairing details. Regenerate the pairing token/certificate together only with all clients explicitly re-paired.

See [AI_HANDOFF.md](AI_HANDOFF.md), [ACKNOWLEDGEMENTS.md](ACKNOWLEDGEMENTS.md) and [AGENTS.md](AGENTS.md).
