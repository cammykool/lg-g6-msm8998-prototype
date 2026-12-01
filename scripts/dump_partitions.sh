#!/usr/bin/env bash
# Read-only partition dumper for the LG "lucy" MSM8998 prototype.
#
# Safety:
#  - Only ever runs `dd if=<partition>` on the device, with output to stdout
#    (piped over USB). There is never an `of=` on the device.
#  - Never remounts, never uses fastboot, never touches userdata unless
#    INCLUDE_USERDATA=1 is set explicitly.
#  - Needs root to read block devices (they are root:system 0660). This script does
#    NOT run `adb root` for you. Run it yourself first if you accept that it
#    restarts adbd (no flash writes, but it is a runtime state change).
#
# Usage:
#   ./dump_partitions.sh                 # the critical set
#   EXTENDED=1 ./dump_partitions.sh      # + other firmware (laf, rpm, hyp, ...)
#   PRIVATE=1 ./dump_partitions.sh       # + device-unique data (IMEI/calibration) — never share
#   INCLUDE_USERDATA=1 ./dump_partitions.sh
set -euo pipefail

OUT="$(cd "$(dirname "$0")" && pwd)/partitions"
BYNAME=/dev/block/bootdevice/by-name

# Requested set. dsp and vendor don't exist on this build (Android 7.1 has no
# vendor split; ADSP/SLPI images live in modem); they are skipped if missing.
CRITICAL=(boot recovery abl xbl xbl2 modem dsp tz devcfg system vendor)
EXTENDED_SET=(ablbak xblbak xbl2bak tzbak devcfgbak recoverybak rpm rpmbak hyp hypbak
  pmic pmicbak cmnlib cmnlib64 keymaster mdtpsecapp storsec apdp msadp dip
  laf lafbak cdt ddr raw_resources sec misc fota)
# Contain IMEI, RF calibration, keys or DRM — keep private, never upload.
PRIVATE_SET=(persist modemst1 modemst2 fsg fsc ftm factory devinfo drm keystore
  sns encrypt eksst rct mpt ssd)

parts=("${CRITICAL[@]}")
[[ "${EXTENDED:-0}" == 1 ]] && parts+=("${EXTENDED_SET[@]}")
[[ "${PRIVATE:-0}" == 1 ]] && parts+=("${PRIVATE_SET[@]}")
[[ "${INCLUDE_USERDATA:-0}" == 1 ]] && parts+=(userdata)

[[ "$(adb get-state 2>/dev/null)" == device ]] || { echo "No device in adb 'device' state"; exit 1; }
if ! adb shell id | grep -q 'uid=0('; then
  echo "adbd is not root; block devices are unreadable as shell."
  echo "If you accept an adbd restart (no flash writes), run:  adb root"
  exit 1
fi

mkdir -p "$OUT/private"
touch "$OUT/manifest.sha1"

for p in "${parts[@]}"; do
  if [[ "$p" == userdata && "${INCLUDE_USERDATA:-0}" != 1 ]]; then continue; fi
  dev=$(adb shell "readlink $BYNAME/$p 2>/dev/null" | tr -d '\r' || true)
  if [[ -z "$dev" ]]; then echo "skip  $p (not present)"; continue; fi
  name=$(basename "$dev")
  sectors=$(adb shell "cat /sys/class/block/$name/size" | tr -d '\r')
  expect=$(( sectors * 512 ))

  dest="$OUT/$p.img"
  for x in "${PRIVATE_SET[@]}" userdata; do [[ "$p" == "$x" ]] && dest="$OUT/private/$p.img"; done

  if [[ -f "$dest" && $(stat -c %s "$dest") == "$expect" ]]; then
    echo "have  $p"; continue
  fi
  printf 'dump  %-14s %-8s %6d MiB ... ' "$p" "$name" $(( expect / 1048576 ))
  # Read-only: dd reads the partition, stdout goes over USB, stderr to /dev/null.
  adb exec-out "dd if=$BYNAME/$p bs=4194304 2>/dev/null" > "$dest.part"
  got=$(stat -c %s "$dest.part")
  if [[ "$got" != "$expect" ]]; then
    echo "SIZE MISMATCH (got $got, expected $expect) — kept as $dest.part"; continue
  fi
  mv "$dest.part" "$dest"
  # Check the copy against a hash computed on the device (also read-only).
  remote=$(adb shell "sha1sum $BYNAME/$p" | awk '{print $1}')
  local_=$(sha1sum "$dest" | awk '{print $1}')
  if [[ "$remote" == "$local_" ]]; then
    echo "ok $local_"
    echo "$local_  ${dest#"$OUT/"}" >> "$OUT/manifest.sha1"
  else
    echo "HASH MISMATCH device=$remote local=$local_"
  fi
done
sort -u -k2 "$OUT/manifest.sha1" -o "$OUT/manifest.sha1"
echo "Done. Images in $OUT (private/ holds device-unique data — do not share)."
