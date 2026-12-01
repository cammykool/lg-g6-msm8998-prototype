#!/system/bin/sh
STORAGE="/data/system/ckerror"
COREDUMP_FILENAME=$STORAGE/coredump_$1_pid_$2-$3.gz
COREPATTERN_PATH="/proc/sys/kernel/core_pattern"

if [ "$1" == "--setup" ]; then
    echo "|/sbin/coredump.sh %e %p %t" > $COREPATTERN_PATH
else
    exec /sbin/gzipelix > $COREDUMP_FILENAME
fi
