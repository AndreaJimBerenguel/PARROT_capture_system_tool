#!/bin/bash

echo "Inside start.sh capturing_system new"
echo "ENABLE_MITM is set to: $ENABLE_MITM"

# Conditionally start mitmproxy based on ENABLE_MITM flag
if [ "$ENABLE_MITM" = "yes" ]; then
    echo "Starting mitmproxy..."
    mitmweb --listen-host 0.0.0.0 --listen-port 8080 --web-host 0.0.0.0 --web-port 8081 > /dev/null 2>&1 &
    ps aux | grep '[m]itmweb' | head -n 1 | awk '{print $2}' > /tmp/mitmweb_pid.txt
    echo "mitmproxy deployed"
else
    echo "Skipping mitmproxy deployment (ENABLE_MITM=$ENABLE_MITM)"
fi

sleep 5

cd /opt/android-sdk/emulator

PWD_container=$(pwd)
echo "pwd container $PWD_container"

# Start emulator with or without proxy based on ENABLE_MITM flag
if [ "$ENABLE_MITM" = "yes" ]; then
    echo "Starting emulator with mitmproxy configuration (API Level: $AVD_API_LEVEL)..."
    nohup ./emulator -avd avd-android-${AVD_API_LEVEL}-withoutplaystore -http-proxy http://127.0.0.1:8080 -no-snapshot-load -dns-server 8.8.8.8 -netdelay none -netspeed full -verbose -show-kernel > /dev/null 2>&1 &
else
    echo "Starting emulator without mitmproxy configuration (API Level: $AVD_API_LEVEL)..."
    nohup ./emulator -avd avd-android-${AVD_API_LEVEL}-withoutplaystore -no-snapshot-load -dns-server 8.8.8.8 -netdelay none -netspeed full -verbose -show-kernel > /dev/null 2>&1 &
fi

cd /opt/android-sdk/platform-tools
while [ "$(./adb shell getprop sys.boot_completed | tr -d '\r')" != "1" ]; do
    echo "Waiting for emulator to fully boot..."
    sleep 30
done


# Only perform mitmproxy certificate installation if ENABLE_MITM is yes
if [ "$ENABLE_MITM" = "yes" ]; then
    echo "Downloading and installing mitmproxy certificate..."
    
    if ! curl --proxy http://127.0.0.1:8080 http://mitm.it/cert/cer > /opt/android-sdk/ca.cer; then
        echo "Failed to download certificate"
        exit 1
    fi

    sleep 1

    ./adb push /opt/android-sdk/ca.cer /sdcard/Download/ca.cer

    echo "Gaining root access on the emulator..."
    ./adb root
    sleep 5

    echo "Disabling verity..."
    ./adb disable-verity

    echo "Rebooting the emulator for verity changes to take effect..."
    ./adb reboot

    echo "Waiting for emulator to reboot..."
    while [ "$(./adb shell getprop sys.boot_completed | tr -d '\r')" != "1" ]; do
        echo "Waiting for emulator to reboot..."
        sleep 30
    done
    echo "Emulator rebooted and boot completed."

    echo "Gaining root access on the emulator..."
    ./adb root
    sleep 5
else
    echo "Skipping mitmproxy certificate installation (ENABLE_MITM=$ENABLE_MITM)"
fi

tail -f /dev/null
