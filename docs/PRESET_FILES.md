# Individual preset files

QCPad can export the **current preset, including unsaved edits**, and import an
individual `.qcpreset` file into a new empty slot. This is QCPad's portable format,
not Neural DSP plugin XML and not a Cortex Control full-device backup.

## Save a preset on your desktop

1. Load the preset in QCPad.
2. Open the header gear → **Export current preset**, or Directory → Library tools
   → **Export current…**.
3. Choose **Save to Files** for iCloud Drive, On My iPad or another Files provider.
   Choose **Share / AirDrop** to send the file to your Mac. Choose the destination
   in the system dialog; QCPad does not choose a desktop folder for you.
4. Keep the `.qcpreset` file as an individual backup or share it with another
   compatible QCPad installation.

## Import from your desktop

1. Put the file in iCloud Drive, or AirDrop it to the iPad and save it in Files.
2. Connect QCPad to the target pedal, then choose **Import preset file** in the
   header gear, or **Import file…** in Library tools.
3. Choose the file. QCPad checks the preset and looks for its Captures and IRs on the connected pedal, including sounds used in other scenes. If sounds are missing, the list gives their names and the blocks that need them. If the sound library could not be read, it says **Could not check**. Matching names alone do not prove a match.
4. Choose a user setlist, an empty slot and a new name. Only empty slots are shown;
   the helper checks again immediately before sending. Existing names/slots are
   protected against accidental replacement.
5. When all sounds are present, press **Import & open preset**. Otherwise choose **Cancel import** and add the listed sounds, or tick **Import anyway** and press **Import anyway** to continue with sounds missing or unchecked. Use **Check sounds again** after adding sounds. QCPad checks once more before importing; if the list has changed, review it again. This saves and opens the new preset. If the
   current tone has unsaved edits, confirm discarding them or cancel and save first.

Scenes, model settings, routing, expression/footswitch assignments, preset MIDI and
native preset metadata are retained. Instrument tags are retained when supplied
by the native directory. The helper confirms the complete imported content and
that the other stored entries remain unchanged. A possibly sent import is never
retried automatically.

Capture and IR sound files are not included. Add the matching sounds to the target
pedal before importing, or explicitly continue and select them in the affected blocks afterward. Looper audio, global device settings and helper settings are
not inside an individual preset file. This is not an offline editor or a full
backup/restore tool. Cortex Control standalone-file interoperability is not claimed.

## Take the preset to another pedal

Export saves your blocks, scenes, footswitch/expression assignments and settings.
Keep the **Sounds needed.txt** list with the `.qcpreset` file. It lists the Captures
and IRs the preset uses, including their block locations.

- **Captures:** download the same Captures onto the other pedal from Cortex Cloud.
  For your own Captures, upload them from the original pedal first; for shared
  Captures, ask the person who supplied the preset for their download links.
- **IRs:** get the original WAV files and import them through QCPad's IR library.
  You can also connect the other pedal to Cortex Control on a computer and drag
  the WAV files into its IRs Library.
- Import the preset in QCPad into an empty slot. If a sound still cannot be found,
  open that block, choose the matching sound from the other pedal, then save.

QCPad does not copy Capture audio out of the pedal. It can export an IR's WAV only
when it retained the original WAV imported through QCPad. The sound list is a
shopping/check list, not the sounds themselves. See [Neural DSP's instructions](https://neuraldsp.com/manual/quad-cortex).

The pre-import sound check requires an updated QCPad engine or PedalBridge. An
older helper cannot silently skip it: the import screen asks for a helper update.

## Format and implementation

The UTF-8 JSON envelope uses `format: "QCPadPreset"`, `version: 1`, the exact native
firmware string, a display name, optional instrument tag, a Base64 native
`BinaryPreset` payload, its SHA-256 checksum and `assets: "references-only"`.
The maximum document is 512 KiB and the decoded native payload is limited to
256 KiB. Transfer uses ordered bounded chunks, a document SHA-256, a five-minute
connection-local preview and a single-use import token. The regular request-size
limit is unchanged. No file can specify a helper filesystem destination or a raw
USB/MIDI command.

Current qualification is CorOS4.1.1. The measured opaque boolean field4 of native
`StompModeAssignment` is preserved; other unknown schema extensions are refused.
Imports validate model availability, row/column and parameter limits, finite
numbers, normalized model values, bypass/Scene/footswitch bounds and destination.
Hidden/unavailable models, including unqualified 2-Track model27002 on4.1.1, are
not admitted merely because a file names them.

Private native test files, raw presets and recordings must never be committed.
See `TESTING.md` for actual device qualification, file-picker/share-sheet coverage
and the limits of external Files-provider/AirDrop testing.

## Actual cross-platform check

Full iPad45 Save to Files export, a USB file copy to Mac and Mac45 Open/import into
a different empty slot passed on CorOS4.1.1. The actual saved payload/checksum and
the imported native settings were compared; original unsaved tone/location restored.
The sound list was saved alongside the file. This does not qualify AirDrop,
iCloud, Android or missing-asset scenarios; see TESTING.md for scope and limits.
