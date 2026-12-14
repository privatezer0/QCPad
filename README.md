## Direct USB iPad beta update — December13,2026

Apple has assigned QCPad's DriverKit and USB VendorID capabilities. Full iPad
1.1(66), retaining the native editor and scoped driver, has uploaded successfully
and is Processing in App Store Connect. It fixes build64's missing Python OpenSSL
privacy manifests. Public direct-USB availability and a TestFlight-installed USB
check are still pending; current public iPad builds use PedalBridge. iPhone1.1(62)
remains available through the existing TestFlight invitation using PedalBridge.
See [current TestFlight status](docs/TESTFLIGHT.md).

## iPhone build — 1.1 (62)

Uploaded to TestFlight and submitted to QCPad Public Beta on December 3, 2026.
Current Apple status: **Waiting for Review**. [Release record](docs/TESTFLIGHT.md).

QCPad now has a separate iPhone target with the full PedalBridge editor. The phone
keeps the iPad look and feature set with bottom Grid/Presets/Live/More navigation,
a swipeable four-row signal chain, focused block controls/model browsing, explicit
block moves and larger performance pads. Portrait and landscape are supported.
Direct full USB editing remains in the M-series iPad build; the phone uses
PedalBridge. Existing iPad installations and their full USB runtime are preserved.
See [iPhone guide and build instructions](docs/IPHONE.md) for operation, validation
and the distinction between development delivery and physical qualification.

# QCPad — current releases

The owner accepts the M-series iPad 1.0 (60), A16 iPad 1.0 (60), and Android
0.13.4-beta.1 (10) builds as ready for beta. The final repeated
Pi flash found the bridge on all three tablets; the preceding independent flash
connected and loaded live controls on all three tablets. [Beta delivery record](docs/BETA_DELIVERY.md).


**iOS 1.0 (60)** is approved in TestFlight and assigned to QCPad Public Beta.
[Submission details](docs/TESTFLIGHT.md). The TestFlight version
uses **PedalBridge on a Mac or Raspberry Pi**; direct iPad USB distribution is
waiting for Apple's DriverKit approval. Direct USB remains available in the full
development build on supported M-series iPads.

**Android 0.13.4-beta.1 (10)** is built with the current shared editor and pedal
engine. It remains versioned as beta; the owner has accepted it for beta testing after
the repeated Pi flash passed. Android supports direct USB and PedalBridge.
Package validation alone is not a hardware pass.

Preset import/export remains experimental. Export includes a text list of the
Captures and IRs a preset needs; those sounds must be transferred separately.
The independent 2-Track Looper remains disabled. See [current test results](TESTING.md).

The development notes below preserve earlier milestones and their limitations.

## iPad connection recovery — build54

Automatic mode tries direct USB first, then the remembered PedalBridge. If that
helper cannot reach your previously connected Quad Cortex, QCPad can find a
unique nearby helper with the same pedal. Your manual connection override stays
in control. Ordinary idle connection loss retries in the background; competing
editors or an interrupted edit still require review and OK. Interrupted edits
are never replayed. Android-native parity remains in progress.

## Create a split by dragging — development build50

Drag **+ SPLIT** from above a signal row onto the block you want to branch around.
The preview follows your finger. Release to add a split before that block and a
merge after it, then drag either visible endpoint to widen or shorten the path.
The parallel row must be available. Cancelling the drag leaves the preset alone.
Hold either endpoint to open **Delete split**; deleting the path keeps the blocks
and their settings. Tap **SPLIT / MIX** for detailed splitter and mixer settings.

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

## Latest update —0.13.3

Sliders now use a thick filled bar without circular handles. The Knobs/Sliders toggle sits in the upper-right of the control panel. An interrupted editor
connection shows an explanation and **OK — Reconnect**; close the official editor
before reconnecting. Mac USB/PedalBridge yield to locally running Cortex Control.
See [editor handoff](docs/EDITOR_HANDOFF.md) for remote-host limitations.

## Beta review and platform checks

QCPad0.12.1(36) is submitted to TestFlight external review: **Waiting for Review**.
iPad automatic reconnect/tone preservation and Android native-emulator checks
passed; physical Android and iPad touch qualification remain pending.
[Current results and limits](docs/PLATFORM_ACCEPTANCE36.md).

## Latest Apple host update — 0.12.1 (36)

Mac and iPad now reconnect to the remembered Bluetooth helper without requiring
a fresh advertisement. Live Mac→Pi→QC split/merge tests passed on a new spare;
all original effects, settings, scene and slots were verified restored.
[Mac build36 download](https://github.com/privatezer0/QCPad/releases/tag/v0.12.1-build36) ·
[Android code2 download](https://github.com/privatezer0/QCPad/releases/tag/v0.12.1) ·
[Hardware checks and limits](docs/SPLIT_DRAG_HARDWARE.md).

[Read the plain-language user guide](docs/USER_GUIDE.md).

## Split and merge touch dragging — QCPad0.12.1(35)

Grab either routing leg (or its visible junction handle) and drag horizontally to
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

![QCPad connection options](docs/Connection-Options.svg)
The bridge-only iPad App Store archive succeeds; **TestFlight upload is blocked**
until a QCPad App Store Connect app record is created in a signed-in account.
No build has been uploaded or approved in this increment.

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

## QCPad0.10.3(32) — red Amp and Capture borders

Amp and Neural Capture blocks now share the same red category border, including
selection and drag previews. Cab retains the distinct speaker/sound-waves symbol
from0.10.2. This is a palette-only change; no pedal/helper/settings changes.

## QCPad0.10.2(31) — distinct speaker symbol

Cab blocks now use an original side-profile speaker-and-sound-waves SVG instead
of a cabinet enclosure, distinguishing them from Amp and Capture equipment.
Original two-size icon previews inspected; existing three-size layout test passes.
This is artwork only: no helper/protocol, preset or pedal-control changes.

## QCPad0.10.1(30) — recognizable equipment icons

Original SVG drawings now distinguish amp heads, combo-amp Neural Captures,
speaker cabinets and a utility wrench. EQ, Looper, FX Loop, Wah and Synth have
their own symbols instead of falling back to Utility. Grid/drag silhouettes fill
more of the block; category colors and existing controls/gestures are retained.
No Neural DSP artwork was copied. No helper/protocol or pedal-setting changes.

Validation: both tablet-size icon sheets and actual grid previews inspected;
existing three-size layout and sync/touch checks pass. Signed iPad build30 is
installed; final on-device connection/layout and installer delivery recorded below.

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
**QCPad 0.7.0 (24)** offers a saved choice of **PedalBridge** or **Direct USB**.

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


## Public beta acceptance

Use the [beta acceptance checklist](docs/BETA_ACCEPTANCE.md) to record current-build
results for each supported platform and connection. Not run and Blocked remain open;
previous builds do not automatically qualify a release candidate.
