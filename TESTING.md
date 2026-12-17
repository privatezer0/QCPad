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

---

## Direct Android USB attempted — December 13, 2026

Actual QC152a:880a reached the ARM64 phone emulator via USB passthrough. Adding the
missing USB-host declaration only in the disposable guest allowed Android
UsbManager enumeration and normal USB permission. Direct connection still FAILED:
configuration and normal/forced HID-interface claims return false, including with
PedalBridge stopped and guest-reset=false. No protocol handshake/live USB grid was
reached. New opt-in native USB instrumentation records this failure; no mock/bridge
success substituted. See docs/ANDROID_PHONE.md. Emulator stopped; normal
PedalBridge restored visibly QC USB connected/Bluetooth ready, identity hashes
unchanged. No tone edits or release APK change. Physical Android USB remains
unqualified; the earlier negative/no-forwarding result below is historical.

## Android phone edition — December 13, 2026

Android 0.14.0-beta.1 (11) adds the iPhone compact UI below 600 dp, native
portrait/landscape and safe insets while preserving Android tablet layout, USB,
PedalBridge, app/signing/Keystore identity and the full editor. Android-only staged
startup/adapter; shared iOS/web/Python/protocol sources unchanged. Native Android15
phone and tablet emulation, seven phone browser sizes, full existing browser and
iPhone suites, 186 Python tests, APK source/signature closure and existing signed
iPhone62/full iPad66-driver10 bundle validation pass. Real emulator Java pinned-TLS
client read live QC state/catalog via Mac PedalBridge, repeated reads and saved
pairing reconnect; normal release launch displayed the actual live grid. No pedal
commands/writes or helper restart. Cortex Control closed normally to free QC.
USB worker/no-device/stop/preference-relaunch pass; physical Android phone USB and
Bluetooth radio remain unqualified. No claim that emulator simulation establishes
those hardware paths. Signed APK delivered on Alian with Desktop Latest Version
link and complete SHA256 readbacks; build10 retained privately. Details:
docs/ANDROID_PHONE.md; private work/AndroidPhone11.

## iPhone installed and connected — final 1.1 (62), December 3, 2026

Signed final build62 is installed on the iPhone15ProMax and independently reported
as1.1/62 by Installation Proxy. Normal launch succeeded without QA flags. The
preceding61 phone session visibly connected over PedalBridge and displayed live QC
block controls. An observed active Scene-chip/power overlap in actual landscape
was fixed in62, with a new pairwise header-geometry regression at all seven sizes.
The full phone suite passes again, including active Scene participation, actual
finger panning and guarded explicit moves. No agent tone/MIDI/save writes were
used to qualify the phone. Existing native validation and iPad60/driver10 remain.

Final IPA: QCPad-iPhone-1.1-build62-development.ipa,393670bytes,SHA256
509a58084e7718b03feae6acd5167a68cb752d0e9b730d00100e7075ad4c31ea.
Both LatestVersion mirrors fully SHA-read back;61retained privately, retired only
from affected phone delivery entries. Existing iPad packages/installations are
unchanged. No TestFlight upload or public distribution claim. Owner explicitly
keeps any MIDI-only version for a separate later task. USB instability caused
initial deployment failures; a short device watcher caught the working connection.
No Mac/helper/DHCP service was restarted to install the phone app.

## iPhone 1.1 (61): implemented and packaged — December 3, 2026

Owner requested the complete iOS QCPad experience optimized for iPhone, with
PedalBridge for full editing. MIDI-only control is explicitly deferred. Added an
isolated QCPAD_PHONE/bridge host, retaining the original bundle/Keychain identity,
all shared editor modules, Files support and foreground idle policy. Native iPad
USB/driver/runtime and the existing iPad projects/installers are preserved.

Phone UI has Grid/Presets/Live/More thumb navigation, a horizontally pannable
four-path/eight-position chain, focused parameter and model panels, explicit
context-guarded block moves, larger performance pads, portrait/landscape and short
landscape treatment. Phone taps/pans are separate from tablet block dragging.
Closing controls consumes delayed touch clicks so they cannot open Preferences
underneath. Direct USB HID is not offered on iPhone; no unsupported transport is
reported as working. See docs/IPHONE.md.

TESTED: full existing browser suite, seven phone sizes including real touch panning
without edits, explicit move/context and cancellation, repeat selection, parameter
edits, search/scroll, scenes/Live/preferences; 183 Python tests; Bluetooth lifecycle
regressions; signed iPhone Release and complete shared assets; native iPhone
Simulator layout; full iPad Release and actual one-driver10/native runtime bundle
validation. Native simulator used the existing isolated local fixture; it did not
write a real pedal. A generation regression verifies phone builds cannot alter the
full iPad project/resources even with UI-test generation requested.

PACKAGED: QCPad-iPhone-1.1-build61-development.ipa, 393578 bytes, SHA256
3993e9f824585283ea916e0d3f062ebff4710dfcb909b1e300e6674f6bc02bf1.
Both normal Latest Version mirrors fully read back; existing iPad installers are
unchanged. This is a provisioned development installer, not a TestFlight release.
PHYSICAL INSTALLATION: signed 1.1 (61) installed on the paired iPhone 15 Pro Max
through USB Installation Proxy once its intermittent cable connection held.
Independent installed-app metadata confirms version/build and existing identity.
CoreDevice network installation had failed; no device/service reset was used.
Live pedal editing qualification is separate and is not claimed from installation.
No Mac services, DHCP, helper setup, iPad apps or pedal tones were changed for this
phone work. Private build/device receipts stay in work/Phone61, never Git.

## iOS 1.0 submitted; Android 0.13.4-beta.1 packaged

QCPad iOS 1.0 (58) was uploaded and submitted to external TestFlight beta review.
The existing QCPad Public Beta group was selected, automatic notifications were
turned off, and App Store Connect showed Remove from Review afterward. Updated
beta text uses plain language about separately adding Captures/IRs. This TestFlight
build supports PedalBridge; direct iPad USB distribution still awaits Apple's
approval. The owner's full USB-capable iPad Pro build remains installed.

The requested sequence is complete: actual iPad Files → Mac import passed with
native settings/restoration checks; A16 normal-release first connection/relaunch
passed after on-device automation approval; iOS submitted; Android rebuilt.
Android remains beta (version0.13.4-beta.1/code10), not 1.0. Its signature matches
the previous APK. Every packaged shared web file and 20 compiled companion modules
match current source; the packaged icon pixels match the iPad icon. Clean generated
staging prevents stale removed modules from carrying over. No iOS runtime/source
changes were needed for Android. Full native iPad58/driver10 validation still passes.

Android hardware smoke testing is deliberately deferred until tomorrow. No claim
of complete native connection/reconnection parity is made by these package checks.
The new signed APK is in both owner installer folders with complete SHA readbacks;
the previous APK is retained outside those folders. No Android device tests or
hardware writes were performed in this rebuild. 2-Track remains disabled.

## iOS 1.0 (58) uploaded — November29,2026

Owner designated this iOS release1.0; Android remains beta until its separate
hardware smoke checks. The current-source App Store archive passed signature,
landscape, exact shared-web comparison and no-QA-resource validation. Xcode
reported Upload succeeded; Apple processing/review submission is still pending.
This is explicitly the PedalBridge-only TestFlight archive while the independent
USB distribution entitlement is pending. The full native iPad Pro development
installation remains58/driver10 with USB retained. No runtime code changed for
the marketing-version update. The real Files transfer and A16 release setup /
remembered-reconnect checks passed before this upload.

## A16 release setup passed — build58, November29,2026

After the owner approved Apple's UI Automation prompt, the read-only real-release
setup test passed on the physical A16 iPad. The app connected to the Mac helper
and loaded the live pedal preset and four-row grid without manual helper choice.
Normal terminate/relaunch reconnected to the remembered helper with its chooser
closed. No QA launch flags, fixtures or pedal writes were used. Normal Release58
was reopened afterward, with foreground screen-awake policy retained. The A16
uses the bridge-only host because this hardware cannot use iPad USB DriverKit;
the iPad Pro retains its separate full native58/driver10 installation.

The real Files transfer and A16 acceptance steps are complete. TestFlight58 is
next, followed by Android rebuild; Android hardware smoke remains tomorrow.

## A16 install check — current status

Current-source58 bridge-only Release installed successfully on the physical A16
and passed signed-bundle validation. The first-launch/relaunch test compiled,
but XCTest stopped before executing its body because iPadOS timed out enabling
UI Automation. First connection and remembered reconnection are therefore still
unverified on this device. The owner was notified of the required on-device step.
No TestFlight submission or Android rebuild has begun; the requested order is
being retained. The full USB-capable iPad Pro app is still installed separately.

## Actual iPad Files → Mac import — build58, November29,2026

Passed with the real iPad document picker: Save to Files → On My iPad → QCPad.
Both the preset and its plain-language sound note were copied to the Mac. The
exported native payload was byte-for-byte equal to the protected source spare.
Mac QCPad58 opened that actual file through its file chooser and imported it into
another verified empty slot. Independent pedal readback matched every normalized
native setting, including all11 blocks and8 scenes; only the requested name
changed. Original unsaved tone, location, scene, dirty state and saved preset
listing were restored. Both uniquely owned temporary presets were removed and
the complete occupied listing matched its starting state. Existing Looper X
settings were preserved; no recording or clear commands were used.

Mac58 uses isolated build output (`QCPAD_MAC_BUILD_DIR`) and includes the current
shared UI and import safeguards. Native iPad58/driver10 remains unchanged. This
check does not claim compatibility with the official editor's preset format.

## Knob light and block power — iPad build58

The knob's outer light now fills from the fixed lower-left start of its270°
sweep to the marker. The knob body/track stays stationary; marker and fill update
immediately while an edit is pending, then follow confirmed pedal values or a
rejected-edit rollback. Continuous and discrete controls retain their behavior;
slider mode is unchanged. Model-panel power is green when active and dimmed gray
when bypassed, with an accessible pressed state.

182 Python tests and the complete browser suite pass, including new rendered
checks for minimum/midpoint/maximum, fixed track origin, pending/rejected edits,
external parameter updates and on/off power state. Actual full DEBUG58 on the
iPad connected through direct USB; owner confirmed the ring and colors look good.
No QA parameter/preset writes or new spare tests were needed for this visual fix.
Full normal Release58/driver10 is the delivery build, with retained on-device
engine and all existing features. TestFlight upload remains STOPPED by owner.

Remaining iOS acceptance checks: real Files save/reimport, official-editor
handoff through the Mac helper, and first-time setup on the A16 iPad. Existing
route regression evidence is retained; those open checks are not claimed passed.
Apple USB distribution approval remains external;2-Track stays disabled.

## iPad57 — actual three-case preset import check completed

182 Python tests, full browser tests and22 Pi preset tests pass. Actual iPad/Pi
Cancel, Continue-missing and import-after-adding-the-IR checks pass on spares.
The correct Capture was already present; no Capture audio/library files changed.
Native loading quirks for Capture settings/bypass and IR selections are corrected
with typed post-load controls and strict final verification. Names-only warning,
Cancel / Continue, short sound list. Original tone/scene/dirty state, preset listing
and IR library restored; all test items removed. Full normal57/driver10 installed
and both owner installer mirrors verified. See docs/IOS_SMOKE_2026-11-29.md.
Mac sound-check rollout remains deferred; no Android/TestFlight update claimed.

## iPad56 / preset sound check — November29,2026

177 Python tests and targeted tablet import/export UI checks pass. Updated Pi
passes17 preset tests. Actual iPad/Pi read-only missing-sound warning, blocked
Import anyway, cancellation, sound-list export and current-tone preservation pass.
Full normal iPad56/driver10 installed and mirrored with complete readbacks. No
hardware import was sent in this check. Older successful spare import evidence
remains historical; Mac sound-check build/test is owner-deferred, Android parity
pending. See docs/IOS_SMOKE_2026-11-29.md and docs/PRESET_FILES.md.

## Reconnect confirmed; visible button; three-route iOS smoke — build53

Owner confirms normal build52 now shows Searching after OK and reconnects without
another Search tap. The enabled button was visually ambiguous without focus; build53
adds a permanent2px green border and44px minimum height. Unfocused computed-style
check confirms enabled state/green border/height, with retained private screenshot.
Editor-priority and delayed-reconnect browser regressions pass. Full Release/Debug53
validated; driver10 and all existing features retained. Full iOS smoke is in progress,
not complete. docs/IOS_SMOKE_2026-11-29.md separates direct USB, Mac PedalBridge and
Pi PedalBridge. Android waits until all three iOS runs complete.

Owner added later first-run acceptance on an extra Mac and regular iPad A16 and
on the existing Pi after a private backup and reset/reflash. No extra Pi available;
Pi Zero arrives later and exact model remains unconfirmed. Those onboarding and
helper distribution tasks are queued AFTER iOS and Android, not started here.
PedalBridge macOS is a directly distributed signed installer, Pi a direct image;
PedalBridge does not use App Store/TestFlight. Preserve current Pi until that phase.

## Fresh searching window after OK reconnect — build52, November29,2026

Owner's normal-build51 cable check recovered automatically after OK without a
second Search tap, but it displayed Unable to connect for roughly20seconds while
the native session was still attaching. The reconnect button had retained the
settled startup timer from the previous connection. It now starts a fresh bounded
search window before polling again. Native session/lease/command behavior is
unchanged; actual editor ownership still requires explicit OK and interrupted
edits are never replayed. Shared web fix also stages into Android and Mac builds.

Focused real-browser tests cover USB/helper20-second pending without false error,
bounded help, eventual automatic success, no extra Search, exactly one release/
reconnect and zero tone commands. Existing startup and editor-priority tests pass.
Full normal Release52 with driver10 validated; owner install/retest is in progress.
Do not call physical recovery fixed or full iOS smoke complete until verified.

Owner explicitly requires reconnect fix FIRST, then the entire iOS smoke run on
three routes: direct iPad USB, iPad Bluetooth→Mac PedalBridge→QC USB, and iPad
Bluetooth→Pi PedalBridge→QC USB. Android waits until all three runs complete;
PedalBridge development/distribution follows Android. Existing helpers may be used
for testing; do not begin changing helper code/images yet. Preserve saved/unsaved
tones and all existing files on each route; spare-only writes and verified restore.

## Long-press split deletion qualified — build51, November29,2026

Hold either split/merge handle still for450ms to open Delete split. Moving more
than7px cancels the timer while endpoint dragging remains immediate. Menu opening
sends no edit. Delete removes only the branch through the guarded typed split
command; it retains upper/lower-row blocks and their settings. Escape or tapping
outside dismisses safely. Compatibility clicks after outside dismissal are consumed
so a control underneath cannot accidentally open. Keyboard/context-menu access and
stale scene/preset/connection checks are retained.

Three-size real-browser touch checks cover both handles, drag/hold separation,
cancel, menu dismissal, explicit single deletion, stale context, refused edit rollback
and retained lower-row effects. The full browser suite passes. Full signed Debug
and normal Release51 validated with all existing runtime/features and driver10.
Owner physically created and deleted a split on build51 with direct QC-to-iPad USB.
Fresh native history records creation and deletion; branch returned to -1/-1 and
complete normalized native tone matched the spare baseline, including all effect
signatures. Fresh final session ledger/report confirm original tone, location,
scene/dirty state and existing saved presets restored. No active spare remains.

Earlier build50 drag-to-create was confirmed by the owner and private native
pre-edit receipts show same-block3/3 endpoints with unchanged effect signatures.
Normal release51 installation/smoke and connection/reconnection checks are next;
Android parity follows iOS, then PedalBridge distribution. Last24-hour changes and
APK-specific qualification are tracked in docs/ANDROID_IOS_PARITY.md.

Full iOS USB Store export was rechecked today and still fails because Apple has
not granted the required DriverKit/USB transport Store-profile capabilities. No
approval email was found. That gate is separate from PedalBridge's directly signed
macOS installer and downloadable Pi image. Do not start PedalBridge changes before
finishing the tablets. No new TestFlight submission is claimed by this build.

## Graphical split creation — build50, November29,2026

Drag a row's + SPLIT button onto a block to create a split immediately before
that block and a merge immediately after it. A live branch preview and highlighted
drop target follow the finger. Move either existing endpoint directly afterward;
tapping the row button still opens detailed routing controls when needed. No
mandatory before/after dropdown setup. Placement does not move or replace effects.

Touch fixtures at three tablet sizes, including an open parameter panel, verify
live preview without a write, one guarded drop, single-block endpoints, scene
invalidation, cancel/outside drops, busy lower-row refusal, pending/rejected writes
and keyboard access to detailed controls. The capture remains on the source button;
drop hit-testing uses actual cell bounds so the preview cannot intercept a drop.
Native branch context/model-preservation checks and no-replay behavior are retained.
Actual drag-to-create touch confirmation is pending after the build50 install.

Build49 actual direct-iPad checks are now complete for representative BASS rotary
and slider gestures and separate fork/merge movement: owner confirms the pedal
followed and the panel stayed open. Native observations independently include both
control styles with otherSettingsPreservedtrue; history confirms split moved and
returned and merge moved from after6 to after5, with identical complete effect
signatures/settings. Final fresh session ledger and report confirm original tone,
location, dirty state and saved presets all restored. No existing preset overwritten.
This does not claim every device/model/control or full beta readiness.

## Actual build49 direct-iPad controls confirmed — November29,2026

Owner performed real BASS slider and rotary-knob gestures on the current verified
empty spare with QC directly attached to the M-series iPad. Fresh native records
contain changed observations for both sliders and knobs, with every observation's
otherSettingsPreserved flag true. Owner confirms the panel remained open and the
pedal followed both views. This closes the representative physical knob/bar check
that wireless XCTest could not perform; it is owner-assisted hardware evidence,
not browser-fixture or automated-XCTest evidence. No other pedal parameters or
saved owner presets were changed by these gestures. Original live tone is retained
in the active guarded qualification session for final restoration.

Visible splitter-handle qualification is next on the same spare. Current split
and final restoration remain pending. Inspect its private ledger before any app
restart, installation or recall; never treat this control result as beta completion
or permission to bypass preservation checks. Source remains build49/driver10.

## Build49 installed; owner touch check active — November29,2026

After the owner's charge/pause, the prior session ledger and restoration result
were retrieved afresh: all four original tone/location/dirty/existing-preset
preservation flags true, matching the prior named session. Full build49/driver10
validated and installed in place. A fresh native report independently confirms
appBuild49, on-device direct USB connected and networkRequiredfalse; foreground
idle prevention retained. No saved connection preference changed by qualification.

A new verified empty spare was prepared for owner-assisted gestures. The exact
BASS target is the second control on the top-row seventh US DLX Vibrato block;
requested knob10→approximately8, then slider→approximately6, followed by split
handle dragging. Those gestures and final restoration are PENDING and must be
verified from fresh native reports, not inferred from install or prior results.
Keep the active session alive; inspect its private native ledger before restart.
No TestFlight or normal installer promotion is claimed by this diagnostic install.

## Owner panel confirmation and qualification warning — November29,2026

Owner reports build48 panel remained open while adjusting a knob. Its native
private spare/history comparison shows only the VOLUME parameter changed; the
manual qualification was narrowly tracking BASS. The preservation observer
correctly rejected that difference, but its technical warning was confusing and
propagated through a parameter request that had already succeeded on the pedal.
This was not evidence of an unrelated effect being altered. Existing saved owner
presets remain untouched; current active test spare must still be finished through
the guarded cleanup before installing or restarting anything.

Build49 source makes this opt-in DEBUG observer pause, retain the successful edit
acknowledgment, and give plain-language BASS/different-control/Finish USB test
instructions. Native preservation, fingerprint and restoration guards are retained;
no retries, automatic rollback or broader masking were added.170 Python checks
pass, including mismatch refusal with no additional commands. Build/install status
and fresh restoration must be checked independently. This does not qualify every
control or the outstanding actual splitter-handle gestures.

## Panel stability, startup search and visible split handles — November29,2026

Full build48 keeps driver10, the embedded on-device editor and every existing
feature. The owner confirmed that actual direct-iPad knob/slider edits reached
the pedal, but reported intermittent panel dismissal. Opt-in on-device UI tracing
then measured repeated connection-identity changes without a preset change:
NativeBackend.refresh publishes its base snapshot before adding USB identity and
history metadata, while DirectDispatcher previously read without its refresh lock.
State reads now use the same lock, keeping those intermediate snapshots private.
A deterministic concurrent regression covers this race; duplicate touch compatibility
click suppression also covers zero-detail, zero-coordinate and detached-cell cases.

Startup now shows Searching for device during discovery, with practical connection
help after a bounded unsuccessful attempt and an explicit retry. Saved-helper
configuration does not open a premature chooser. Split/merge line endpoints now
have visible fork/merge handles and44px touch targets using the existing guarded
drag operation; creation/settings remain available. DEBUG cleanup shows restoration
progress and prevents repeat finish writes; bounded event tracing is opt-in only.

Local checks:170 Python tests and the complete browser suite passed, including
concurrent state reads, real browser touch split gestures at three tablet sizes,
panel tap compatibility, rotary controls, startup timing and no-write failure paths.
Full signed build48 validated with the retained driver. Actual iPad panel stability
and the new visible-handle gestures still need owner confirmation; no beta-ready
or completed physical control qualification is claimed. Candidate/debug artifacts
are private and do not replace validated release45 in installer mirrors.

The first manual spare was fully restored (all four preservation flags true).
Subsequent owner manual parameter changes on the original unsaved tone were
backed up privately and preserved as the baseline for a new spare. That spare
also restored tone/location/dirty state/existing saved entries with all flags true.
No saved owner preset was overwritten. Current manual recheck may allocate a
fresh spare; inspect its private session ledger before any restart or recovery.

Correction to the earlier hub suggestion: a normal USB-C hub cannot make the iPad
both QC USB host and Mac USB peripheral. QC remains directly connected to iPad;
owner gestures plus wireless readback are the current test method. Apple touch-runner
initialization remains a separate blocker, not a reason to remove working features.

## USB qualification preserves saved connection choice — November 28, 2026

Fixed a DEBUG qualification cleanup bug: it called the user-facing transport
setter, saving USB over the owner's remembered route. Regression, recovery and
knob/bar cleanup now retain an ephemeral USB route for the final read without
writing connection preferences. Production route selection is unchanged.

Validated with a fresh complete optimized build45/driver10 and a second newly
verified empty spare: all35 actual iPad direct USB checks passed, every original
tone/location/scene/dirty/directory restoration flag was true, and the complete
app preference file exactly matched its pre-test backup both during and after
cleanup. The original live-tone fingerprint also matched the preceding run.
No existing owner preset was overwritten. This fixes test isolation, not the
separate Apple UI Automation initialization timeout; actual knob/bar gestures
remain blocked. No repeated failing touch runs or speculative driver changes.

## Current build45 iPad direct USB recheck — November 28, 2026

Actual M-series iPad Pro with Quad Cortex attached directly by USB: the complete
optimized build45/driver10 connected using its on-device editor, with no network
required for pedal editing. Its read-only report captured the live native state
and confirmed foreground idle prevention. A fresh newly verified empty spare then
passed all35 native regression checks, including bypass, scene/expression setup,
scene labels/colors, occupied-cell swap, block deletion, structural undo/redo,
read-only library surfaces and preset export/decode. The new session ledger and
fresh report confirmed complete original tone, location/scene, dirty state and
existing preset directory restored; no owner preset was overwritten.

Actual knob/bar touch qualification is still **blocked**, not passed: Xcode's UI
test runner timed out enabling Apple UI Automation before entering the test body,
including after refreshing the runner installation. The owner reported no prompt
or Developer setting to approve. The iPad-to-Mac testing connection is wireless;
a wired test connection through a hub is the next diagnostic, not a confirmed fix.
Direct QC-to-iPad editing and native regression success do not substitute for the
remaining physical gesture test. No runtime/driver change was justified by this
runner failure. The reconnected Android tablet is detected, with QCPad0.13.3(8)
and StadiumPad1.3.7(17), and stays awake while plugged in; no new Android editing
qualification is claimed. Raw backups and runner diagnostics remain private.

## Additional Mac USB preservation check — November 28, 2026

With both pedals attached to the Mac, QCPad's native Mac USB backend completed
30 consecutive live-preset reads. All complete normalized preset fingerprints
matched; no pedal writes occurred. Reads measured 30–54 ms (33 ms average), which
measures native reads rather than end-to-end UI edit latency. The direct ownership
lease was released afterward so the installed Mac helper could reacquire QC.

Looper X already contained recorded material. Its state, length, undo/redo and
playback flags remained unchanged; recording, Punch and clearing were intentionally
not exercised against that existing buffer. This is a short read-stability check,
not a claim of overnight soak, new iPad direct qualification or full beta readiness.
QCPad45 and its full USB driver remain unchanged.

## iPad Files export → Mac QCPad import — November28,2026

Actual full-build45 iPad UI exported a newly verified source spare through Save
to Files → On My iPad → QCPad, including the dependency text note. A repeated
save also completed. The saved .qcpreset was copied from the iPad container over
USB to the Mac; its SHA-256 and complete native payload equal the captured source.
This is an actual file transfer, not a synthetic picker cancellation or an in-memory
export substituted for the user file. AirDrop/iCloud delivery was not exercised.

The installed Mac45 app then opened that file through its standard Open dialog,
previewed11 blocks/eight scenes and imported through Import & open preset into a
different, independently verified empty slot. Fresh native pedal readback confirmed
the complete normalized preset content (with only the intentional new name), plus
unchanged unrelated saved entries. The original tone, location, scene and dirty
state were restored afterward. Only the two newly allocated test spares remain;
no existing saved preset was overwritten. Raw documents/proofs remain private.

The physical export XCTest now waits for the actual Files picker to dismiss,
scrolls the local container list and handles replacing its own named test exports.
An earlier harness assertion expected a transient toast hidden by the export
modal; independent saved-file checks proved that save completed. One initial
helper connection ended before the picker; later exports/reconnects passed but
that single event is not diagnosed or claimed fixed. Continue the stability/soak
gates. DEBUG --verify can retain20 bounded action/operation/error diagnostics in
the app Documents folder, without request bodies, tokens or preset contents.
Normal full signed Release45 is reinstalled after qualification; all features and
driver10 retained. This run partially qualifies QCL-07/08/09, not other platforms,
helpers, corruption/disconnect cases or standalone official-editor interoperability.

## Current iPad → Mac PedalBridge reconnect — November28,2026

A full-feature build45 physical iPad XCTest selected the explicit known Mac helper
over Bluetooth, loaded the live four-row QC grid, terminated/relaunched the app
and reconnected through its remembered helper without showing the chooser.
Passed in24.5seconds. No pedal parameter, scene, preset or global writes occurred.
The first run reached Connected before WebKit exposed its grid; the test now
waits for grid accessibility rather than incorrectly sampling immediately.
Normal full signed Release45 was reinstalled/launched afterward. This closes a
representative saved-helper reconnect check, not all BLE/cable/soak scenarios.
The test requires an explicit private helper fingerprint in its environment; none
is committed. QCPad's saved helper is now the Mac used for this check.

## Mac direct USB stability — build45, November28,2026

The earlier Mac USB-present/no-preset blocker is resolved. QCPad45 and
PedalBridge0.5.2(22) coordinate exclusive QC USB ownership through a per-user
advisory lock, held only by an active direct QCPad worker. PedalBridge yields QC
without stopping Stadium. Stale files and crashed processes cannot hold ownership.
Native HID enumeration begins on the main thread; the owning worker closes its
session. Errors use generic other-editor guidance and explicit OK reconnect.

Actual Mac qualification: live direct USB,35 native spare checks, real pointer
knob/bar-slider changes with fresh pedal readback and unrelated-setting comparison,
UI undo/redo, standard Save-dialog preset export with checksum validation, and
actual official-editor takeover followed by OK reconnect. The original unsaved
tone, scene, location and existing saved presets were confirmed restored after
both native and UI runs. Physical I/O, Global EQ and persistent General settings
were unchanged; expected storage metadata reflects the new test spare.

169 Python tests, the complete browser regression suite and249 helper tests pass.
Full iPad45/driver10 was staged from current sources, validated and installed;
this is packaging evidence, not a new iPad hardware-route pass. The validator now
rejects stale staged native engine source. Run prepare_native_python.py before
building and validate_native_bundle.py on the actual completed iPad bundle.

Remaining gates: current iPad route tests, cable-removal/no-device scenarios,
long-duration stability, all-model control coverage and the other Not run rows in
docs/BETA_ACCEPTANCE.md. This is representative Mac qualification, not full beta
acceptance. DriverKit distribution approval is still pending; no new TestFlight
upload and no reduction of the owner's full native app.

## Automatic USB priority and beta acceptance checklist

QCPad44 adds Automatic USB-first connection selection on iPad/Mac/Android, with
remembered manual USB/PedalBridge overrides in Setup. Automatic absent-USB uses
saved PedalBridge; only exact QC USB identity counts. Native state/config reads
resolve routes, not command retries; active Apple-host commands block route changes.
Original full runtime/features and driver10 remain bundled. Android build9.

Full iPad44 packaging/signature validator,162 Python tests and complete browser
regression suite pass, including Automatic/manual option coverage and route-state
invalidation. Mac setup Automatic/manual override was inspected against an attached
QC without preset writes. USB presence is true but the live Mac preset did not load;
Mac actual editing remains OPEN. These checks are not full route qualification.
iPad44 installed; Android APK built with original signer, no tablet currently visible
for install. Apple USB distribution approval remains pending; no new TestFlight upload.

The product beta checklist is docs/BETA_ACCEPTANCE.md. Its Not run rows deliberately
remain open for each actual release-candidate/device/route execution.

## DriverKit distribution request — November28,2026

An owner-authorized request for the full QCPad iPad USB driver was submitted to
Apple Developer and a submission confirmation was observed. It describes a free,
MIT-licensed, open source independent editor, supplies exact USB matching and
app/driver identifiers, disclaims manufacturer affiliation/vendor-ID ownership,
and asks if manufacturer authorization is required. Approval is pending; do not
claim Store USB distribution is enabled or that full43 was uploaded. Existing
owner full43/driver10 development app is retained. Private confirmation/contact
records remain outside this public repository.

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

## Direct iPad USB controls qualified — owner development build43

The full iPad app retains the native editor, driver10, USB/MIDI, PedalBridge and
all existing editor/library features. Actual Quad Cortex → M-series iPad USB
editing passed with no network/helper: UIKit rotary and bar-slider gestures on
one amp BASS parameter changed native readback from4.1128 to3.92/2.14, then
4.00/1.00. All other native settings were preserved. The exact original tone,
location, scene, dirty/unsaved state and existing saved presets were restored;
only a newly verified empty test spare was saved. This qualifies representative
continuous controls, not every model or the deferred official-editor handoff.

The opt-in DEBUG qualification captures native backups, scopes to device/preset/
scene/model identity, uses unique short spare names, persists recovery data before
later setup checks, and validates linked scene values when scene following is off.
Normal signed full Release43 is installed and launched on the owner iPad, with
one embedded driver10 and all native/web modules validated. Both owner installer
mirrors were copied and fully SHA-256 compared.
XCTest performs real UIKit gestures; a read-only layout probe supplies current
control bounds when WebKit does not expose a rotary AX slider. Qualification is
blocked in Release.158Python regressions and the actual iPad hardware test pass.
Public TestFlight42 remains a separate bridge-only distribution build; never use
it to replace the owner's full development installation. No TestFlight upload in
this increment. StadiumPad selector placement does not change QCPad's upper-right
Knobs/Sliders switch.

## Direct iPad USB first — November 28, 2026

Owner changed test order: QC stays directly attached to iPad; Mac/PedalBridge and
Cortex Control handoff deferred. Actual iPad local control gestures pass. Found
and fixed omitted `official_editor.py`/`edit_history.py` in the development native
runtime; dependency closure now checked at staging and bundle validation.151Python
tests and browser knob regression pass. Signed native/test builds and actual iPad
install/launch pass. Direct runtime now starts, but USB DSP connection is still
unqualified: QC USB/MIDI visible, driver service absent; awaiting Settings driver
check. No pedal writes/spare edits or studio audio changes. TestFlight42 remains
bridge-only and unchanged; no unqualified development installer replaces releases.
See [direct qualification](docs/DIRECT_USB_QUALIFICATION.md).

## iPad/official-editor follow-up — November28,2026

Added a deterministic connected-QC lifecycle regression: active handle closes before
pause, no reconnect while the official editor is open, fresh read-only connection
after it closes, and no parameter/save replay.150Python tests pass. This is a
synthetic transport test, not physical official-editor takeover qualification.
The current signed StadiumPad UIKit touch-test build compiled successfully, but
actual gestures await a Mac USB data connection; the iPad currently uses Wi-Fi.
The prior Apple automation-mode timeout was not repeated unchanged. Real Cortex
Control handoff also awaits moving QC USB from Pi to Mac. Production apps, pending
TestFlight42/62 submissions, native tone and studio audio settings unchanged.

## Bar sliders and editor handoff — November28,2026

0.13.3 Mac/iPad42, Android8.149Python tests and22browser files pass across
this run (the responsiveness fixture now acknowledges the intentional disconnect
modal). Signed builds/export pass; Mac/Android/iPad installed in place. iPad is
locked, so foreground native gesture/reconnect qualification is not claimed.
No tone/save/global/audio writes. Public Store build remains bridge-only; no new
TestFlight submission at the time of the feature build; now public42 is submitted, Waiting for Review (docs/TESTFLIGHT.md). The matching helper is0.5.1. Mac development signed,
not notarized. Actual connected TCL QCPad panel opened and displayed the thick filled bars without
handles, with the original dirty tone/scene preserved. No model parameter writes.


Model sliders use a18pt filled rectangular bar, without a circular handle; the
44pt touch area and knob/slider preference remain. A disconnected editor shows
a modal explanation and OK — Reconnect. Polling/automatic reconnect stays paused
until acknowledgement; the new session reads fresh state and never replays edits.
Mac USB engine and Mac PedalBridge detect Cortex Control locally and yield the
QC session while it is running. This cannot detect an official editor on another
computer; generic connection failures say another editor *may* be using the pedal.

## Android block panel flashing — 0.13.2 (41), Android7

Fixed duplicate block activation: the pointer-release handler opened the controls,
then a delayed Android compatibility click could hit the newly rendered grid and
toggle them closed. Grid pointer gestures now consume their compatibility clicks
before reflow can retarget them to cells, ports or new controls. A new pointerdown
clears that guard, so a genuine second tap still closes the panel. Keyboard and
accessibility activation remain supported. Empty cells use the same protection.

The new regression reproduced the failure before the fix and passes afterward,
including50/350ms delayed clicks, reflow onto an input port, genuine second taps,
another block, empty cells, keyboard and live polling. No live tone writes.
146Python tests and21browser files pass, retaining drag/split/menu/knob coverage.
Signed Mac/iPad41 and Android7 builds installed without clearing preferences.
Actual TCL via scrcpy/CUA: block controls stayed open after selection and a genuine
second tap closed them. No tone/parameter/save/recall/global writes. Three installers
fully SHA256-readback verified in both owner mirrors. Apple gesture qualification
limits remain; TestFlight39 is unchanged.

## Model knobs and sliders — November 28, 2026

QCPad0.13.1 (Apple40 / Android6): continuous model parameters have directly
draggable rotary controls and a remembered Knobs/Sliders panel toggle. Sliders
have10px tracks,30px thumbs and44px hit areas. Named switches/choices remain
discrete. Exact numeric entry and existing context/coalescing/readback/Undo guards
remain. The panel close X is an original down-chevron before the name; Delete
uses an original trash-can icon and retains confirmation. Scene/EXP tooltips and
nontechnical guide explain parameter scene values vs expression sweep.

146Python and20browser test files pass, including knob drag/no-down-jump, keyboard
limits, saved view, failure rollback, fit at five viewport sizes and current
structural/split/assignment regressions. Mac/iPad40 and Android6 signed and installed.
Android native layouts inspected; physical rotary/tap automation is not qualified
by these source/browser tests. Six affected installers fully SHA256-readback verified in both owner mirrors.
No live tone/save/recall or global/studio audio writes are part of this UI increment. Native direct-route qualification
limits are unchanged. TestFlight39 remains the prior submitted build.

## Full preset history — QCPad0.13.0(39), Android5 / PedalBridge0.5.0

Undo/Redo now use a private before/after journal of the complete live preset,
including structural changes. Model add/delete/replace, full-row rearrangement,
routing/splits, scene metadata/copy/swap, parameters, bypass, expression/scene
assignments, footswitch assignments and preset tempo can return to the last
QCPad Save/Load boundary. The history has no fixed64-entry limit. A new edit after
Undo discards Redo. Library file operations, globals and disabled2-Track Looper
are outside preset history. No cloud integration or recording was added.

Actual spare qualification:94 mixed edits undone to baseline, redone, and undone
again, comparing complete meaningful native preset fingerprints at every step.
New-edit branching and Save/Load boundaries passed. Separate Capture add/delete/
replace tests restored adjusted numeric settings; no Capture files changed.
Actual Android Bluetooth host passed bypass Undo/Redo and a full-row exchange
Undo/Redo/restoration. A delayed clean-state flag initially cleared Redo; fixed
and retested with an explicit delay. Tests are native transport calls, not a
claim of automated physical finger gestures.

State is bound to the exact pedal/preset, retained privately on the editing host,
and checked against live native state before applying. Unknown fields/references
are retained. Restoring replacements first frees affected slots to avoid temporary
DSP/physical-port duplication; Capture references load before their settings.
Every step requires complete readback before moving the history cursor. No
uncertain write is retried. A failed restoration blocks further edits until
explicit Refresh establishes the actual state.2-Track remains disabled even
through history. Missing Capture assets are refused before any destructive write.

Android's launcher icon now uses the exact same tracked original master as iPad
and Mac. There is no second approximation of the brand artwork.
See [history details](docs/EDIT_HISTORY.md). Original11-effect tone/scene/clean state and full stored
listing restored; only QA spare removed.146QCPad/228helper Python tests and all19
browser regression files pass. Matching dirty history survived actual helper
restart. Additional native gate/output/splitter/mixer, scene-following bypass,
expression bypass, stomp label/momentary/unassign and time-signature/beat-accent
Undo/Redo checks passed on a second verified spare. Splitter restoration uses
measured native targets; time signature is applied before restoring all beat accents.
Build38 was withdrawn from review after those final checks found special setter
requirements. Build39 replaces it; see docs/TESTFLIGHT.md for observed Apple status.
Mac/iPad39, Android5, helperMac0.5.0(20) and livePi0.5.0 installed. Final Android
native bypass and full-row exchange Undo/Redo passed; full native baseline restored.
The second original11-effect tone/scene/clean state and stored listing were restored;
only the reserved QA spare was deleted. Both private receipt archives had exact
SHA256 readbacks on Mac. Normal Android QCPad and iPad StadiumPad reconnected on
independent USB-backed Pi leases. Five installers verified in both owner mirrors.
Apple39 processed and was submitted to QCPad Public Beta; observed Waiting for
Review, notifications off. Public releases v0.13.0-build39 and PedalBridgev0.5.0
contain Mac/Android and Mac/Pi installers respectively; no private IPA published.


## Build37: clearer history controls and physical Android Bluetooth checks

QCPad0.12.2 (Apple37 / Android3), November27,2026. Undo and Redo now use readable
labels and distinct arrow icons. The safe edit history no longer discards entries
at64; a100-step regression passes. **All-operation undo back to save/load remains
unfinished**: structural/model/routing operations can still reset safe history.
A candidate native-history implementation was withheld pending safe qualification.

The owner confirmed actual iPad split finger dragging works. This is owner-tested,
not a claimed XCTest gesture pass. Updated37 installed and normally launched on
the iPad with foreground idle prevention. TestFlight37 uploaded, processed and
submitted to QCPad Public Beta; Apple shows Waiting for Review, not approval.
Automatic tester notifications remain off.

Actual TCL Android Bluetooth reads passed helper status, full QC grid/catalog and
five successive state reads. The app now requests Bluetooth enablement through the
normal Android dialog and reports discovery errors. A retained high-priority GATT
link keeps the metadata connection alive alongside editor streams; reply buffering
avoids repeated per-byte allocations. These improve the connection path but do not
establish a measured end-to-end edit latency improvement.

StadiumPad on Android also read the same Pi's USB Stadium while iPad QCPad retained
QC's independent lease. Two tablets/different pedals passed; each pedal still has
one editor owner. Direct Android USB, full physical drag/write acceptance and all
save/load-boundary undo remain pending. All native checks here were read-only;
current unsaved QC tone, all15 effects/settings, and studio audio were preserved.
See [details](docs/ANDROID_HISTORY37.md).

## Build36 beta review and platform acceptance - November27,2026

Build36 is submitted to QCPad Public Beta and shows **Waiting for Review**.35 was
removed from review and is Ready to Submit. Physical iPad automatic reconnect,
lease release and complete native tone/state preservation pass; final app left
open/connected. Actual Android emulator WebView/native-host checks pass at two
tablet sizes, including transport persistence and Python worker startup/stop.
No physical Android tablet is connected and iPad XCTest touch initialization
remains blocked; no physical gesture/USB/BLE pass is inferred. Production binaries
are unchanged. [Results and repeatable test](docs/PLATFORM_ACCEPTANCE36.md).

## Live split qualification and remembered helper reconnect — Apple build 36

Four actual Mac→Bluetooth→Pi→USB→QC split/merge drags passed on a newly allocated
spare, preserving all 15 effects and settings. Original full native content, scene,
clean state, stored slot list and Global EQ/I/O/MIDI controls were verified restored;
only the test spare was removed. Mac relaunch exposed cached-peripheral discovery
failure; the fix verifies the remembered helper first and discovers services on an
already connected peripheral. Two clean relaunches now connect automatically.
Apple build36 installed on Mac/iPad; Android remains code2. Physical iPad touch
automation timed out before gestures; Android emulator/absent-USB checks pass but
physical Android and Mac direct USB remain unqualified. Full browser regression
passes. [Detailed checks and limits](docs/SPLIT_DRAG_HARDWARE.md).

## Split and merge touch dragging — QCPad0.12.1(35)

Grab either routing leg (or its small junction handle) and drag horizontally to
move the split or merge point. The wire follows the finger; releasing snaps to
the nearest valid block gap. Split cannot cross the merge, and merge cannot cross
the split. Separate-output branches retain their separate output. Keyboard left/
right works on the focused junction. Tap SPLIT / MIX for the existing full panel.

Only release sends one existing typed `split` command. The confirmed preset, scene,
connection and original branch must still match the finger-down context before
sending. Cancellation sends nothing. Pending display is separate from native
state and rolls back on a rejected/unconfirmed transaction; no write is replayed.
The helper retains native context, private backup, full model/stomp preservation
and readback checks. No new low-level command or helper update is required.

Three landscape sizes (853x533,1024x768,1366x1024) pass real browser touch-input
simulation: immediate preview, one release write, bounds, scene-change refusal,
cancel, failed-write rollback, keyboard and complete model-data preservation.
The shared browser regression suite passes. These are synthetic/native-host
checks, not a new physical pedal write qualification during owner guitar practice.
Build35 uploaded, finished processing and replaced build34 in external TestFlight
review. App Store Connect shows Waiting for Review; no approval is claimed.
The same build35 is installed and normally launched on the owner’s iPad.

## QCPad0.12.0 — Mac and Android beta hosts, portable presets

Free and open source (MIT). New Apple-silicon Mac and Android10+ 64-bit hosts use
the same editor UI as iPad. Both provide Direct USB and remembered PedalBridge
selection. Direct Android USB is experimental; physical Mac/Android USB and radio
qualification remains pending. Existing iPad direct-USB/2-Track/IR limits remain.

Individual `.qcpreset` exports now include a readable Capture/IR dependency note,
both inside the file and as a sidecar. Import the same file with QCPad on another
platform into an empty slot; assets must already exist on the destination pedal.
No audio is bundled and Cortex Control standalone-file compatibility is not claimed.
PedalBridge0.4.12 supplies the note for bridged exports.

See [Mac/Android installation, builds and qualification](docs/MAC_ANDROID.md).
The bridge-only iPad App Store archive succeeds; **TestFlight upload is blocked**
until a QCPad App Store Connect app record is created in a signed-in account.
No build has been uploaded or approved in this increment.

This session:129 Python tests; full browser regression plus dependency-note UI;
five viewport layouts down to853×533; actual Mac WebKit renders at1024/1366 with
32 cells/no horizontal overflow; signed Mac bundle and private worker stop/start
smoke; signed Android APK installed/launched in emulator, bundled Python/protobuf
loaded, absent-USB state and clean stop verified. Android native endpoint/radio
and actual system provider/Share receipt checks are still pending. No live tone,
preset, mixer, audio setting or Pi service was changed for this platform work.

## QCPad0.11.0(33) — pedal-style grid and routing layout

Split/merge wires now fork before the split position, return after the merge
position and wrap through the full lower parallel row, including equal indices.
Their geometry follows measured cell gaps and port edges after resizing, browser
collapse, parameter opening and Directory return. Rounded legs replace the short
column-to-column U. Native routing values and write semantics are unchanged.

Unused grid ports show **+**. A lower-row unassigned input supplied by a split,
and an unassigned output returned to its parent mixer, show disabled gray plus
buttons. Separate branch outputs remain editable; existing assigned ports keep
their names. Larger two-line route labels and a larger white bank/colored letter/
preset name replace the field-style heading. Tuner, Stomps, Scenes, Tempo/Tap,
Preferences and Gig View are at the top; the duplicate Gig button beside the
scene gear is removed. Preset-name Directory navigation remains available.

Validation: full browser regression suite passed, plus new two-tablet geometry
checks covering full lower-row traversal, gap anchors, edge indices, separate
outputs, reserved/addable plus ports and redraw after layout/view changes.
Three viewport layout tests passed. Synthetic and actual iPad Pro images reviewed.
Signed build33 connected through PedalBridge, with 32 cells, no horizontal overflow
(1366/1366 CSS pixels), idle prevention enabled. No pedal tone/global-setting write
or preset recall was needed; no new transport qualification is claimed.

Final build33 installed again after source cleanup and normally launched. Validated
IPA copied to both owner Latest Version folders with full SHA256 readbacks; only
the superseded QCPad iPad installer retired. PedalBridge unchanged. Current SHA256:
`79b1cccbd3e542f87c99e659848e773fdbad4e5d754bedfbc06cf4457efa8121`.

## QCPad0.10.3(32) — red Amp and Capture borders

Amp and Neural Capture blocks now share the same red category border, including
selection and drag previews. Cab retains the distinct speaker/sound-waves symbol
from0.10.2. This is a palette-only change; no pedal/helper/settings changes.

Signed build32 installed and launched normally on iPad Pro. Reviewed both-size
icon renders show Amp and Capture red, with the separate purple speaker Cab.
Existing three-size layout test and signed bundle validation passed. Current
installer mirrored/full SHA256 readback in both Latest Version folders; only its
superseded iPad version retired, helper/unrelated installers preserved:
`8ecee2562ae2323c2a16e5047721920a5037d8c0e067bb3b3cfcd7903f875bfd`.
No pedal/preset or global-setting write was performed.


## QCPad0.10.2(31) — distinct speaker symbol

Cab blocks now use an original side-profile speaker-and-sound-waves SVG instead
of a cabinet enclosure, distinguishing them from Amp and Capture equipment.
Original two-size icon previews inspected; existing three-size layout test passes.
This is artwork only: no helper/protocol, preset or pedal-control changes.

Signed build31 installed and launched normally on iPad Pro. Bundle validation,
reviewed two-size icon renders and three-size layout checks passed. No pedal write
was performed. Current iPad installer mirrored with full SHA256 readbacks to both
Latest Version folders; only its superseded version retired:
`18d70bda1d87a91a64323e8c43d4d9a78c87a635a8ffa78e66f9f82f0fb3fe34`.


## QCPad0.10.1(30) — recognizable equipment icons

Original SVG drawings now distinguish amp heads, combo-amp Neural Captures,
speaker cabinets and a utility wrench. EQ, Looper, FX Loop, Wah and Synth have
their own symbols instead of falling back to Utility. Grid/drag silhouettes fill
more of the block; category colors and existing controls/gestures are retained.
No Neural DSP artwork was copied. No helper/protocol or pedal-setting changes.

Validation: both tablet-size icon sheets and actual grid previews inspected;
existing three-size layout and sync/touch checks pass. Signed iPad build30 is
installed; final on-device connection/layout and installer delivery recorded below.

Actual iPad Pro build30 read-only layout check passed: connected over PedalBridge,
1366px viewport/body match, screen-awake enabled; normal launch restored afterwards.
Bundled SVG/CSS sources compare exactly to the reviewed source. Signed bundle
validation and archive integrity passed. Installer copied with full SHA256 readbacks
to both Latest Version folders before retiring the superseded iPad installer;
unrelated helper/installers preserved:
`QCPad-iPad-0.10.1-build30-development.ipa` —
`cebfe54b7028377666a263f15c88f1895724fbd6f93a4fba79897c86d906c8c6`.
No pedal parameter, preset, file, audio or global-setting write was needed.


## QCPad0.10.0(29) — local IR WAV import and retained-original export

Local Librarian → IR library now imports mono48kHz WAVs (PCM8/16/24/32 or
float32, up to512KiB). Preview explicitly describes1024-sample trim/padding.
No resampling/normalization; reject unsupported channels/rates, malformed audio,
nonfinite/out-of-range samples, silent processed window and duplicate name/audio.
Checksummed ordered bounded staging, device scope and single-use previews precede
one request-correlated native CREATE. Fresh listing readback protects every prior
IR record and the current live tone. A missing acknowledgement triggers only reads,
never a repeated CREATE. The native processed-audio key permits duplicate protection
before sending; the exact source is retained privately before that one write.

**Export original WAV** writes the byte-identical retained QCPad import to Files
or Share/AirDrop. It is scoped to the helper and physical pedal, key and name, with
SHA256 integrity checks. Existing pedal-only IRs have export disabled: targeted
READs of the successful official test IR returned metadata, no audio payload.
This is not a general pedal WAV extractor. Other sample rates/stereo conversion,
Cortex Cloud and Capture recording are outside this increment. See
[IR file format, limitations and transfer evidence](docs/IR_FILES.md).

Observed official Cortex Control4.1.0 → CorOS4.1.1 synthetic import established the
actual float32 WAV envelope (including JUCE's unusual RIFF size),1024 samples and
native key derivation. Only a private debug copy was instrumented temporarily;
installed official app and its byte-identical settings, OS protections and audio
routing remained unchanged. Proxy/third-party executable/raw traces stay private.

Native QCPad imports and exact original exports passed; duplicate waveform under
another name rejected before overwrite. Regression checks on newly verified empty
spares passed bypass undo/redo, isolated numeric undo, Scene/EXP/copy, bypass follows
Scenes, occupied swaps, actual Lite IR Loader assignment, deep clipboard, matching
version downloaded Capture loads and individual preset export/decode. EQ/I/O/MIDI
controls and stopped Looper runtime were read back unchanged; only storage usage
telemetry differs while test IRs exist. Complete original tone and other saved
preset listings/Capture libraries were restored; exact own spares removed.

Regression boundaries: full IR Loader insertion on the original dense row was
safely refused by the QC; a Lite loader on the other DSP row succeeded. One rapid
mixed-history numeric undo check did not confirm and was stopped without replay;
scoped bypass/MIX undo checks after a fresh own-spare recall passed. This does not
qualify arbitrary native history grouping. Full-row browser automation remains in
the suite; this increment's live swap used occupied positions rather than a newly
filled8-block row.2-Track remains disabled; direct-iPad/Mac USB and physical
expression calibration are not newly qualified by Pi/BLE regression results.

123QCPad and209helper Python tests pass. Existing complete browser regression and
new IR preview/chunk/import/source-export gating/Files/Share checks pass at both
1024×768 and1366×999. Actual iPad and final installer delivery are recorded below.

Final hardware restoration independently passed: all four exact generated test
IRs were deleted once with native confirmation, restoring the original empty
loadable IR library. Original Capture/Downloads records, complete live tone,
EQ/I/O/MIDI controls and stopped Looper state match the private starting snapshots;
only own spare entries were removed. No owner files or studio settings changed.

After the owner unlocked iPad Pro, actual build29 WAV tests passed over BLE→Pi→
QC USB: native source reader, preview/chunks/import/library readback, exact original
export/native checksum+byte comparison, unchanged complete live-tone SHA,1366px
layout, system WAV import/export picker presentation, picker checksum and Share
sheet presentation. Tests exercised native delegate/file code and DOM/API controls;
external provider/AirDrop receipt and physical finger gestures are not claimed.

The first actual-iPad attempt exposed root-owned test archive directories created
by the privileged native probes, so source retention was denied BEFORE CREATE.
Only the generated private IR Sources tree ownership was corrected to the normal
helper service user, preserving0700 directories/0600 files. Retest passed under
the actual service identity. Future probes must use that identity or isolated
archives instead of creating root-owned state in the service's runtime cache.


Delivery0.10.0(29): final signed build installed; actual iPad WAV/Files/Share
checks passed after unlock and test-cache ownership correction. Pi source hashes match all five
updated helper modules and service is active; temporary trace unit inactive.
Mac0.4.11(16) signed, frozen-module/source comparisons and startup smoke passed.
Archives verified and complete SHA256 readbacks passed in both Latest Version
folders before superseded affected installers were retired:
- QCPad-iPad-0.10.0-build29-development.ipa: `788e02a3adb58e4c9952286bc8492efbbf9784d1c913e28768513f26c55b3434`
- PedalBridge-Mac-0.4.11.zip: `9f8041a0f230c1ba54a0fbfe12fab5b5a85b5fde90d4f850bf73744e845ff4a1`
No raw owner records, captured traffic, third-party debug executable or installers
are committed. The installed official editor settings compare byte-identically.


Final post-unlock receipt: actual iPad Pro reports build29 connected, idle timer
prevention enabled,1366px viewport/body without overflow. Normal launch restored
after the automated tests. Independent native cleanup/readback passed afterwards:
all four generated IRs across the tests are removed, original empty IR library,
original Capture/Downloads, complete tone and EQ/I/O/MIDI/stopped Looper preserved.
The signed Mac archive was refreshed only for the completed validation README;
code/build versions are unchanged. Both installer mirrors were fully SHA256-verified.


## QCPad 0.9.1 (28) — grid gestures and complete local Capture list

Tap an occupied block to show controls/model browser; tap it again to close both.
The browser collapses with no selection. Every empty grid position has a visible
square and plus affordance. Empty touches freeze grid replacement until release.
The category control is a back arrow when viewing models, returning to effect
types. Long-press opens Delete/Replace; moving the same held finger dismisses the
menu and starts drag, including after the menu appears. Fresh preset/scene/model/
connection scope prevents a stale menu from editing a different block. The model
name remains a heading; the owner cancelled the proposed title-click selector.

Save now uses a larger original disk SVG. Directory selection returns to Grid
only after the requested preset is confirmed; rejection/cancel leaves Directory.
Capture models are listed directly in the left browser with search and incremental
scroll loading, rather than only a selected name/Browse shortcut. Existing capture
library/folder tools remain accessible. Changing effect type or Capture generation
uses native model placement followed by checked Capture assignment, with fresh
wire context and an explicit partial-failure message if the second step fails.
No automatic save/uncertain retry. Same-generation loads retain controls.

**Missing downloaded Captures fixed.** The local `cloud-2-1` folder identifies
itself as downloads=true, cloud=false: it contains already-downloaded device files.
Read it without account/HTTP/cloud calls and join by native key with the normal
library. The observed2063+24 records contain one shared key:2086 unique captures.
Downloads also has its own library filter/folder. Downloaded-folder write tools
remain disabled; use Cortex Control for organizing that protected source. Local
user-folder copy/move guards compare the complete combined asset metadata.

Native check: a newly verified empty spare slot, private original tone/settings
backup, an existing downloaded Capture loaded/read back. Original local and
Downloaded records, saved preset listing, complete original tone and stopped
Looper state restored; only own spare removed. No globals/audio routing changed.
115QCPad/201helper Python tests pass. Browser checks cover back/toggle/empty cells,
long hold→drag, Delete/Replace, capture generation wire context, scrolling/search,
Directory success/failure, and both tablet sizes. See final device/delivery record.

Actual build28 iPad Pro checks passed over BLE→Pi→QC USB: browser/control toggle,
menu fit and category navigation, back arrow, larger disk and inline Capture list
with24 Downloads. Complete live preset export SHA remained unchanged. These were
on-device DOM/API checks; physical pointer/hold/drag were browser-automated at two
sizes. New native DSP writes were separately confined to the fresh spare above.

**IR import/export remains in progress and unavailable.** The current UI work was
owner steering during the IR task. Temporary official-editor tracing tools are
private research only; no successful IR transfer is claimed.2-Track stays disabled.

Final delivery: signed build28 installed and launched normally on iPad Pro.
Pi capture module SHA matches the helper source and its service is active. Mac
helper0.4.10(15) signed/frozen-source/startup checks passed. Validated installers
mirrored to both Latest Version locations with complete SHA256 readbacks before
retiring affected superseded versions:
- QCPad-iPad-0.9.1-build28-development.ipa — `26c04ccf7e9c36eea86993f59970b0f44b5d9a1799ef3faaa27c58d131a0a98a`
- PedalBridge-Mac-0.4.10.zip — `e3393192877f4a74d2ab2bcae1f5d091273260cc48857f0db1b47340d54836b0`
IR file import/export remains unfinished; these Capture/UI checks do not qualify it.


## QCPad 0.9.0 (27) — existing Capture library tools

**No capture recording or Cortex Cloud integration.** Browse the captures already
on the pedal from Local Librarian → Neural Captures or the selected Capture model
browser. Search names/authors; filter V1/V2, instrument and read-only/user entries.
Results are bounded to 48 rows per page rather than returning thousands over BLE.
User-folder key-only references are joined to the root catalog for names/details,
without rewriting their native reference records. The separate typed capture reader fixes the old preset-only 256-slot reader and
the old string argument passed to `set_capture`.

Browse native Capture folders, create folders inside My Captures, copy existing
capture references to user folders and move references between user folders.
Native numeric folder IDs are validated by their freshly read ancestry: IR and
Capture folders share the same ID namespace, so type 2 alone proves nothing.
Factory folders are never moved or modified. Exact fresh key/name identities,
duplicate destinations and complete metadata sets (excluding folder-local index)
are checked. No capture audio is recorded, uploaded, overwritten or deleted.
Moves change native folder membership, not the audio/model data used by presets.

Load an existing capture into an empty cell or a matching V1/V2 Capture block.
Occupied effects and other Capture versions are protected. Native loading resets
controls, even when a complete model is rewritten with the same file reference.
Load that reference once, then restore numeric/Scene/EXP data and bypass using an
indexed partial model with no hash/reference. Confirm the complete resulting
model and all other models/bypass; an uncertain write is never replayed.

**IR import/export remains unavailable.** The library on this unit is empty.
Four bounded synthetic import probes (WAV shapes, the desktop's apparent raw
float stage and a root-library target) did not create a confirmed IR. No existing IR/capture file was
replaced or removed. Inspection of the installed Cortex Control 4.1.0 and upstream
protocol notes is research, not successful transfer qualification. Do not enable
an Import/Export button or call a metadata manifest an exported IR. Native IR
browsing/assignment remains as before, with assignment hardware qualification
still pending actual loadable IR content. 2-Track remains disabled.

Native CorOS 4.1.1/Pi checks: new empty preset only; V1 and V2 add/change, non-default
controls and complete Scene bypass preserved; new user folder and native reference
copy/move/return confirmed. Original My Captures metadata and all 2,063 root records
are protected; the full original tone and stopped 7,328-frame Looper X state/history
are restored/read back independently. No global audio/routing changes.
114 QCPad and 200 helper Python tests plus the complete two-size browser suite pass.
Actual iPad Pro build 27 DEBUG DOM/API checks over BLE→Pi→USB pass: existing V1
load/visible control preservation; native My Captures browser; copied-reference
move there/back; 1366 px layout with no horizontal overflow. These are actual device
API/DOM checks, not a physical finger gesture test. Native V2 qualification is
separately recorded above. Foreground screen-awake policy remains enabled.
Independent final readback confirmed all original Capture records and saved
preset listings, original live tone, stopped Looper runtime/history and Favorites.
Only the new spare and three generated test folders/references were removed.
Direct iPad USB and Mac QC USB hardware are not newly qualified by this work.

## QCPad 0.8.0 (26) — preset names and bulk librarian

Library rows now have **Rename**. This changes a saved preset name in place with
one native File UPDATE, preserving the freshly read ProductData fields. Complete
other listings, instrument/metadata readback and automatic Favorites-reference
rename are checked. The current loaded preset must be changed away from before
renaming, moving or deleting it, protecting live unsaved edits. Factory content,
invalid names, duplicate names and stale entries are rejected before writes.

Checkboxes select up to32 presets from one setlist. **Rename selected** supports
numbered names in either order, literal find/replace and prefix/suffix. Bulk Copy,
Move, Favorite, Unfavorite and Delete have previews. Copy/Move choose a user setlist
and a starting empty slot; occupied slots are skipped, and complete capacity/name
checks run before the first write. Copy explicitly loads saved sources and opens
the resulting copies; current unsaved edits require confirmation. Copy preserves
native preset content and instrument tags, not referenced asset audio files.

Each batch has a connection-local, ten-minute preview token and ordered single-use
steps. Each step rechecks source identity, destination and the complete live-tone
fingerprint/position/Scene/dirty state. One confirmed preset operation runs per
request, so Stop acts after the in-flight action. Closing a preview sends no write;
closing while running stops further steps. Partial completion is reported and
retained; batches are NOT atomic or automatically rolled back. An uncertain write
is never replayed. Reconnect invalidates the plan. Refresh/review after an error.

Native new empty spares passed rename/back with full preset content and instrument,
favorited rename with automatic reference update, all two-item bulk actions,
complete copy fingerprints and tag preservation, other listings and restoration.
Original full live tone, exact own stopped Looper runtime and empty Favorites were
unchanged.107QCPad/193helper Python and full browser suite pass, including two tablet
sizes, preview-only behavior, an in-flight Stop, partial failure, token replay,
stale entries/tone, occupied destinations, dirty copies and name validation.
2Track stays disabled; empty-setlist deletion and IR/capture file management remain
unqualified/separate backlog. No cloud or studio audio/network/firmware changes.
Final physical iPad/install checkpoint follows below.

### Final physical iPad/delivery checkpoint — 2026-11-27

Signed0.8.0(26) installed. Actual iPad DOM controls→BLE/Pi/QC passed single stored
rename/back, checkbox selection/two-item prefix rename/preview/ordered confirmation,
find-replace restoration and closing Delete preview with zero deletions. Native
independent readback then verified BOTH whole source presets and instrument tags,
deleted ONLY the exact two own source spares, and confirmed all original saved
entries, original whole live tone, empty Favorites and exact stopped Looper runtime
unchanged. Existing own empty lab remains empty; no new lab this increment.
No physical-touch XCTest or original empty-buffer restoration is claimed: own
prior test loop remains stopped7328frames/history5 with modifiers off.

107QCPad/193helper Python,14pure-protobuf batch tests and full browser suite pass.
Synthetic held-response Stop confirms only the in-flight step completes; uncertain
second-step failure retains the first confirmed result without replay. Actual
native two-item rename/favorite/rename-back/unfavorite/copy/move/delete all pass,
including full copied content and instrument1/2. Metadata/favorite-reference rename
uses the measured complete fresh ProductData update; no arbitrary path/message API.
Browser1024×768 screenshot inspected: library dialog596.9px high, no horizontal or
outer vertical overflow; preset list scrolls internally. Normal actual Pro launch
connected/awake1366×999 with body matching viewport. Embedded web/engine bytes,
changed deployed Pi hashes and frozen Mac code match final source. Signed Mac
0.4.8(13) and extracted ZIP signature/startup smoke pass; no actual Mac QC USB test.
No cloud/TestFlight, studio audio/network/firmware/Pi repairs or stopped DHCP.
Both Latest Version mirrors full SHA256-readback verified:

- QCPad-iPad-0.8.0-build26-development.ipa: 22568140 bytes; `a5b2183fad078681b108d64b1c4529a52f0cece3cac2c1dcc1ab8c8f5c3b3d95`.
- PedalBridge-Mac-0.4.8.zip: 21688139 bytes; `142a120a7926de3b45a8c180a58e1de8e88cb0042df565e863ffe8414d19f696`.


## QCPad 0.7.1 (25) — stored preset copy and librarian organization

Directory → Library tools adds **Copy…** with a user-setlist/empty-slot/name picker.
It copies the SAVED source, explicitly loads that source and opens the verified
copy. Unsaved current edits require discard confirmation. Complete native preset
content and instrument tag are retained through the qualified payload-import
path, not the upstream recall-and-Save-As helper that loses metadata. Fresh source
name/slot and destination empty/name checks occur before recall and before create.
No automatic resend of an uncertain write; existing file-import staging is protected.
Referenced IRs/captures are not duplicated as audio files.

**Move** now offers empty slots in any user setlist. Source factory content,
current loaded presets, occupied destinations and duplicate destination names are
protected. Native cross-setlist MOVE is sent once and both full other-entry
listings plus moved name/instrument are verified. Favorites stars reflect the
actual list and toggle add/remove. Instrument filter uses native None/Guitar/Bass/
Synth/Vocal/Other tags. Search remains local to the chosen setlist.

The model-header **Scenes** control is now a compact74×26 pill, fully inside the
38px header, rather than a tall wrapping label. Its full accessibility label and
tooltip remain “Bypass follows scenes”; its behavior is unchanged.
2-Track stays disabled. Empty-setlist deletion remains unqualified/disabled;
stored rename, bulk clipboard/organization and asset file management remain backlog.

Native newly verified empty source/copy spares: complete copy/open, instrument1,
full Scenes/assignments/routing readback, cross-setlist move/return, original tone
and both other listings passed. Exact own stopped Looper runtime unchanged. One
new empty test setlist may remain because folder deletion is not qualified; no
owner content was placed there.93QCPad/179helper Python and full browser tests at
both tablet sizes pass. Final iPad/installer checkpoint follows below.

### Final iPad/install checkpoint — 2026-11-27

Signed0.7.1(25) installed on the actual iPad Pro. Actual DOM controls through
BLE/Pi/USB passed saved source copy/open, loaded-item Move protection, Favorites
on/off restoration and empty-slot Move. Independent native readback confirmed the
whole iPad copy fingerprint against the saved source with only its name changed,
instrument1 preserved, then deleted ONLY the two exact own test entries. All other
entries, original full live tone, original empty Favorites list and exact stopped
Looper response were unchanged. No Looper transport writes were sent. The own
empty test setlist remains; its deletion is still disabled/unqualified.

Final normal launch connected/awake,1366×999 body matches viewport. Actual screenshot
inspected: compact Scenes control fully contained in its header. Browser checks
also assert74×26 bounds at1024×768 and1366×999. Source web/embedded engine bytes and
changed Pi module hashes match; frozen Mac engine code matches source. Signed
Mac0.4.7(12) startup smoke passes, not actual Mac QC USB hardware qualification.
93QCPad/179helper Python and full browser suite pass. No physical-touch XCTest,
TestFlight, cloud, studio audio/network/firmware or Pi repair claim. Isolated DHCP
continues. Both Latest Version mirrors full SHA256-readback verified:

- QCPad-iPad-0.7.1-build25-development.ipa: 22558988 bytes; `4892906e13c76c39465d238865b8d461c351d4c157090b33a927464f5c8cca57`.
- PedalBridge-Mac-0.4.7.zip: 21678392 bytes; `a7e9640277dc08c5c249b9425cbc27ee4f3fe697857224b68f5127ba6dcb8f3d`.


## 2-Track follow-up — 2026-11-27

Fresh physical read-only ModelRepo/XML, full-preset/position and exact Looper
runtime checks found no qualified independent track transport; all checked state
was unchanged. Hidden27002 has eight labels overlapping Looper X positions.
Official current device list/manual list only Looper X. Installed Cortex Control
4.1.0 string inspection adds supporting evidence only, not proof of protocol
absence. See [investigation and qualification boundary](docs/TWO_TRACK_INVESTIGATION.md).
No repeat risky writes, new test presets or changed settings. Added explicit
regression tests for generic controls, model placement and file import rejection.
88 QCPad and 174 helper Python tests pass.
This is research/safety-test work, NOT a working 2-Track release. No new binary
installed; validated0.7.0(24)/helper0.4.6(11) stay installed. Further firmware/native
transport capability is required; no fake two-track UI or global MIDI substitute.

## QCPad 0.7.0 (24) — Punch and individual preset files

Punch In/Out is available in Looper X, including a bounded momentary release.
Measured native state 10 is Punch recording; Punch Out returns to playback state 2.
Actual iPad DOM controls through BLE/Pi/USB passed Punch In/Out/Stop on a spare.

Individual `.qcpreset` files can be exported through iPad Files or Share/AirDrop,
then imported from Files into a freshly verified empty user slot. Import stores
and opens the new preset, with explicit protection for unsaved edits. See
[format and desktop transfer](docs/PRESET_FILES.md). This QCPad format preserves
complete native preset content, Scenes, assignments, routing, MIDI and available
instrument tag. Referenced IRs/captures and loop recordings are not bundled.
Cortex Control standalone-file compatibility is not claimed. Ordered bounded
checksummed staging, single-use import tokens and complete native content/list
readback passed, including actual iPad file import and restoration of the source.
System Files, Share and export chooser presentation are checked separately;
unattended tests do not claim delivery to another device or external provider.

**2-Track is unavailable on current CorOS 4.1.1.** Hidden model 27002 accepted
parameter echoes, but final runtime inspection found shared Looper X One Shot,
Half Speed and buffer changes despite all track parameters reading off. Those
echoes did not qualify independent track operation. The model remains hidden,
legacy control requests reject before writes, generic hidden-model edits are
blocked, and the panel reports unavailable. Further protocol work is required.
The generated unsafe test preset is removed before delivery. Original source
preset content is restored. The own volatile test loop remains stopped with
7,328 frames/history 5 and One Shot/Half Speed/Reverse off; original empty-buffer
restoration is not claimed. No owner saved presets or studio audio were changed.

### Final delivery qualification — 2026-11-27

85 QCPad / 171 helper Python tests, full browser suite at both tablet sizes,
and seven pure-Python protobuf file tests pass. Actual iPad24 Punch In/Out/Stop
and complete file import/restore passed through BLE/Pi/USB. Final signed build24
Files import delegate/SHA, native Share sheet and export chooser presentation pass;
read-only 2-Track unavailable capability passes. Normal launch connected/awake,
1366×999 body matches viewport,32 grid cells. Source/web bytes match the embedded
bundle; deployed Pi module hashes and frozen Mac engine match final source.
Own unsafe 2-Track prototype was deleted after fresh exact slot/name checks;
other listings and complete original source remained unchanged. Runtime stopped,
7,328frames/history5; One Shot/Half/Reverse off. External Files-provider delivery,
AirDrop receipt and actual Mac USB hardware are not claimed. Signed Mac0.4.6(11)
startup smoke passed. Both Latest Version mirrors fully SHA256-readback verified:

- QCPad-iPad-0.7.0-build24-development.ipa: 22555702 bytes, `6aaed6e12c1194bd2fb45836a4bf7d2c364b81868f01abcddc0f31f27534f85f`.
- PedalBridge-Mac-0.4.6.zip: 21674459 bytes, `99ec303efc9de7e1517e7dd5c4895d4e0476d447f3534c25bc295cc9618df5fb`.


## Looper X / Favorites / Recents / IR browser — QCPad0.6.1(23), 2026-11-27

Open the header gear → **Looper X**, or select a Looper X block and use its new
Looper X button. The live panel has Record/Overdub, Play/Stop, Undo/Redo,
Duplicate/Re-loop, One Shot, Half Speed and Reverse. Record honors the preset's
Toggle/Momentary mode; momentary release is a separate bounded named command.
Status/progress come from native Looper messages. Empty-buffer operations are
protected; Half Speed may be set before recording. State9 was measured as active
Duplicate; pending cycle transitions have an explicit waiting display. No fake
Clear command and no uncertain-write replay. Punch In/Out and 2-Track Looper
transport are not enabled by this increment. Existing generic Looper parameter
controls remain available through Looper parameters.

Directory → Library tools now has Setlists, Favorites, Recents and IR library
navigation, native Favorites add/remove and search. Loading a special-list item
resolves its exact native folder and fresh slot; duplicate names are rejected
instead of guessing. Favorites edits are idempotent and confirmed against the
native list. Existing factory/current-preset/empty-destination protections remain.
IR browser offers only native loadable keys, with two-slot assignment on known
IR Loader models. A full keyed Model+Bypass update preserves other model/Scene/EXP
settings. The hardware has NO loadable IRs, so actual IR assignment is NOT hardware
qualified; synthetic preservation/stale-reference tests and real empty-library
read are qualified. No filesystem-path injection, upload/import, bulk, cloud,
account or full file-backup implementation is implied.

USB MIDI is limited to named controls with finite values and the chosen QC's
physical USB endpoint. Linux previously closed its nonblocking raw MIDI fd without
draining; new code drains the exact endpoint with the Linux asound.h output-stream
ioctl before close. Three successive native Play/Stop cycles then passed. Mac
CoreMIDI and experimental direct iPad transport get the same named-control table;
actual hardware qualification is Pi USB, not an actual Mac/direct-iPad USB claim.

Native spare tests: verified a new empty slot, copied tone privately/safely, Looper
X modes, Record arm/cancel, actual short test recording/playback, Reverse, One Shot,
Half Speed, Undo/Redo and Duplicate queued/active status. Original Favorites list
restored after own spare favorite add/remove; actual Recents and empty IR reads.
Full own-spare effect/parameter/Scene/EXP/bypass/assignment/routing/metadata fingerprint
restored. A short test recording remains STOPPED in volatile Looper memory: removing
and recalling the block and cancelling a new arm did NOT erase its history. Do NOT
claim original empty runtime buffer restoration. No owner loop audio existed before
tests; no owner recording was overwritten. Do not power-cycle the pedal unattended
or invent a Clear MIDI command to hide this limitation.

75QCPad/161helper Python checks and full browser suite pass at1024×768/1366×999,
including implicit native grid/parameter indexes, momentary pointer-release,
queued Duplicate, active Duplicate Stop, stale signatures, native favorites,
ambiguous names and IR references. Exact final on-device/installer evidence follows.
Official behavior/reference: [Neural DSP Quad Cortex4.1.1 manual](https://neuraldsp.com/manual/quad-cortex), Looper X, MIDI CC48–61 and Directory sections.

### Installation and delivery checkpoint — 0.6.0(22)

Installed signed development22 on the M1 iPad Pro. Actual WKWebView DOM handlers
through iPad BLE→Pi→QC USB passed block Scene bypass toggle/restore, native copy,
empty-cell paste with complete native preservation readback, metronome and targeted
librarian reads, and absent-pedal calibration disabled controls. Width1366/body1366.
A subsequent independent native read matched complete original own-spare model,
scene/expression/bypass/stomp/routing/metadata fingerprint WITHOUT repair writes.
This is an actual on-device control-path test, not a physical-touch XCTest.
Only test cleanup needed an explicit discard flag for authorized spare edits; app
unsaved-change safeguards remain. Final build's code-signing/bundle validation and
source-to-shipped web/engine byte comparisons passed. Pi deployed source hashes
match; signed Mac0.4.4(9) packaged modules/startup smoke passed, NOT actual Mac USB.
Both Latest Version copies fully SHA256-readback verified:
- QCPad-iPad-0.6.0-build22-development.ipa:22496123bytes,
  c6823d17ea8710dfbceca3fbfc37fa1ca7c06c2eb6c5cc900ec2529e13888728.
- PedalBridge-Mac-0.4.4.zip:21649139bytes,
  984f5d86baab0ab151ab0f3f363e8e5b01a42719122ae364df79cc03f3fee89c.
Helper source pushed5782729. No TestFlight submission implied. Actual expression
pedal sweep, global tempo/Looper and broader library parity remain unqualified or
unimplemented as detailed below. iPad foreground sleep prevention remains enabled.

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

Native authorized new-spare tests confirmed block Scene participation A/B, complete
clipboard preservation, footswitch name/momentary/removal, expression bypass and
removal, metronome volume/sound/beat, local setlist creation/stored copy/move/delete.
Each restored the complete own spare fingerprint; owner saved presets preserved.
61QCPad/145helper Python tests and full browser suite pass, including both tablet
sizes and absent calibration. See latest installation checkpoint for actual iPad
control-path results; native tests alone do not imply physical-touch XCTest.

# QCPad 0.5.2 (21) — physical I/O, 2026-11-27

Adds a dedicated physical I/O modal with port icons and actual connection presence:
Input1/2 and Return1/2 gain, available impedance/input-type/ground-lift selectors;
physical output and send levels, available mute/ground lift, output-pair linking;
headphone level; USB level, USB-to-headphones selection and dry/wet recording route.
Tap a numeric value for exact entry. Linked output pairs show combined controls,
unlinked pairs show individual ports. This is separate from row output Mute/Solo,
which remain readonly. Master-volume knob assignment, headphone feed-mix editing,
MIDI globals and expression calibration are NOT implied by these I/O controls.

Ranges/enum meanings come from the installed official editor model definitions:
input−12..60dB, physical/headphone−40..12dB, USB−40..0dB, impedance10k..10M,
Instrument/Mic/Mic+48V and published USB selection order. Only known actual port IDs
and fields are accepted. The complete read ignores sparse echoes; signatures exclude
live expression position/meters, not persistent settings. One sparse write per field,
private native pre-setting backup, all unrelated port controls preserved by readback.
Paired outputs may change together as the pedal specifies. No uncertain replay.

Actual native tests: input1/2/return gain, impedance, input2 Instrument↔Mic, ground
lift, both output pairs' levels, output mute/ground lift, headphones/USB levels,
USB headphone selection/dry-wet and both output links confirmed. Every test restored
the entire settings signature; +48V was NOT activated during tests. New iPad build21
then exercised its real WKWebView slider handlers over BLE→Pi→QC: row attenuation/
restore, EQ attenuation/complete restore, physical headphone attenuation/complete
I/O restore all passed. Independent native readback confirmed entire tone/scene/
expression/metadata/stomp/routing, original Global EQ and original physical I/O.
Only own32C spare recalled; owner saved presets preserved. This is on-device handler
qualification, not a passing physical-touch XCTest (runner startup failure noted below).

47QCPad/131helper Python tests and full browser suite pass. Both tablet modal layouts
fit without scrolling. A held stale I/O read test confirms a late timer reply cannot
roll back a newer write; EQ timer gets the same revision guard. Signed21 installed;
normal launch connected, idle prevention enabled. Pi source hashes matched. Mac
helper0.4.3(8) signed/startup-smoke checked, not separately Mac QC USB-qualified.
Both installer mirrors verified: iPad22476107bytes, SHA256
 e99604a1e27b66fac526059b87ea43b534f8a35c2226eb59abff29e7996de5de;
Mac21647697bytes, SHA256
680d0acece6b9eb5d657a5fad7f96447f88f0b5e7a2c49d453371381b412d5c1.
No TestFlight, cloud, firmware, studio audio/network changes or Pi storage repair.
Performance, clipboard/local librarian and remaining feature-parity backlog continue.

# QCPad 0.5.1 (20) — row routing and Global EQ, 2026-11-27

Adds row input gates (noise reduction/bypass/input gain), output volume/pan,
parallel split/merge placement and visible branch wiring, Balance/A-B/Crossover
splitter controls and mixer level/pan/phase. Input/output icons open the appropriate
row editor. New branches refuse an independently occupied lower row before writing.
All control writes require a matching complete row-control signature; branch edits
require matching topology. Native confirmation also checks every effect's full
scene/expression/parameter data and stomp assignments. Row output Mute/Solo are
visible READ-ONLY: Mute did not confirm on this firmware during the spare test, so
neither is advertised as qualified. No unsafe repeated write or silent retry.

Global EQ adds five colored bands, editable frequency-response graph, Gain/Hz/Q,
filter shape, band on/off, bypass, output level and OUT1/2-OUT3/4 assignment. Exact
numeric entry is available by tapping a value. Scales are facts extracted from the
installed official Cortex Control's globalEQModel definition:20–20000Hz/skew0.3,
Q0.1–10, gain−12..12dB, output−20..20dB; not guessed from unscaled protocol values.
Curve display uses conventional biquad equations; equivalence to QC's internal DSP
curve has not been measured. Native frequency/control writes and full unchanged
parameter readback confirmed, but no claim of an independent pedal-screen Hz reading.

Global reads match the COMPLETE28-parameter response with bypass presence; a delayed
sparse bypass echo is ignored. Earlier restoration check exposed that sparse-read
race; corrected complete reader then independently confirmed the original complete
EQ restored. Each change sends one sparse field, keeps a private before-settings
snapshot and requires every untouched EQ field to remain equal. A stale EQ signature
rejects before writing. No uncertain write is resent; read-only refresh recovers UI.

Actual Pi/QC tests on the existing newly verified32C own spare: gate noise/bypass,
output volume/pan, row destination, create/clear branch, splitter type/frequency,
mixer level/phase confirmed; complete effects/scene/assignment/routing/control data
restored by recalling only the saved own test spare. Mute failed confirmation then
was restored with that spare and disabled. Global gain/frequency/Q/type/enabled,
output level, both output pairs and bypass confirmed; original full EQ restored.
Original owner saved presets remain untouched.42QCPad/126helper Python tests and
full browser suite pass, including both tablet sizes and modal overflow checks.

Apple's physical UI-test runner twice timed out enabling automation BEFORE any test
started. This is not a passing touch test. A separate debug-only actual-WKWebView
control-path check is guarded by the explicitly authorized own-spare name and known
baseline, exercises row/EQ sliders through their DOM handlers over BLE/Pi and restores
the saved spare/global baseline. The final report passed row volume attenuation/restoration and EQ gain attenuation/
complete restoration; actual iPad modal width958px equals scroll width, no clipping.
This is actual app DOM-handler→BLE→Pi→QC verification, not a passing physical-touch
XCTest. It exposed one missing globalEQ read exemption in BridgeClient; fixed without
weakening write context checks. A fresh independent native readback then confirmed all model/scene/expression data,
metadata, stomp assignments, routing and original complete Global EQ restored.
Only the own saved spare was recalled to clear test dirty state.

Delivered: signed0.5.1(20) installed; normal awake launch verified. Pi source hashes
match current helper source. Mac helper0.4.2(7) signed and --help startup check passed;
no Mac-connected QC hardware test is implied. Both full installer mirrors verified:
iPad22469584bytes/SHA2567396e52a64ab66042892de9a9e3a05fa7b3b76a6393c6db6eb62c4402cf44e91;
Mac21640463bytes/SHA256615e23a60fd7ab1c4bab5834a1b52e2d052ed23e674c3c73be20fd1e06c91210.
No TestFlight, cloud/accounts, firmware update, studio audio/network changes or Pi repair.
Further local parity work remains; physical I/O, full metronome/Looper/MIDI, clipboard
and librarian are not implied by these routing/EQ controls. Direct full iPad USB and
pure pedal selected-editor following still need qualification.

# QCPad 0.5.0 (19) — local editing foundations, 2026-11-27

Owner authorized implementing the non-cloud parity backlog, testing on newly
verified spares, installing and pushing. Owner subsequently requested unattended
work, foreground screen-awake behavior and private text only for needed physical
steps. Cloud/Cortex Cloud/account integration is explicitly excluded. This is the
FIRST delivered increment; routing/Global EQ/performance/librarian work remains.

Implemented: guarded native undo/redo with expected before/after tone fingerprints
and a bounded helper-side history; discrete switches/dropdowns and named choices;
exact numeric entry by tapping a value; Scene assignment on/off; expression 1/2
assignment, inverted min/max travel ranges and removal; scene name/color and native
copy/swap; all-category model search; nearest-empty Save As selection with stale
query protection. Existing numeric, bypass and full-row move behavior retained.

History exposes only confirmed QCPad atomic edits for this helper/preset. It clears
on save/recall, USB reconnection, preset changes or external tone changes; it never
walks earlier native history. Unknown dynamic-choice metadata is compared strictly
instead of taking the whole editor offline. One native undo/redo send must match
its expected entire tone fingerprint; no uncertain replay. Complex multi-message
operations are not grouped into native undo. Additional physical checks confirmed
scene-assignment, expression and full-row swap undo/redo exactly. Replacement/removal
did not restore the expected complete tone, so they are not offered native Undo. Native undo did NOT reverse
scene names/colors, so those metadata actions and model replacement/removal are excluded from tracked history
and clear the current app undo boundary; no misleading Undo is offered. Raw private backups/context/device
checks and readback remain. Assignment preflight errors do not falsely mark a
successful connection as an uncertain hardware write. Scene/EXP assignments require
unassigning the other controller first; this app workflow is explicit.

Physical checks: NEW verified empty32C “QCPad Editor Test” contains starting live
tone. Bypass undo→redo→undo, numeric value/undo, scene flag assignment/removal,
native scene copy AND swap with differing values, expression inverted80%/20% then
clear, Scene H name/color and a discrete option index all confirmed on actual
Pi→QC USB. Actual iPad XCTest then performed bypass→Undo→Redo→Undo over BLE/Pi,
waiting for confirmed native history availability each time. Separate fresh native
readback verified all model/scene/expression data, scene names/colors, stomps and
routing restored; only own saved spare reloaded to clear dirty state. Existing
owner saved presets untouched. Initial numeric test omitted the current wire value
in its harness context and was rejected BEFORE writing; corrected harness passed.

Validation:31 QCPad Python tests,115 helper Python tests; full existing browser
suite plus discrete controls/exact entry/Scene-EXP exclusion/reverse ranges/metadata/
Undo-Redo and nearest-empty Save As checks. Three tablet layouts fit without body
scrolling; parameter controls were resized to keep assignment buttons inside the
strip. Signed dual bundle includes editor_features.py; direct iPad full USB remains
unqualified. iPad0.5.0(19) installed and launched; foreground idle prevention true.
No TestFlight, cloud or new Mac helper binary. Pi code is deployed; Mac helper source
is updated but its installer still needs a later build in this ongoing task.

Remaining authorized work: routing (split/mix/gate/output), Global EQ/physical I/O,
clipboard, fuller performance/tuner/metronome/MIDI/Looper and local librarian tools.
Read-only EQ/settings metadata research has begun; the first catalog discovery used
an unsupported .values() accessor and did not change settings. Do not invent unmeasured
frequency/Q/output-level scales or advertise new EQ controls before qualification.
No studio audio/network changes, Pi storage repair or changes to isolated DHCP.

# QCPad 0.4.3 (18) — full-row native exchanges, 2026-11-27

Owner asked to rearrange a full row without losing effects/settings. The former
empty-cell workaround is superseded WITHIN a row. CorOS4.1.1 accepts one GridMove
frame containing source→destination is_drop=True and destination→source
is_drop=False. Both elements marked True destructively replace a destination;
both False do not commit. Mixed-drop exchange preserves the existing native
models: no recreation, temporary cell, DSP allocation, or parameter rewrite.

After one send, require both endpoint signatures, the full normalized model-data
multiset and expected stomp assignments to match readback. Signatures include all
scene values, expression assignments/ranges, bypass data, capture/IR strings and
model flags; dynamic options compare stable selected meaning. No uncertain write
is retried. The iPad still shows the pending swap immediately. Same method is in
the embedded native engine, whose physical direct-iPad USB qualification remains
pending.

Important boundary: firmware's mixed-drop exchange is row-local. Across different
rows, the mixed-drop pair was a no-op; two True drops were destructive on the
NEW test spare and immediately restored from its saved copy. Retain the previously
qualified cross-row temporary-cell algorithm. Crossing two different full rows
still requires an empty cell and is rejected before any write; do not claim that
cross-row limitation is solved by the same-row feature.

Actual hardware: created a new verified empty “QCPad Full Row Test” copy of the
starting live tone. All eight cells in row1 occupied. Native distant-end, amp/amp,
and capture/other swaps preserved both endpoint parameters, all model data, stomp
assignments and same-row routing. Test changes restored only this saved new spare;
existing owner saved presets untouched. Physical iPad XCTest then dragged row1
position1 onto occupied position8 over BLE→Pi→QC USB, waited for the helper's
confirmed command reply, dragged back and received the second confirmation. Both
labels restored. A separate fresh native readback after stopping that iPad session
verified ALL effect data, grid positions, stomps and routing against the saved
starting snapshot; reloaded only the own spare to clear dirty test metadata.

Automated validation:103 helper Python tests,19 QCPad Python tests (including
same-model/different-settings swaps,32 occupied synthetic cells, scene/expression
data, changed-settings rejection and one-send/no-replay), full browser suite and
one actual iPad drag XCTest passed. XCTest is skipped unless the explicit
QCPAD_SPARE_WRITE_TESTS=1 test environment is set, and refuses a different preset.
The debug-only confirmation label exists only with --verify-spare-drag; normal
launch has no diagnostic label. The first touch test stopped before writes because
its spare-name assertion queried StaticText instead of the actual preset button;
corrected selector and the fresh test passed. iPad initially required owner unlock.

No TestFlight upload or new Mac helper installer. Pi service source deployed and
hash checked; native direct iPad editing remains unqualified. Existing Pi storage
history and isolated Mac DHCP unchanged; no audio/network configuration changes.

# QCPad 0.4.2 (17) — occupied-block move correction, 2026-11-26

Owner clarified iPad dragging did not change the pedal. Actual Pi/CorOS4.1.1
qualification found native GridMove drops REPLACE an occupied destination; the
previous optimistic UI showed a swap. Model preservation caught the deletion only
after the write and blocked later edits, while the app still showed USB connected.
Two opposite moves in one frame also delete a model; drop=False does not commit.

Occupied moves now park the destination in an empty cell in one of the two involved
lanes, move source to destination, then move the parked effect to the source. Every
step requires native readback of the exact model/parameter multiset, destination,
vacated source and expected stomp assignments. Stop at the first uncertain step;
never retry or automatically save. If both involved lanes are full, reject BEFORE
any native write rather than creating an unrelated parallel path or replacing an
effect. Empty destinations use one native move. Native iPad engine shares the fix,
but direct physical iPad USB editing remains unqualified.

PedalBridge state exposes writesBlocked. QCPad displays Refresh required, rejects
further mutations, keeps read-only selection/Refresh and tuner-off available, and
adds Refresh in Gig View. Successful read-only Refresh clears the blocked state.
Private diagnostics are bounded and cannot mask the original error on storage I/O.

Actual tests: new verified empty 32F “QCPad Move Check”; empty and occupied same-row,
cross-row-empty and cross-row-occupied moves confirmed. Each test restored only this
new saved spare. Guarded swap preserved full model/parameter data and stomp mappings.
An earlier occupied replacement had removed one effect from the owner's live
unsaved tone. Recovered its exact parameters from the automatic pre-error backup,
restored original grid/stomp mappings, verified routing, saved into NEW empty 32E
“QCPad Recovered Tone”, and independently reloaded/verified all14 effects. Original
saved owner presets were never overwritten. 32F preserves the 13-effect debugging-
start tone; recovered32E is selected at delivery. Private native backups stay off Git.

Installed 0.4.2(17) on M1 iPad Pro. Actual BLE→Pi→QC USB connection and32-cell screen
passed; unchanged idle polling remains compact. Browser tests cover real drag
callbacks/optimistic rollback and blocked-write UI with held synthetic replies.
99 helper Python tests,11 QCPad Python tests, full browser suite, signed build and
bundle validation passed. Two installer mirrors passed complete SHA256 readback.
No TestFlight upload. PedalBridge Mac source has the fix; this session deployed and
qualified the Pi service, not a newly packaged Mac app.

# QCPad 0.4.1 (16) — responsive presentation, 2026-11-26

Owner reported too much lag and requested immediate tablet feedback while the
pedal catches up. Displayed intentions are now separate from confirmed hardware
state. Scene/stomp/mode/tuner highlights, model identity, routing, preset title and
block placement update synchronously. Known presets have a bounded session-local
preview cache; unknown presets show a loading target, never invented controls.
New scene/model/preset parameter controls wait for actual data. Knob previews retain
the latest unsent value across earlier acknowledgements. A final old-control
value is queued before a subsequent scene/model/preset transition, while that
transition is displayed immediately; active pointer targets stay intact. Multiple moves can queue
without freezing the grid. Wire context is constructed ONLY from confirmed state;
preset/connection/model/destination guards remain, failures cancel dependent queued
edits and restore confirmed presentation, and uncertain writes are never replayed.
Idle polls yield to edits and replies from polls started before an acknowledgement
are ignored. Successful saves still require confirmation. Tuner background cleanup
tracks the requested state before the await, avoiding late On overwriting Off.

Tested: existing three tablet layouts, touch/sync, discovery and two-size performance
checks pass. New held-reply tests keep the wire stalled and prove immediate scene,
rapid mode, stomp, two queued move, model and preset feedback; older acknowledgements
do not overwrite newer choices/knob values; model rejection cancels the next edit;
parameter wire context uses the previous confirmed wire value; cached recall previews
and disconnect invalidation pass. Eleven Python tests remain passing. Signed bundle
includes presentation.js and validates. Actual Pro build16 connected to the Pi/QC
and rendered its live grid/controls via read-only verification; this is not a new
hardware tone-write test or a measured end-to-end BLE latency claim. Native full USB
qualification remains pending, unchanged from0.4.0. No studio audio/network or pedal
tone/save writes in this update.

---

# QCPad 0.4.0 (15) — dual transport and refined performance views, 2026-11-26

Implemented: saved Direct USB/PedalBridge choice; StadiumPad-derived Bluetooth
L2CAP framing/discovery/pin identity and automatic local enrollment; independent
Keychain helper; separate PedalBridge status/Pi Wi-Fi/service restart/web settings;
connected-peripheral discovery when another app already uses the Pi. No routine
login, pairing-link entry, chooser on a normal saved-helper launch, or uncertain
write retry. Legacy TLS links remain decodable for migration.

The retained on-device engine/USBDriverKit extension are embedded again and share
the current checked QC backend/model implementation. Native starts lazily in USB
mode, closes before switching, refreshes exact preset/scene/model/parameter context,
and saves private pre-edit backups. A permanently stopped bridge actor cannot
resurrect from an old queued read; initial lease acquisition may briefly wait for
cleanup, but no editor action is resent. Opt-in unchanged-state replies reduce
idle transport traffic without suppressing real changes.

Gig presets/scenes use graphite gradients while inactive and a bright gradient
across the selected tile, with an explicit Active/Loaded badge. Preset bank numbers
are white at the name’s font size; A–H letters use the official QC manual palette. Stomps use metal enclosures, machined switch caps and LED rings;
mixed groups turn wholly off, then wholly on. Preferences is accessible from the
Gig modal without closing the pedal's Gig screen. Eight positions remain 4×2.

Tested here: 94 helper tests; 11 QCPad Python tests; three browser tablet layouts,
sync/touch/discovery checks, and two-size performance state/group tests. Physical
M1 iPad Pro connects over Bluetooth to actual Pi→QC USB CorOS4.1.1; live four-row
grid/catalog/model controls observed. Physical XCTest helper chooser + app restart
and remembered-helper/no-launch-dialog checks passed. Native runtime executes on
iOS with networkRequired=false; absent direct QC is reported accurately, and USB→
bridge handover restores the connected live session. Signed host + Python/engine +
one scoped driver9 validation passed. New design installed on Pro; no owner tone
or saved preset writes, audio routing changes or TestFlight upload in this session.

NOT qualified: full native direct-USB handshake/edit/save. QC remains attached to
Pi; owner has been asked by authorized iMessage to move its cable to the M1 iPad.
Driver enablement alone is not proof. A-series iPads require PedalBridge for full
editing. Pure pedal UI-only block selection following remains unresolved. Existing
Pi filesystem bitmap damage remains; official PSU now shows no throttling. No
mounted filesystem repair or Mac network changes; isolated DHCP listener retained.

---

# QCPad 0.3.2 (14) — Pi/helper discovery, November 25, 2026

The connection dialog searches for `_pedalbridge._tcp` automatically and on demand.
Discovered Pi dashboards can be opened explicitly to obtain the private pairing
link; Mac helpers show copy-link guidance. Discovery carries no credentials and
never changes trust or sends pedal commands. Existing pinned Keychain pairing
and reconnect behavior are retained.

Signed device build and bridge-only validator pass. Three tablet layout checks,
sync/touch checks and a new synthetic discovery/no-automatic-pairing check pass.
Physical Pi/client Wi-Fi/USB testing awaits hardware; no new pedal write or
TestFlight upload. Pure pedal UI-only block following remains unresolved.

---

# QCPad 0.3.1 (13) / PedalBridge 0.2.1 (4) — 2026-11-24

Local Network permission is resolved; the physical iPad Pro connects to the real
QC through pinned TLS. Separate Stomps, Scenes, Gig View and Tuner buttons are
implemented. Native mode events update the app. A single changed model/parameter
block focuses its controls and corresponding catalog entry. Pure pedal screen
selection is NOT supported: the complete inbound frame trace during owner amp /
delay selections contained no identifiable selection message, and no safe outbound
open-block-editor command was found. Do not claim bidirectional editor-window sync.

Dragging uses an immediate local ghost and holds the touched DOM stable during
polling. Native text selection/callouts are disabled on noneditable controls.
Confirmed placement waits for the pedal response; queued edits are discarded if
connection, preset, scene or model changes. No uncertain write retries.

Owner explicitly authorized one newly empty spare and restoration. The current
dirty tone was privately backed up and saved into that spare without overwriting
any existing preset. Hardware checks passed: native Stomp/Scene/original mode
readback; block move out and back; small amp parameter write/readback; exact saved
spare reload, clean dirty flag, original mode restored; directory comparison shows
all prior entries unchanged and only the new spare. Dynamic TRIGGER option labels
and metadata stayed identical through all eight scenes despite wire rescaling.
Gig View requests and identity-checked tuner on/off sends succeeded; physical
screen appearance/tuner state were not independently confirmed. The first move
included a slow initial directory burst; return move was about 1.46 seconds end to
end. Immediate finger tracking is browser-tested, not a physical touch latency claim.

23 helper unit tests, three browser tablet layouts and the sync/touch regression
suite pass. The suite covers stable active-drag DOM, one move, changed-block follow,
mode/tuner requests, scene updates and reconnect selection reset. Mac helper now
waits for its child to stop on quit, with a bounded own-child watchdog; clean quit
left no helper orphan. Research frame capture is local opt-in only; private raw
traces, presets and pairing material must never be committed.

Final signed build13 installed in place on physical Pro. Fresh native report
confirms connected=true, 32 cells, controls, all four mode buttons, selection/callout
styles disabled, landscape 1366×999, bridgeOnly=true and driverBundled=false.
Screenshot inspected; selected model highlighted and footer visible.
No TestFlight upload, Pi qualification or full desktop feature parity claim.

---

# QCPad0.3.0(12) bridge-only development — November24,2026

- Device/simulator builds succeed with no embedded DriverKit/Python runtime.
- Three iPad browser layout/interaction checks pass (regular and Pro viewport sizes),
  including model selection, parameters/scenes, directory scroll and bridge-only pairing.
- Eleven existing Python/model/native-history tests pass; legacy native transport tests
  remain historical compatibility checks and do not establish current iPad USB support.
- Signed packaged PedalBridge0.2 reads real CorOS4.1.1 QC via USB, four grid rows,
  600 visible models and live directory. A pinned-TLS client verifies stable
  preset/scene/control state across read-only requests. No DSP/preset/save writes.
- Native regular-iPad simulator runs the real pinned helper connection, 32cells,
  live model controls, bridgeOnlytrue/driverBundledfalse. Simulator is distinct
  from a physical install; current physical-device install results are recorded below.
- Native Swift bridge client also rejects a deliberately wrong TLS certificate pin,
  refuses malformed/duplicate pairing fields, and reads the real helper grid/catalog
  with stable preset/scene. No writes were sent.
- Physical Pro installation succeeds after owner reconnects it to Mac. Apple app
  inventory independently confirms QCPad0.3.0/build12. Native 1366×999 landscape
  report confirms bridge-only/driverBundledfalse,32cells. The remaining physical connection blocker is positively identified by NWPath as
  `localNetworkDenied` with Wi-Fi present. Owner must enable Local Network access;
  the app now provides that specific instruction instead of a generic timeout. Regular-iPad
  physical installation was not completed; its Apple tunnel attempt failed.
- No new TestFlight upload. Native editing/save/restoration and performance MIDI
  on QC remain unqualified until explicit owner-authorized spare tests.

---

# QCPad naming update — 2026-11-24

Renamed visible editor/about/alert labels and generated app display name. Existing technical identifiers and storage remain intact. GitHub repository history and private visibility retained. Three iPad browser layout/interaction checks and eleven Python tests pass. No native build, installation or hardware writes performed for this change. The later owner direction is PedalBridge; the direct-USB experiments below are paused. Owner confirmed the app-specific Drivers section and enabled driver, superseding earlier pending questions.

---

# Post-restart diagnosis —2026-11-24, build11 / static driver9

- Actual M1 iPad Pro runs iPadOS26.7.3, which supports DriverKit. No OS update established as required.
- Owner restarted/unlocked/reopened. Native11 diagnostics: USB registry query succeeds, one matching QC device, one online Quad Cortex MIDI destination, no CortexUSBDriver service, Workspace returns zero. Physical connection is present.
- Isolated temporary Apple NullDriver probe with separate ID also returns zero. Both mobileprovision and default provisionprofile variants install; neither produces a positive query. No conclusion that the OS is at fault from this alone. Probe removed, CortexPad11 reopened and kept awake. No security approval bypass.
- Pending human check: actual Settings > Apps > CortexPad shows Keep screen awake/Drivers or not. The known unreliable Workspace API cannot settle this alone.
- Apple DTS custom-HID guidance reveals device-level ownership is needed; current interface-level driver9 is not fixed or hardware qualified for that. Preserve composite audio/MIDI when implementing the correction.
- Eleven Python tests, signing/bundle checks pass. Earlier three UI-layout checks remain applicable; no web UI changes in11. No pedal preset/parameter, MIDI output or audio routing changes. No qualified release/TestFlight upload.

---

# Registration diagnosis —2026-11-24, build10 / driver9

- Owner confirmed no Drivers section after6. Native USB qualification remains blocked.
- Real app Settings toggle added and foreground idle policy confirmed on-device.
- Public Workspace query first returned missing system-extension.install permission;8 fixes that entitlement.9/10 query executes but reports zero registered extensions (known API caveat on iPadOS before27).
-9 corrects driver bundle filename/executable to its identifier.10 uses Xcode's standard driver Copy Files embedding and passes ValidateEmbeddedBinary. Artifact validator now rejects incorrect filenames, missing host permissions, duplicates, incorrect profile shape and out-of-scope hardware matches.
-10 installs and launches on the physical Pro. Fresh read-only diagnostic independently reports10, idle timer disabled, local USB engine, disconnected, zero extension records. Clean reinstall9 after private own-app-container backup did not change registration. Restart/unlock requested; not performed remotely while owner is away.
- Eleven Python tests and three browser viewport/interaction checks pass. Strict/deep signing and actual built-bundle validation pass. No pedal parameters, presets, audio settings or routing touched in this investigation.
- No release mirror, TestFlight upload, or claim of native USB success. Earlier records below are historical; pending enablement questions are superseded by this registration blocker.

---

# Driver registration repair —2026-11-24 afternoon

- Owner reported no Drivers section. Correct iPad location is Settings > General > Drivers; prior Privacy & Security instructions were wrong.
- Discovered3's driver was bundled in a Mac-style directory iPad did not register. Build4 switched to Xcode's SystemExtensions location but was rejected for driver provisioning. Build5's mobile-profile naming alone did not fix rejection.
- Build6 aligns the USB entitlement with the profile's vendor-only grant shape. Device/product/interface filtering remains Quad Cortex only. Correct mobile provisioning and SystemExtensions placement retained; Settings.bundle added.
- Build6 successfully installs and launches. The OS app inventory and fresh private on-device diagnostics independently report build6, driverBundledtrue and idleTimerDisabledtrue. Local code-signing verification alone was insufficient for earlier attempts.
- Built-artifact validation checks placement, one dext, settings bundle, mobile profile, iOS support, grant shape, strict device matching and signatures.11Python tests and three browser layouts pass.
- Driver visibility/enablement confirmation and actual USB editing are still pending. Do not equate successful install with successful driver activation.

---

# Native direct-USB validation —2026-11-24

- Native USBDriverKit driver compiles and Apple Development signs. Narrow USB entitlement is present; generated DriverKit development profile includes the M1 iPad Pro. No security bypass or distribution approval was required for this development build.
- iPad host compiles, has communicates-with-drivers entitlement and embeds the signed extension plus all signed runtime frameworks. Strict/deep signature verification passes.
- Physical Pro install/launch succeeds. On-device diagnostic reports1366×999 landscape safe area,32cells, USB transport, local protocol engine startup and idleTimerDisabled=true. Driver bundle is present. Actual driver availability is still waiting for owner enablement/cable connection, not a successful USB session.
- Native regular-iPad simulator build starts its local runtime and correctly reports that a physical M-series iPad/driver is needed. No simulated pedal or fake connected state is substituted.
- Eleven Python tests pass, including report framing boundaries, driver interface scoping, no networking for the native entry point, stale-context/occupied-slot protection and model conversions. Three browser viewport/selection/scroll/slider/settings checks pass.
- **Actual direct-iPad USB reports, edits and save/reload remain untested.** Owner left for work; the pending question requests driver enablement and connecting Quad Cortex directly to iPad. The app is kept awake in the foreground. No native USB success is claimed.

The following records are historical0.1 evidence from the Mac-connected pedal and must not be presented as native iPad USB acceptance:

# Validation — 2026-11-23/24, studio Mac

## Automated

- Seven Python tests: catalog filtering, numeric conversions, capture identifier removal, stale preset context rejection, disconnected write refusal and occupied-slot protection.
- Three browser layouts:1024×768,1180×820 and1366×1024. Core controls fit without page scrolling; model list highlights the selected block; directory scrolling is retained during polling; parameter drag emits actual writes; scene selection works; no JavaScript errors.
- Native UIKit/WKWebView simulator on regular iPad:1180×795 usable safe area,32gridcells, no body overflow, real bridge connected, selected model and3parameter controls. TLS-pinned native URLSession reached the real packaged bridge.
- Signed simulator relaunch retained its Keychain pairing and reconnected without importing pairing again. An earlier unsigned simulator build could not persist Keychain access; this was a test-host signing issue, not a change to iPad security.
- Authenticated bridge rejected unauthenticated state reads with401 and oversized commands with400.
- Apple Development-signed iPad build compiles and installs on the connected12.9-inch iPad Pro. Launch is blocked by the device being locked; no claim of physical touch qualification. The owner's regular iPad was not physically tested in this task.
- Mac companion built with PyInstaller, all nested Mach-O code signed with the existing Apple Development identity, strict/deep verification passed. Installed at /Applications/CortexPad Bridge.app; its real GUI showed Connected · CorOS4.1.1 ·32H CortexPad Test. This is local development signing, not notarization.

## Actual Quad Cortex hardware (CorOS4.1.1)

Original My Presets2D was dirty. Its live binary was privately backed up before writes. A fresh directory read verified My Presets32H empty. Saved the live preset there as **CortexPad Test**, recalled ONLY that copy, and performed:

- Numeric parameter change and fresh device readback, then restoration.
- Bypass change/readback/restoration.
- SceneA→B→A with active-scene readback.
- Add model1 on otherwise-empty row4; move it one cell; remove it; verify the row empty again.
- Save/reload the spare; verify four original row1blocks, no row4testblock, sceneA.
- Grid row4 input routing change/readback, then restore its original input.
- Native iPad simulator sceneB button changed the real pedal's active scene; restoredA.
- Native iPad simulator slider gesture changed real Myth Drive gain from0.8 to3.31 via WKWebView → pinned TLS → packaged companion → USBHID. Device readback confirmed it; restored0.8 and saved only the spare copy.
- Timed individual parameter write plus fresh readback approximately0.18–0.20seconds on the local wired Mac/USB setup, before LAN/gesture load. Not a guarantee of physical iPad latency.
- Read the pedal's MIDI configuration:channel1, MIDI overUSB enabled. Mac CoreMIDI sees its endpoint. Direct physical iPad USB MIDI commands remain untested because moving the USB cable requires the owner.

The original saved2D was never overwritten. The original unsaved live edits are preserved in32H and the private backup. The pedal is left on the saved spare in sceneA. No studio audio routing, interface gain, microphone permissions or global audio defaults were changed.

## Limits

MIDI-only has no readback. Full standalone iPad USB HID editing is not implemented. CorOS4.1.1 is used under the upstream4.1 EXPERIMENTAL profile, regardless of these local checks. Other firmware, unplug/replug recovery, multi-hour reliability, every model/scene combination, string cab controls, physical iPad touch interaction and pedal-selected-block following are not qualified by these tests. No Apple beta review or App Store submission was made for CortexPad.

## Development installer delivery — 2026-11-26

QCPad-iPad-0.4.0-build15-development.ipa, 22,438,682 bytes, SHA256
`c8c4c3f3e1de9de8707e41d9b9f42d1b5759bd7f5540ae64a85b7b0a87ddadd4`.
Both established Latest Version mirrors passed complete SHA256 readbacks before
retiring the affected 0.3.2 preview; unrelated installers were preserved. This is
an owner development installer, not TestFlight or qualified native USB editing.
PedalBridge source/deployed Pi adapter is commit `663f3b2`; Mac helper0.4.1 remains
compatible and was not repackaged in this session.

## 0.4.1(16) delivery receipt

Owner development IPA: QCPad-iPad-0.4.1-build16-development.ipa,22,442,504bytes,
SHA256`5d070a74d5890f249c4d5238296e228a88defb77ad580d4fea8e7dd18b9d5f9e`.
Full readbacks passed in both established Latest Version mirrors before retiring
only the affected0.4.0 preview. Installed and launched normally on the Pro. No
TestFlight upload or new native full-USB qualification is implied.

## iPad automatic helper recovery checks

Run `node tests/automatic-recovery.cjs` for idle recovery without another search,
manual competing-editor acknowledgement and absence of edit replay. The full
`npm test` also verifies that an interrupted unconfirmed edit invalidates queued
work and remains subject to review.

The native selection policy can be checked on a Mac with:

```sh
mkdir -p work/qa
swiftc ios/AutomaticHelper.swift tests/AutomaticHelperTests.swift -o work/qa/helper-policy-tests
work/qa/helper-policy-tests
```

It covers preferred, unique, ambiguous, manual, blocked and wrong/unknown device
identities. These local tests do not qualify Bluetooth hardware. Actual iPad54
Mac-without-QC to Pi-with-the-same-QC recovery passed with zero editor writes
and an independently verified complete native spare fingerprint. See the dated
iOS smoke ledger for remaining route/release limitations.

## Bluetooth-first Pi setup candidate — November 30

The PedalBridge tab can name a Pi helper, optionally join Wi-Fi with a country
code, and create an Ethernet SSH login on a blank appliance image. Existing Pi
owner accounts cannot be reset here. Setup passwords clear after sending; fixed
native field allowlists are retained. The helper's full display name updates
when discovery sees its new advertisement; the saved connection identity stays
unchanged. Mac helpers keep their existing networking behavior.

Validation: complete browser suite, 182 Python tests, new two-size setup fixture,
Android Java compilation and full iOS Release compilation passed. The compile
candidate retains the direct Python runtime, one USB driver and current web
sources; no installed iOS build or release artifact was replaced. Actual Pi
Bluetooth first-boot/name/reconnect and the affected installed iOS paths still
need physical qualification before release. No pedal edits were made for this
setup work.
Mac follow-up: the AppKit host and the same shared Swift Bluetooth/settings
sources also compile successfully for arm64 macOS. This is a compile check,
not a newly installed or signed release qualification.

## A16 helper selection investigation — November 30

A helper retry now immediately replaces any earlier error with “Connecting to”
the selected helper while the native operation is pending. A held-result browser
test covers failure, immediate retry feedback, a later failure and success, with
no pedal commands. The complete browser suite, 182 Python tests and full iOS
Release compilation/current runtime/one-driver bundle content check pass.

This fixes stale chooser feedback only. An owner-reported Bluetooth timeout on
the A16 remains under investigation. The same new Pi image is owner-reported
connected from both iPad Pro apps; wired settings report both pedals online over
USB. No helper/pedal restart, preset write or app replacement was used to make
that observation. A16 app relaunch alone did not resolve the reported failure;
its Bluetooth reset result is still pending. Do not label the transport fixed
from the UI test.

## A16 connection lifecycle fix — iOS 1.0(60), November 30

The A16 trace showed successful bridge-information reads immediately followed
by app-initiated teardown; a completed attempt's timeout could also fire during
a newer attempt. Metadata deadlines now belong to a specific attempt and clear
when it completes. Identity resolution inspects each candidate once per lookup
and does not disconnect shared metadata links for another saved identity.
Stopping a client cancels its pending Bluetooth open; manual selection pauses
old automatic recovery and stops the old client before connecting the choice.
Failed selection retains the saved configuration for later recovery. Identity
verification, the single editor lease and no-replay guards remain in place.

Added `python3 scripts/test_bluetooth_lifecycle.py`: it compiles the real Swift
client against a CoreBluetooth test double. Cases cover an old deadline versus
a replacement attempt, a nonmatching lookup versus shared discovery metadata,
and stopping recovery during a manual choice. The retained pre-fix source fails
with a Bluetooth timeout after its first metadata request succeeded; all three
cases pass with the fix. This test uses no radio, network peer or pedal writes.

Validation: full iOS Release compile and current engine/one-driver content check,
signed A16 Release build, identity/Keychain group comparison with retained58,
complete current web asset comparison and Mac Swift compilation pass. Browser
and Python suites passed for the included chooser UI change. A16 normal build60
installed over the same bundle without uninstall/data reset. Actual A16 trace
opens the editor channel and remains free of the old timeout/teardown events;
owner confirms the live QC grid works. Original saved QC identity is unchanged.
Normal relaunch removed the opt-in diagnostic argument. The owner separately
confirmed that the A16 automatically returned to the live grid without selecting
the helper again.

Only the A16 installation was updated. Working iPad Pro, Pi/helper configuration,
Mac installation and all pedal presets/settings were left unchanged. The retained
full USB iPad58 installer and public TestFlight58 archive remain separate and
unchanged; this is not a new TestFlight submission or a new Pro USB qualification.

Troubleshooting builds can be launched with `--bluetooth-diagnostics` to save up
to120 recent connection-stage records in the local app container. Logging is off
on normal launch. It excludes helper names, addresses, identities, credentials,
raw traffic and pedal data. Private owner logs are not repository fixtures.

A16 owner development IPA60 was packaged from the same validated signed app and
mirrored to both owner Latest Version folders with complete SHA256 readbacks.
The prior full Pro58 IPA was retained. This does not alter the uploaded public
TestFlight58 build. Project generation now records the tested iOS build60.

## Full Pro build60 after an independent reflash — November 30

The owner independently flashed the same Pi candidate again. Its new per-install
identity differed from the earlier flash. Wired settings independently showed
both pedals online over USB. The Pro was still on QCPad58; its full USB-capable
build60 was compiled, fully signed/validated, and installed without uninstall or
reset. Bundle/Keychain identities match58, every current web asset is present,
and its USB driver executable is byte-identical to the retained tested driver10.
The complete native runtime/source closure remains present. No reduced A16 build
was installed on the Pro.

Actual Pro trace reads bridge metadata and opens the editor channel without the
old teardown. After selecting the current Pi entry, the owner confirmed the live
grid loads. The separate StadiumPad69 update also works; Android was reported
working again without an update. A16 was left unchanged on60. No Pi service,
configuration/image, pedal preset, global setting or firmware was changed here.

Full Pro60 owner development IPA was mirrored to both Latest Version folders with
complete SHA256 readbacks; old58 was retained privately. Public TestFlight58 is
unchanged. Both Pro apps remain in opt-in diagnostic mode during the owner's next
independent flash test; no normal relaunch is claimed during that walkthrough.
A new fresh-flash cycle across every device is still unqualified, as are the
original cold-boot USB-unavailable reports. Do not treat changed identity alone
as proof of every failure or claim a new Pro direct-USB hardware smoke.

## Independent fresh-flash connection cycle passed — November 30

After the Pro60/A16 recovery fix, the owner independently reflashed the same Pi
image, then explicitly confirmed all three test tablets discover the new Pi,
connect and load the live grid/controls. No client/helper change or card-writing
assistance was made by the agent during that walkthrough. This replaces the
previous pending fresh-cycle status for discovery and live connection. It is
owner-observed acceptance; it is not a new every-operation/write/transport smoke
or first-time name/Wi-Fi/SSH setup qualification. Installed apps remain unchanged.
