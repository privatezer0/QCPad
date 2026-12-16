# Full USB iPad 1.1 (66) — external testing enabled December 16, 2026

Owner requested a live status check and then explicitly authorized external beta
review submission. Safari/App Store Connect showed build66 **Ready to Submit**,
only QCPad Internal assigned, and blank What to Test. Upload/processing had
completed; external submission had not been made.

Added accurate full-USB testing notes and QCPad Public Beta, retained automatic
tester notification, and clicked Submit for Review. App Store Connect then showed
**Testing** for1.1(66), both on the iOS build list and inside QCPad Public Beta
(33 testers/invitations,88days remaining). No waiting/rejection state was shown.
Existing build62 also remains Testing. No new upload, app replacement, driver or
helper restart, entitlement/security change, or pedal write occurred. TestFlight
availability does not qualify direct USB operation; a TestFlight-installed check
on compatible M-series hardware is still pending.

---

# Full USB iPad 1.1 (66) — December 13, 2026

Build64 was rejected with ITMS-91061: the CPython `_ssl.framework` and
`_hashlib.framework` each lacked a bundled privacy manifest. Apple's separate
SDK-version warning was not this rejection. Apple assigned DriverKit and USB
VendorID managed capabilities on December8; the previous pending-approval notes
below are historical.

Build66 retains the full native Python editor, one scoped driver10, shared editor
and PedalBridge. The embed step stages OpenSSL privacy sidecars in the copied
standard library, using the upstream converter's manifest hook before signing.
It leaves the downloaded runtime and security libraries intact. The framework
manifests declare no independent tracking or collection; they declare FileTimestamp C617.1.
App-level behavior remains covered by the host manifest. Bundle validation now
requires both manifests and rejects the macOS-only extension-install entitlement.

Validation:186 Python tests passed, signed Release archive succeeded, strict
native bundle/signature/profile/source-closure checks passed, and all16 shared web
files match current source. No UI/protocol/driver executable changes or new pedal
writes. Build/export work and private receipts are on Alian in
`work/TestFlight66` and `build/TestFlight66.xcarchive`.

Reproduce the full iPad project with `CORTEXPAD_TEAM_ID=<team>` and
`QCPAD_VERSION=1.1 QCPAD_BUILD=66` when running `scripts/prepare_project.py`.
Do not set QCPAD_DISTRIBUTION: that historical target deliberately excludes USB.
The archive is uploaded using App Store Connect automatic distribution signing.
The preliminary65 upload was cancelled before completion during the final
metadata-API audit;66 adds the C617.1 reason recommended by
[CPython upstream](https://github.com/python/cpython/issues/132006).
Upload succeeded and App Store Connect shows1.1(66) Processing. External beta
review submission and a TestFlight-installed USB check are still pending. Xcode
reported missing upstream Python/driver dSYM upload warnings; these did not block
upload, but limit symbolicated crash reports for those binaries. The existing
owner development app and previous TestFlight builds remain untouched. Archive
validation alone is not a TestFlight-installed direct-USB hardware qualification.

---

# QCPad iPhone 1.1 (62) — submitted December 3, 2026

The isolated phone Release archive, strict signed phone-bundle validation and
App Store Connect upload succeeded. Apple finished processing the upload and
App Store Connect visibly shows **Waiting for Review**, assigned to **QCPad
Internal** and **QCPad Public Beta**. Automatic tester notification is enabled.
No new testers, invitations or public-link settings were added or changed.
Approval and external download availability are not yet confirmed.

This is the full shared editor with phone-specific portrait/landscape layouts,
Grid/Presets/Live/More navigation, scrolling signal paths, focused controls and
larger Live pads. It uses the existing bundle identity and requires PedalBridge
on a Mac or Raspberry Pi with Quad Cortex connected to that helper by USB.
No direct iPhone USB HID or MIDI-only edition is claimed. Phone testing notes,
beta description and review instructions identify these requirements and retain
existing experimental/unsupported-feature limits.

The archived app passes identity, version/build, phone-only device family,
orientation, code-signature, complete shared-resource equality and no-native-driver
validation. Source/UI behavior is unchanged from the installed, validated build62
(source c5ddcb3); the previous browser/phone/Python/hardware observations remain
recorded in TESTING.md. Packaging is not additional pedal-write qualification.
The working iPad installations, driver/runtime and existing approved 1.0 (60)
beta were not replaced, expired or removed. Existing development installers
remain in both Latest Version mirrors; the TestFlight upload is a separate
Apple distribution artifact, not a replacement sideload installer.

---

# QCPad iOS 1.0 (60) — approved November 30, 2026

The final Store60 Release archive and App Store Connect upload succeeded. Apple
processing completed; the build was added to QCPad Public Beta and submitted with
automatic tester notification enabled. App Store Connect then displayed **Approved**
for 1.0 (60), assigned to QCPad Internal and QCPad Public Beta. The preceding 58
is also approved. No new testers or public-link settings were added or changed.

The archive's shared web resources are byte-identical to the installed, tested
full Pro60 and A16-60 resources. Strict code-signature validation passed. This is
the existing App Store-compatible PedalBridge host; the owner's full Pro USB app
and A16 app were not replaced or relaunched during the manual flash test.

DriverKit status independently checked in Apple's developer account: DriverKit
USB Transport - VendorID is **Submitted**, requested November 28, 2026. Distribution
is not assigned yet; the driver identifier retains development-only DriverKit and
USB Transport. Public iPad USB remains unavailable until Apple grants distribution.
Users can inspect the identifier's Capability Requests tab and click Submitted to
view Request History. No approval or timeline is inferred from receipt alone.

The owner separately confirmed a final repeated flash finds the Pi on all three
tablets. The preceding cycle explicitly connected and loaded live controls on all
three. Owner accepts the M-series, A16 and Android packages as ready for beta.
No Android binary was rebuilt during this release.

---

# Upload stopped at owner request — November29,2026

The separate Store57 upload attempt was cancelled (exit130) during App Store
Connect analysis. No completed upload or beta-review submission is claimed. Do
not resume it without a new owner instruction. The owner full USB-capable app
was retained; the later build58 knob/power visual update is a full development
build, not a new TestFlight submission.

# Private Store candidate57 prepared — November29,2026

A separate PedalBridge-only Store57 archive and App Store export succeeded in an
isolated checkout/build directory. Signed bridge-bundle validation passes; all14
web files exactly match current tested source. It has NOT been uploaded, submitted
or installed on the owner's iPad. It cannot provide direct USB while Apple's
DriverKit distribution permission remains unavailable. The full owner57/driver10
app and validated full development installer remain intact. Do not describe this
separate candidate as a full USB distribution build.

Fresh full-iPad57 tests now pass the direct, Mac helper and Pi helper smoke packs.
Final original-tone restoration/normal installation is still pending the current
iPad USB attachment check. See [current iOS checks](IOS_SMOKE_2026-11-29.md).
No new TestFlight submission or Apple entitlement approval is claimed.

# Latest full-capability export attempt — November28,2026

Full owner0.13.3(43), source based oncc1ccc6 plus the native regression harness:
archive succeeds, but App Store export fails before upload because the driver’s
iOS Team Store profile does not include `com.apple.developer.driverkit` or
`com.apple.developer.driverkit.transport.usb`, including the VendorID/ProductID
capability. Apple must assign the distribution capability to the team and driver
bundle identifier. Development provisioning is separately working and physically
tested. No feature was removed to bypass this signing gate, and the owner full
USB-capable app remains installed.35additional native spare checks,160Python
regressions and complete browser checks pass, with final native restoration.

Fresh App Store Connect observation: public0.13.3(42) still **Waiting for Review**.
No new public link/invitations or claimed approval. The full43 build has NOT been
uploaded or submitted. Request the proper driver distribution capability before
retrying export; do not repeatedly export with an unchanged incapable profile.

Apple guidance: [DriverKit entitlements](https://developer.apple.com/documentation/driverkit/requesting-entitlements-for-driverkit-development).

# QCPad TestFlight

App: **QCPad**. iPad bundle ID: `com.privatezero.cortexpad`.
Current submission: **0.13.3 (42), Waiting for Review**.
Language: English (US). Category: Music. No payment, subscription or cloud login.
Privacy policy: `https://github.com/privatezer0/QCPad/blob/main/docs/PRIVACY.md`.
Independent editor, not affiliated with Neural DSP.

## Latest observed status — November 28, 2026

Build42 (0.13.3), source8345ada, uploaded successfully, completed Apple processing
and was submitted to the existing QCPad Public Beta group. App Store Connect
visibly shows **Waiting for Review**. Internal group retained automatically;
automatic tester notifications OFF. No invitations or new public link created.
No approval/download availability claimed; existing builds not expired or removed.
Includes bar sliders, the top-right Knobs/Sliders selector, model panel tap fix and
Mac official-editor priority/reconnect notice. Store build remains PedalBridge-only;
direct iPad driver/native runtime excluded. Match helper0.5.1 for latest priority
behavior. Existing native test limitations remain in TESTING.md.

## Historical build39 status — November 28, 2026

Build38 processed and was briefly submitted to QCPad Public Beta, then withdrawn
from review after extended controls qualification found special splitter and tempo
write requirements. Those fixes passed native spare tests and are included in39.
Build39 archive, signed development export, App Store Connect upload and processing
succeeded. Submitted to QCPad Public Beta; live status is **Waiting for Review**.
Automatic tester notifications off, no invitations/public link created. No approval
is claimed. Build37/36 were not expired during this update.
Requires PedalBridge0.5.0 for full preset history. Notes cover structural Undo/Redo,
Capture/IR references, spare testing and disabled2-Track/cloud/direct-iPad-USB limits.

## Historical build37 status - November 27, 2026

Build37 processed and was submitted to QCPad Public Beta. Live status is Waiting
for Review; notifications off. No approval is claimed. See
[build37 qualification](ANDROID_HISTORY37.md).

## Historical build36 status - November 27, 2026

Build 36 finished processing and was submitted to **QCPad Public Beta** for
external Beta App Review. The actual App Store Connect list showed36 **Waiting
for Review** and35 **Ready to Submit** afterward. 35 was removed from review to
make room for its replacement. 34 also remains uploaded without an active review.
No approval is claimed. Automatic tester notifications were disabled; no public
link or tester invitations were created. Review contact/account/signing data
remain private in Apple/local storage, never in this repository.

The archive is a PedalBridge-only iPad host. It excludes experimental DriverKit
and the embedded direct-USB engine/entitlements. Direct iPad USB is unqualified
and is not advertised as a working TestFlight feature. Mac and Android retain
their separate direct implementations and documented qualification limits.

## What to test

Requires Quad Cortex with supported CorOS 4.1.1, connected by USB to PedalBridge
0.5.0 on Mac or Pi. Select that helper in Preferences. Test remembered Bluetooth
helper reconnection on relaunch, split/merge wire dragging, model controls,
scenes/stomps/Gig View, librarian and experimental individual preset files.
Use spare presets. Captures/IR audio are not bundled; keep the dependency note.
Standalone Cortex Control file compatibility is not claimed. Independent 2-Track
Looper is disabled; Cortex Cloud is excluded. IR export supports retained original
WAVs imported through QCPad, not arbitrary pedal-only audio extraction.

[Current platform acceptance and remaining limits](PLATFORM_ACCEPTANCE36.md).

## Build with your own Apple account

```sh
QCPAD_DISTRIBUTION=1 CORTEXPAD_TEAM_ID=YOUR_TEAM python3 scripts/prepare_project.py
xcodebuild -project QCPadStore.xcodeproj -scheme CortexPad -configuration Release \
  -destination 'generic/platform=iOS' -archivePath build/QCPad.xcarchive \
  -derivedDataPath build/StoreDerived -allowProvisioningUpdates archive
```

Create your own matching App Store Connect app record and upload/distribute with
Xcode. Supply review contact and signing information directly to Apple, never in
public source. Follow any account/agreement steps personally when required.
