# QCPad TestFlight preparation

App: **QCPad**. iPad bundle ID: `com.privatezero.cortexpad`.
Version: **0.12.0 (34)**. Proposed SKU: `qcpad-ios`.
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

## Observed status

Archive succeeded locally. Xcode export/upload failed with “Error Downloading
App Information”; its App Store Connect query returned zero matching apps. The
Safari and separate browser sessions both required web sign-in. No app record was
created, no upload completed, and no beta review or approval is claimed. The signed
archive remains private and ready for the app-record/sign-in step.
