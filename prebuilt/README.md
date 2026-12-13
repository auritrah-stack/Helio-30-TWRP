# Stock boot components

These files are extracted from the user's Symphony Helio 30 HW1 V9 stock firmware archive. They are hosted as separately downloadable assets; the GitHub Actions workflow retrieves them before compiling.

- `Image.gz`: gzip-compressed ARM64 kernel component from `Firmware/boot.img`.
- `dtb/helio30.dtb`: complete Android DT-table blob extracted from the v2 boot image's DTB section. It is intentionally kept byte-for-byte as the stock table, not replaced by the decompiled inner FDT.
- The stock `dtbo-verified.img` is not rebuilt by this tree; the separate DTBO partition should remain untouched for the first recovery boot.

Download URLs:
- Kernel: https://backend.composio.dev/api/v3/sl/HS5tUvmvXI
- DTB table: https://backend.composio.dev/api/v3/sl/pZhqlo4SHB

The build workflow verifies these SHA-256 values before using either file:
- `Image.gz`: `d282ee407470ae84a2f4316476ac125d31429df6157ea4366c7af7305c032014`
- `dtb/helio30.dtb`: `2e86ecc8e017d5e6e2b4a91b3569a5ce4239f2e0b3a1475361dc1571e492358d`
- Source stock boot image: `3c06b40e14e16a6dd4b0d6f67611e33e7c50b16be4ea801d8ebb2fb7f12dd2c9`
