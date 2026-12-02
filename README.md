# LG "lucy" (LGM-G600L) — Snapdragon 835 / MSM8998 engineering prototype audit

Read-only ADB audit, 2026-12-01. No writes, remounts or flashing were performed on the device (`adb root` was used only to read partitions).
Identifiers (device serial, SoC serial, Wi-Fi/BT MACs, build-engineer username) are redacted.
No IMEI/MEID was exposed by the device over ADB.

**Discussion:** [XDA thread](https://xdaforums.com/t/prototype-lg-g6-running-a-snapdragon-835-engineering-unit-firmware-dumped.4810937/) · **Firmware:** [Internet Archive](https://archive.org/details/lg_lucy_msm8998_LGM-G600L_V00a_firmware)

## Verdict

**An LG G6-program board (codename `lucy`, not retail `lucye`) on real MSM8998 v2.1 silicon,
running an early LG Android 7.1.1 userdebug bring-up build whose device tree is still
Qualcomm's stock `msm8998-mtp`.** Not a V30 (`joan`) mule, and not a bare Qualcomm MTP.

| Question | Evidence | Conclusion |
|---|---|---|
| G6 or V30? | `ro.product.device`/`ro.hardware`/`androidboot.hardware` = `lucy`; model `LGM-G600L`; panel LG Display SW49408 1440×2880 LCD (`LGD_SW49408_CMD_DSC_PANEL`), the G6 FullVision panel | G6 program. Nothing references `joan` |
| Real MSM8998? | `soc_id 292`, `machine MSM8998`, `revision 2.1`, CPU parts `0x800`/`0x801` (Kryo 280), kernel `msm-4.4` (retail G6/MSM8996 uses 3.18) | Yes, genuine 835 silicon |
| MTP reference board? | DT model `Qualcomm Technologies, Inc. MSM8998 v2 MTP`, compatible `qcom,msm8998-mtp`, `hw_platform MTP`, board-id `0x0408` | DT inherited from Qualcomm's MTP, but the hardware is LG's: LG panel, ESS ES9218 DAC driver with LG GPIOs, LG cable detect, `lge.rev=rev_01`, camera HAL logs "Apply HDK, Rev0 Board Setting" |

## Photos & screenshots

<table>
<tr>
<td align="center"><img src="images/5_photo_front.jpg" width="220"><br><sub>Front, with the userdebug watermark</sub></td>
<td align="center"><img src="images/7_photo_back.jpg" width="220"><br><sub>Back</sub></td>
<td align="center"><img src="images/4_cpuz_snapdragon835.png" width="180"><br><sub>CPU-Z: Snapdragon 835 / MSM8998</sub></td>
</tr>
<tr>
<td align="center"><img src="images/3_software_info.png" width="180"><br><sub>Software info: userdebug, test-keys</sub></td>
<td align="center"><img src="images/2_qualcomm_test_apps.png" width="180"><br><sub>Qualcomm test apps on the home screen</sub></td>
<td align="center"><img src="images/1_home_userdebug_watermark.png" width="180"><br><sub>LG userdebug watermark</sub></td>
</tr>
</table>

<p align="center"><img src="images/6_photo_not_for_sale.jpg" width="600"><br><sub>"not for sale" etched on the frame (unit code covered)</sub></p>

Unit-specific codes and serial digits are covered, and all photo metadata (including GPS) is removed.

## Hardware fingerprint

| Component | Value |
|---|---|
| SoC | Qualcomm MSM8998 v2.1 (Snapdragon 835), 4× Kryo 280 Gold + 4× Silver, foundry_id 3 |
| PMIC | model 65556, die rev 0x20000, 3 PMICs |
| RAM | 4 GB LPDDR4x (`ddr_size` 4265345024, MemTotal 3.6 GiB) |
| Storage | SK hynix UFS `H28U74301AMR`, fw `D001`, LUN0 ≈ 59 GiB (64 GB class) |
| Display | LGD SW49408, MIPI DSI command mode with DSC, 1440×2880 @ 60 Hz, 640 dpi, single DSI |
| Audio | WCD9335 "Tasha" codec (`msm8998-tasha-snd-card`) + **ESS ES9218 (Sabre) DAC**: `es9218-codec` bound at i2c 1-0048, codec registered |
| Cameras (HAL expects) | `imx298_lgit` (rear main), `imx219` (rear wide), `hi553` (front) |
| Cameras (found) | A sensor answers with chip ID **0x258 (IMX258)** where the IMX298 is expected; IMX219 and Hi-553 give no ID read. **The modules fitted don't match this firmware**, so the camera won't work |
| Other | NXP PN547 NFC, TI BQ25898S charger, USB DWC3 @ a800000, UFS @ 1da4000 |

## Firmware

| Image | Version |
|---|---|
| Android build | `lucy_lgu_kr-userdebug 7.1.1 NMF26O 1701309194b95 test-keys` |
| Build date | Fri Jan 13 2017 (KST), security patch 2017-02-01 |
| LG branch / tag | `lamp_n_mr1_release` / `LAMPNMR1R170112`; kernel tree `lamp_n_mr1_8998_…` |
| LG SW / factory ver. | `MG600L_LAMPNMR1R170113` (V00a) / `LGMG600LAT-00-V00a-LGU-KR-JAN-13-2017+0` |
| Kernel | Linux 4.4.16+, gcc 4.9, built on host `LGEARND7B4` |
| XBL (boot) | `BOOT.XF.1.2-00308` (Msm8998LA) |
| TrustZone | `TZ.BF.4.0.6-00036` |
| RPM | `RPM.BF.1.7-00112` |
| Modem | `MPSS.AT.2.0-01136.1-8998_GEN_PACK-1` (`8998.gen.prodQ`) |
| ADSP / SLPI | `ADSP.HT.3.0-00264-CB8998-1` / `SLPI.HB.2.0-00132-M8998AZL-1` |
| Carrier / region | LG U+ (LGU), Korea, UX 5.1 |

## Security state

- `ro.build.type=userdebug`, `ro.debuggable=1`, `test-keys`. `adb root` works natively (confirmed: adbd restarts as uid 0, context `u:r:su:s0`).
- SELinux **Permissive**, forced by the kernel command line (`androidboot.selinux=permissive`).
- `ro.oem_unlock_supported=1`; `persist.sys.usb.diag_enable=1` (Qualcomm DIAG port enabled).
- The ADB shell runs as uid 2000. Block devices are `root:system 0660`, so partition dumps need root.

## Partition layout (UFS, 6 LUNs, 73 named partitions)

`abl ablbak apdp boot cache cdt cmnlib cmnlib64 cmnlib64bak cmnlibbak ddr devcfg devcfgbak devinfo dip dpo drm eksst encrypt factory fota fsc fsg ftm grow grow2–grow7 hyp hypbak keymaster keymasterbak keystore laf lafbak limits logfs mdtpsecapp mdtpsecappbak misc modem modemst1 modemst2 mpt msadp persist persistent pmic pmicbak raw_resources raw_resourcesbak rct recovery recoverybak rpm rpmbak sec sns ssd storsec storsecbak system toolsfv tz tzbak userdata xbl xbl2 xbl2bak xblbak`

There are no `vendor` or `dsp` partitions (no vendor split on Android 7.1; ADSP/SLPI firmware is in `modem`).

## Non-retail / engineering software

**Qualcomm:** ModemTestMode, qti-logkit, access-qcom-logkit, RIDLClient (field log upload), improveTouchStudio,
MdtpDemo, VoicePrintDemo, `my.tests.snapdragonsdktest`, `com.qti.vzw.ims.internal.tests`, atfwd, fastdormancy.

**LG:** HiddenMenu, HiddenMenuKorea, elt_test (`com.lge.eltest`), GnssTest / GnssPosTest / GnssAirTest,
LGATCMDService, LGSystemUI_Debug, LGDMSClient.

(The full list is in `packages.txt`.)

## Leftover hints of earlier hardware

The kernel ships four device trees: this board's (`board-id 0x408`, v2 silicon), another v2 board (`0x308`), and two for **v1 MSM8998 silicon** (`0x308`, `0xb08`). So earlier `lucy` bring-up boards probably existed. Details are in [`extracted/`](extracted/).

## Firmware dump

37 partitions were read off the device with `dd` over `adb exec-out` (read-only; nothing written to the phone).
Each image was verified against a SHA-1 computed on the device. The hashes are in [`partition_hashes.sha1`](partition_hashes.sha1)
(`ddr` and `misc` are omitted: per-unit calibration/state).

Dumped: `boot recovery recoverybak abl ablbak xbl xblbak xbl2 xbl2bak tz tzbak devcfg devcfgbak rpm rpmbak hyp hypbak pmic pmicbak
cmnlib cmnlib64 keymaster mdtpsecapp storsec apdp msadp dip laf lafbak cdt raw_resources sec fota modem system`

Notes:
- Every `*bak` partition is identical to its primary, so the boot chain is consistent.
- `xbl` and `xbl2` hash the same; `apdp`, `msadp`, `dip`, `cdt` and `fota` are blank.
- Device-unique partitions (`persist`, `modemst1/2`, `fsg`, `ftm`, `factory`, ...) and `userdata` were **not** dumped and won't be published.

The images are **not** in this repo (proprietary LG/Qualcomm code). Download (zip, 2.4 GB, SHA-1 `6ddb67350fbf93157021d8f49a4d63848aa7760a`): **[Internet Archive](https://archive.org/details/lg_lucy_msm8998_LGM-G600L_V00a_firmware)**

## Repository layout

| Path | Contents |
|---|---|
| `logs/` | `getprop`, `/proc/cpuinfo`, `/proc/meminfo`, `dmesg`, partition table and mounts, `pm list packages -f`, device tree / `soc0` info, kernel version. All redacted |
| `images/` | Photos and screenshots of the unit (redacted, metadata stripped) |
| `partition_hashes.sha1` | SHA-1 of each dumped image |
| `scripts/dump_partitions.sh` | The read-only dumper (needs `adb root`) |
| `extracted/` | Boot image offsets, decompiled device trees, kernel config, ramdisk init/fstab files and the `/system` file list. See [`extracted/README.md`](extracted/README.md) |
| `scripts/sanitize.sh` | Redacts serials, MACs, IMEI-like numbers and the build username from raw logs |

Redaction placeholders: `<SERIAL-REDACTED>`, `<SOC-SERIAL-REDACTED>`, `<MAC-REDACTED>`, `<BUILD-USER>`, `<ANDROID-ID-REDACTED>`, `<REDACTED>`.

---

<sub>Note: I used Claude (AI) to help with the audit, analysis and write-up. Everything is backed by the logs in this repo.</sub>
