#!/bin/bash
set -euo pipefail
source "$PROJECT_DIR/work/python-ios/Python.xcframework/build/utils.sh"
install_python work/python-ios/Python.xcframework
if [ "$PLATFORM_NAME" = iphoneos ]; then
 mkdir -p "$TARGET_BUILD_DIR/$FULL_PRODUCT_NAME/Library/SystemExtensions"
 ditto "$PROJECT_DIR/build/Driver/Build/Products/Debug-driverkit/CortexUSBDriver.dext" "$TARGET_BUILD_DIR/$FULL_PRODUCT_NAME/Library/SystemExtensions/CortexUSBDriver.dext"
 /usr/bin/codesign --verify --strict "$TARGET_BUILD_DIR/$FULL_PRODUCT_NAME/Library/SystemExtensions/CortexUSBDriver.dext"
fi
