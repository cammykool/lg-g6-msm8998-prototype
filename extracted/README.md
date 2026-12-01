# Extracted from the firmware dump

Text pulled out of the dumped `boot`, `recovery`, `laf` and `system` images, for porting (TWRP, kernels, device
trees) and for comparing against other LG builds. **No executables or firmware binaries are included.**
Engineer names, email addresses and the build username are redacted. LG team mailing lists are left as they were.

## Boot image layout (`boot`, `recovery`, `laf`)

All three are Android boot image header v0, page size 4096, kernel `Image.gz-dtb`. **They share a byte-identical
kernel.** Values for `mkbootimg` (or a TWRP `BoardConfig.mk`):

```
--base 0x00000000 --pagesize 4096
--kernel_offset 0x00008000 --ramdisk_offset 0x02000000
--second_offset 0x00f00000 --tags_offset 0x00000100     # laf uses tags_offset 0x01e00000
--os_version 7.1.1 --os_patch_level 2017-02             # laf header leaves these 0
```

The full command line and sizes are in `*/bootimg_header.txt`. Notable cmdline flags: `androidboot.selinux=permissive`,
`buildvariant=userdebug`, `lge.rev=rev_01`, `androidboot.hardware=lucy`, and panel
`mdss_mdp.panel=1:dsi:0:qcom,mdss_dsi_sw49408_dsc_qhd_cmd:1:none:cfg:single_dsi`.

## Device trees (`dts/`)

Four DTBs are appended to the kernel. They were decompiled with `dtc`:

| File | Model | msm-id | board-id |
|---|---|---|---|
| `msm8998-v2-board-0x408.dts` | MSM8998 v2 MTP | `0x124 0x20000` | `0x408` ← **this unit** |
| `msm8998-v2-board-0x308.dts` | MSM8998 v2 MTP | `0x124 0x20000` | `0x308` |
| `msm8998-v1-board-0x308.dts` | MSM8998 v1 | `0x124 0x00` | `0x308` |
| `msm8998-v1-board-0xb08.dts` | MSM8998 v1 | `0x124 0x00` | `0xb08` |

The build still ships DTBs for **v1** MSM8998 silicon and two other board IDs, which suggests earlier `lucy` boards existed.

## Kernel (`kernel/`)

`lucy_msm8998_defconfig.txt` is the running kernel's config, from the embedded `/proc/config.gz` (`CONFIG_IKCONFIG`).
It's Linux 4.4.16 with LG options: `CONFIG_LGE_*` touch (`LGSIC_SW49407`, firmware path `touch/lucy`), PN547 NFC,
hall IC, PM/thermal and others. As far as I know, LG never released kernel source for this prototype build, so this config may be the best public reference for it.

## Ramdisks (`boot/ramdisk`, `recovery/ramdisk`, `laf/ramdisk`)

The init `.rc`, `fstab`, `.prop` and `.sh` files, plus a full file listing of each ramdisk (`ramdisk_file_list.txt`).

- `recovery/ramdisk/etc/recovery.fstab`: the partition-to-mount-point map a TWRP port needs. `modem` mounts as vfat at
  `/firmware`, and `drm` mounts at `/persist-lg`.
- `laf/ramdisk/`: LG's download-mode ("LAF") environment (`init.laf.*.rc`, `fstab.laf`, `init.mid.*`, `init.sniff.*`).

## System (`system/`)

- `build.prop`: the system build properties.
- `file_list.tsv`: all 9,351 entries in `/system` (type, size, timestamp, path), so you can diff this build against
  retail G6 firmware without the image itself.
