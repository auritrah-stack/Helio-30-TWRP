# Firmware-to-device-tree audit

## Source archive and integrity

- Archive: `Symphony_Helio_30_MT6771_HW1_V9_200720_11.zip`
- Size: 2,347,450,693 bytes
- MD5: `00eeeea51f3045165e0e9ae267b57d95` (matches Google Drive metadata)
- ZIP CRC scan: passed; `ZipFile.testzip()` returned no bad member.

## Stock firmware facts checked

- Vendor build fingerprint: `Symphony/helio_30/helio_30:11/RP1A.200720.011/1683604363:user/release-keys`
- Android 11 / SDK 30; vendor security patch `2023-05-05`; board `k71v1_64_bsp`; platform `mt6771`; VNDK 30; dynamic partitions and A/B update enabled.
- Stock `boot.img`: 32 MiB; SHA-256 `3c06b40e14e16a6dd4b0d6f67611e33e7c50b16be4ea801d8ebb2fb7f12dd2c9`. Header v2, 2048-byte pages, kernel size 10,198,647, ramdisk size 12,579,144, DTB size 112,245. Kernel address `0x40080000`, ramdisk address `0x55000000`, tags/DTB address `0x54000000`.
- Stock kernel: gzip ARM64 image; Linux `4.14.186`; exact byte match with concatenated `prebuilt/kernel.parts/*`.
- Stock DTB: one-entry Android DT-table; exact byte match with `prebuilt/dtb/helio30.dtb`.
- Stock DTBO: one-entry Android DT-table; includes `nt35595_fhd_dsi_cmd_truly_nt50358_drv`, FocalTech SPI (`focaltech,fts`), Synaptics TCM I²C, and MediaTek LCD-backlight nodes. The 1080×2400 resolution is from the device specification, not a literal width/height field in the DTBO.
- Scatter: `boot_a` and `boot_b` are each 32 MiB; `vendor_boot_a/b` are 64 MiB; `dtbo_a/b` are 8 MiB; `super` is 6 GiB. The scatter contains no partition named `recovery`; stock `boot.img` contains both kernel and ramdisk, so the recovery build target is `bootimage`.
- Stock fstab: `system`, `vendor`, and `product` are logical ext4 partitions; `/data` is F2FS with FBE v2 and metadata encryption; `/metadata` maps to `md_udc`; `/data` key directory is `/metadata/vold/metadata_encryption`.
- Stock USB configuration uses ConfigFS and the `musb-hdrc` controller. Stock ueventd defines `/dev/mtp_usb`; stock vendor init creates an `mtp.gs0` ConfigFS function. The brightness node is `/sys/class/leds/lcd-backlight/brightness`.

## Repository file review

- `BoardConfig.mk`: architecture/ABI, board identity, VNDK, dynamic partition size, boot header version/addresses, boot partition size, recovery-as-boot, screen dimensions, fstab path, brightness path, MTP/USB, F2FS/LP/fastbootd and FBE flags checked against firmware or device specifications. Recovery pixel format and TWRP theme are build/UI choices, not values explicitly encoded in the firmware.
- `AndroidProducts.mk` and `twrp_helio_30.mk`: product/lunch target and Symphony identity checked for internal consistency.
- `device.mk`: dynamic partitions, API 30 and default product characteristics agree with vendor build properties.
- `recovery.fstab`: core logical, metadata, userdata, boot-chain, and selected stock partitions checked against stock fstab/scatter. It intentionally does not expose every factory/service partition as a TWRP backup target.
- `init.recovery.mt6771.rc`: retains the device-specific ConfigFS/MUSB setup. It is a recovery-specific adaptation, not a byte-for-byte copy of stock recovery init; USB behavior still requires a device test.
- `prebuilt/kernel.parts/*`, `prebuilt/dtb/helio30.dtb`, and `prebuilt/SHA256SUMS`: binary sizes and hashes checked; kernel and DTB match stock exactly.
- `.gitignore`, README files, and the Actions workflow reviewed for stale asset URLs, target naming, and manifest branch.

## What this audit does not prove

A successful compile and static firmware comparison cannot prove that every TWRP feature works on the physical phone. The following remain **unverified until the recovery is booted and tested on the device**: display initialization, touch input, brightness control, ADB, MTP, SD/OTG, logical partition mounting, fastbootd, backup/restore, flashing, and encrypted `/data` decryption. In particular, the stock `/data` encryption depends on the device's vendor keymaster/gatekeeper stack; enabling generic TWRP FBE flags does not prove hardware-backed decryption. Do not format data as a test.

The factory `super.img` metadata lists `product_a`, `vendor_a`, `system_a`, and a small `system_b`; the phone's live logical-partition layout and active slot must be checked on-device before any flashing. Do not assume the factory archive reflects later slot/GSI modifications.
