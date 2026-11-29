# Official editor priority

If the official editor is open on the USB host Mac, QCPad/PedalBridge release their
QC connection. QCPad explains the disconnect. Close any other editors on this system or other devices connected to the pedal, then tap
**OK — Reconnect**. QCPad reconnects read-only first; interrupted edits are discarded.
If the official editor is still open, the message appears again.

A general USB/Bluetooth/network failure also stops automatic reconnect and shows
an explanation. It may be another editor, a disconnected cable, or the helper.
We do not infer a confirmed editor conflict from a generic socket closure. A Pi
cannot inspect applications on a separate Mac. Firmware and physical USB ownership
still determine whether another host can connect.

The host process check reads executable paths only, never command arguments,
credentials or audio settings. It neither quits nor modifies the official editor.

Sliders use a thick18pt filled bar, with no circular handle. Drag anywhere across
the44pt touch area, use arrow keys, or enter an exact parameter value.

Mac direct QCPad also publishes a per-user advisory USB intent lock. Mac PedalBridge
yields only QC while that lock is held; QCPad bridge mode never holds it. Lock release
on exit/crash permits the helper to reconnect. Presence checks never claim USB.
Actual build45 direct controls and official-editor handoff passed on a new spare;
see TESTING.md for scope and remaining gates.
