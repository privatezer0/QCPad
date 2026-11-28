# Local IR WAV files

QCPad0.10.0 adds Local Librarian → IR library → **Import WAV…**. Choose a
mono48kHz WAV up to512KiB, preview the sample handling and choose a new name.
Supported source encodings: PCM8/16/24/32-bit and IEEE float32. Stereo, other
sample rates, malformed/nonfinite/overrange audio and silent first1024 samples
are refused before a USB write. This initial importer does not resample audio.

The pedal uses1024 samples. Longer sources are trimmed and shorter sources are
zero-padded, explicitly shown in the preview. There is no automatic normalization.
The exact original source is retained privately by the selected helper/device;
import changes the library and does not recall, save or alter the live preset.

Existing names and the native processed-audio key are checked before CREATE, so
an identical impulse under a different filename cannot replace an existing IR.
The entire prior library metadata and live preset fingerprint are checked after
one correlated CREATE. An uncertain CREATE is never replayed. Read-only library
reconciliation may find a successful import even if its acknowledgement was lost.
Import previews are bounded, checksummed, ordered, short-lived and single-use;
a new physical connection clears staging. No tablet-supplied filesystem path or
raw protobuf command reaches the helper.

## Export is a retained original, not a pedal download

**Export original WAV…** is enabled only when the chosen helper has the verified
original from a QCPad import for this physical pedal/key/name. It writes that exact
WAV to Files or Share/AirDrop, including any original samples beyond the pedal's
1024-sample processing window. A SHA256 check protects source storage and the
native iPad exporter. Source records are private data, excluded from Git and
installers; moving to another helper does not automatically move that archive.

Targeted native READs for the successful official test IR returned metadata but
no `ir_payload`. Therefore this release cannot extract WAVs for pre-existing,
factory, downloaded or other-editor imports. Those rows explicitly disable source
export. A metadata document is never offered as an audio file. This is a current
transport limitation, not a claim that all possible firmware protocols were ruled
out. Cortex Cloud, recording captures and account access are not involved.

## Measured transfer basis

On CorOS4.1.1, a temporary private process-local HID trace of the installed official
Cortex Control4.1.0 successfully imported a generated2048-frame/48kHz/24-bit mono
WAV. Only the debug copy was instrumented; the installed official app, OS security
and studio audio configuration were unchanged. Its observed CREATE was:

- FileMessage type1, unique request_id, folder `local_ir_root`, factory=false;
  a new file name and UTC date; bytes in `ir_payload`.
- WAV float32/mono48kHz, fmt18, fact1024, data4096;4154 actual bytes.
- The measured JUCE output's RIFF size field is4192 despite its4154-byte payload;
  the importer reproduces that successfully measured wire header.
- Native CIR key: MD5 of the4096 sample bytes, each digest byte formatted as
  lowercase hex without leading padding. This permits duplicate protection before
  sending. It is a native identifier, not a security hash; SHA256 protects files.

The tracing proxy and third-party debug executable stay outside Git/delivery.
Native import/assignment, regression/restoration and actual iPad checks are recorded
in TESTING.md, with physical-touch versus DOM/API qualification distinguished.

Reference: [official Cortex Control IR import workflow](https://neuraldsp.com/cortex-control).

## On-device qualification

Actual iPad Pro build29 passed native source read → staged import → Pi USB library
readback, byte-identical retained-original export, system WAV picker/delegate
checksum, export picker and Share presentation. Complete live preset SHA stayed
unchanged. The one exact generated iPad IR was removed afterwards; independent
native checks restored the original empty IR library and original tone, Capture/
Downloads, EQ/I/O/MIDI controls and stopped Looper. External AirDrop/provider receipt
and physical touch gestures were not exercised by this DOM/native-delegate test.

Native probes must run as the helper service account or use an isolated archive.
The initial root-run probe's generated IR Sources directories were root-owned,
preventing the service from retaining new imports; this failed before USB CREATE.
Correcting ownership only within that generated private archive (directories0700,
files0600) allowed the actual tablet/service path to pass. No app/pedal files were
overwritten and no protocol source change was required for this deployment fix.
