# Cortex Control parity audit

Reviewed 2026-11-27 08:40 PST. QCPad **0.4.3 (18)** source baseline `b1425d6`;
PedalBridge `b2f0092`. This is a documentation/source audit, not a new hardware
qualification or an implementation of the missing features. No pedal writes,
firmware updates, network changes or new app installation were performed.

QCPad is a working subset of the desktop editor, **not functional parity**.
Similar-looking buttons are insufficient evidence of matching behavior. Existing
low-level pyquadcortex methods also do not constitute a QCPad feature until the
UI, typed command boundary, validation and appropriate hardware tests exist.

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
[IR file format, limitations and transfer evidence](IR_FILES.md).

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

## Implementation progress — 0.5.0 (19)

Owner has now authorized the local backlog; Cortex Cloud/account services are excluded.
The first increment implements confirmed-edit undo/redo, switch/choice/number widgets,
Scene assignment, EXP ranges/removal, scene names/colors/copy/swap, global model search,
and nearest-empty Save As. These passed source/browser and scoped spare hardware
checks recorded in TESTING.md. Undo is bounded to tracked helper/preset edits; it is
not arbitrary historic undo or grouped undo for multi-message operations. Expression
bypass/calibration, full routing, Global EQ, clipboard, performance and librarian
workflows remain. The pinned inventory below describes the original0.4.3 audit and
must be read alongside this progress entry, not treated as the current implementation.

## Implementation progress — 0.5.1 (20)

Row gate/noise/bypass/input gain, output volume/pan, branch topology and connection
paths, splitter modes/controls and mixer level/pan/phase are now exposed. Output
Mute/Solo remain readonly after native confirmation failure. Global EQ has all five
band controls, graph editing, bypass, output level and both output-pair assignments.
Official installed editor model definitions supplied the unit ranges and taper;
actual sparse writes/full settings readback and restoration passed. Graph response
uses standard biquad math; internal QC DSP curve equivalence is not measured.
Physical I/O, full performance/clipboard/local librarian continue as outstanding.
Read TESTING.md for the actual on-device versus native qualification boundaries.

## Implementation progress — 0.5.2 (21)

Physical I/O modal now exposes supported input/return gains/impedance/type/ground
lift, output/send levels/mute/ground lift and pairing, headphone level and USB
level/headphone feed selection/dry-wet route. Typed sparse writes and whole-settings
restoration passed native tests; actual iPad headphone control path passed. The
master-volume assignment, headphone submix, global MIDI and expression calibration
remain separate gaps. No phantom-power activation was part of hardware testing.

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

## Sources and method

- [Neural DSP's current Quad Cortex 4.1.1 manual](https://neuraldsp.com/manual/quad-cortex), including **Cortex Control App**, The Grid, Parameter Editors, Virtual Device Presets, Expression Pedals, Gig View, Directory, I/O, MIDI and Device Settings.
- [Official CorOS/Cortex Control 4.1.0 release notes](https://neuraldsp.com/quad-cortex-updates/coros-and-cortex-control-4-1-0-are-now-available), especially Device Presets, dual footswitch functions, Favorites/Recents and multi-device management.
- Current shipped UI (`web/index.html`, `web/app.js`), normalized state (`companion/model.py`), command engine (`companion/backend.py`), native host and helper allowlists. Historical/unused code and vendored client methods are not counted as implemented app functionality.

Statuses: **Implemented** means a reachable current workflow, not universal hardware
qualification; **Partial** means a reachable subset or behavior mismatch;
**Missing** means no corresponding shipped workflow; **Unqualified** means source
exists but the required hardware proof is absent. Rows are feature families, not
an equal-weight completion score. Scene and library terms below follow the
manual; findings and priorities are this audit's source-based assessment.

## Feature inventory

| Area | Function | Status | Current QCPad finding | Evidence |
|---|---|---|---|---|
| Grid | Four-by-eight grid | Implemented | Current view renders 32 cells, occupied models and selection. | [web/app.js:65](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L65) |
| Grid | Model browsing and search | Partial | Live catalog and category browsing work. Search stays in the chosen category; typing at the category root forces AMP. | [web/app.js:82](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L82) |
| Grid | Category parity | Partial | Generic categorizer folds unrecognized families into UTILITY; no dedicated plugin, MORPH or IR Loader taxonomy. This does not prove the models themselves are absent. | [companion/model.py:6](https://github.com/privatezer0/QCPad/blob/b1425d6/companion/model.py#L6) |
| Grid | Model insertion, replacement and removal | Implemented | Typed model/remove operations are exposed; visible catalog membership and context are checked. | [companion/backend.py:131](https://github.com/privatezer0/QCPad/blob/b1425d6/companion/backend.py#L131) |
| Grid | Ordinary numeric parameters and bypass | Implemented | Paged numeric controls and bypass reach the checked backend. This is not every parameter type. | [web/app.js:87](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L87) |
| Grid | Dropdowns, switches and exact number entry | Partial | All exposed parameters render as continuous range inputs. Dynamic choice writes require integral indices; there are no proper choice widgets or model-parameter number entry. | [web/app.js:88](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L88) |
| Grid | Text/file parameters and specialized editors | Missing | String parameters are skipped. No dedicated cab microphone/IR, custom-device or Looper panel; generic knobs are not full editor parity. | [companion/model.py:29](https://github.com/privatezer0/QCPad/blob/b1425d6/companion/model.py#L29) |
| Grid | Single-block moves and swaps | Partial | Full same-row swaps are qualified. Exchanging across two different full rows still needs an empty cell. Multi-block moves and replace modifier are absent. | [companion/backend.py:160](https://github.com/privatezer0/QCPad/blob/b1425d6/companion/backend.py#L160) |
| Grid | Undo and redo | Missing | No user undo/redo commands or controls. Reverting a rejected preview is not native undo. | [web/app.js:20](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L20) |
| Grid | Block copy/paste and multi-selection | Missing | Selection holds one cell; there is no block clipboard or multi-selection workflow. | [web/app.js:64](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L64) |
| Grid | Pinned/favorite models and audition cycling | Missing | No pin/unpin or audition controls; model selection sends an immediate replacement command. | [web/app.js:82](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L82) |
| Routing | Input/output source selection | Partial | Per-row source/destination selectors are exposed. These do not edit the input gate or output strip. | [web/app.js:129](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L129) |
| Routing | Splitter and mixer editors | Missing | Normalized rows omit splitter/mixer data, and the grid has no split/mix tokens or parameter editors. Native moves can create a branch but cannot edit it through the UI. | [companion/model.py:45](https://github.com/privatezer0/QCPad/blob/b1425d6/companion/model.py#L45) |
| Routing | Input gate and lane output strips | Missing | No gate/gain or lane volume/pan/mute/solo editors. | [web/app.js:129](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L129) |
| Routing | Side-chain selection | Partial | Numeric/dynamic parameters may appear through the generic renderer; no dedicated source UI or visual connection representation. | [companion/model.py:34](https://github.com/privatezer0/QCPad/blob/b1425d6/companion/model.py#L34) |
| Scenes | Recall existing scenes | Implemented | A-H recalls, names/colors in Gig View and incoming active-scene state are exposed. | [web/app.js:63](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L63) |
| Scenes | Assign/unassign parameters to scenes | Missing | sceneMode is read into the view but there is no assignment operation or control. Existing scene data is not the ability to configure assignments. | [companion/model.py:41](https://github.com/privatezer0/QCPad/blob/b1425d6/companion/model.py#L41) |
| Scenes | Scene names, colors, copy and swap | Missing | Names/colors are displayed; no editing, copy or swap action is exposed. | [web/app.js:94](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L94) |
| Expression | Assignments, ranges and bypass behavior | Missing | No expression assignment/range/bypass editing UI or typed editor action. Preservation during a block move is not editing support. | [companion/backend.py:120](https://github.com/privatezer0/QCPad/blob/b1425d6/companion/backend.py#L120) |
| Expression | Calibration and position | Missing | No calibration workflow or live expression position display. | [web/index.html:9](https://github.com/privatezer0/QCPad/blob/b1425d6/web/index.html#L9) |
| Performance | Basic stomp assignments and toggling | Partial | Assign A-H and group bypass toggles exist. Unassign, custom stomp names, momentary behavior and actual footswitch-event emulation are not exposed. | [web/app.js:107](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L107) |
| Performance | Secondary/dual footswitch functions | Missing | The current stomp handler only sends bypass changes for associated blocks; it cannot independently trigger secondary actions such as Freeze. | [web/app.js:109](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L109) |
| Performance | Mode configuration and HYBRID | Missing | Can request Preset/Scene/Stomp slots but cannot configure the cycle, reorder it or split footswitch rows into performance HYBRID modes. This is unrelated to StadiumPad transport Hybrid. | [companion/backend.py:225](https://github.com/privatezer0/QCPad/blob/b1425d6/companion/backend.py#L225) |
| Performance | Gig View | Partial | Preset/scene/stomp surfaces work. No scene/stomp customization, adjacent-bank controls, hybrid layout or embedded editor shortcuts. | [web/app.js:94](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L94) |
| Utilities | Tuner | Partial | On/off exists; note/cents/needle, reference, input and mute controls are not wired to UI. The engine has a tunerState reader, so do not declare telemetry impossible. | [web/index.html:20](https://github.com/privatezer0/QCPad/blob/b1425d6/web/index.html#L20) |
| Utilities | Tempo and metronome | Partial | BPM entry and tap exist. No global/preset mode, metronome start, level, pan, sound, meter, subdivisions or routing controls. | [web/index.html:22](https://github.com/privatezer0/QCPad/blob/b1425d6/web/index.html#L22) |
| Utilities | Preset MIDI Out | Missing | The footer Preferences button is connection setup, not a MIDI editor. No preset-load or footswitch MIDI message editor is exposed. | [web/app.js:139](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L139) |
| Utilities | CPU and audio metering | Missing | No CPU view or live input/output/GR meters. Meter and grMeter parameter types are explicitly skipped. | [companion/model.py:33](https://github.com/privatezer0/QCPad/blob/b1425d6/companion/model.py#L33) |
| Utilities | Master volume | Missing | No master level or output-assignment controller. | [web/index.html:8](https://github.com/privatezer0/QCPad/blob/b1425d6/web/index.html#L8) |
| Utilities | Global I/O | Missing | The I/O dialog only offers row routing. No physical gains, impedance, phantom, ground lift, pairing, USB/phones routing or MIDI global settings. | [web/app.js:137](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L137) |
| Utilities | Global EQ | Missing | No Global EQ UI or typed write operation. The UI explicitly says it is not included. | [web/app.js:137](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L137) |
| Utilities | Looper X | Missing | A model may appear and expose ordinary parameters, but record/play/overdub/undo/reverse/transport and assignment UI are absent. | [web/app.js:87](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L87) |
| Library | Preset browsing and recall | Implemented | Existing directory entries can be searched within a folder and recalled. This is not a full librarian. | [web/app.js:89](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L89) |
| Library | Save and Save As | Partial | Current overwrite and empty-slot Save As exist. The form defaults to fixed 32H, not the nearest empty slot, and has no graphical slot chooser. | [web/app.js:134](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L134) |
| Library | New blank preset | Missing | No clear/new-blank operation. Save As copies the current live grid. | [web/app.js:134](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L134) |
| Library | Directory item operations | Missing | No independent preset metadata editor, contextual rename/delete/move/swap/bulk duplicate actions. A loaded preset can still be renamed/copied through Save/Save As. | [web/app.js:89](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L89) |
| Library | Setlist and folder management | Missing | Existing folders can be selected. No create/rename/delete/nested-folder management or default save-destination controls. | [web/app.js:89](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L89) |
| Library | Full directory categories and sorting | Missing | No dedicated preset/capture/IR/plugin tabs, author/date sorting, library filters or recent searches. | [web/app.js:89](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L89) |
| Library | Favorites and Recents | Missing | No item favorites/recent browser or management actions. | [web/index.html:7](https://github.com/privatezer0/QCPad/blob/b1425d6/web/index.html#L7) |
| Library | Existing Neural Capture loading | Partial | An existing capture list can be fetched and a key loaded. No metadata editing, directory management, import/export or V1/V2-specific library UI. | [web/app.js:84](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L84) |
| Library | IR library and loading | Missing | No IR browser, WAV importer, slot selector or string/file control to replace an IR. Having the IR Loader model in a catalog is insufficient. | [companion/model.py:29](https://github.com/privatezer0/QCPad/blob/b1425d6/companion/model.py#L29) |
| Library | Virtual Device Presets and defaults | Missing | No factory/user device-preset list, audition, save, overwrite, rename, delete or default selection. I/O and EQ presets are also absent. | [web/app.js:82](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L82) |
| Library | Plugin preset transfer | Missing | No XML/file import workflow or associated IR transfer. Existing licensed model visibility through the catalog is separate. | [ios/App.swift:103](https://github.com/privatezer0/QCPad/blob/b1425d6/ios/App.swift#L103) |
| Library | Backup manager and restore | Missing | Private pre-edit native snapshots exist in the helper; these are not a complete user-accessible device backup/restore manager. | [companion/backend.py:120](https://github.com/privatezer0/QCPad/blob/b1425d6/companion/backend.py#L120) |
| Device | QC system and performance settings | Missing | No pedal Wi-Fi, brightness, storage, MIDI settings, global cab/IR bypass, scene bypass behavior, hold timing or device-name editors. Pi Wi-Fi settings configure the helper, not QC. | [web/app.js:138](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L138) |
| Device | Multiple pedals on one helper | Missing | Choosing a helper is supported, but the QC adapter requires exactly one matching QC device on that helper. No multi-QC/mini switcher. | [helper:55](https://github.com/privatezer0/PedalBridge/blob/b2f0092/pedalbridge/quad_cortex.py#L55) |
| Device | Cortex Cloud and account workflows | Missing | No account authentication, cloud library transfer or cloud backups. | [web/app.js:130](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L130) |
| Device | New Neural Capture V1/V2 | Missing | No calibration/training/A-B/save workflow; existing-capture selection is distinct. V2 also involves account/cloud services. | [web/app.js:130](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L130) |
| Device | Firmware and support tools | Missing | No USB firmware updater, device report sender or QC diagnostics UI. No such operations were attempted in this audit. | [web/app.js:130](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L130) |
| Interaction | Pedal/tablet selected editor follow | Partial | Edited-block detection can focus a single changed block. select only updates the helper selection; it does not tell QC to open that editor. Pure pedal UI-only selection remains unresolved. | [companion/backend.py:129](https://github.com/privatezer0/QCPad/blob/b1425d6/companion/backend.py#L129) |
| Interaction | External keyboard shortcuts | Missing | No command-key/grid-navigation bindings in the WKWebView or native host. | [web/app.js:151](https://github.com/privatezer0/QCPad/blob/b1425d6/web/app.js#L151) |
| Transport | Direct iPad full editing | Unqualified | Bundled engine/driver and saved mode exist. Actual direct-iPad USB full-edit qualification remains pending; Pi/BLE results do not qualify it. | [README.md:20](https://github.com/privatezer0/QCPad/blob/b1425d6/README.md#L20) |

## Findings requiring accurate UI wording

1. The **I/O** button currently means row input/output selection, not the full pedal I/O page.
2. **Tuner** currently means activate/deactivate on the pedal, not a live tablet tuner. Its dialog overstates the protocol limitation: `tunerState` exists in the engine/helper, but no UI consumer or measured pitch-readout qualification exists.
3. **Stomps** currently sends bypass changes, not general footswitch press/release events or all secondary/momentary functions.
4. Parameter `options` and `sceneMode` reach the normalized view, but the renderer uses sliders and supplies no scene-assignment control. Data preservation during moving blocks must not be described as assignment editing support.
5. The directory supports existing preset selection and Save As, not full content management. Private automatic recovery snapshots are not full device backups.
6. The footswitch mode slot selector is not a mode-layout editor. Native configured slot meaning must be respected when adding Hybrid support.

## What can build on existing protocol code

These are **candidate starting points, not new hardware qualification**. Verified
that the named methods exist in the currently vendored client. Keep the typed
helper API narrow; each addition needs its own validation and readback.

| Gap | Existing client entry points | Remaining work |
|---|---|---|
| Undo/redo | `undo`, `redo` | UI, state refresh/context handling and real spare tests. |
| Scene configuration | `copy_scene`, `set_scene_label`, `set_scene_color`, `set_param_scene_mode` | Editors, copy/swap semantics, assignment UI and verification. |
| Expression | `set_expression`, `set_expression_bypass` | Range/bypass editors; calibration remains separate. |
| Gate/output/mixer | `set_param` with `LaneInput`, `LaneOutput`, `Mixer`; `set_split` | Rich normalized state, graphical routing and routing-preservation tests. Do not assume every splitter write shape works. |
| Global EQ | `set_global_eq`, `set_global_eq_output`, `set_global_eq_bypassed` | Graph/controls, output targets and real readback. |
| Global I/O/master | `set_input_port`, `set_output_port`, `set_usb_port`, `set_output_pairing`, `set_master_volume` | Exact unit conversions, endpoint controls and explicit output readback. |
| Tempo/metronome | `set_tempo_mode`, `set_metronome_running`, `set_metronome_volume`, `set_metronome_sound`, `set_metronome_routing`, `set_time_signature` | Proper menu and tested global/preset behavior. |
| MIDI/footswitch configuration | `set_midi_out`, `set_preset_load_midi_out`, `set_stomp_momentary`, `set_stomp_label`, `clear_stomp_assignment`, `set_mode_cycle` | Editors, native mode/press semantics, dual-function research and tests. |
| Libraries | `list_irs`, `set_ir`, `favorites`, `recents`, `copy_preset`, `move_preset`, `delete_preset` | Browsers, file workflows and narrowly scoped item operations. |
| Tuner | Engine/helper `tunerState`; client `tuner`, `set_tuner_input`, `set_tuner_reference`, `set_tuner_mute` | Measure actual note/cents data and cadence before implementing a needle. |

Block clipboard, the new device-preset workflow, capture/file uploads, full backup
restore and account-dependent services need additional end-to-end investigation;
method-name presence must not be treated as proof of usable support.

## Recommended implementation order

1. **Daily editing foundations:** native undo/redo; correct dropdowns/switches and number entry; single-block clipboard; clearer selection-follow status; nearest-empty Save As chooser.
2. **Complete tone editing:** scene assignment/metadata/copy/swap, expression assignments, splitter/mixer/gate/output editors, Global EQ and physical I/O/master controls.
3. **Performance parity:** configurable stomps including secondary/momentary actions, mode layouts, bank navigation, usable tuner, metronome and Looper controls.
4. **Librarian parity:** item/setlist organization, IR/capture browsers and transfer, Device Presets/defaults, Favorites/Recents and user-accessible backups.
5. **Separate host/service work:** multiple QC devices per helper, plugin transfer/account workflows, capture creation and firmware/support services. Account/license operations are not replaceable by UI imitation.

Desktop-only window resizing and computer driver/DAW setup are platform adaptations,
not equivalent missing tablet tone-editing controls. The manual is the reference
for behavior, not a requirement to copy desktop keyboard/mouse gestures literally.

The audit was initially documentation-only. On 2026-11-27 the owner authorized
implementing the local backlog, testing on spares, installing and publishing tested
increments; Cortex Cloud/account services are excluded. Existing saved-preset
protection, global-state restoration, typed APIs and spare-only write rules apply.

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
