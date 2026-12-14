# TWRP device tree — Symphony Helio 30

**Device:** Symphony Helio 30 (HW1 V9)  
**Codename:** `helio_30`  
**MTK board:** `k71v1_64_bsp` / `MT6771`  
**Stock OS:** Android 11 (SDK 30), security patch 2023-05-05

This tree is based on the stock `Symphony_Helio_30_MT6771_HW1_V9_200720_11.zip` firmware. The archive passed ZIP CRC validation and its MD5 matches Google Drive metadata. Inspection covered the scatter file, stock boot image and ramdisk, DTB/DTBO, and extracted logical partitions.

## Important: recovery-as-boot

The stock scatter defines `boot_a` and `boot_b` (32 MiB each), but **does not define a dedicated recovery partition**. The stock `boot.img` contains both the Linux kernel and ramdisk. The correct build target is therefore **`boot.img`**:

```bash
mka bootimage
```

Do not flash a generated `recovery.img` to a guessed recovery partition. Back up your stock boot image first. Check the active slot:

```bash
fastboot getvar current-slot
```

Flash only the matching boot slot (example for slot B):

```bash
fastboot flash boot_b boot.img
```

Use `boot_a` only when the active slot is A. Do not flash both slots automatically. Keep stock `dtbo`, `vbmeta*`, `vendor_boot*`, and `super` unchanged during the first recovery test.

## Firmware-derived boot and hardware settings

- Boot header: Android boot image v2; page size 2048 bytes.
- Kernel: stock gzip-compressed ARM64 Image, Linux 4.14.186.
- Kernel base/offset: `0x40000000` / `0x00080000`.
- Ramdisk offset: `0x15000000`; tags and DTB load address: `0x54000000`.
- Stock DTB table: one entry; the original table blob is retained as a prebuilt.
- The device specification lists a 1080×2400 display. The stock DTBO identifies the `nt35595_fhd_dsi_cmd_truly_nt50358_drv` panel, a FocalTech SPI touchscreen (`focaltech,fts`), and a Synaptics TCM I²C node; the DTBO itself does not expose an explicit 1080×2400 width/height property. The separate DTBO partition is not rebuilt here. [Product launch specifications](https://en.prothomalo.com/corporate/local/edison-brings-helio30-smartphone).
- Dynamic partitions: `system`, `vendor`, and `product` are logical ext4 partitions in `super`.
- `/data` is F2FS with FBE v2 and metadata encryption. Stock fstab maps `/metadata` to `/dev/block/platform/bootdevice/by-name/md_udc` (not the separate scatter entry named `metadata`).
- Stock recovery init uses ConfigFS and the `musb-hdrc` UDC; stock ueventd defines `/dev/mtp_usb`.

## Prebuilt files

The stock kernel is stored as five tracked chunks under `prebuilt/kernel.parts/` and reassembled by the workflow. The exact stock DTB table is tracked at `prebuilt/dtb/helio30.dtb`. The workflow verifies both SHA-256 hashes before building. See [prebuilt/README.md](prebuilt/README.md) and [prebuilt/SHA256SUMS](prebuilt/SHA256SUMS).

For a local build, reassemble the kernel and verify the tracked assets:

```bash
cat prebuilt/kernel.parts/*.part > prebuilt/Image.gz
sha256sum -c prebuilt/SHA256SUMS
```

## Build locally

Use the minimal TWRP manifest branch `twrp-11` for an Android 11 recovery:

```bash
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-11
repo sync -c --no-clone-bundle --no-tags -j2
# Place this repository at device/symphony/helio_30
export ALLOW_MISSING_DEPENDENCIES=true
source build/envsetup.sh
lunch twrp_helio_30-eng
mka bootimage -j4
```

Expected output: `out/target/product/helio_30/boot.img`.

## GitHub Actions

Open **Actions → Build TWRP 11 - Symphony Helio 30 → Run workflow** and keep the `twrp-11` branch selected. The workflow reassembles the kernel from tracked chunks, verifies the stock kernel and DTB hashes, builds `boot.img`, validates the embedded kernel/DTB, boot-header addresses and 32 MiB partition limit, then uploads `boot.img` as an Actions artifact.

The workflow is adapted from the public [Custom Recovery Builder TWRP workflow](https://github.com/carlodandan/Custom-Recovery-Builder/blob/main/.github/workflows/Recovery-Builder-TWRP.yml), with the manifest pinned to `twrp-11`, this device tree, the `bootimage` target, and firmware-specific kernel/DTB validation. It uploads the validated `boot.img` as a GitHub Actions artifact. The hosted runner may still run out of disk or time; if that happens, use a Linux x86_64 self-hosted runner with ample free storage and RAM.

## Mounting, MTP, and encryption status

The recovery fstab follows the stock fstab and includes logical `system`, `vendor`, and `product`; F2FS `/data`; `/metadata`; boot/DTBO/vbmeta; and selected stock partitions. F2FS support, LP tools, fastbootd, MTP, and Android 11 FBE build options are enabled.

**Configuration is not proof of runtime support.** MTP, touchscreen/backlight, dynamic-partition mounting, and especially encrypted-`/data` decryption must be tested on the actual phone. Stock firmware uses the Beanpod/Microtrust Keymaster/Gatekeeper stack; this initial tree does not claim that generic TWRP FBE support alone can decrypt that hardware-backed key setup. A raw F2FS mount may succeed while user files remain encrypted. Do not format data as a troubleshooting step unless you have a complete backup.

## First-device-test checklist

1. Keep a copy of the original stock `boot.img` and verify the active slot.
2. Inspect the Actions artifact; confirm the image is no larger than 32 MiB.
3. Flash only the active `boot_a` or `boot_b` partition.
4. Check display, touch, brightness, ADB, and MTP.
5. Test read-only mounting of `system`, `vendor`, and `product`; then test `/data` without formatting it.
6. Save `/tmp/recovery.log` and report any failed mount or USB behavior before changing more settings.

No successful on-device boot, MTP, or decryption test is claimed by this initial repository version.
