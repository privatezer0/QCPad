# QCPad Android

**0.14.0-beta.1 (11): Android phones and tablets.** Phones now use the iPhone-style
compact portrait/landscape editor; tablets retain their landscape layout. Both
Direct USB and PedalBridge remain available. See [phone setup and actual test
results](../docs/ANDROID_PHONE.md), including physical USB/Bluetooth limits.

Native Android host with the exact shared `../web/` editor. Direct USB uses
Android USB host/OTG plus the same checked local Python engine; PedalBridge uses
the existing MIT Bluetooth codec and independent QC editor lease. No Cortex Cloud
or login is required. Saved helper identity stays in Android's private keystore.

Initial build: Android 10+, ARM64 or x86_64. Direct USB is experimental and requires
physical-device testing; a successful APK/emulator build is not USB qualification.
Only QC's measured editor interface is claimed; audio settings are not changed.

Build, installation, file portability and qualification boundaries are documented
in [Mac/Android notes](../docs/MAC_ANDROID.md). Signing keys, local.properties,
Gradle caches, staged Python, assets and APK outputs must remain outside Git.
