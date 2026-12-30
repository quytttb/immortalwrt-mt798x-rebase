#!/bin/bash
# Build Viettel firmware. BL2/FIP (bootloader) are published separately from
# https://github.com/quytttb/bl-mt798x-dhcpd and are linked from the release
# notes instead of being cloned or built here.
#
# Usage: ./scripts/build-viettel.sh [defconfig]

set -euo pipefail

DEFCONFIG="${1:-defconfig/viettel-only.config}"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FIRMWARE_VERSION="${FIRMWARE_VERSION:-$(git describe --tags --always --dirty)}"
cd "$REPO_ROOT"

# Steps 1-4: feeds, Aurora, translations, and the requested defconfig.
bash scripts/prepare-build.sh "$DEFCONFIG"

echo ""
echo "=== Bước 5: Download sources ==="
make download -j8 || make download -j1 V=s

echo ""
echo "=== Bước 6: Build firmware ==="
make -j"$(nproc)" V=s || {
    echo "Parallel build failed, retrying single-thread..."
    make -j1 V=s
}

echo ""
echo "=== Bước 7: Collect firmware artifacts ==="
rm -rf dist
mkdir -p dist
shopt -s nullglob
for image in bin/targets/mediatek/filogic/*viettel_nr3053*.itb \
             bin/targets/mediatek/filogic/*viettel_32x6*.itb; do
    cp "$image" dist/
done
cp bin/targets/mediatek/filogic/sha256sums dist/ 2>/dev/null || true
shopt -u nullglob

# Keep the release description coupled to the exact files that passed validation.
bash scripts/generate-release-notes.sh dist "$FIRMWARE_VERSION" > dist/release-notes.md

# Regenerate checksums for the collected firmware artifacts.
(
    cd dist
    rm -f sha256sums
    sha256sum -- * > sha256sums
)

bash scripts/verify-viettel-artifacts.sh dist

echo ""
echo "Artifacts:"
ls -lh dist/
echo ""
echo "Build hoàn tất. Firmware trong thư mục dist/"
echo "Bootloader (FIP/BL2): https://github.com/quytttb/bl-mt798x-dhcpd/releases"
