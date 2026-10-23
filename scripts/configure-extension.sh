#!/bin/sh
set -eu
resources="$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH"
mkdir -p "$resources"
rm -f "$resources/fixture.html" "$resources/fixture.js"
if [ "$CONFIGURATION" = "Debug" ]; then
  printf '%s\n' 'globalThis.SAFARI_OTP_DEBUG = true;' > "$resources/build-config.js"
  cp "$SRCROOT/Extension/DebugResources/fixture.html" "$resources/fixture.html"
  cp "$SRCROOT/Extension/DebugResources/fixture.js" "$resources/fixture.js"
else
  printf '%s\n' 'globalThis.SAFARI_OTP_DEBUG = false;' > "$resources/build-config.js"
fi
