#!/bin/sh
# Convert the existing artwork to macOS icon sizes; preserve the source master.
set -eu
icon_work="$DERIVED_FILE_DIR/SafariOTPIcon.iconset"
mkdir -p "$icon_work" "$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH"
for size in 16 32 128 256 512; do
  /usr/bin/sips -z "$size" "$size" "$SRCROOT/assets/brand/icon-master.png" --out "$icon_work/icon_${size}x${size}.png" >/dev/null
  double=$((size * 2))
  /usr/bin/sips -z "$double" "$double" "$SRCROOT/assets/brand/icon-master.png" --out "$icon_work/icon_${size}x${size}@2x.png" >/dev/null
done
/usr/bin/iconutil -c icns "$icon_work" -o "$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH/AppIcon.icns"
