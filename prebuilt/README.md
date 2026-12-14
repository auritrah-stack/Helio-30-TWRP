# Stock boot components

Source: `Symphony_Helio_30_MT6771_HW1_V9_200720_11.zip` (2,347,450,693 bytes; Google Drive MD5 `00eeeea51f3045165e0e9ae267b57d95`). The archive passed `zipfile.testzip()` with no corrupt member.

- `kernel.parts/00.part` through `04.part`: five tracked pieces which concatenate byte-for-byte to the stock gzip ARM64 kernel from `Firmware/boot.img`. The combined file is `Image.gz` (10,198,647 bytes; SHA-256 `d282ee407470ae84a2f4316476ac125d31429df6157ea4366c7af7305c032014`).
- `dtb/helio30.dtb`: exact 112,245-byte Android DT-table blob extracted from the v2 boot image; byte-for-byte identical to the stock DTB section (SHA-256 `2e86ecc8e017d5e6e2b4a91b3569a5ce4239f2e0b3a1475361dc1571e492358d`). This file is tracked in Git.
- The separate stock `dtbo-verified.img` is not rebuilt by this tree; leave the device's DTBO partition unchanged for the first recovery test.

Stock `boot.img`: 33,554,432 bytes; SHA-256 `3c06b40e14e16a6dd4b0d6f67611e33e7c50b16be4ea801d8ebb2fb7f12dd2c9`. Header v2, page size 2048, kernel size 10,198,647, ramdisk size 12,579,144, DTB size 112,245.

The workflow concatenates the kernel chunks and runs `sha256sum -c prebuilt/SHA256SUMS` before compiling. `Image.gz` is generated during the build and intentionally ignored by Git.
