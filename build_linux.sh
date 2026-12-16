#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: ./build_linux.sh [--sdk PATH] [--metal-installer PATH]

Build an unsigned iOS IPA on Linux with xtool.

Options:
  --sdk PATH              Install a local darwin.xtoolsdk before building.
  --metal-installer PATH  Install Apple's Metal Developer Tools .exe before building.
  -h, --help              Show this help.

Without these options, the script requires the Darwin SDK and Metal toolchain
to already be installed in xtool.
EOF
}

sdk_path="${DARWIN_SDK_PATH:-}"
metal_installer_path="${METAL_INSTALLER_PATH:-}"

while (($#)); do
    case "$1" in
        --sdk)
            if (($# < 2)); then
                echo "Missing path after --sdk" >&2
                exit 2
            fi
            sdk_path="$2"
            shift 2
            ;;
        --metal-installer)
            if (($# < 2)); then
                echo "Missing path after --metal-installer" >&2
                exit 2
            fi
            metal_installer_path="$2"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [[ -n "$sdk_path" && "$sdk_path" != /* ]]; then
    sdk_path="$PWD/$sdk_path"
fi
if [[ -n "$metal_installer_path" && "$metal_installer_path" != /* ]]; then
    metal_installer_path="$PWD/$metal_installer_path"
fi
cd "$repo_root"

if [[ "$(uname -s)" != "Linux" ]]; then
    echo "This build script is intended for Linux." >&2
    exit 1
fi

if [[ -n "$sdk_path" && ! -s "$sdk_path" ]]; then
    echo "Darwin SDK file does not exist or is empty: $sdk_path" >&2
    exit 1
fi
if [[ -n "$metal_installer_path" && ! -s "$metal_installer_path" ]]; then
    echo "Metal installer does not exist or is empty: $metal_installer_path" >&2
    exit 1
fi

for command_name in xtool swift wine rustc cargo rustup python3; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        echo "Required command not found: $command_name" >&2
        exit 1
    fi
done

if [[ -n "$sdk_path" ]]; then
    xtool sdk install "$sdk_path"
fi

sdk_list="$(swift sdk list)"
if ! grep -iq darwin <<<"$sdk_list"; then
    echo "Darwin SDK is missing. Pass --sdk /path/to/darwin.xtoolsdk." >&2
    exit 1
fi

if [[ -n "$metal_installer_path" ]]; then
    xtool metal-toolchain install "$metal_installer_path"
fi

metal_status="$(xtool metal-toolchain status)"
if ! grep -qi "status: installed" <<<"$metal_status"; then
    echo "Metal toolchain is missing. Pass --metal-installer /path/to/installer.exe." >&2
    exit 1
fi

project_file="$repo_root/ALVRClient.xcodeproj/project.pbxproj"
project_backup="$(mktemp)"
cp -p "$project_file" "$project_backup"
restore_project() {
    cp -p "$project_backup" "$project_file"
    rm -f -- "$project_backup"
}
trap restore_project EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

echo "Building ALVR iOS core..."
chmod +x build_and_repack.sh repack_alvr_client_linux.sh
./build_and_repack.sh

echo "Preparing Xcode project for xtool on Linux..."
python3 .github/scripts/prepare-xtool-linux.py

echo "Building unsigned iOS IPA..."
xtool dev build \
    --configuration release \
    --triple arm64-apple-ios \
    --ipa

ipa_path="$repo_root/xtool/ALVRClient.ipa"
if [[ ! -s "$ipa_path" ]]; then
    echo "xtool did not produce the expected IPA: $ipa_path" >&2
    exit 1
fi

echo "Build complete: $ipa_path"
