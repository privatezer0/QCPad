# Owner beta acceptance — November 30, 2026

The owner considers the following complete and ready for beta testers, after
the final repeat of the independent Pi fresh-flash test:

| Platform | Delivered package | Notes |
| --- | --- | --- |
| M-series iPad | QCPad-iPad-1.0-build60-development.ipa | Full direct USB + PedalBridge; driver 10 preserved |
| A16 iPad | QCPad-iPad-A16-1.0-build60-development.ipa | PedalBridge; direct DriverKit USB unsupported on A16 |
| Android | QCPad-Android-0.13.4-beta.1-build10.apk | Signed sideload beta, direct USB + PedalBridge |

The packages are copied unchanged from the tested owner deliveries. Android has
not been silently rebuilt or relabeled 1.0. No client, preset or helper settings
were changed while assembling the Beta Installers folder.

The preceding independent flash passed discovery, connection and live controls
on all three tablets. The final repeat also found the Pi on all three tablets (owner-reported).
That repeat confirms discovery; live controls were explicitly confirmed on the
preceding cycle. This acceptance does not invent
new per-command/per-transport tests or claim Pi Zero 2 hardware qualification.
See TESTING.md and the iOS smoke records for the detailed evidence.

Development IPAs install only on provisioned devices; they are backups, not a
public sideload method for arbitrary iPads. The final iOS 1.0 (60) TestFlight build was uploaded using the same tested
shared UI; Apple approved it and assigned QCPad Public Beta. See TESTFLIGHT.md. Full M-series direct USB distribution remains
subject to Apple's DriverKit approval. Owner beta acceptance does not override
Apple's distribution requirements. The independent 2-Track Looper stays disabled.
