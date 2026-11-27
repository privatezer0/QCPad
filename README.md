## QCPad0.6.0(22) — local performance and library increment, 2026-11-27

Adds **Bypass follows scenes beside the block power button**. This controls block
on/off participation independently of individual parameter Scene assignments.
Disabling retains the current on/off state in all eight Scenes. The qualified
native update includes the COMPLETE keyed Model and ColBypass together; the flag
alone was ignored by the pedal. EXP-bypass/Scene conflicts are rejected.

Performance & Tools (header gear or Block tools) adds deep block clipboard into
EMPTY cells, footswitch names/latching/momentary/removal, expression bypass
pedal/mode/delay/invert/latch, and preset tempo/metronome controls/accent buttons.
Clipboard preserves complete model parameters, Scene values, expression ranges
and all bypass slots. Captures are explicitly excluded from Paste pending native
first-save preservation qualification. Virtual momentary stomps restore original
bypass on release with original preset/model context. Clipboard is connection-local.

Directory → Library tools adds targeted native setlist browse/search, new user
setlist, live Save As, stored preset move into an empty slot and stored preset
delete with confirmation. Factory content/current loaded preset are protected.
Empty-setlist deletion remains DISABLED: the native operation did not confirm;
it was not retried. A test-only empty setlist may remain. No owner content was
put there. Targeted256-slot File READ took32ms and subsequent grid read43ms in
the native probe, avoiding a whole-file-tree flood. This is measured local USB,
not a promised end-to-end Bluetooth latency.

Expression calibration exposes actual EXP1/2 presence/position, explicit Start
and Save. Save requires this session's calibration token and observed heel/toe
travel. No physical expression pedal was attached; only absence behavior and
simulated owned/full-sweep checks are qualified, NOT actual calibration travel.
Preset metronome settings do not change global tempo mode: choose Preset mode on
the pedal. Global tempo/MIDI, Looper transport, broader file/bulk/favorites/IR
workflows and pure pedal UI block-selection following remain separate backlog.

QCPad0.5.2 adds physical input/output/headphone and USB settings with a dedicated
I/O popup. Source-defined units, complete native readback and restoration checks
cover these controls; see TESTING.md for exact coverage and remaining limitations.

QCPad0.5.1 adds row gate/output/split/mixer editors and Global EQ. Its five-band
EQ includes graph editing, exact values and output assignment. Native writes are
checked against readback and original test settings are restored; see TESTING.md
for qualification and limits. Row Mute/Solo remain read-only. This remains a growing
subset of Cortex Control; cloud/account services are outside this project's scope.

# QCPad

Independent iPad editor for Neural DSP Quad Cortex, inspired by Cortex Control.
**QCPad 0.6.0 (22)** offers a saved choice of **PedalBridge** or **Direct USB**.

## Desktop feature coverage

QCPad currently implements a subset of Cortex Control. The [feature parity audit](docs/FEATURE_PARITY.md) compares the 0.4.3 source with Neural DSP's current manual and release notes, distinguishes partial UI from missing or unqualified functions, and records the implementation backlog. Existing protocol-library methods are not counted as finished app features.

## Connect

For PedalBridge, connect Quad Cortex by USB to the Mac or Raspberry Pi running
[PedalBridge](https://github.com/privatezer0/PedalBridge), and close Cortex Control.
In QCPad Preferences → Connection, choose PedalBridge and select the nearby helper.
Allow Bluetooth access once. There is no pairing code, login or link to paste.
The app remembers its own helper independently of StadiumPad and reconnects without
opening Preferences. Tablet Wi-Fi can remain on the home network or be unavailable.

Preferences → PedalBridge shows both connected pedals and their USB/network status.
It can restart the helper service without rebooting the host. Raspberry Pi helpers
also expose Wi-Fi network selection and the optional troubleshooting web interface;
Mac networking stays in macOS Settings. Passwords are not logged or stored in this repo.

Direct USB embeds the retained on-device Python/HID engine and narrowly matched
USBDriverKit extension. It requires an **M-series iPad**, a direct QC USB data cable,
and driver enablement under Settings → Apps → QCPad → Drivers. Regular iPads use
PedalBridge for full editing. This route is **experimental, not yet hardware-qualified**;
build/signing checks and a visible driver switch do not prove successful USB editing.
See [Apple's USBDriverKit support](https://developer.apple.com/documentation/usbdriverkit).

Choose either route explicitly for testing; switching stops the previous editor.
There is one helper editor lease per pedal. StadiumPad has its own lease. A changed
connection clears pending writes; uncertain edits are never resent. Use Refresh and
inspect the current values after an error. Legacy saved TLS links remain readable
for migration, but the normal connection UI uses Bluetooth helper selection.

## Response while editing

The tablet previews your requested change immediately, then confirms it in the
background. Scenes, stomps, modes, knobs, models and block moves stay responsive
while the pedal catches up. A failed edit restores the last confirmed display and
cancels dependent queued edits. Nothing uncertain is automatically resent. Known
presets can show a cached preview while loading; new preset/model controls become
editable after real data arrives. The footer shows when changes are still syncing.

## Editing tools

Undo/redo tracks confirmed QCPad edits in the current helper/preset and verifies the
native result. It stops at that boundary; saved/changed presets, reconnects and
external changes clear it. Scene names/colors, model replacement/removal and multi-message operations do not
expose native Undo until their complete behavior is qualified. Use the arrows or Command/Ctrl-Z and Shift-Z.

Parameters use proper switches/choices; tap a numeric value for exact entry. Each
parameter has Scene and EXP assignment tools, including reversible expression
ranges. The Scene configuration button edits names/colors and copies/swaps scenes.
Model search spans categories; Save As selects the nearest available slot.

This release starts the local parity backlog. Routing/Global EQ and other omissions
remain documented in the audit; cloud services are excluded from this project scope.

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
Development signing. The dual target embeds Python and the scoped USBDriverKit extension. Development profiles must grant the two host driver entitlements and the driver’s vendor-scoped USB entitlement.

```sh
npm ci
npm test
python3 scripts/prepare_native_python.py
CORTEXPAD_TEAM_ID=YOUR_TEAM python3 scripts/prepare_driver_project.py
xcodebuild -project CortexUSBDriver.xcodeproj -scheme CortexUSBDriver -configuration Debug -derivedDataPath build/Driver -allowProvisioningUpdates build
CORTEXPAD_TEAM_ID=YOUR_TEAM python3 scripts/prepare_project.py
xcrun swift -module-cache-path work/module-cache scripts/Icon.swift build/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png
xcodebuild -project CortexPad.xcodeproj -scheme CortexPad -configuration Debug \
  -destination 'generic/platform=iOS' -derivedDataPath build/BridgeOnly \
  -allowProvisioningUpdates build
python3 scripts/validate_native_bundle.py build/BridgeOnly/Build/Products/Debug-iphoneos/CortexPad.app
```

The historical executable, bundle ID, Xcode target and Keychain service remain
`CortexPad` for in-place update compatibility; visible branding is QCPad.
The native engine is started only when Direct USB is selected.
See [AI_HANDOFF.md](AI_HANDOFF.md), [ACKNOWLEDGEMENTS.md](ACKNOWLEDGEMENTS.md) and
[direct-USB history](docs/LEGACY_DIRECT_USB.md). No new TestFlight submission
is implied by this development build.

The historical `validate_bridge_bundle.py` intentionally rejects drivers/Python and applies only to archived 0.3.x bridge-only builds. Use the native/dual validator for 0.4.x. The opt-in `scripts/prepare_ui_tests.py` adds physical-iPad qualification tests. Connection tests are read-only. The separate full-row drag test is skipped unless `QCPAD_SPARE_WRITE_TESTS=1` and refuses to edit unless the newly verified “QCPad Full Row Test” spare is selected; running it still requires explicit owner authorization.

Within a row, occupied block drops use a native two-element exchange, even with all eight positions filled. Effects, parameters, scene values and stomp assignments follow their blocks; no empty slot or effect recreation is needed. Cross-row exchanges retain the separately verified temporary-cell method; exchanging between two different full rows still requires an empty slot. Unconfirmed edits show **Refresh required**; no uncertain write is replayed.
