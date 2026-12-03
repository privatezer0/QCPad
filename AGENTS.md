## iPhone direction — owner instruction, 2026-12-03

Build the full QCPad iOS editor for iPhone with the same visual identity and
features, using phone-appropriate layouts and PedalBridge. Keep the phone target
and build resources separate from the tested full iPad app/USB driver/runtime.
Do not replace or reduce the working iPad installation. USB MIDI control-only is
a separate future task, explicitly deferred by the owner. Native phone rendering,
phone gesture regressions and existing tablet/browser/Python checks are required;
fixtures and packaging do not establish physical pedal editing qualification.

# QCPad

- Work, caches and builds on external Alian. Owner sessions with access must read privatezer0/Handoff before continuing. Public contributors should use the sanitized README, AI_HANDOFF.md and TESTING.md in this repository. Preserve unrelated owner projects and audio settings.
- Preserve all owner presets and unsaved edits. Back up the live grid privately before hardware edits. Use a newly verified EMPTY spare slot for tests, never saved owner presets. Restore test changes. Never use read_preset for live inspection: it recalls a stored preset and discards edits. Use read_current_preset.
- Full editing is Quad Cortex USB HID. Normal iPad public APIs expose MIDI, not this full editor transport. Do not present a Mac bridge as standalone USB editing. DriverKit requires M-series iPads, driver entitlement and user enablement; do not weaken system protections or claim it works without testing.
- Exact source-credit/MIT notices for vendored pyquadcortex must remain. CorOS4.1.1 is not the upstream measured profile: record each local hardware check, never falsely mark upstream operations verified.
- Match the inspected desktop GRID/DIRECTORY layout, four rows of eight cells, category/model sidebar, scene buttons, parameter strip and footer. Original line icons/artwork; no Neural DSP account/branding impersonation. Unsupported features must say so instead of simulating success.
- Legacy companion binds only with an unguessable per-install token, TLS with pinned certificate on iPad, bounded requests, a single serialized USB session and readback. No secrets, keys, owner raw backups, catalogs, captures/audio, screenshots, installers or third-party binaries in Git.
- USB MIDI must target only the chosen Quad Cortex endpoint/channel and report its restricted capabilities clearly. No automatic parameter/save writes on launch or connection.
- Commit source/tests/docs and push after completed features/builds; never force push. Update Handoff and mirror validated installers to both owner Latest Version folders with complete SHA256 readbacks before removing superseded affected versions.

## Historical owner correction — superseded by later PedalBridge direction

The requested product is standalone editing with Quad Cortex connected directly to iPad. The owner explicitly rejected the Mac bridge substitution. Continue the native DriverKit/iPad implementation; do not make bridge work the default path or describe old Mac USB tests as proof of native iPad USB. Apple development entitlements are available without distribution approval; signed development driver/app profiles were successfully generated. Distribution approval remains separate. Do not bypass driver enablement or system protections. Keep the app awake while in the foreground as explicitly requested.

## Current owner direction — later on 2026-11-24

The owner stopped the direct-iPad USB route and chose PedalBridge on Mac/Pi, with Quad Cortex connected to the helper by USB and the tablet connected over the network. This supersedes the historical direct-USB instruction above. The product/repository is QCPad, separate from StadiumPad. Do not resume DriverKit work or claim QC bridge support already exists; that adapter remains planned. Preserve technical bundle IDs, storage/Keychain keys and historical driver identifiers during the branding change. Owner confirmed the app-specific Drivers entry is visible and already enabled; registration APIs alone did not prove driver operation.

## Implemented current route — QCPad0.3.0(12)

The owner explicitly requested bridge-only QCPad. Current target uses ios/BridgeClient.swift
and UIKit/WKWebView only; no DriverKit, CPython, NativeEditor or direct CoreMIDI is
built into the app. PedalBridge0.2 implements the server-side QC adapter; read
README/TESTING for actual qualification, separate Stadium/QC leases and remaining
limits. Maintain Keychain/pinning/no-replay/context guards. Legacy driver files
are historical, excluded from the generated project. Do not re-embed them.

Current 0.3.1(13) touch/mode/sync results and spare restoration are recorded at the top of TESTING.md/AI_HANDOFF.md. Pure pedal UI selection remains unresolved.

## Current owner direction — 2026-11-26 dual transport

The owner now explicitly requests direct-connected OR PedalBridge QCPad, with the
StadiumPad Bluetooth appliance experience. This supersedes bridge-only directions
above. The app remembers USB/bridge and an independent BLE helper. No routine login,
code/link or launch chooser. Retained DriverKit/CPython are embedded again; native
engine starts only in USB mode and stops before route switch. Direct full editing
still needs M-series hardware, enabled driver and actual USB qualification; never
claim a compiled build or enabled switch proves it. Pi uses the exact-descriptor
QC hidraw endpoint because its hidapi-libusb handle was openable but silent. Preserve
all original tone/write guards and source credits. No direct QC Wi-Fi editor exists.

## Owner-authorized feature completion — 2026-11-27

Implement the non-cloud parity backlog, starting with editing foundations, scene/expression, routing and Global EQ; test on newly verified spare presets, install on the owner's iPad and push source/tests/docs. Cloud/Cortex Cloud/account services are excluded by explicit owner instruction. The owner requests unattended work and screen-awake behavior; keep foreground idle prevention enabled. Physical steps may be requested through the separately authorized private text channel when necessary, without putting contact details in this public repo. Preserve existing saved presets and unrelated studio settings; snapshot/restore global controls when qualifying them. Deliver tested increments and keep the remaining backlog explicit.

## Preserve the tested full build — owner instruction, 2026-11-28

Continue from the complete working feature set when making fixes. Do not replace
the owner's full USB-capable installation with a reduced bridge-only build during
TestFlight work. Keep existing features and presets intact; explicitly distinguish
distribution limitations from the owner's installed app. Direct iPad USB is the
current test priority; establish a real read-only connection before spare-preset
parameter tests. Local fixtures alone do not qualify pedal editing.

## Protect iOS during Mac and Android work — owner instruction, 2026-11-29

The working full iOS app is the regression baseline, not a disposable build. Keep
Mac, Android and iOS build outputs separate. Do not remove or replace iOS features,
USB driver/runtime, bundle identifiers, saved connection choices or preset data to
make another platform compile. Platform-specific changes belong behind that
platform's implementation boundary. Shared web/protocol changes require the full
QCPad browser and Python suites and full iOS bundle validation before delivery.
Requalify affected iOS USB and PedalBridge paths on spare presets before calling
the shared change complete; compilation or fixtures do not prove pedal behavior.
Retain the last validated full iOS installer until its replacement passes. Record
any remaining hardware checks explicitly. Mac QCPad and Android rollout remains
separate from the currently authorized Mac PedalBridge helper update.
