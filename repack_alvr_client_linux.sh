#!/usr/bin/env bash
set -euo pipefail

BUILDDIR="ALVR/target/aarch64-apple-ios/distribution"
HEADERPATH="ALVR/alvr_client_core.h"
LIBRARY="ALVRClientCore.xcframework/ios-arm64/libalvr_client_core.dylib"

test -s "$BUILDDIR/libalvr_client_core.dylib"
test -s "$HEADERPATH"

rm -rf ALVRClientCore.xcframework
mkdir -p "$(dirname "$LIBRARY")/Headers"
cp "$BUILDDIR/libalvr_client_core.dylib" "$LIBRARY"
cp "$HEADERPATH" "$(dirname "$LIBRARY")/Headers/alvr_client_core.h"

python3 - <<'PY'
import plistlib
from pathlib import Path

info = {
    "AvailableLibraries": [
        {
            "LibraryIdentifier": "ios-arm64",
            "LibraryPath": "libalvr_client_core.dylib",
            "HeadersPath": "Headers",
            "SupportedArchitectures": ["arm64"],
            "SupportedPlatform": "ios",
        }
    ],
    "CFBundlePackageType": "XFWK",
    "XCFrameworkFormatVersion": "1.0",
}

with Path("ALVRClientCore.xcframework/Info.plist").open("wb") as file:
    plistlib.dump(info, file, fmt=plistlib.FMT_XML)
PY
