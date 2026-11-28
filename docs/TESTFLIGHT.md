## Latest upload - Apple build 36

The remembered-helper reconnect fix was rebuilt as 0.12.1 (36), installed on the
owner's Mac and iPad, and uploaded successfully. App Store Connect currently
shows build36 **Processing**. Build35 remains **Waiting for Review** until the
replacement is ready to submit. No build36 review submission or approval is
claimed at this processing stage. The Store host remains PedalBridge-only.

# QCPad TestFlight preparation

App: **QCPad**. iPad bundle ID: `com.privatezero.cortexpad`.
Version: **0.12.1 (35)**. Proposed SKU: `qcpad-ios`.
Language: English (US). Category: Music. No payment/subscription or cloud login.
Privacy policy: `https://github.com/privatezer0/QCPad/blob/main/docs/PRIVACY.md`.
This is an unofficial independent editor, not affiliated with Neural DSP.

The archive is a PedalBridge-only iPad host. It excludes experimental DriverKit
and the embedded direct-USB engine/entitlements. Direct iPad USB is not qualified
and is not advertised as a working TestFlight feature. The Mac and Android hosts
retain their separate direct implementations, with the documented test boundaries.

## Build and upload

With your own signed-in Apple developer account/team:

```sh
QCPAD_DISTRIBUTION=1 CORTEXPAD_TEAM_ID=YOUR_TEAM python3 scripts/prepare_project.py
xcodebuild -project QCPadStore.xcodeproj -scheme CortexPad -configuration Release \
  -destination 'generic/platform=iOS' -archivePath build/QCPad.xcarchive \
  -derivedDataPath build/StoreDerived -allowProvisioningUpdates archive
```

Create the QCPad iOS app record in App Store Connect using that bundle ID, then
upload/distribute the archive with Xcode Organizer. Supply owner review contact
information directly in App Store Connect, not in this public repository. Follow
Apple's current agreements/authentication steps personally when required.

## Suggested beta testing notes

Requires Quad Cortex with the supported CorOS4.1.1 and PedalBridge0.4.12 on Mac
or Pi, connected to the pedal by USB. Select the helper in QCPad Preferences.
Test grid/model controls, scenes/stomps/Gig View, librarian operations and
individual `.qcpreset` import/export with dependency notes. Use spare presets.
Cloud services are not integrated. Independent2-Track Looper stays disabled;
pedal-only IR and Capture audio downloads are unavailable. Exported preset files
open in QCPad, not directly in Cortex Control.

## Observed status — November27,2026

QCPad **0.12.1 (35)** uploaded successfully, finished processing and was submitted
to **QCPad Public Beta** for external Beta App Review. App Store Connect visibly
shows **Waiting for Review**. It is not approved yet. This build includes direct
split/merge wire dragging, and is the same UI revision installed on the owner's
iPad. [Feature and delivery details](SPLIT_DRAG_DELIVERY.md).

The app-record/sign-in blocker is resolved. The initial0.12.0(34) submission was
removed from review and replaced by35 at the owner's request.34 remains uploaded,
Ready to Submit, without an active review. The beta description, feedback/privacy
URLs, review contact and hardware/setup notes were saved in App Store Connect.
No app login is required. Contact data, signing profiles and screenshots remain
private. Public tester invitation links have not been enabled and no testers
have been invited by this session.
