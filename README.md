# QCPad

Independent tablet editor for Quad Cortex, formerly named CortexPad. Source repository: [privatezer0/QCPad](https://github.com/privatezer0/QCPad).

## Current owner direction — 2026-11-24

The owner paused direct iPad DriverKit development and chose **PedalBridge**: Quad Cortex will connect by USB to a Mac or Raspberry Pi, and the tablet will communicate with that helper over the network. The planned Pi can provide its own wireless access point. **The Quad Cortex PedalBridge adapter has not yet been implemented or qualified.** PedalBridge currently supports Stadium; that does not establish Quad Cortex support.

The existing editor UI and protocol experiments are retained. The owner confirmed that the app-specific Settings page shows Drivers and that the legacy driver is enabled. Full direct iPad USB editing was never qualified. Do not resume that route without a new owner request.

This naming update changes visible app labels and the repository name only. Existing technical identifiers, saved pairing/storage keys and Xcode target names remain compatible. The local checkout may still be named CortexPad.

The following implementation/build notes describe the **paused direct-USB experiment**, not the intended PedalBridge product or a finished release.

---

Development version **0.2.0 (6)**. Independent Quad Cortex editor inspired by Cortex Control. Connect the pedal directly to an **M-series iPad**; no Mac process or network bridge is used by the current iPad app.

## Current status

The native USB driver and iPad app compile and are Apple Development signed. The driver profile includes the owner's M1 iPad Pro. Build11 (driver9) is installed on the Pro with the canonical bundle-identifier filename in SystemExtensions, Xcode's standard embedding phase, both host entitlements, and an actual app Settings toggle. Its local protocol engine starts, and the public registration query returns zero extensions; the owner subsequently confirmed the app-specific Drivers entry is present and enabled. After an iPad restart, targeted registry and online MIDI checks confirm Quad Cortex is physically connected, but no editor driver service is available. Direct iPad USB editing remains blocked and unqualified; installation is not proof of driver registration. The app disables its idle timer while foreground so the screen stays awake during setup and testing.

**Actual direct-USB communication and editing remain unqualified and this route is paused.** A compiled driver and a running local engine do not prove that USB reports or preset edits have reached the pedal. The earlier0.1 Mac-bridge tests are historical and are not direct-iPad acceptance evidence.

## Connect

1. On the iPad, enable **CortexPad USB Editor** in Settings → General → Drivers. This driver is bundled with the app; no system security bypass is used.
2. Connect Quad Cortex directly to the iPad with a USB data cable. A suitable USB-C hub is fine. The Mac is not part of this connection.
3. Open CortexPad. The driver only matches Quad Cortex VID0x152A/PID0x880A, HID interface5; audio and MIDI interfaces are not claimed.
4. The editor connects automatically. Use Connection settings → Direct USB editor if switching back from the separate MIDI-only mode. Confirm that the real preset name/grid appear before editing.
5. Start with a spare preset. Save As freshly checks that the chosen destination is empty. Existing non-current preset slots cannot be overwritten from Save As.

The full driver route requires an M-series iPad. A regular A-series iPad can use the separate documented USB MIDI performance mode, which cannot read or edit the full preset grid. No full editor compatibility is claimed for that hardware.

Apple makes DriverKit entitlements available for **development**; distribution approval is a separate process. The current development profile has the required USB entitlement. No distribution entitlement request, App Store or TestFlight submission has been made. References: [Apple DriverKit development](https://developer.apple.com/videos/play/wwdc2022/110373/), [development profiles](https://developer.apple.com/help/account/provisioning-profiles/create-a-driverkit-development-provisioning-profile), [iPad driver support](https://developer.apple.com/documentation/driverkit/creating-drivers-for-ipados).

## Editing implementation

- Desktop-style four-row/eight-column grid, category/model browser, selected-model highlighting, lower parameter controls and scenesA–H.
- Device catalog, numeric model controls, model replacement/add/remove, long-press movement, bypass and footswitch assignments.
- Scrollable/searchable preset directory, recall, explicit current-slot save and protected empty-slot Save As.
- Existing Neural Capture browsing/placement, grid routing, tempo and performance view.
- A local private backup of the live preset is taken before the editor begins hardware edits.
- Tuner on/off and tap use the pedal's documented USB MIDI commands. A live tuner pitch/needle feed is not implemented.

The model and protocol operations reuse Stokes' MIT pyquadcortex engine **on the iPad**. The UI calls local native code; it does not call the legacy HTTP service. CorOS4.1.1 uses the upstream4.1 EXPERIMENTAL profile. Runtime editor access is restricted to4.1.1 pending other firmware qualification.

Desktop parity remains incomplete: no cloud/account/firmware/plugin licensing, capture creation/file transfer, complete global I/O/GlobalEQ/phantom-power, splitter/mixer/expression editors, Undo/Redo, string cab/mic selectors or pedal-selected-block following. MIDI-only has no editor readback. Unsupported operations are not simulated.

## Build

Use the external SSD for source, caches and build output. Requires Xcode with DriverKit/iPad SDKs, Python3.13 and an existing Apple development account/certificate.

```sh
python3 -m venv work/venv
work/venv/bin/pip install -r requirements-build.txt
npm ci
work/venv/bin/python scripts/prepare_native_python.py
CORTEXPAD_TEAM_ID=YOUR_TEAM python3 scripts/prepare_driver_project.py
CORTEXPAD_TEAM_ID=YOUR_TEAM python3 scripts/prepare_project.py
xcrun swift -module-cache-path work/module-cache scripts/Icon.swift build/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png
xcodebuild -project CortexUSBDriver.xcodeproj -scheme CortexUSBDriver -configuration Debug -derivedDataPath build/Driver -allowProvisioningUpdates -allowProvisioningDeviceRegistration build
xcodebuild -project CortexPad.xcodeproj -scheme CortexPad -configuration Debug -destination 'generic/platform=iOS' -derivedDataPath build/Native -allowProvisioningUpdates build
work/venv/bin/python -m unittest discover -s tests -p '*_test.py'
npm test
```

The preparation script downloads the fixed BeeWare Python3.13 iOS support build3.13-b18 and verifies SHA256 before extraction. The runtime, packages, signing profiles and binaries stay ignored under work/build; no installer or secret belongs in Git. App Store distribution will need the relevant Apple distribution capabilities, not just these development profiles.

See [AI_HANDOFF.md](AI_HANDOFF.md), [TESTING.md](TESTING.md), [ACKNOWLEDGEMENTS.md](ACKNOWLEDGEMENTS.md). [The earlier bridge preview](LEGACY_PREVIEW.md) is retained only as historical documentation.
