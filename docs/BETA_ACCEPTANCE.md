# QCPad Public Beta Acceptance Checklist

Use this as the release-candidate acceptance record for QCPad, StadiumPad and PedalBridge. macOS coverage includes both client apps and the Mac helper. Test on the actual iPad Pro, regular iPad, 8-inch Android tablet, 12-inch Android tablet, Mac and physical Pi 5 that the beta will support.

Automatic is the default: direct USB first; without USB, StadiumPad offers Wi-Fi or PedalBridge and QCPad tries its saved PedalBridge. A deliberate manual choice in Connection Setup overrides Automatic and must survive relaunch. QCPad has no direct QC Wi-Fi or Stadium-style Hybrid mode.

Every case below starts Not run for this candidate. Existing test reports may be linked as supporting evidence but do not turn a different build/device/route into a current pass. This is a plan, not a declaration that the beta is ready.

## How to run and record results

Statuses: Not run, Pass, Fail, Blocked, or N/A. N/A requires a reason tied to the published feature/compatibility table. Blocked is not Pass. Each completed run must record test ID, route ID, actual build versions, pedal firmware, OS/device, tester/date, observed result, issue/evidence link and restoration result. Keep raw pedal backups and private identifiers outside public repositories.

P0: must pass for every advertised applicable feature/route before public beta. P1: fix or explicitly review and accept with a documented limitation. Every claimed transport is mandatory. An unapproved DriverKit distribution entitlement, an unusable core route, data loss, stuck recording/mute/solo, or failure to preserve the original tone blocks that claim/release.

Start with read-only connection and UI checks. Then use owner-authorized newly verified empty spares, a private saved/live backup and a verified restore path. Do not run global, mixer, looper or file-write tests against existing owner content. Hardware changes during a run invalidate stale client context; never retry an uncertain write automatically.

For every route configuration, run CON, the relevant editing/mixer checks, applicable PL checks, and REL restoration/reliability checks. Run the complete feature packs on direct USB and Full PedalBridge for every advertised client platform and both helper hosts. Test Hybrid editing plus its Matrix path and fallback explicitly. Unsupported features are tested for honest disabling, not invented functionality. Record multiple executions per case rather than overwriting a pass from another route.

Official-editor takeover applies when the pedal shares a Mac with the helper or Mac client. For direct tablet USB, physically moving the cable is a disconnect/reconnect test, not simultaneous ownership. A Pi cannot infer that an editor is open on an unrelated Mac and must not claim it did. Keep listening volume low for mixer/global/looper checks.

Suggested order: distribution/install and read-only routes; core controls on spares; structural edits and undo/redo; files/librarian; scenes/performance; Matrix/globals/loopers with full restore; official-editor takeover; failure/reconnect; long-run latency/soak; final signed-package repeat and sign-off.

## Release gates still requiring verification

Current release gates to carry forward: Apple DriverKit distribution request has been submitted for QCPad but approval and a distributed direct-USB installation still require verification. 2-Track Looper stays disabled. Current USB-first/manual-override changes require final installed-build route checks. Mac signed-package privacy/connection acceptance, actual Pi clean-image first boot/setup/radios and all untested platform/route combinations stay open until their run records pass. A successful development install, emulator run or CLI connection does not close these distribution/hardware gates.

## Connection configurations

| Run | Client | Connection | Helper | Pedal upstream | Matrix | Result |
| --- | --- | --- | --- | --- | --- | --- |
| Q01 | M-series iPad Pro | Direct USB | None | QC USB | N/A | Not run |
| Q02 | Regular non-M-series iPad | Direct USB negative check | None | QC USB | N/A | Not run |
| Q03 | M-series iPad Pro | Full PedalBridge Bluetooth | Mac | QC USB | N/A | Not run |
| Q04 | M-series iPad Pro | Full PedalBridge Bluetooth | Pi 5 | QC USB | N/A | Not run |
| Q05 | Regular iPad | Full PedalBridge Bluetooth | Mac | QC USB | N/A | Not run |
| Q06 | Regular iPad | Full PedalBridge Bluetooth | Pi 5 | QC USB | N/A | Not run |
| Q07 | 8-inch Android | Direct USB | None | QC USB | N/A | Not run |
| Q08 | 8-inch Android | Full PedalBridge Bluetooth | Mac | QC USB | N/A | Not run |
| Q09 | 8-inch Android | Full PedalBridge Bluetooth | Pi 5 | QC USB | N/A | Not run |
| Q10 | 12-inch Android | Direct USB | None | QC USB | N/A | Not run |
| Q11 | 12-inch Android | Full PedalBridge Bluetooth | Mac | QC USB | N/A | Not run |
| Q12 | 12-inch Android | Full PedalBridge Bluetooth | Pi 5 | QC USB | N/A | Not run |
| Q13 | Apple Silicon Mac | Direct USB | None | QC USB | N/A | Not run |
| Q14 | Apple Silicon Mac | Full PedalBridge Bluetooth | Mac | QC USB | N/A | Not run |
| Q15 | Apple Silicon Mac | Full PedalBridge Bluetooth | Pi 5 | QC USB | N/A | Not run |

For QCPad, non-M-series direct USB is a negative compatibility check. A Mac client connecting by Bluetooth to a Mac helper means two separate Macs. Repeat supported Mac tests for any additional architecture/OS advertised. Legacy LAN-helper paths are additional configurations only if retained and advertised.

## Connection selection and recovery

Both apps on iOS, Android and macOS. Repeat on every supported route.

| ID | Priority | Do this | Pass means | Result |
| --- | --- | --- | --- | --- |
| CON-01 | P0 | First launch with the intended pedal already plugged directly into the client by USB. | Automatic selects direct USB; the correct live preset appears; no wireless chooser or preset write occurs. | Not run |
| CON-02 | P0 | Launch without a direct USB cable. | StadiumPad asks Wi-Fi or PedalBridge. QCPad tries its saved PedalBridge; if none is saved, it offers nearby helpers. | Not run |
| CON-03 | P0 | Restart the app with an old remembered wireless route and a direct USB cable attached. | Automatic respects the attached pedal. Old wireless settings remain available but do not override Automatic. | Not run |
| CON-04 | P0 | Force a manual route in Connection Setup while USB is attached. | The selected route stays selected through polling, foregrounding and relaunch; automatic detection does not fight the override. | Not run |
| CON-05 | P0 | Return from a manual override to Automatic. | USB takes precedence again if attached. Without USB, the documented wireless choice or saved-helper behavior resumes. | Not run |
| CON-06 | P0 | Attach USB while using wireless in Automatic; repeat during a parameter edit. | Switch after the in-flight edit settles; no half-applied edit, duplicate command, replay or change to a different pedal. | Not run |
| CON-07 | P0 | Unplug USB while idle, while dragging a control and while a write is awaiting confirmation. | Controls stop accepting stale edits. Clear recovery appears. No uncertain write is resent over the fallback route. | Not run |
| CON-08 | P0 | Use a charge-only cable, loose adapter, unpowered pedal or unsupported USB hub. | No false Connected badge; message names practical cable/power/driver checks and offers usable settings. | Not run |
| CON-09 | P0 | Connect an unrelated audio/MIDI device; connect two matching pedals. | Unrelated USB does not win. Multiple matching pedals require an explicit choice or a clear ambiguity message; no guessing. | Not run |
| CON-10 | P0 | Choose between two or three PedalBridge installations. | Names distinguish them; only the selected helper controls the pedal. Each app remembers its own helper. | Not run |
| CON-11 | P0 | Close and reopen after a successful helper connection; restart tablet Bluetooth and the helper. | Saved helper reconnects without routine settings dialogs or repeated system pairing prompts. | Not run |
| CON-12 | P0 | Let the helper restart or disappear during an edit, then return. | Fresh session and current pedal state replace stale state. Pending edits are cancelled, never replayed. | Not run |
| CON-13 | P0 | Connect the wrong pedal or replace the pedal behind the selected helper. | Identity mismatch ends the old session; edits remain disabled until a fresh verified connection. | Not run |
| CON-14 | P0 | Open the official desktop editor while the app owns the same physical pedal. | Official editor can take ownership; app releases gracefully and explains the conflict in plain English. | Not run |
| CON-15 | P0 | Close the official editor and tap OK to reconnect. | One fresh connection succeeds; no retry storm, stale edit replay or repeated misleading dialog. | Not run |
| CON-16 | P1 | Turn Bluetooth off or deny Bluetooth access; deny local-network access. | Message identifies the permission or radio needed for the selected route; direct USB remains usable where supported. | Not run |
| CON-17 | P1 | Background, lock, unlock and resume the client; sleep and wake the Mac. | Connection recovers or offers a clear reconnect; session/preset/scene indicators are accurate; no duplicate workers. | Not run |
| CON-18 | P1 | Change Wi-Fi networks or leave the home network while using a Bluetooth helper. | Bluetooth control continues when the pedal is USB-connected to the helper; home internet loss alone is not reported as pedal USB loss. | Not run |
| CON-19 | P1 | Run QCPad and StadiumPad together, using one helper and then separate helpers. | Independent target selection and leases; one app does not steal the other pedal or mix its state. | Not run |
| CON-20 | P1 | Connect two clients to the same pedal through one helper. | Ownership policy is clear. The second client receives an understandable busy response; no competing writes or accidental lease theft. | Not run |
| CON-21 | P1 | Read every connection badge before, during and after route changes. | USB, Wi-Fi, Full PedalBridge, Hybrid or No connection matches the route actually in use; no stale success badge. | Not run |
| CON-22 | P1 | Dismiss a connection error and open Settings instead of reconnecting. | User can change route or cancel; no modal loop or forced login/pairing-link workflow. | Not run |

## QCPad grid models and controls

QCPad iOS, Android and macOS; direct USB and each advertised PedalBridge host.

| ID | Priority | Do this | Pass means | Result |
| --- | --- | --- | --- | --- |
| QC-01 | P0 | Open several factory/user presets, including a dense four-row preset. | Correct bank, slot, name, scene, dirty state and all blocks appear; loading never saves the previous tone. | Not run |
| QC-02 | P0 | Change presets on the QC and in the app in both directions. | Both follow the selected preset; late old replies do not restore the previous preset. | Not run |
| QC-03 | P1 | Tap a block, tap it again, and select another block. | Controls open, close and switch predictably; model sidebar collapses when nothing is selected; no Android flashing/disappearing panel. | Not run |
| QC-04 | P1 | Open a model category, go back to all categories and choose a replacement. | Back arrow is clear; category/model lists are complete; replacement confirmation targets the selected block only. | Not run |
| QC-05 | P0 | Add and replace amp, cab, utility, modulation, delay and reverb blocks on a spare. | Correct native models and defaults appear; every unrelated block and setting remains intact. | Not run |
| QC-06 | P0 | Select an existing Capture block and load another existing Capture. | All available library pages can be browsed/searched; chosen Capture loads; unrelated controls and files are preserved. | Not run |
| QC-07 | P1 | Browse Captures of every supported library/version/folder type. | No missing pages, stale search results, duplicate entries or accidental capture creation. | Not run |
| QC-08 | P0 | Use a long press for Delete/Replace, then try a normal tap and a drag. | Context menu and dragging coexist; no text selection; Delete affects only the chosen spare block. | Not run |
| QC-09 | P0 | Drag a block into empty and occupied cells, including a completely full row. | Native destination matches; no effect, routing, scene value or assignment is lost; unavailable moves explain why. | Not run |
| QC-10 | P0 | Move blocks across supported rows and across split branches. | Only valid destinations are accepted; routing and block settings survive exactly; unsupported moves make no change. | Not run |
| QC-11 | P1 | Drag quickly, release outside the grid and cancel a gesture. | Icons follow the finger immediately; no accidental delete, duplicate move, stranded ghost or late jump. | Not run |
| QC-12 | P0 | Adjust several parameters with knobs, then with sliders, including limits and discrete values. | Native readback agrees; correct units/range/steps; no jump on touch; immediate local feedback. | Not run |
| QC-13 | P1 | Toggle knobs/sliders, reopen controls and relaunch. | Choice persists; QCPad selector stays upper right; sliders are easy to grab and all labels fit. | Not run |
| QC-14 | P0 | Edit two parameters quickly and change scene/model before the replies arrive. | Latest intended values win only in their original context; old values never land in another model, preset or scene. | Not run |
| QC-15 | P0 | Toggle block bypass locally and on the pedal. | Native bypass, grid dimming and control state agree; bypassed blocks remain readable. | Not run |
| QC-16 | P0 | Undo all parameter, bypass, model, add/delete, block-move and split edits back to load/save. | Every step restores exact native tone/routing/assignments; history does not stop at structural edits. | Not run |
| QC-17 | P0 | Redo the entire undo chain; make a new edit after undo. | Redo restores the same states; a new edit clears the abandoned redo branch; unavailable buttons are visibly disabled. | Not run |
| QC-18 | P0 | Save a spare, continue editing, undo, reload and restart the app. | Saved bytes are correct; save/load history boundaries are consistent; no undo crosses into an unrelated preset. | Not run |
| QC-19 | P1 | Compare displayed inputs, outputs, split lines, bank/letter, preset heading and icons with the pedal. | Readable I/O tiles, valid plus signs, dim unavailable inputs, lines aligned to block boundaries, distinct amp/cab/Capture icons. | Not run |

## QCPad routing scenes and performance

QCPad on each supported client. Use backed-up globals and newly verified spare presets.

| ID | Priority | Do this | Pass means | Result |
| --- | --- | --- | --- | --- |
| QCP-01 | P0 | Create, edit and remove supported split/mixer branches. | Correct native positions, levels/pans/modes and branch connections; no silent changes to neighboring blocks. | Not run |
| QCP-02 | P0 | Grab split and merge lines with touch/mouse and move them through all valid boundaries. | Line tracks the gesture and lands at the native boundary before/after the intended block; preserves both branches. | Not run |
| QCP-03 | P0 | Drag a split while a row is full; cancel; undo and redo. | All effects/settings survive; invalid destinations reject cleanly; undo/redo exactly restores routing. | Not run |
| QCP-04 | P0 | Edit valid row inputs and outputs; inspect unused and split-reserved row inputs. | Available endpoints can be added; reserved endpoints show disabled plus signs, not misleading None values. | Not run |
| QCP-05 | P0 | Switch through A-H scenes on the pedal and in the app. | Correct scene and values follow both ways; active color is unmistakable; no unintended save. | Not run |
| QCP-06 | P0 | Enable/disable a block following scene changes; edit scene-specific parameters and bypass. | Following behavior matches QC; excluded blocks retain their intended settings through scene switches. | Not run |
| QCP-07 | P0 | Edit/copy/swap scene names, colors and data on a spare. | Only intended scene data changes; source/destination are clear; undo/redo preserves all other scenes. | Not run |
| QCP-08 | P0 | Assign/unassign expression and stomp controls; test range endpoints and scene interaction. | Correct native assignment, ranges and on/off behavior; no unrelated assignment is removed. | Not run |
| QCP-09 | P1 | Open Grid, Scenes, Stomps and Gig View; change preset banks and active scenes. | All surfaces show the same current state; readable bank/letter/name and bright active cards; top controls remain accessible. | Not run |
| QCP-10 | P0 | Activate a mixed bypass stomp group twice. | Intended group toggles correctly on both pedal and app; no stuck or partially stale buttons. | Not run |
| QCP-11 | P0 | Open Tuner, turn it off, navigate away and reconnect. | Activation/muting follows supported native behavior; exit is predictable; no stuck tuner or false pitch display. | Not run |
| QCP-12 | P0 | Change tempo and tap tempo; edit sync/division where supported. | Native BPM and beat divisions agree; taps are bounded; no queued stale taps after reconnect. | Not run |
| QCP-13 | P0 | Open and adjust supported global EQ and physical I/O controls. | Native readback confirms only requested fields; exact original globals restored after testing. | Not run |
| QCP-14 | P1 | Open expression calibration with and without an attached pedal; test only the supported workflow. | Missing hardware disables unsafe actions; valid calibration is clearly guided; unsupported save is not presented as working. | Not run |
| QCP-15 | P0 | Use a new Looper X spare: record, play/stop, overdub, undo/redo, half speed and reverse. | Audio/loop state follows each command exactly; app and QC agree; original Looper X and existing loop settings are untouched. | Not run |
| QCP-16 | P0 | Test Looper X Punch, momentary press/release, quantize and duplicate/one-shot where enabled. | Release/cancel/background never leaves recording latched; displayed loop length/progress/state is accurate. | Not run |
| QCP-17 | P0 | Select a 2-Track Looper block and inspect its controls. | 2-Track editing remains explicitly disabled while unqualified; no experimental transport write can be triggered. | Not run |
| QCP-18 | P1 | Open a block on the physical QC and inspect the app, and vice versa. | Record exactly which screen-selection sync is supported. Do not claim pedal-only block opening mirrors if native messages are unavailable. | Not run |

## QCPad librarian files and clipboard

QCPad on all three platforms. Test transfers using disposable test files and empty verified destinations.

| ID | Priority | Do this | Pass means | Result |
| --- | --- | --- | --- | --- |
| QCL-01 | P0 | Copy/paste a block with parameters, scene settings and assignments. | Paste targets the selected empty/confirmed cell; all supported settings survive; stale clipboard context cannot overwrite a different block. | Not run |
| QCL-02 | P0 | Copy a preset to an empty slot and compare native contents. | Exact tone/routing/scene/controller data retained; source unchanged; no overwrite of an occupied destination. | Not run |
| QCL-03 | P0 | Rename and move a spare preset between supported folders. | Correct entry, slot and directory updates; current tone is not silently replaced or saved. | Not run |
| QCL-04 | P1 | Create/rename allowed folders and toggle favorites; search and refresh long libraries. | Names/order/pages remain accurate after relaunch and on the pedal; protected folders are handled clearly. | Not run |
| QCL-05 | P0 | Delete a spare preset or empty spare folder; cancel before confirming. | Only confirmed disposable destination is deleted; cancel changes nothing; protected/nonempty folders are not silently removed. | Not run |
| QCL-06 | P0 | Bulk rename/copy/move/delete prepared spares; preview, cancel and stop mid-batch. | Exact target list shown; stop waits for the current action; accurate partial results; uncertain steps never replay. | Not run |
| QCL-07 | P0 | Export an individual preset using Files/Save As; cancel, repeat and use an existing filename. | Readable valid file, sensible name/extension, explicit replacement behavior and no changes to the live pedal. | Not run |
| QCL-08 | P0 | Import the exported preset into a different verified empty slot. | Preview identifies the tone; all native settings match; the source slot and existing presets stay untouched. | Not run |
| QCL-09 | P0 | Cross-import between iPad, Android and Mac QCPad, using both Mac and Pi helpers. | Equivalent exported native contents load correctly; context, limits and empty-slot protection remain enforced. | Not run |
| QCL-10 | P1 | Try QCPad exports in Cortex Control and official exports in QCPad only if compatibility is advertised. | Verify the actual file format and full native result; otherwise show/document incompatibility rather than claiming support. | Not run |
| QCL-11 | P0 | Import truncated, oversized, corrupt or wrong-format preset files; disconnect mid-import. | Clear error; no partial overwrite, no retry after an uncertain write; recover from current native state. | Not run |
| QCL-12 | P0 | Export a preset referencing Captures and IRs; read its dependency text note. | Lists exact referenced names/identifiers and what must be installed separately; never claims assets were bundled when they were not. | Not run |
| QCL-13 | P0 | Import that preset on a pedal/helper missing its Capture or IR references. | Missing dependencies are identified; references are not silently replaced with unrelated files. | Not run |
| QCL-14 | P0 | Import a supported mono 48 kHz test IR WAV and assign it on a spare. | IR transfer is confirmed, library/assignment match, original WAV retained, live unrelated tone and existing files unchanged. | Not run |
| QCL-15 | P0 | Reject stereo/wrong-rate/truncated/oversized IR files; unplug USB during transfer. | Clear supported-format/recovery guidance; no fake success, no repeated transfer or partial destructive retry. | Not run |
| QCL-16 | P0 | Export a QCPad-retained original WAV and compare its checksum. | Exported source bytes match. An IR whose source is not retained has an honest unavailable explanation, not fabricated audio. | Not run |
| QCL-17 | P0 | Move/copy existing Capture library entries and select them in blocks. | Folders/pages and block references remain valid; no capture recording, deletion or overwrite of existing files. | Not run |
| QCL-18 | P1 | Cancel file pickers/share sheets; deny filesystem access; use a disposable unwritable/full test destination. | Return safely to the app; explain unsaved export or failed import; no misleading success or preset change. | Not run |

## Client platform checks

Both apps, each advertised operating system and supported device size.

| ID | Priority | Do this | Pass means | Result |
| --- | --- | --- | --- | --- |
| PL-01 | P0 | Install/update from the same package a beta tester will receive, without developer tools. | Launch and all advertised transports work; update preserves preferences and data; distribution build contains required modules. | Not run |
| PL-02 | P0 | Install QCPad direct USB on an M-series iPad through the intended distribution channel. | Apple USB distribution entitlement/profile includes the required driver; enabled driver actually attaches and reads the pedal. | Not run |
| PL-03 | P0 | Use QCPad on a regular non-M-series iPad. | Direct USB restriction is clearly explained; PedalBridge remains functional; no request to enable a nonexistent usable driver. | Not run |
| PL-04 | P1 | First launch/denial/recovery for iPad Bluetooth and Local Network permissions; driver disabled/re-enabled. | Only needed permission is requested; messages point to the right app/system setting and recover without reinstalling. | Not run |
| PL-05 | P1 | Run on iPad Pro and regular iPad in every advertised orientation/window size. | All controls/popups fit safe areas; touch targets readable; supported landscape policy holds; no clipped parameter panel. | Not run |
| PL-06 | P0 | Android direct USB grant/deny/replug, app background/return and default USB-app selection. | Permission result is handled without a blank/stuck screen, repeated prompt loop or wrong interface claim. | Not run |
| PL-07 | P1 | Android Bluetooth/Nearby Devices and applicable discovery permissions: allow, deny, revoke, re-enable. | Clear recovery; no unnecessary location requirement on OS versions that do not require it; settings return safely. | Not run |
| PL-08 | P1 | Use both the 8-inch Android tablet and the 12-inch TCL. | Identical feature access; readable grid and controls; menus, file pickers and preferences fit and scroll only where needed. | Not run |
| PL-09 | P1 | Android long press, drag, back button, outside-popup tap and rotation/landscape handling. | No text-selection interference, accidental exit, stuck gestures or hidden navigation controls. | Not run |
| PL-10 | P0 | Mac fresh install/update on each advertised CPU/OS version. | Correct architecture and minimum OS; no claim of Intel support from an Apple Silicon-only build. | Not run |
| PL-11 | P1 | Mac resize/fullscreen, mouse/trackpad dragging, keyboard focus and file dialogs. | Grid and parameter layouts remain usable; sliders/knobs work with pointer input; no clipped menus or inaccessible save controls. | Not run |
| PL-12 | P0 | Mac deny/allow Bluetooth and Local Network privacy permissions. | Actual signed app is permitted and connects; CLI connectivity alone is not accepted as evidence. | Not run |
| PL-13 | P1 | Keep clients foreground for an hour; background/lock them and return. | Foreground stays awake as requested; background behavior is appropriate; no battery, timer or connection leak. | Not run |
| PL-14 | P0 | Record baseline audio settings, then use every advertised connection and controls. | Studio default input/output, sample rate, microphone gain and other music apps remain unchanged; no audio interface disruption. | Not run |
| PL-15 | P1 | Use large text/display scaling, VoiceOver/TalkBack where available, low contrast conditions and touch-only input. | Critical labels, active states, dialogs and primary controls remain understandable; no reliance on color alone. | Not run |

## Latency reliability and final release

All products and every advertised platform/route; use final signed distribution artifacts.

| ID | Priority | Do this | Pass means | Result |
| --- | --- | --- | --- | --- |
| REL-01 | P0 | Record exact app build, helper build, firmware, device model, OS, route and tester for each run. | A pass applies to that combination only; historical checks and different binaries do not silently count as current passes. | Not run |
| REL-02 | P0 | Capture a private baseline of saved preset bytes, unsaved tone, location/scene and affected globals. | Authorized new spares and full restoration plan verified before any hardware write; original saved files never used as test destinations. | Not run |
| REL-03 | P0 | Complete every applicable test in the selected route/device run; restore and compare afterward. | Original saved and unsaved state, scene/location, assignments and globals match the baseline exactly; no residual mute/solo/tuner/loop recording. | Not run |
| REL-04 | P1 | Measure at least 30 preset changes, model changes, drags and parameter edits per route. | Report UI response and pedal-confirmed timing separately, median and 95th percentile, failures and device/build context. | Not run |
| REL-05 | P1 | Apply proposed latency targets to optimized release builds. | Local feedback target <=100 ms; native confirmation target <=500 ms median and <=1 second p95 for simple edits on a healthy link. Review exceptions by operation; these are acceptance targets, not measured results. | Not run |
| REL-06 | P0 | Run 100 mixed actions and 20 disconnect/reconnect cycles per client and core route. | No wrong target, data loss, permanent freeze, stale successful status or unexplained connection loss; final native state matches intended actions. | Not run |
| REL-07 | P1 | Soak 60 minutes on each core route and one 2-hour mixed dual-pedal session. | No crash, progressive latency, unbounded memory/log growth or battery/foreground sleep defect; record disconnect count. | Not run |
| REL-08 | P0 | Install QCPad/StadiumPad through TestFlight on a tester device and signed Mac/Android packages on clean devices. | Capabilities in the delivered binaries match documentation and tested source; direct QCPad USB remains gated on Apple approval and real attachment. | Not run |
| REL-09 | P0 | Audit public source, packages, Pi image and release notes. | No owner accounts, tokens, SSH/private signing keys, passwords, presets, Captures, IR audio or local identifiers; original license/credits retained. | Not run |
| REL-10 | P0 | Review all errors using ordinary language and simulate every major failure. | Explains what failed, what to check and how to reconnect/change settings; raw socket/IP traces stay in optional diagnostics. | Not run |
| REL-11 | P0 | Publish a supported-feature/route table and known limitations with the candidate. | 2-Track remains disabled; QC has no direct Wi-Fi/Hybrid; IR export source-retention limitation and experimental preset compatibility are explicit. | Not run |
| REL-12 | P0 | Approve the release candidate only after reviewing failures, blockers and exclusions. | All applicable P0 cases pass; P1 failures fixed or individually accepted/documented; no remaining corruption/crash/core-route blocker. | Not run |
| REL-13 | P1 | Verify download page, user guide, screenshots, checksums, issue-report template and rollback link. | Actual released screenshots and supported platforms; no broken links or premature public-beta invitations; website design remains a separate approved task. | Not run |

## Run record

- Candidate and Git commit:
- App/helper versions and package checksum:
- Client model/OS and pedal firmware:
- Route run ID and tester/date:
- Test IDs and Pass/Fail/Blocked/N/A results:
- Observed result and issue/evidence reference:
- Original saved and unsaved tone restored:
- Globals/mixer/looper/files restored:
- Remaining blockers and owner release decision:
