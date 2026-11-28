# Apple37 / Android3 qualification

## Delivered change and limits

Undo/Redo have original bent-arrow icons plus explicit labels and high-contrast
buttons. Removing the64-entry application cap preserves longer runs of supported
safe edits.100 consecutive entries can be undone in the regression. This does not
extend coverage to all edit types: unsupported structural/model/routing mutations
can reset history. Native firmware history integration remains withheld.

## Physical read-only checks

- iPad: updated0.12.2(37) installed/launched; foreground screen-awake policy retained.
  Owner confirmed split touch behavior. XCTest automation has not been qualified.
- TCL Android: installed0.12.2(code3), accepted standard OS Bluetooth enable/nearby
  permissions, read remembered Pi helper, native QC state, catalog and five later
  snapshots without changing the pedal. Initial state acquisition took4.16seconds;
  this includes connection/initialization and is not an edit-latency measurement.
- Android StadiumPad via Pi USB: connected snapshot with39blocks, three Matrix
  outputs, USB availability true; initial read1.351seconds. iPad QCPad retained its
  QC lease concurrently. Different pedal leases can coexist; same-pedal editing
  remains exclusive. Saved helper selections were not overwritten by the probe.
- Normal Android StadiumPad direct Wi-Fi UI displayed live grid/EQ. Matrix correctly
  explained USB is required. No production data was cleared or app uninstalled.

Native opt-in instrumentation uses readOnlyBridge=true, existing permissions and
saved helper identity. It sends no pedal editing command. Default acceptance runner
retains its emulator-only guard. Private traces, device identifiers and native tone
backups stay outside Git. Physical Android direct USB and gesture write tests are
not inferred from these reads.

## Preservation and resources

The owner tone had unsaved edits, so no preset recall or write qualification was
attempted in this increment. Independent full normalized fingerprint matched the
recorded original, including15effects/settings. No Looper/global/audio changes.
Stopped task emulator/simulator and three idle Gradle workers; removed5.86GiB of
known generated build/cache directories while preserving current archives, source,
installers and private backups. New builds use one Gradle worker without a persistent
daemon and repository-specific external PyInstaller caches.

## Beta

Apple0.12.2(37) processed and was submitted to external Beta App Review. Live status:
Waiting for Review. Automatic tester notifications off; no approval or invitation
claimed. Distribution archive excludes experimental direct-iPad USB/DriverKit.

## Delivery verification

130 QCPad and213 PedalBridge Python tests pass; the full19-file browser regression
passed earlier in this increment. Android StadiumPad codec checks, eight parity
loopbacks and six selection loopbacks pass against the final production classes.
Signed final apps installed without clearing data: Mac/iPad0.12.2(37), Android
0.12.2(3), StadiumPad Android1.3.3(13), helper Mac0.4.13(18) and live Pi0.4.13.
Six affected installers passed full SHA256 readback in both owner delivery folders.
Development iPad IPA stays private; public releases contain only distributable
MacZIP/AndroidAPK/helper packages. Installed test-only Android runners removed.

Android power service reports Awake/stay-on with normal StadiumPad foreground;
iPad QCPad process and live helper QC lease are present. No studio apps or audio
settings were changed.
