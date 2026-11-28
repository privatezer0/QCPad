# Undo and Redo

Use Undo to step backward through preset edits; Redo reapplies them. The complete
preset is retained at each confirmed change, so deleting/replacing a model or
moving blocks in a full row does not discard its parameters, scene/EXP data,
bypass or footswitch assignments. A new edit clears the Redo branch. Save and
Load start a new boundary, including saving unchanged tone bytes.

The private journal lives on the machine doing USB editing: PedalBridge for
bridge connections, or the local engine for direct USB. Tablet app reconnection
does not discard an active helper's journal. Device/location and complete native
meaning must match before restoration. Dirty matching journals can survive an
engine restart. A clean state after an offline restart is conservatively treated
as a new boundary because a hardware Save/Load could have occurred unobserved.
Do not interpret that as offline synchronization or recovery of history from
before QCPad connected. Observed unsolicited pedal save/load events also start
a new boundary. Scene selection itself is not a tone edit; Undo/Redo returns to
the scene captured for its affected edit.

History covers the preset, not saved library-file deletion/moves, global settings,
cloud services or the disabled2-Track Looper. Renaming the loaded saved preset in
the librarian establishes a new saved boundary. Existing Capture/IR assets must
remain on the pedal; preset history does not bundle, recreate or delete audio.

Private native states are compressed and stored with checksums, restrictive file
permissions, atomic cursor replacement and bounded decoding. No raw restore
payload is accepted from clients. Full readback must match before the cursor
advances. Native routing/parameter metadata and unknown fields are preserved;
explicit false/default footswitch map entries have the same meaning as omitted
defaults. Replaced slots are freed before allocation; Capture loading and numeric
restoration are separate phases so loading cannot reset restored controls.

If a restoration cannot be confirmed, stop and use Refresh to inspect the actual
state. No uncertain control is replayed. Refresh after uncertainty abandons that
active cursor rather than pretending a partial restoration succeeded; private
before-edit backups remain available. Storage failure cannot silently claim a
successful history step.

Use QCPad's Undo/Redo for these logical steps. The pedal's own native Undo may
step through individual native controls used during a restoration; its stack is
separate from QCPad's journal.

## Delivery

QCPad0.13.0: Mac/iPad39 and Android5. PedalBridge0.5.0(20) on Mac and0.5.0 on Pi.
Signed/installed on the existing devices without clearing preferences. Android
foreground QCPad and iPad StadiumPad reconnected concurrently to the same Pi's
separate USB pedal leases. Original QC tone's11effects/settings, scene, clean state
and complete stored listing restored; only the newly created QA spare removed.
Private preservation/restoration archive read back on Mac with exact SHA256 match.
No studio audio/default/gain, pedal firmware, library audio or global-control edits.

146QCPad/228helper Python tests and all19browser regression files pass. Physical
Android native host passed delayed Undo/Redo and full-row exchange restoration;
a negative mismatched-spare check refused before writing. Dirty journal survived
an actual helper service restart with Undo/Redo/restoration after reconnect.
Android packaged icon's decoded pixels exactly match the shared iPad master.
Build38 was withdrawn after final controls qualification found special native setters.
Build39 supersedes it, processed and submitted to QCPad Public Beta; observed
Waiting for Review, notifications off. No Apple approval is claimed.

## Qualification

-94 actual mixed preset edits, including more than64 scene-label changes and
  structural/performance operations; complete fingerprint checks through all
  Undo and Redo steps, plus re-Undo to baseline.
- Model add/remove/replace, movement, input routing, splits, scene labels/colors,
  scene copy/swap, bypass, parameter, preset tempo, scene/EXP assignment and
  footswitch assignment round trips checked on a newly verified empty spare.
- Gate/output/splitter/mixer, scene-following bypass, expression bypass, stomp
  labels/momentary/unassign, time signature and beat accents passed full round trips.
  Splitter controls use measured native addresses; time signature precedes restoring
  all captured beat accents. The94-step mixed regression passed again afterward.
- Capture add/delete/replace with an adjusted control restored all meaningful
  settings. No Capture library files were changed.
- Physical Android QCPad over Bluetooth/Pi USB: edit/Undo/Redo with delayed
  clean-state readback, full-row exchange/Undo/Redo, and baseline restoration.
  The runner refuses a mismatched spare slot before writing.
- Shared engine tests cover100Undo/100Redo, persisted-state corruption and device
  mismatch, Save/Load boundaries, redo branching, delayed dirty flags, missing
  assets, disabled2-Track and stopping after an intervening pedal load.

These checks do not establish native Android direct-USB or iPad DriverKit
qualification, nor a physical touch-automation pass.2-Track stays disabled.
