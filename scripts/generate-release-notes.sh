#!/bin/bash
# Generate the release body from the artifacts that were actually built.
set -euo pipefail

DIST_DIR="${1:-dist}"
VERSION="${2:-dev}"

[[ -d "$DIST_DIR" ]] || {
    echo "Artifact directory does not exist: $DIST_DIR" >&2
    exit 1
}

size_of() {
    stat --printf='%s bytes' "$DIST_DIR/$1"
}

cat <<EOF_BODY
## ImmortalWrt ${VERSION}

### Tiếng Việt

ImmortalWrt 25.12 (filogic / MT7981) cho Viettel NR3053 và 32X6.

Mỗi thiết bị có 2 file firmware + \`sha256sums\`. Kích thước bên dưới được lấy trực tiếp từ artifact đã build.

#### Viettel NR3053

| File | Thành phần | Kích thước | Cách dùng |
|------|------------|------------|-----------|
| \`immortalwrt-mediatek-filogic-viettel_nr3053-squashfs-sysupgrade.itb\` | Firmware | $(size_of immortalwrt-mediatek-filogic-viettel_nr3053-squashfs-sysupgrade.itb) | sysupgrade / TFTP (bootmenu [5]) |
| \`immortalwrt-mediatek-filogic-viettel_nr3053-initramfs-recovery.itb\` | Recovery RAM | $(size_of immortalwrt-mediatek-filogic-viettel_nr3053-initramfs-recovery.itb) | UART / TFTP test (bootmenu [2]) |

#### Viettel 32X6

| File | Thành phần | Kích thước | Cách dùng |
|------|------------|------------|-----------|
| \`immortalwrt-mediatek-filogic-viettel_32x6-squashfs-sysupgrade.itb\` | Firmware | $(size_of immortalwrt-mediatek-filogic-viettel_32x6-squashfs-sysupgrade.itb) | sysupgrade / TFTP (bootmenu [5]) |
| \`immortalwrt-mediatek-filogic-viettel_32x6-initramfs-recovery.itb\` | Recovery RAM | $(size_of immortalwrt-mediatek-filogic-viettel_32x6-initramfs-recovery.itb) | UART / TFTP test (bootmenu [2]) |

#### Bootloader (FIP / BL2)

FIP (ATF BL31 + U-Boot) và BL2 preloader không nằm trong release firmware này.
Tải file đúng model từ [quytttb/bl-mt798x-dhcpd Releases](https://github.com/quytttb/bl-mt798x-dhcpd/releases)
(source: [quytttb/bl-mt798x-dhcpd](https://github.com/quytttb/bl-mt798x-dhcpd)):

- NR3053: FIP \`fip-mt7981-viettel_nr3053-SP2.bin\`, BL2 \`bl2-mt7981_viettel_nr3053_SP2.img\`
- 32X6: FIP \`fip-mt7981-viettel_32x6-SP2.bin\`, BL2 \`bl2-mt7981_viettel_32x6_SP2.img\`
- RAM-boot BL2 cho mtk_uartboot (MT7981 DDR3 BGA, dùng cho NR3053): \`bl2-mt7981-ddr3-bga-ram-SP2.bin\`

- Hướng dẫn nạp firmware: [docs/huong-dan-nap-firmware.md](https://github.com/quytttb/immortalwrt-mt798x-rebase/blob/main/docs/huong-dan-nap-firmware.md)
- Kiểm tra file trước khi nạp: \`sha256sum -c sha256sums\`.

---

### English

ImmortalWrt 25.12 (filogic / MT7981) for Viettel NR3053 and 32X6.

Each device has 2 firmware files + \`sha256sums\`. Sizes below are taken directly from the built artifacts.

#### Viettel NR3053

| File | Component | Size | Usage |
|------|-----------|------|-------|
| \`immortalwrt-mediatek-filogic-viettel_nr3053-squashfs-sysupgrade.itb\` | Firmware | $(size_of immortalwrt-mediatek-filogic-viettel_nr3053-squashfs-sysupgrade.itb) | sysupgrade / TFTP (bootmenu [5]) |
| \`immortalwrt-mediatek-filogic-viettel_nr3053-initramfs-recovery.itb\` | Recovery RAM | $(size_of immortalwrt-mediatek-filogic-viettel_nr3053-initramfs-recovery.itb) | UART / TFTP test (bootmenu [2]) |

#### Viettel 32X6

| File | Component | Size | Usage |
|------|-----------|------|-------|
| \`immortalwrt-mediatek-filogic-viettel_32x6-squashfs-sysupgrade.itb\` | Firmware | $(size_of immortalwrt-mediatek-filogic-viettel_32x6-squashfs-sysupgrade.itb) | sysupgrade / TFTP (bootmenu [5]) |
| \`immortalwrt-mediatek-filogic-viettel_32x6-initramfs-recovery.itb\` | Recovery RAM | $(size_of immortalwrt-mediatek-filogic-viettel_32x6-initramfs-recovery.itb) | UART / TFTP test (bootmenu [2]) |

#### Bootloader (FIP / BL2)

FIP (ATF BL31 + U-Boot) and the BL2 preloader are not included in this firmware release.
Download the image for the matching model from [quytttb/bl-mt798x-dhcpd Releases](https://github.com/quytttb/bl-mt798x-dhcpd/releases)
(source: [quytttb/bl-mt798x-dhcpd](https://github.com/quytttb/bl-mt798x-dhcpd)):

- NR3053: FIP \`fip-mt7981-viettel_nr3053-SP2.bin\`, BL2 \`bl2-mt7981_viettel_nr3053_SP2.img\`
- 32X6: FIP \`fip-mt7981-viettel_32x6-SP2.bin\`, BL2 \`bl2-mt7981_viettel_32x6_SP2.img\`
- RAM-boot BL2 for mtk_uartboot (MT7981 DDR3 BGA, usable for NR3053): \`bl2-mt7981-ddr3-bga-ram-SP2.bin\`

- Flashing guide: [docs/huong-dan-nap-firmware.md](https://github.com/quytttb/immortalwrt-mt798x-rebase/blob/main/docs/huong-dan-nap-firmware.md)
- Verify files before flashing: \`sha256sum -c sha256sums\`.
EOF_BODY
