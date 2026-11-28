# Direct iPad USB qualification — November 28, 2026

The owner requested testing Quad Cortex connected directly to the iPad before
returning to Mac/Pi PedalBridge or Cortex Control handoff. The currently submitted
TestFlight build 42 is bridge-only. It cannot qualify the experimental direct USB
route. A development build containing the scoped DriverKit extension and local
Python engine was built, signed, installed and launched for this check.

The iPad reports one Quad Cortex USB device and its MIDI endpoint online. The
first actual runtime check found `No module named companion.official_editor`.
Native staging omitted that module and `edit_history.py`. Both are now included.
Staging and bundle validation check the dependency closure, including imports
inside functions, so a missing module fails packaging. A regression removes each
of the previously omitted modules and verifies rejection.

After correction, the runtime starts without that import error, but full USB
editing is **not connected**: the actual driver-service query returns absent.
Extension-list queries alone are known to be incomplete on the tested iPadOS;
the device's Settings driver switch must also be checked. No active editor
connection, native parameter write, spare-preset test, or tone preservation
readback is claimed. No writes were attempted while disconnected. No saved preset,
unsaved tone, library, global control or studio audio setting was changed.

The actual iPad XCTest control test **passes**, using the real WKWebView control
UI with a local synthetic parameter. Rotary drag increases its value; the bar drag
decreases it within range, retains at least a 44pt touch target, and switching
back works. The fixture intercepts every backend request and leaves the saved
Knobs/Sliders preference alone. It proves physical touch interaction, not USB DSP
editing. The initial attempt used the wrong accessibility type for the view toggle
(button instead of switch); the corrected test passes with retained screenshots.
151 Python tests and the browser knob-control regression also pass.

`--verify-direct-usb` in a DEBUG development build performs bounded state reads
and records private driver/connection diagnostics. It does not save the temporary
USB route, recall a preset or change any parameter. If connected, its initial
snapshot is retained privately before further tests. Normal release builds exclude
the qualification hooks. The test app keeps the iPad awake in the foreground.

Cortex Control takeover/OK reconnect remains deferred at the owner's request.
It requires moving the pedal to the Mac for that later test. The iPad cannot
inspect processes on a separate Mac. Current public installers and submitted
TestFlight builds were not replaced with this unqualified development build.
