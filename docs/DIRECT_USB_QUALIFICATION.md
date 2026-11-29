## Current build48 follow-up — November29,2026

The owner reports that real direct-USB controls update the pedal, but the panel
can close intermittently. Live tracing found intermediate native snapshots without
USB identity. Build48 synchronizes direct state reads with refresh; the concurrent
regression,170 Python checks and complete browser suite pass. Physical stability
and the new visible split/merge drag handles remain under owner-assisted testing.
See the current AI_HANDOFF.md/TESTING.md entry before relying on older results.

For guarded DEBUG recovery, use BOTH `--recover-direct-controls` and
`--verify-direct-controls`. The second flag is required by the native qualification
gate; recovery is checked before beginning a new session. No flag may bypass the
native identity, empty-spare or fingerprint guards. A private qualification status
report distinguishes an explicit gate rejection from a completed restoration.
Never retry an uncertain write. Private reports must be fresh and session-matched.

## Current direct USB result — November28,2026

The current full owner build43/driver10 has passed actual M-series iPad USB
knob and slider touches with native readback, plus35 further native-engine
checks on a newly verified empty spare: read-only library/runtime surfaces,
portable preset checksum/decode/dependency note, bypass undo/redo, parameter
Scene/EXP assignment, scene labels/colors/navigation, clipboard read, occupied
same-row swap, structural undo/redo and remove/undo. Original tone, location,
scene, dirty state and all existing saved presets confirmed restored.
160Python regressions and the complete browser regression suite also pass.

This does not qualify physical calibration, recording/overdub runtime, every
model/control, file-provider receipt or unavailable cable arrangements. Current
full TestFlight export is BLOCKED: Apple’s generated driver Store profile lacks
DriverKit and USB VendorID/ProductID entitlements. The archive succeeds; export
fails before upload. Keep the full native owner app installed. Do not silently
replace it with the historical bridge-only Store build. Full43 is not uploaded.
Prior build42 remains Waiting for Review, freshly inspected in App Store Connect.
Private native reports are excluded from source and public releases.

# Direct iPad USB qualification — November 28, 2026

The owner requested testing Quad Cortex connected directly to the iPad before
returning to Mac/Pi PedalBridge or Cortex Control handoff. The currently submitted
TestFlight build 42 is bridge-only. It cannot qualify the experimental direct USB
route. A development build containing the scoped DriverKit extension and local
Python engine was built, signed, installed and launched for this check.

The iPad reports one Quad Cortex USB device and its MIDI endpoint online. The
first actual runtime check found `No module named companion.official_editor`.
Native staging omitted that module and `edit_history.py`. Both are now included.
Staging and bundle validation check the dependency closure, including imports
inside functions, so a missing module fails packaging. A regression removes each
of the previously omitted modules and verifies rejection.

After correction, the runtime starts without that import error, but full USB
editing is **not connected**: the actual driver-service query returns absent.
Extension-list queries alone are known to be incomplete on the tested iPadOS;
the device's Settings driver switch must also be checked. No active editor
connection, native parameter write, spare-preset test, or tone preservation
readback is claimed. No writes were attempted while disconnected. No saved preset,
unsaved tone, library, global control or studio audio setting was changed.

The actual iPad XCTest control test **passes**, using the real WKWebView control
UI with a local synthetic parameter. Rotary drag increases its value; the bar drag
decreases it within range, retains at least a 44pt touch target, and switching
back works. The fixture intercepts every backend request and leaves the saved
Knobs/Sliders preference alone. It proves physical touch interaction, not USB DSP
editing. The initial attempt used the wrong accessibility type for the view toggle
(button instead of switch); the corrected test passes with retained screenshots.
151 Python tests and the browser knob-control regression also pass.

`--verify-direct-usb` in a DEBUG development build performs bounded state reads
and records private driver/connection diagnostics. It does not save the temporary
USB route, recall a preset or change any parameter. If connected, its initial
snapshot is retained privately before further tests. Normal release builds exclude
the qualification hooks. The test app keeps the iPad awake in the foreground.

Cortex Control takeover/OK reconnect remains deferred at the owner's request.
It requires moving the pedal to the Mac for that later test. The iPad cannot
inspect processes on a separate Mac. Current public installers and submitted
TestFlight builds were not replaced with this unqualified development build.

## Driver enablement follow-up

The owner enabled the driver in Settings. A fresh actual read still reports no
editor connection or QCPad driver service. Added a bounded read-only USB subtree
diagnostic: the Quad Cortex HID interface currently has Apple's built-in
AppleUserUSBHostHIDDevice attached, with no QCPad service below it. The matching
QCPad driver process is absent. A bounded private live system-log collection had
no QCPad driver-start entries. This narrows the blocker to driver attachment; it
does not establish why matching failed. A fresh physical unplug/reconnect after
enablement has been requested and is pending. Do not claim the driver is fixed
or parameter writes tested.

The same complete development build remains installed, with the same driver
binary and all existing web/native features retained. Only diagnostic code was
added. Its signing, scoped driver identity, provisioning and bundle placement
validate. A timestamp prevents mistaking an old report for a fresh check. No
preset, parameter, library, studio audio, helper or network writes occurred.
Distribution-only builds must not replace this full owner installation.

## Device-level matching correction

A fresh reconnect with the enabled interface-matched driver still did not connect.
Apple DTS explains that custom HID drivers on iPad must match the USB device,
rather than the interface; interface matching places the driver beside the
built-in HID owner and can make opening fail. See
https://developer.apple.com/forums/thread/789712. The observed HID ownership is
consistent with this cause; hardware qualification of the correction is pending.

The driver now matches only the exact Quad Cortex vendor/product at the device
level, checks those identifiers again at runtime, and opens only interface5 with
HID class3. It enumerates a bounded set of interfaces and releases unselected
references. An already selected USB configuration is retained; only an initially
unconfigured device receives its normal initial configuration, with standard
interface matching enabled. Audio and MIDI interfaces are not opened by the editor.
Startup failures log their stage and close acquired sessions. Driver build10
replaces build9 in the same full development app, with existing features retained.

Driver/app signed builds, full native bundle validation, all151Python tests, and
exact packaged web/native-module comparisons pass. The complete app is installed
and running. A fresh physical attachment with this corrected driver is required
before claiming success. No preset/parameter/save/library/studio-audio writes
have been attempted. Spare-preset knob/bar/readback/restoration checks remain
pending a direct editor connection. No public/TestFlight or validated owner
installer is replaced by this unqualified diagnostic build.

Full43 owner development IPA refreshed from the validated full archive on
November28,2026. SHA256:
`dd7827850319e3a83acd37379371d4b1630fe485e07611817085a53bca86d4fd`.
Complete readback matches in both owner installer mirrors; their inventory and
checksum entries now identify full43/driver10 rather than the historical
bridge-only42. Private rollback copies stay outside the share. This is a development
IPA for the owner's registered device, not an App Store/TestFlight upload or public
installer. The working full app and physical QC-to-iPad cable remain preserved.
