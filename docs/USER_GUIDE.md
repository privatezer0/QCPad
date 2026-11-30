# QCPad User Guide - text edition

QCPad 0.13.0. The illustrated PDF is delivered separately. Screenshots use a fictional example preset.


Undo and Redo now include preset structure: deleting/replacing a model, moving
blocks in a full row, routing/splits and scene edits. Step back to your last Save
or Load; a new edit clears Redo. Requires PedalBridge0.5.0 when using a helper.
Library files/global settings are separate from preset history. See EDIT_HISTORY.md.

## 1. QCPad User Guide



### Connect

Use PedalBridge, or an available Direct USB option. See page 2.

### Choose a sound

Open Directory, choose a preset, then tap a block to edit. See pages 3-4.

### Save what you like

Use the disk icon to save. Export a preset file for another QCPad. See page 8.

Inside: Connect 2  /  Presets 3  /  Edit 4  /  Splits 5  /  Scenes 6  /  Library 7  /  Files 8  /  Captures & IRs 9  /  Tools 10  /  Help 11

Screenshots show the real Mac interface with an example preset. Tablet controls work in the same way; your models, colors and available connection choices may differ. Tap also means click when using a mouse.



## 2. Connect once, then get playing.



### Using PedalBridge

1. Connect Quad Cortex by USB to the Mac or Raspberry Pi running PedalBridge. Close Cortex Control and other editors using that pedal.

2. Turn on Bluetooth on your tablet or Mac. Open QCPad and allow Bluetooth access if asked.

3. Open Preferences > Connection. Choose PedalBridge, then Find nearby PedalBridge. Choose the helper connected to your Quad Cortex.

4. Wait for your preset to appear. QCPad remembers that helper for the next launch.

You can leave the tablet on its charger or use it without a cable. Your guitar sound still comes from Quad Cortex, not from QCPad.

### Direct USB on Mac or Android

Connect Quad Cortex to the device using a USB data cable, choose Direct USB in Connection preferences, and accept the USB prompt if one appears. Direct USB is experimental in these beta builds.

The iPad TestFlight edition does not offer direct USB editing. Quad Cortex Wi-Fi alone is not a direct editor connection.



## 3. Find a preset. Keep your changes.



### Load

Tap Directory, choose a setlist, then tap a preset. It loads and returns you to Grid. You can also tap the preset name to open Directory.

### Save

Tap the disk icon. Choose the user setlist, enter a name and select a slot. Use an empty slot for a new version. Overwrite only when that is what you intend.

### Check

An asterisk (*) beside the preset name means there are unsaved changes. Wait for the save confirmation before loading another preset or closing the app.



## 4. Tap a block. Shape the sound.



### Everyday editing

1. Tap a block to open its controls. Tap it again to hide them.

2. Drag a control slider. Tap its displayed number when you want to enter an exact value.

3. Use the page arrows below the controls to reach more settings.

### Add or replace

1. Tap an empty + square to choose something to add.

2. With a block selected, choose another model from the list at left to replace it.

3. Use the back arrow beside the effect-type name to browse a different kind of effect.

### Move or remove

1. Press and hold a block for its Replace / Delete menu.

2. To move a block, hold and drag it to the desired grid position, then release.

3. The power symbol bypasses the block. Its settings remain available.

Two different X buttons: the X at the left of the control-panel heading closes the controls. The X near the right removes the block. Closing the controls does not remove an effect.



## 5. Split the path. Move the split.



### Add or adjust a path

Tap + SPLIT or SPLIT / MIX for routing controls. Tap the input or output label at a row end to change where that row comes from or goes.

### Drag the wire

Grab the split or return leg, or its small junction handle, and drag sideways. The wire follows your finger. Release it to snap into a valid gap between blocks.

### Read the plus signs

An empty + means you can assign that input, output or block. A gray, disabled plus at a parallel-row end means that connection is already supplied by the split or merge.

Keep the split before the merge. Wait for a change to finish before making another routing edit. Save the preset when the routing sounds right.



## 6. One preset. Several sounds.



### Scenes A-H

Tap a scene letter above the Grid, or open Gig View > Scenes and tap a large pad. The highlighted pad is the active scene.

### Does this block follow scenes?

Select the block. The small Scenes button beside its name controls whether scene changes switch that block on or off. Turn it off to keep the block's on/off state independent of scene changes.

The Scene button beneath an individual control handles that control's scene-specific values. This is separate from the block's on/off behavior.

### Stomps and footswitches

Select a block and use Assign footswitch. Use Stomps for the pedalboard-style switches. In Performance & Tools, Footswitch setup provides names and switch behavior.

Gig View offers Presets, Scenes and Stomps. Use its tabs to choose what you want to control; close the window to return to editing. Save after changing scene settings or assignments.



## 7. Reuse sounds. Organize your library.



### Copy a block with its settings

1. Select a block, open Performance & Tools, and choose Copy selected block.

2. Select an empty grid square. Open the tools menu and choose Paste into selected empty cell.

### Open the librarian

Go to Directory > Library tools, or choose Local librarian in Performance & Tools. Choose a setlist and use Search to narrow the list.

### Copy, move and rename

Copy creates another saved preset in an empty slot and opens the new copy. Move relocates a saved preset to an empty slot. Rename changes a saved preset's name. If an action is unavailable on the current preset, load a different preset first.

### Work with several presets

Select the presets you want, choose a group action, and review the preview before continuing. Copying and moving offer empty destination slots. Read the result before starting another group action.

### Favorites and Recents

Use the librarian's Favorites and Recents tabs to find familiar sounds quickly. Factory items and some actions are read-only.

A library copy uses the saved preset. Save edits you want to keep before copying, moving or loading something else.



## 8. Take one preset with you.



The file is a QCPad preset.Use it with QCPad on iPad, Mac or Android. Direct import of this file into Cortex Control is not supported.

### Export to your iPad or Mac

1. Load the preset you want to export.

2. Open Performance & Tools > Export current preset.

3. Choose Save to Files or Share / AirDrop. On Android, use Share.

4. Choose a folder or recipient. Keep the .qcpreset file and its dependency note together.

On Mac, Save uses a normal save window. On Android, saving the preset and note may ask you to choose a folder.

### Import into another slot

1. Connect QCPad to the destination Quad Cortex.

2. Open Performance & Tools > Import preset file.

3. Choose the exported .qcpreset file and review the preview.

4. Choose a writable setlist and an empty slot. Confirm the import, wait for completion, then check the sound.

Use the same steps to test a round trip on your own pedal: export, then import into a different empty slot.

Preset files include the setup, scene and assignment information. Capture audio, IR audio and loop recordings are not bundled. Read the dependency note before using the preset on another pedal.



## 9. Captures and IRs: what comes along?



### Preset

The arrangement of blocks, their settings, scenes and assignments.

### Neural Capture

An existing captured amp, pedal or other sound stored on Quad Cortex.

### IR

A cabinet or speaker-response file used by an IR Loader block.

### Choose an existing Capture

1. Select the block you want to replace, or an empty grid square.

2. Browse to Neural Captures. Use folders, Search and the version/instrument filters to find it.

3. Choose Load or Replace, read any confirmation, and check the sound.

For organizing, open Library tools > Neural Captures. Use Copy to folder or Move where available. Open a folder inside My Captures to move its references. Some downloaded or read-only items cannot be moved here.

### Use an IR

1. Select an IR Loader block. Open IR library from the tools menu or librarian.

2. Choose the loader's IR slot, then choose an IR from the list.

3. For a new file, use Import WAV. The current beta accepts mono, 48 kHz WAV files smaller than 512 KB.

Export original WAV works only when that original was imported through QCPad and retained on the same helper. It does not extract an arbitrary IR already stored only on the pedal.

Moving a preset to a different pedal? The dependency note lists the referenced Captures and IRs, with names when available. Make sure the destination already has the required assets. QCPad does not currently create Captures or download their audio.



## 10. Tune, tap and perform.



### Tuner

Tap TUNER, play a single string and tune using the note display. Close the tuner when finished.

### Tempo and Tap

Tap TAP several times in rhythm. For detailed tempo and click settings, open Preset tempo & metronome in Performance & Tools.

### Looper X

Open Looper X in Performance & Tools when your preset contains the supported looper. Use the controls shown there. Check the looper state before clearing anything. The separate 2-Track Looper is disabled in this beta.

### Inputs, outputs and Global EQ

Tap I/O for row routing. Choose PHYSICAL I/O for the pedal's hardware port settings, or GLOBAL EQ for the overall output equalizer. These settings can affect more than the current preset.

### Expression pedals

Use EXP below a block control to assign an expression pedal. Expression bypass and Expression calibration are in Performance & Tools. Calibration options depend on the attached pedal and supported device state.

Current beta boundariesCortex Cloud, account services, firmware updates and Capture creation are not part of QCPad. An unavailable or gray control is not a successful edit.



## 11. If something does not look right.



### No helper appears

Turn on Bluetooth, move closer, and check that PedalBridge is running. In Preferences > Connection, choose Find nearby PedalBridge again.

### Helper is online, pedal is offline

Check the USB data cable between Quad Cortex and the helper. Close Cortex Control or another editor that may be using that connection.

### Another tablet owns the pedal

Close or disconnect QCPad on the other tablet or Mac, then reconnect here. Only one editor should control the same pedal at a time.

### Direct USB does not connect

Use a data-capable cable and any required adapter. Allow USB access if asked. On the iPad TestFlight edition, choose PedalBridge instead.

### A change is unconfirmed

Stop editing and tap the round Refresh arrow. Check the pedal and the updated controls before trying again; do not keep repeating the same change.

### The model list disappeared

That is normal when no block is selected. Tap a block or an empty + square to reopen the relevant browser.

### A Capture is missing from the list

Choose All captures, clear Search and filters, and check the next page of results. Read-only and downloaded folders may offer fewer organizing actions.

### An imported preset sounds different

Check its dependency note. Its referenced Captures and IRs must exist on the destination pedal; the preset file does not include their audio.

Good habit: keep a saved copy of a sound you like, try major changes in an empty spare slot, and wait for each save or import to finish before moving on.

## Model control view

Choose Knobs or Sliders at the bottom of the selected model panel. Knobs respond
to dragging up/right (increase) or down/left (decrease); touching a knob does not
jump its value. Sliders have larger handles and tracks. The app remembers the
view. Tap a numeric value for exact entry. Switches and named choices keep their
normal controls in either view. The down-chevron beside the model name hides the
panel; the trash can deletes the selected block after confirmation.

Scene lets a parameter hold a different value in each scene. EXP assigns an
expression pedal and minimum/maximum sweep; Scene and EXP are mutually exclusive
for a parameter. The separate Scenes bypass button controls whether scene changes
affect that block's on/off state.

### Check sounds before importing a preset

QCPad checks whether the connected pedal has the Captures and IRs used by the
preset, including other scenes. Missing sounds are listed with their block
locations. **Could not check** means QCPad could not read part of the pedal's
sound library; it does not mean the sound is definitely missing.

Choose **Cancel import** to add the sounds first. After adding them, use **Check
sounds again**. To continue without them, tick the acknowledgement and choose
**Import anyway**. Those blocks may be silent or sound different until you open
them, choose the matching sounds and save. An imported preset never replaces an
existing saved preset: you must choose an empty slot.

Keep the exported **Sounds needed.txt** list with the preset. The list explains
how to get the matching Captures and original IR WAV files onto another pedal;
it does not include the sound files themselves.
