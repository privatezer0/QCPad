# QCPad / PedalBridge connection

The current iPad app supports PedalBridge and an experimental direct USB route. Neural DSP created Quad Cortex
and Cortex Control; this independent tool is intended to make tablet use convenient
and does not diminish that work or imply endorsement. The helper uses Stokes'
MIT-licensed pyquadcortex USB research; its exact upstream revision/license are
retained in this repository and in PedalBridge. No Neural DSP editor binaries or
artwork are bundled in the iPad app. Earlier implementation notes below are history.

---

# Acknowledgements

Thank you to **Neural DSP** for developing Quad Cortex, CorOS and Cortex Control. Their DSP, hardware and desktop editor make this project possible. CortexPad is an unofficial experiment intended to provide an iPad control surface; it is not a criticism of their work or a replacement for their support. Quad Cortex, Cortex Control and Neural DSP names belong to their respective owners. No affiliation or endorsement is implied.

The essential USB protocol work is **Stokes’ [pyquadcortex](https://github.com/stokes-audio/pyquadcortex)**, copyright 2026 Stokes, MIT. Vendored from commit `d8d40f3` (full revision in `third_party/UPSTREAM.md`). Its transport, protobuf schema, catalog conversion and careful hardware findings supply the bridge’s editor implementation. Thank you for the unusually detailed protocol documentation and explicit refusal of unverified controls. The upstream MIT license remains at `third_party/pyquadcortex/LICENSE`.

Cortex Control’s installed desktop interface was the visual/interaction reference. CortexPad’s UI and SVG icons were written independently; official images, logos, DSP binaries, factory presets and capture audio are not redistributed.

Runtime/build dependencies include Python (PSF license), hidapi/Python hidapi (their included license terms), protobuf (BSD-3-Clause), typing_extensions (PSF), PyInstaller (GPL with bootloader exception) and Playwright (Apache-2.0). Package-provided copyright and license files must remain in distributed bundles. UIKit, WebKit, CoreMIDI, Security and CryptoKit are Apple system frameworks supplied by the OS.

The native driver/user-client integration was informed by Apple's [Communicating between a DriverKit extension and a client app](https://developer.apple.com/documentation/driverkit/communicating-between-a-driverkit-extension-and-a-client-app) sample and public USBDriverKit headers. The sample's MIT-style license is retained at third_party/AppleDriverSample-LICENSE.txt.

The on-device runtime uses [BeeWare Python-Apple-support](https://github.com/beeware/Python-Apple-support), fixed build3.13-b18 (CPython3.13.18), and CPython's public embedding API. Thank you to the BeeWare and Python contributors. The Python license and package-provided notices are copied into the app's engine/Licenses directory; the standard library's own notices remain bundled. Runtime binaries are downloaded for builds, not committed to this source repository.

The Bluetooth discovery, bounded L2CAP multiplexer and raw-DEFLATE framing are shared with this owner’s MIT-licensed StadiumPad implementation. QCPad uses independent saved helper settings and the QC editor lease.

Preset A–H letter colors follow the [official CorOS 4.1.1 manual Gig View reference](https://neuraldsp.com/manual/quad-cortex). The bank number stays white, and scene colors continue to come from the connected preset. The reference image is used only for local inspection and is not redistributed.

The installed Cortex Control's Global EQ model definitions were consulted to
identify the official control ranges and frequency taper. QCPad uses its own UI
code and artwork; no Neural DSP application resources or binaries are distributed.

## Mac and Android hosts

- Chaquopy Python SDK17.2 (MIT): https://github.com/chaquo/chaquopy — Android Python runtime and Java bridge.
- AndroidX Core (Apache2.0): https://developer.android.com/jetpack/androidx — narrowly scoped file sharing.
- Gradle wrapper (Apache2.0): https://github.com/gradle/gradle — fetched and checksum-verified by the build script, not vendored as a binary.
- Android BLE transport/store derived from StadiumPad (MIT), retaining its private local identity and no-replay behavior.
- AppKit/WebKit/Core Bluetooth/CoreMIDI are Apple system frameworks. No Neural DSP artwork is included.
