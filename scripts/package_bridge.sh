#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
mkdir -p build work
xcrun swiftc native/MIDICommand.swift -o build/cortexpad-midi -framework CoreMIDI -module-cache-path work/module-cache
work/venv/bin/python scripts/collect_licenses.py
work/venv/bin/python -m PyInstaller --noconfirm --clean --windowed --name 'CortexPad Bridge' --osx-bundle-identifier com.privatezero.cortexpadbridge --paths . --paths third_party/pyquadcortex --collect-all pyquadcortex --hidden-import hid --add-data "$PWD/build/BridgeLicenses:Licenses" --add-binary "$PWD/build/cortexpad-midi:build" --distpath build/dist --workpath work/pyinstaller --specpath work companion/app.py
