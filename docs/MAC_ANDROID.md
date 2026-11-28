# Mac and Android beta builds

QCPad is free and open source (MIT). It is an independent editor, not an official
Neural DSP product. The Mac, Android and iPad hosts ship the same `web/` editor;
none is a remote desktop view of Cortex Control. Existing feature limitations,
including disabled 2-Track Looper and retained-original-only IR export, apply to
all platforms. The current native protocol target is CorOS 4.1.1.

| Platform | Direct route | PedalBridge route |
|---|---|---|
| Apple silicon Mac, macOS 14+ | Bundled local Python/HID engine, no driver extension or external server | Shared Bluetooth/pinned transport client |
| Android 10+, 64-bit ARM or x86 | Experimental USB host/OTG adapter; explicit USB permission | Bluetooth helper selection with remembered private local identity |
| iPad development build | Experimental M-series DriverKit route; still unqualified | Bluetooth to Mac/Pi helper |
| iPad TestFlight build | Excludes the unqualified experimental driver | PedalBridge only |

**Qualification:** Mac Bluetooth→Pi→QC USB split/merge editing and two remembered
helper relaunches are physically tested on Apple build36. See
[spare/restoration record](SPLIT_DRAG_HARDWARE.md). Shared browser/transaction tests,
Mac WebKit layouts and worker startup, and Android emulator/Python startup pass.
Physical direct Mac/Android USB and Android radio qualification remain pending.
Direct Android USB is experimental and refuses an unrecognized QC HID descriptor.
Older 32-bit Android devices are not supported.

## Install

Download the Mac ZIP or Android APK from GitHub Releases. On Mac, unzip and move
QCPad.app to Applications. This Apple-silicon beta is development-signed and not
notarized. On Android, install the APK and allow the expected Bluetooth/USB
permissions for your chosen connection. Both installations keep their own settings.
No account, pairing token, Wi-Fi configuration or private signing key is included.

Open Preferences and choose **Direct USB** or **PedalBridge**. A direct pedal must
not also be owned by Cortex Control or the local helper. The shared editor retains
context/readback and no-replay guards; a failed connection never resends a write.
Android claims only the measured editor HID interface, not USB audio interfaces.
Neither host changes the system audio input, output, gain or studio routing.

For PedalBridge, install its Mac or Pi package and select that helper. Each app
remembers its own choice. PedalBridge 0.4.12 adds preset dependency notes; older
helpers still export valid presets but do not supply the new note.

## Individual preset portability

Load the preset, then Directory → Library tools → Export current. Save the
`.qcpreset` plus its **Dependencies.txt** note, or use Share (AirDrop on Apple
platforms). The same file imports in QCPad on another platform into a verified
empty slot. The destination must run the supported CorOS version, with required
models, captures and IRs installed. The note also lives inside the JSON document.

Capture and IR audio are **not bundled**. The note lists supported Capture/IR
Loader references across scenes, exact asset IDs, readable names when metadata
is available, and row/block/IR-slot locations. Missing names are reported honestly.
Original WAVs retained from QCPad IR imports can be exported separately; existing
pedal-only IRs and Capture files cannot currently be downloaded. This format is
not a Cortex Control standalone import format.

On Mac, Save writes the preset and an adjacent dependency note (using a fresh
note name if one already exists); Share offers both files. On Android, a preset
with dependencies uses a folder picker to write both files; Share grants temporary
read access to just those export files. The separate Save dependency note button
is available on every platform. No storage-wide permission is required.

## Build

Use Python 3.13 in `work/venv` with the project's dependencies plus PyInstaller,
and Node for shared UI tests. `python scripts/build_mac.py` produces the Mac app;
set `CODE_SIGN_IDENTITY` to your own identity, or `-` for local ad-hoc signing.
No Mac account identifier is hardcoded into the build scripts.

For Android, install JDK 17 and Android SDK/platform/build-tools 35 outside the
source tree. Set `JAVA_HOME`, `ANDROID_SDK_ROOT` and optionally
`QCPAD_BUILD_PYTHON`, then run `python scripts/build_android.py`. The script fetches
the official pinned Gradle wrapper and stages shared sources/assets; caches and
outputs remain under ignored `work/`/`build/` folders. Chaquopy embeds Python 3.13;
its MIT notices and bundled dependencies must stay with the APK. A personal
release key can be supplied using `QCPAD_ANDROID_SIGNING_FILE` (Java properties:
storeFile, storePassword, keyAlias, keyPassword). Without it, local builds use a
development/debug key. Never commit that file or keystore.

For the App Store host, set `QCPAD_DISTRIBUTION=1` and `CORTEXPAD_TEAM_ID` while
running `scripts/prepare_project.py`, then archive `QCPadStore.xcodeproj`. This
separate target excludes experimental DriverKit/Python and their restricted
entitlements. It uses PedalBridge; do not advertise direct iPad USB as qualified.
The normal development project retains the experimental direct route.

## TestFlight status for 0.12.0 (34)

The bridge-only archive builds successfully. Upload currently stops at “Error
Downloading App Information”: App Store Connect returns no app record for the
bundle identifier, and the web session requires sign-in. The archive is not an
uploaded, approved or available TestFlight build. Create the app record in the
owner's signed-in App Store Connect account before retrying upload/review.
