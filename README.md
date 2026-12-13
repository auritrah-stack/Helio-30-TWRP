# TWRP device tree — Symphony Helio 30

Device: **Symphony Helio 30 (HW1 V9)**  
Device codename: `helio_30`  
MTK board: `k71v1_64_bsp` / `MT6771`  
Stock OS: Android 11 (SDK 30), security patch 2023-05-05

This tree is based on inspection of the stock `Symphony_Helio_30_MT6771_HW1_V9_200720_11.zip` firmware, including its scatter file, boot image, boot ramdisk, DTB/DTBO, and extracted dynamic partitions.

## Important: this device uses recovery-as-boot

The stock scatter file defines `boot_a` and `boot_b` (32 MiB each), but **does not define a dedicated recovery partition**. The stock `boot.img` contains both the Linux kernel and ramdisk. Therefore the build target is **`boot.img`**:

```bash
mka bootimage
```

Do not flash a generated `recovery.img` to a guessed recovery partition. Back up your stock boot image before testing. Check the active slot first:

```bash
fastboot getvar current-slot
```

Flash only the matching boot slot (example for slot B):

```bash
fastboot flash boot_b boot.img
```

Use `boot_a` only when the active slot is A. Do not flash both slots automatically. Keep the stock `dtbo`, `vbmeta*`, `vendor_boot*`, and `super` partitions unchanged during the first recovery test.

## Firmware-derived hardware and boot settings

- Boot header: Android boot image v2; page size 2048 bytes.
- Kernel: stock gzip-compressed ARM64 Image, Linux 4.14.186.
- Kernel base/offset: `0x40000000` / `0x00080000`.
- Ramdisk offset: `0x15000000`; tags and DTB load address: `0x54000000`.
- Stock DTB table: one entry, retained as the prebuilt `prebuilt/dtb`.
- Stock DTBO identifies a 1080×2400 touch panel, FocalTech SPI touch (`focaltech,fts`), and the Synaptics TCM I²C node. The stock DTBO partition is not rebuilt by this tree.
- Dynamic partitions: `system`, `vendor`, and `product` are logical ext4 partitions in `super`.
- `/data` is F2FS with FBE v2 and metadata encryption. Stock fstab maps `/metadata` to `/dev/block/platform/bootdevice/by-name/md_udc` (not the separate scatter entry named `metadata`).
- Stock USB recovery init uses ConfigFS and the `musb-hdrc` UDC. The stock ueventd rules include `/dev/mtp_usb`.

## Build locally

Use the minimal TWRP manifest branch `twrp-12.1`:

```bash
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-12.1
repo sync -c --no-clone-bundle --no-tags -j2
# Place this repository at device/symphony/helio_30
export ALLOW_MISSING_DEPENDENCIES=true
source build/envsetup.sh
lunch twrp_helio_30-eng
mka bootimage -j2
```

Expected output: `out/target/product/helio_30/boot.img`.

## GitHub Actions

Open **Actions → Build TWRP — Symphony Helio 30 → Run workflow**. The workflow syncs TWRP, builds the boot image, validates the Android boot header/DTB and 32 MiB size limit, and uploads `boot.img` as an Actions artifact.

The default GitHub-hosted runner may not have enough storage for a full Android/TWRP source build. The manual workflow also provides a `self-hosted` runner option; a Linux x86_64 runner with ample free disk, RAM, and build time is recommended for reliable builds.

## Mounting, MTP, and encryption status

The recovery fstab is derived from the stock fstab and includes logical `system`, `vendor`, and `product`; F2FS `/data`; `/metadata`; boot/dtbo/vbmeta; and selected stock partitions. F2FS support, LP tools, fastbootd, MTP, and Android 11 FBE build options are enabled.

**Configuration is not proof of runtime support.** MTP, touchscreen/backlight, dynamic-partition mounting, and especially encrypted-`/data` decryption must be tested on the actual phone. The stock firmware uses the Beanpod/Microtrust Keymaster/Gatekeeper stack; this initial tree does not claim that TWRP's generic FBE support alone can decrypt that hardware-backed key setup. A raw F2FS mount may succeed while user files remain encrypted. Do not format data as a troubleshooting step unless you have a complete backup.

## First-device-test checklist

1. Keep a copy of the original stock `boot.img` and verify the active slot.
2. Build and inspect the Actions artifact; confirm the image is no larger than 32 MiB.
3. Flash only the active `boot_a` or `boot_b` partition.
4. Check display, touch, brightness, ADB, and MTP.
5. Test read-only mounting of `system`, `vendor`, and `product`; then test `/data` without formatting it.
6. Save `/tmp/recovery.log` and report any failed mount or USB behavior before making additional changes.

No successful on-device boot or decryption test is claimed by this repository's initial commit.
