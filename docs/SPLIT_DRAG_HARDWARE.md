# Split dragging: live qualification and reconnect fix

November 27, 2026; QCPad 0.12.1, Apple build 36 / Android code 2.

## Live pedal test and restoration

The installed Mac editor used Bluetooth to a Pi PedalBridge and USB from the Pi
to Quad Cortex, CorOS 4.1.1. A clean original tone was backed up privately as a
complete native preset before copying it into a freshly verified empty spare.
All 15 effects and their scene, expression, bypass and stomp settings were retained.

Four actual grid-wire drags moved the merge point 2→5, split 2→4, split 4→2,
and merge 5→2 (zero-based native indices). Each immediate wire preview completed
with native acknowledgement before the next gesture. The helper's four independent
before-edit backups matched the expected routing sequence. Full native fingerprints,
with only that row's split-control points excluded during movement, matched the
baseline; the final spare matched the complete baseline including routing.

The original preset and scene were recalled, its complete native fingerprint and
clean state verified, and only the newly created test spare was removed. The full
stored-slot listing matched its starting value afterward. Global EQ, physical I/O
control signatures and MIDI settings matched their saved starting values. Private
backups and a restoration receipt were also verified off the Pi. No Looper controls,
owner file assets, studio audio levels or OS audio routing were changed.

## Remembered helper reconnect

Mac quit/relaunch testing exposed a saved-helper failure: a cached CoreBluetooth
peripheral could remain connected without producing a new advertisement, while
resolution accepted only freshly advertised helpers. QCPad now first resolves the
remembered peripheral and verifies the helper's existing identity fingerprint.
An already connected peripheral proceeds directly to service discovery instead
of issuing another connect request. Fresh discovery remains the fallback when the
identifier changes; identity checking, serialized writes and no-replay are retained.

Two clean Mac relaunches after the fix automatically loaded the live original
preset without choosing the helper again. This is actual Mac Bluetooth/helper
qualification; it does not qualify a QC USB cable attached directly to the Mac.
The Apple hosts were rebuilt as build 36; Android native code is unchanged.

## Remaining platform limits

- The iPad physical XCTest runner twice timed out while enabling automation,
  before any gesture or pedal write. No physical iPad finger-drag pass is claimed.
  The updated iPad app installed and launched normally; with the Mac test app closed,
  the Pi reported an active QC editor client. Foreground screen-awake behavior remains.
- Browser touch-input simulation passes at 853×533, 1024×768 and 1366×1024:
  preview, one release write, valid bounds, cancellation, stale-scene refusal,
  failed-confirmation rollback, keyboard access and effect-data preservation.
  The complete shared browser regression suite passes.
- No physical Android tablet was connected. The signed code-2 APK runs in the
  emulator; its bundled Python loads, reports absent USB and stops cleanly.
  Android USB/radio/pedal editing remain unqualified.
- No QC USB device was attached directly to the Mac. Its private direct worker
  reports disconnected and stops cleanly; physical direct USB remains pending.

No helper restart or new low-level routing command was needed. Experimental
2-Track and pedal-only IR/Capture audio-download limitations are unchanged.

## Build 36 delivery

Signed Apple hosts were installed locally. Both latest-installer mirrors were
verified by complete SHA256 readback; Android code2 and unrelated installers were
preserved. iPad development signing material stays in private delivery storage.

| Installer | SHA256 |
| --- | --- |
| QCPad-iPad-0.12.1-build36-development.ipa | `b20eb4351e39e2e414ef04b22fbaacacbb12d04ae80d93eb19510e1bc10f1b08` |
| QCPad-Mac-0.12.1-build36-arm64.zip | `5b3d8d8f3ba679058eebb11c10192921cbe4230acaca9b077429c5335fccf481` |

Public Mac build36: https://github.com/privatezer0/QCPad/releases/tag/v0.12.1-build36 .
Its anonymous download was independently SHA256 verified. Android remains at
https://github.com/privatezer0/QCPad/releases/tag/v0.12.1 .

Apple build36 uploaded successfully; App Store Connect shows Processing.
Build35 remains Waiting for Review until the replacement is ready.

## Later acceptance and Apple status

Build36 has now been submitted and is Waiting for Review;35 is Ready to Submit.
[Further iPad reconnect and actual Android WebView checks](PLATFORM_ACCEPTANCE36.md)
passed with their stated physical touch/USB/radio limits. The earlier Processing
status above is historical. No production binary changed in that acceptance pass.
