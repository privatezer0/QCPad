# 2-Track Looper investigation — CorOS 4.1.1

## Result

Independent 2-Track operation is **not qualified**. QCPad must not expose its
transport or make hidden model 27002 placeable. This is a firmware/protocol
capability limit found during investigation, not a working feature awaiting UI.
Do not repeat the rejected parameter-write experiment on an owner's tone.

## Fresh evidence, 2026-11-27

A read-only session on the physical Quad Cortex fetched its native ModelRepo,
current complete preset, loaded position and Looper runtime. The entire preset,
position and exact Looper response were unchanged after the reads. No preset,
parameter, transport, global, audio or routing write was sent. A second session
fetched the original XML and repeated the unchanged-state assertions. PedalBridge
was stopped for each exclusive USB inspection and restarted automatically after
closing the native connection.

The unit reports:

- Model 27000, Looper X: visible, 23 parameters.
- Model 27002, 2-Track Looper: `hidden="true"`, eight switch parameters.
- Both entries have empty `blob` attributes; this fact does not identify their DSP
  implementation or prove either a stub or two independent audio buffers.
- The decoded native Looper message has one status/transport, with no decoded
  track identifier or second track's length, progress or recording state.

The installed Cortex Control is 4.1.0. Read-only executable string inspection
found its normal Looper transport/actions and no `2-Track`/`two-track` transport
names. Absence of strings is supporting evidence, **not proof** that no alternate
undecoded protocol exists.

Neural DSP's current [device list](https://neuraldsp.com/device-list#looper)
lists Looper X as the only released Looper model. The
[CorOS 4.1.1 manual](https://neuraldsp.com/manual/quad-cortex) documents Looper X
and its single set of MIDI controls; it does not document a two-track transport.
These sources were checked on 2026-11-27. No firmware update was attempted.

## Why parameter confirmation was rejected

Earlier authorized spare-only tests accepted model 27002 and echoed all eight
switch values. That proved storage of parameter data, not independent playback,
recording or undo. Final runtime inspection after those tests found the shared
Looper X One Shot and Half Speed enabled and the own test buffer/history changed,
even though the eight hidden-model parameters read off. The exact causal mapping
was not individually measured, and must not be presented as established.

The parameter positions overlap:

| Index | Hidden 2-Track label | Looper X action at that position |
|---|---|---|
| 0 | REC_OVERDUB_1 | Record / Overdub |
| 1 | PLAY_STOP_1 | Play / Stop |
| 2 | UNDO_1 | Undo |
| 3 | REVERSE_1 | Duplicate |
| 4 | REC_OVERDUB_2 | One Shot |
| 5 | PLAY_STOP_2 | Half Speed |
| 6 | UNDO_2 | Punch |
| 7 | REVERSE_2 | Reverse |

An aliased/shared implementation is a plausible explanation, not a proven DSP
mapping. Repeating those writes cannot satisfy the requirement to leave Looper X
untouched. A saved preset backup also cannot restore a volatile audio loop.

At this audit's start and end the own test runtime remained stopped, 7,328 frames,
history 5, with One Shot, Half Speed and Reverse off. This audit preserved that
state exactly; it did not claim restoration of the original empty buffer. The
unsafe saved test prototype had already been removed in the prior delivery.

## Regression boundary and further qualification

Tests require all eight named track controls to reject without even accessing a
device; generic hidden-block controls reject before native access; normal model
placement refuses the hidden entry; individual-file imports reject it without
modifying their input. Catalog presence, accepted placement, parameter echoes or
an app-side pair of colored track panels cannot qualify two independent tracks.

A future implementation needs an actual supported two-track DSP/transport and a
verified means of independently reading each track's record/play state, length
and undo state. Before enabling it, test distinct captured loops, independent
record/play/stop/undo, no cross-track changes and unchanged Looper X runtime on
new empty spares. Preserve the complete original tone/global settings and each
runtime buffer; do not substitute a whole-model parameter write or global Looper X
MIDI messages. No automatic firmware update, guessed raw commands or pedal power
cycle is authorized by this investigation.

No new working 2-Track binary is delivered from this investigation. The installed
QCPad 0.7.0 (24) and PedalBridge 0.4.6 (11) remain the last validated builds.
