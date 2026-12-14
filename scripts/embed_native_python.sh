#!/bin/bash
set -euo pipefail
source "$PROJECT_DIR/work/python-ios/Python.xcframework/build/utils.sh"
# Stage manifests beside extensions so the upstream converter moves them into
# each framework BEFORE signing. Do not modify the shared downloaded runtime.
install_stdlib work/python-ios/Python.xcframework
/usr/bin/python3 "$PROJECT_DIR/scripts/python_privacy.py" stage "$CODESIGNING_FOLDER_PATH/python/lib"
for stdlib in "$CODESIGNING_FOLDER_PATH"/python/lib/python*/lib-dynload; do
 process_dylibs work/python-ios/Python.xcframework "${stdlib#"$CODESIGNING_FOLDER_PATH/"}"
done
/usr/bin/python3 "$PROJECT_DIR/scripts/python_privacy.py" validate "$CODESIGNING_FOLDER_PATH"
if [ "$PLATFORM_NAME" = iphoneos ]; then
 # Remove obsolete debug bundles before embedding the one canonical driver.
 rm -rf "$TARGET_BUILD_DIR/$SYSTEM_EXTENSIONS_FOLDER_PATH/CortexUSBDriver.dext"
 mkdir -p "$TARGET_BUILD_DIR/$SYSTEM_EXTENSIONS_FOLDER_PATH"
 driver="$PROJECT_DIR/build/Driver/Build/Products/Debug-driverkit/com.privatezero.cortexpad.usbdriver.dext"
 test -d "$driver" || { echo "Build the scoped USB driver first."; exit 1; }
 ditto "$driver" "$TARGET_BUILD_DIR/$SYSTEM_EXTENSIONS_FOLDER_PATH/com.privatezero.cortexpad.usbdriver.dext"

fi
