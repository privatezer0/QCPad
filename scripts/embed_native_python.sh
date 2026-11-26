#!/bin/bash
set -euo pipefail
source "$PROJECT_DIR/work/python-ios/Python.xcframework/build/utils.sh"
install_python work/python-ios/Python.xcframework
if [ "$PLATFORM_NAME" = iphoneos ]; then
 # Remove obsolete debug bundles before embedding the one canonical driver.
 rm -rf "$TARGET_BUILD_DIR/$SYSTEM_EXTENSIONS_FOLDER_PATH/CortexUSBDriver.dext"
 mkdir -p "$TARGET_BUILD_DIR/$SYSTEM_EXTENSIONS_FOLDER_PATH"
 driver="$PROJECT_DIR/build/Driver/Build/Products/Debug-driverkit/com.privatezero.cortexpad.usbdriver.dext"
 test -d "$driver" || { echo "Build the scoped USB driver first."; exit 1; }
 ditto "$driver" "$TARGET_BUILD_DIR/$SYSTEM_EXTENSIONS_FOLDER_PATH/com.privatezero.cortexpad.usbdriver.dext"

fi
