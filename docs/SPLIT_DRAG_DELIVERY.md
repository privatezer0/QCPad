# QCPad split-drag update — 0.12.1 (35)

The split and merge routing wires can be dragged directly on the grid. The wire
follows the finger; release snaps to a valid block gap and sends one guarded
native transaction. Canceled gestures send no write. Scene/connection/branch
changes refuse before sending; failed confirmation rolls the visual wire back.
Native model/settings/stomp preservation, backup and readback are unchanged.

Shared browser regression and three landscape touch-input simulations pass.
Signed Mac/Android/iPad builds pass; development iPad35 installed and normally
launched, Android APK updated in emulator and Mac app installed in Applications.
No new physical pedal tone writes were performed during owner guitar practice.
Physical Mac/Android USB/BLE acceptance remains pending. iPad build35 is the
PedalBridge-only Store host; its experimental direct USB engine is excluded.

[Public Mac and Android downloads](https://github.com/privatezer0/QCPad/releases/tag/v0.12.1).
iPad development installer is private; its signing/profile is not a public asset.
All three packages were fully SHA256 verified in both owner delivery folders.

| Installer | SHA256 |
| --- | --- |
| QCPad-Mac-0.12.1-arm64.zip | `13a7acfe14a692bf860cd9519a9a6c8406018e17a83b09ee8c0676f588899501` |
| QCPad-Android-0.12.1.apk | `ee784214f0ee40f8064ba5215732325c842c844ae40a4eb6be6234bf62d98b5d` |
| QCPad-iPad-0.12.1-build35-development.ipa | `0bb2826c00ad5246409d3d9781b6df5c6170b7de2bf0b88cada6c42983a739ab` |

TestFlight: build35 uploaded, processed and submitted to QCPad Public Beta.
Observed status **Waiting for Review**. The superseded build34 was removed from
review. No approval, public tester link or tester invitation is claimed.
