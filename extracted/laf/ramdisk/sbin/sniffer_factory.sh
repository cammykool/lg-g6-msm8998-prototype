#!/system/bin/sh
#
# Copyright(c) 2016 by LG Electronics. Confidential and Proprietary
# All Rights Reserved.
#

#echo ""
#echo " This is for QCT monitor mode"
#echo ""

if [ "$1" == "STOP" ]; then
    iwpriv wlan0 monitor 0
    ifconfig wlan0 down
    sleep 1
    echo 0 > /sys/module/wlan/parameters/con_mode
    ifconfig wlan0 up
    echo "QCT SNIFFER MODE EXIT"
    return
fi

CHANNEL="$1"
BANDWIDTH="$2"
if [ "$CHANNEL" == "" ]; then
    CHANNEL=149
fi
if [ "$BANDWIDTH" == "" ]; then
    BANDWIDTH=40
fi
echo "sniffer.sh CHANNEL:$CHANNEL BANDWIDTH:$BANDWIDTH"

#echo stop daemons
setprop ctl.stop thermald
setprop ctl.stop thermal-engine
setprop ctl.stop mpdecision

#echo make all CPUs online
echo 1 > /sys/devices/system/cpu/cpu0/online
echo 1 > /sys/devices/system/cpu/cpu1/online
echo 1 > /sys/devices/system/cpu/cpu2/online
echo 1 > /sys/devices/system/cpu/cpu3/online

#echo set governors
echo performance > /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor
echo performance > /sys/devices/system/cpu/cpu1/cpufreq/scaling_governor
echo performance > /sys/devices/system/cpu/cpu2/cpufreq/scaling_governor
echo performance > /sys/devices/system/cpu/cpu3/cpufreq/scaling_governor

chmod 777 /sys/devices/system/cpu/cpu0/cpufreq/*
chmod 777 /sys/devices/system/cpu/cpu1/cpufreq/*
chmod 777 /sys/devices/system/cpu/cpu2/cpufreq/*
chmod 777 /sys/devices/system/cpu/cpu3/cpufreq/*

#echo set max freq
cat /sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq > /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq
cat /sys/devices/system/cpu/cpu1/cpufreq/cpuinfo_max_freq > /sys/devices/system/cpu/cpu1/cpufreq/scaling_max_freq
cat /sys/devices/system/cpu/cpu2/cpufreq/cpuinfo_max_freq > /sys/devices/system/cpu/cpu2/cpufreq/scaling_max_freq
cat /sys/devices/system/cpu/cpu3/cpufreq/cpuinfo_max_freq > /sys/devices/system/cpu/cpu3/cpufreq/scaling_max_freq

cat /sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq > /sys/devices/system/cpu/cpu0/cpufreq/scaling_min_freq
cat /sys/devices/system/cpu/cpu1/cpufreq/cpuinfo_max_freq > /sys/devices/system/cpu/cpu1/cpufreq/scaling_min_freq
cat /sys/devices/system/cpu/cpu2/cpufreq/cpuinfo_max_freq > /sys/devices/system/cpu/cpu2/cpufreq/scaling_min_freq
cat /sys/devices/system/cpu/cpu3/cpufreq/cpuinfo_max_freq > /sys/devices/system/cpu/cpu3/cpufreq/scaling_min_freq


echo 4 > /sys/module/wlan/parameters/con_mode
ifconfig wlan0 up
iwpriv wlan0 MonitorModeConf $CHANNEL $BANDWIDTH 1 100 1
#iwpriv wlan0 MonitorFilter 00:11:22:34:57:31 1 0  0
iwpriv wlan0 monitor 1
echo "QCT SNIFFER MODE OK"


#setprop wlan.lge.sniffer.ipaddr 192.168.10.100
#setprop wlan.lge.sniffer.ssid MID01
