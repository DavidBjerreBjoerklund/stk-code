#!/bin/bash
# Run in a separate build directory containing dependencies-appletvos and
# SuperTuxKart-1.5-src/data. Set TEAM_ID and DEVICE_ID for signed builds.
set -eu
src="$(cd "$(dirname "$0")/.." && pwd)"
d="$PWD/dependencies-appletvos"
assets="${STK_TVOS_ASSETS:-$PWD/SuperTuxKart-1.5-src/data}"
test -f "$d/lib/libSDL2.a" && test -d "$assets/karts" || {
    echo "Missing tvOS dependencies or game data. See tvos/README.md." >&2
    exit 1
}
swift "$src/tvos/catalog.swift" "$src/data/supertuxkart_1024.png"
cmake -S "$src" -B build -G Xcode \
    -DCMAKE_SYSTEM_NAME=tvOS \
    -DCMAKE_OSX_SYSROOT=appletvos \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=16.0 \
    -DIOS_IMAGES_XCASSETS="$PWD/TV.xcassets" \
    -DIOS=ON \
    -DBUILD_SQUISH_WITH_SSE2=OFF \
    -DIOS_BUILD_VERSION=1 \
    -DUSE_WIIUSE=OFF \
    -DUSE_SQLITE3=OFF \
    -DUSE_CRYPTO_OPENSSL=OFF \
    -DSTK_TVOS_ASSETS="$assets" \
    -DCHECK_ASSETS=OFF \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DCMAKE_FIND_ROOT_PATH="$d" \
    -DCMAKE_PREFIX_PATH="$d" \
    -DCURL_LIBRARY="$d/lib/libcurl.a;$d/lib/libmbedtls.a;$d/lib/libmbedx509.a"
flags=(-destination 'generic/platform=tvOS' CODE_SIGNING_ALLOWED=NO)
if [[ -n "${TEAM_ID:-}" || -n "${DEVICE_ID:-}" ]]; then
    flags=(-destination "platform=tvOS,id=${DEVICE_ID:?Set DEVICE_ID}"
        -allowProvisioningUpdates -allowProvisioningDeviceRegistration
        "DEVELOPMENT_TEAM=${TEAM_ID:?Set TEAM_ID}" CODE_SIGN_STYLE=Automatic
        "CODE_SIGN_IDENTITY=Apple Development")
fi
xcodebuild -project build/SuperTuxKart.xcodeproj -scheme supertuxkart \
    -configuration Release -sdk appletvos -derivedDataPath "$PWD/derived" \
    OBJROOT="$PWD/build/build" SYMROOT="$PWD/products" "${flags[@]}"
if [[ "${1:-}" == --install ]]; then
    : "${DEVICE_ID:?Installation requires a signed build}"
    stage=$(mktemp -d)
    trap 'rm -rf "$stage"' EXIT
    app="$stage/supertuxkart.app"
    ditto --noextattr --norsrc build/Release-appletvos/supertuxkart.app "$app"
    codesign --verify --strict "$app"
    xcrun devicectl device install app --device "$DEVICE_ID" "$app"
fi
