#!/usr/bin/env bash
# Writes redacted copies of the text logs to ./sanitized/ (originals untouched).
set -euo pipefail
cd "$(dirname "$0")"; mkdir -p sanitized
SERIAL=$(grep -oP '\[ro\.serialno\]: \[\K[^]]+' getprop.txt || true)
SERSUF=${SERIAL: -8}   # hex tail of the serial, also printed alone as the UFS serial
BUILDUSER=$(grep -oP '\[ro\.build\.user\]: \[\K[^]]+' getprop.txt || true)
SOCSER=$(grep -oP '^serial_number: \K[0-9]+' device_tree.txt || true)
for f in getprop.txt cpuinfo.txt meminfo.txt dmesg.txt partitions.txt packages.txt device_tree.txt kernel_version.txt; do
  [[ -f $f ]] || continue
  sed -E \
    ${SERIAL:+-e "s/${SERIAL}/<SERIAL-REDACTED>/g"} \
    ${SERSUF:+-e "s/${SERSUF}/<SERIAL-REDACTED>/Ig"} \
    ${SOCSER:+-e "s/${SOCSER}/<SOC-SERIAL-REDACTED>/g"} \
    -e 's/([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}/<MAC-REDACTED>/g' \
    -e 's/\b[0-9]{14,17}\b/<IMEI-REDACTED>/g' \
    -e 's/(serial_number[=:] ?)[0-9]+/\1<SOC-SERIAL-REDACTED>/g' \
    -e 's/android-[0-9a-f]{16}/android-<ANDROID-ID-REDACTED>/g' \
    -e 's/(\[ro\.build\.user\]: \[)[^]]*/\1<REDACTED>/' \
    ${BUILDUSER:+-e "s/${BUILDUSER//./\\.}/<BUILD-USER>/g"} \
    -e 's/(iccid|imsi|msisdn|imei|meid)([^A-Za-z]*)[0-9A-Fa-f]{8,}/\1\2<REDACTED>/Ig' \
    "$f" > "sanitized/$f"
done
echo "leak check:"
grep -rniE "${SERIAL:-NONE}|${SERSUF:-NONE}|${SOCSER:-NONE}|([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}|${BUILDUSER:-NONE}|android-[0-9a-f]{16}" sanitized/ && echo "!! LEAK" || echo "clean"
