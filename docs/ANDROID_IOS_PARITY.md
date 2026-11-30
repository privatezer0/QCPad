# QCPad Android parity and beta delivery ledger

Updated November 29, 2026. Owner requests applying the last 24 hours of iOS
changes to Android before releasing a signed APK for direct sideloading. No Google
Play submission/review is required for that delivery. Shared source inclusion is
not an installed-APK test result. Keep the established signing identity and update
in place so user data/settings survive; never commit keystores or credentials.

## Changes since November 28 afternoon

| Change | Source/evidence | Android action and acceptance |
| --- | --- | --- |
| Bar sliders without circular thumbs; reduced height; Knobs/Sliders toggle in control-panel upper right | `90cc29b`, `8345ada`; shared web assets | Rebuild assets and physically test both controls, readability/grab targets and persistence. |
| Editor ownership interruption explains closing any other editors, releases ownership once and reconnects on OK; no interrupted-write replay | `90cc29b`, `3b8ee49`, `662e89a`; shared web/backend plus host adapters | Verify applicable direct/helper ownership scenarios and plain-language errors; do not copy Mac process-detection assumptions to a tablet. |
| Automatic prefers attached USB; explicit manual choice persists; QCPad falls back to its saved PedalBridge | `18278df`; Android Java and iOS host changes | Android source already has selection changes; qualify final APK startup, permission, relaunch, USB attach/detach, saved helper and override. No direct QC Wi-Fi or Stadium Hybrid mode. |
| Atomic direct state read prevents transient missing USB identity closing the control panel | `7c1b1fa`; shared `companion/direct_dispatch.py` used by Android | Confirm staged module matches source and real Android knob/slider polling keeps panel open. |
| Touch compatibility clicks cannot close/reopen a selected block after reflow; genuine second tap still closes it | `7c1b1fa`; shared `web/app.js` | Verify physical touch, rapid changes, polling, panel toggles and no text selection on both tablet sizes. |
| OK reconnect gets a fresh searching window instead of an immediate stale failure during native attachment, plus a permanent green button border (build53) | Build52; shared web; 20-second delayed recovery fixture | Include in APK; test USB and helper recovery without another Search tap, with no interrupted-write replay. |
| Quiet startup search, bounded unsuccessful discovery, practical help and retry; no premature settings chooser | `7c1b1fa`; shared web | Test USB/helper successful and failed starts, retry, late success and editor-busy message in APK. |
| Visible split/merge handles, immediate endpoint drag and guarded one-write release | `7c1b1fa`; build49 owner-assisted iPad/native readback passed | Port through shared assets; physical Android fork and return checks with all effects/settings preserved. |
| Drag + SPLIT onto a block creates before/after endpoints with live preview; no mandatory dropdowns | `2e943a3`, build50 owner confirmation; native pre-edit receipts include matching single-block branch | APK must contain current assets. Test occupied/empty cell drop, immediate preview, cancel/outside, busy lower row, native result, undo/redo and preservation. |
| Long-press either endpoint opens Delete split; movement cancels hold timer; outside dismissal cannot click a control underneath | Build51: owner-assisted direct-iPad deletion plus exact native baseline/restoration verified; browser checks at three sizes | Physical Android hold/delete, immediate drag, cancel/stale context and lower-row effects intact. Do not mark passed until installed APK is tested. |
| Preset Files export/import and dependency note hardware evidence expanded | `51844cf`; actual iPad Files export to Mac empty-slot import | Verify Android picker/share equivalent and cross-platform exported content. UIKit picker/test harness changes are iOS-specific, not code to copy into Android. |
| Qualification preserves saved route; monitoring warning does not misreport an acknowledged edit as failed | `062eaa4`, `c3fc52d`; iOS DEBUG harness | Keep equivalent Android spare/live backup, no replay and restoration evidence. Do not ship iOS diagnostic overlays as an Android product feature. |

`scripts/build_android.py` stages `web/` and `companion/` into the APK build inputs.
`android/app/src/main/python/android_engine.py` uses the shared DirectDispatcher.
Inspect the actual APK contents and test; do not assume an older installed APK
contains updated source. Retain all existing editor/library/file features, the
matching app icon, direct USB permission/host support and PedalBridge transport.
Apple DriverKit packaging/entitlement work is iOS-specific. 2-Track Looper remains
explicitly disabled on both platforms while unqualified. Cloud services are excluded.

## Delivery and final qualification

- iOS: build51 physical long-press/delete and restoration passed; finish direct USB
  connection/reconnection and saved-mode checks, PedalBridge reconnect checks, then
  final full release-package smoke test. Keep earlier test evidence separate from
  results on this exact release candidate.
- Apple: full USB Store export rechecked November29 and still fails because the
  Store driver profile lacks Apple's approved DriverKit/USB transport capabilities.
  Do not replace the owner's full installation with a reduced build or claim full
  USB TestFlight submitted. No approval email found in the current email check.
- Android: build/sign the current-source APK, install in place, run direct USB and
  PedalBridge checks plus changed-feature tests on actual tablets, verify restoration,
  then deliver APK/checksums and public source. No Play review dependency.
- PedalBridge: macOS installer and distributable Raspberry Pi image are requested
  beta deliverables. Existing packages are not automatically newly qualified releases.
  Pi first boot, guided setup, USB discovery, radios and web/service controls need
  actual appliance acceptance before an image is called distribution-ready.
- Pi Zero: owner expects hardware tomorrow. Exact model remains unconfirmed. Track
  and test it separately; do not claim the Pi5 image supports it without validation.

Use `docs/BETA_ACCEPTANCE.md` for route/feature cases and `TESTING.md` for actual
results. Preserve original saved and unsaved tones, test only on verified empty
spares, and verify complete restoration before moving cables or replacing an app.

Current priority: finish QCPad iOS, then Android signed sideload APK, then
PedalBridge. PedalBridge macOS delivery is a directly downloaded signed installer,
not TestFlight or App Store. Pi image delivery is also direct. Pi Zero hardware
validation follows arrival/model confirmation; no PedalBridge work started here.

Later first-run acceptance uses the extra Mac and regular iPad A16. No spare Pi
is available: back up the current Pi privately, then reset/reflash only in the
helper phase after both tablet builds. Test automatic discovery/USB detection,
BLE selection, Pi Wi-Fi setup and remembered relaunch without copied settings
or required terminal commands. Do not alter the current Pi during iOS smoke.

### November29, iOS54: forgiving connection recovery

Port the native Automatic helper recovery policy: retain a ready preferred
helper; on failure, probe nearby helper QC status without an editor write/lease,
then select only a unique ready helper matching the last confirmed QC identity.
Respect explicit USB/bridge overrides, stop stale discovery after manual choice,
keep USB first, and remember the recovered helper. Helper selection must preserve
an existing Automatic preference. Match the native handshake identity guard.
The shared page now retries ordinary idle disconnections automatically; competing
editors and interrupted/unconfirmed edits remain manual review/OK with no replay.
iOS54 actual Mac-unavailable→Pi recovery passed with exact native spare readback.
Android native policy and actual hardware recovery are still pending; do not infer
that updating the shared page implements the Android host behavior.

## Import sound check — build56 source

Shared UI and engine now list missing/unchecked Capture and IR sounds before
import, require explicit Import anyway consent, and recheck before the write.
Android native fallback sound-list filenames are prepared but no Android rebuild
or installed-device qualification is claimed. Keep this in the next Android pass.
Mac missing-sound-check build/install is **deferred by the owner** until requested;
shared source is present, but do not start the Mac release/test work yet.

## Import follow-up — build57 source

Musician-facing warning is short: actual sound names under Missing Captures /
Missing IRs, Cancel / Continue; no sound IDs or extra acknowledgement checkbox.
Exported sound list uses actual names, including native Capture hash/name strings.
Native file loading can reset Capture controls and bypass or clear unavailable IR
selections. Import now checks the new slot, recalls it, restores Capture controls,
sets bypass separately and verifies the saved result. Only missing audio choices
may use the pedal's unresolved fallback; those blocks are bypassed. All other
settings are verified strictly. Bring this shared source into the Android build
and repeat actual USB/helper tests. Mac build/install remains owner-deferred.
