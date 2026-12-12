#!/bin/bash
################################
# Install the mitmproxy CA certificate in the Android SYSTEM trust store of the
# running AVD. It runs inside the container (called by start.sh and by
# installation_and_traffic_capture.sh). No manual step is needed.
#
# Why the system store: since Android 7 (API 24), apps only trust CAs from the
# user store if their network security config says so. A CA in the system
# store is trusted by every app that uses the platform trust store, so the
# remaining interception failures are certificate pinning, custom trust stores,
# or traffic that does not go through the proxy (e.g. QUIC).
#
# How (no Magisk needed): the google_apis AVD images allow `adb root`.
#   1. Copy the current system CAs and our CA into a tmpfs mounted over
#      /system/etc/security/cacerts (no writable /system, no disable-verity,
#      no reboot).
#   2. Android 14+ (API 34+) reads the CAs from the Conscrypt APEX
#      (/apex/com.android.conscrypt/cacerts) instead. There, the tmpfs is also
#      bind-mounted over the APEX directory in the mount namespace of the
#      zygote processes (new apps inherit it) and of the apps already running.
# The mount lives in RAM: it is lost when the emulator reboots, and this script
# installs it again. It is idempotent.
#
# Usage: install_system_ca.sh [--check] [CA certificate in PEM format]
#   --check  only report whether the CA is installed (exit code 0 = installed)
################################
set -uo pipefail

ADB=${ADB:-/opt/android-sdk/platform-tools/adb}
CHECK_ONLY="no"
if [ "${1:-}" = "--check" ]; then
    CHECK_ONLY="yes"
    shift
fi
CA_PEM=${1:-${HOME:-/root}/.mitmproxy/mitmproxy-ca-cert.pem}

# mitmproxy creates its CA on first start. Wait for it, or fetch it through the proxy.
for _ in $(seq 1 30); do
    [ -s "$CA_PEM" ] && break
    sleep 1
done
if [ ! -s "$CA_PEM" ]; then
    CA_PEM=/opt/android-sdk/mitmproxy-ca-cert.pem
    if ! curl -sf --proxy http://127.0.0.1:8080 http://mitm.it/cert/pem -o "$CA_PEM"; then
        echo "[ca] mitmproxy CA certificate not found and could not be downloaded" >&2
        exit 1
    fi
fi

# Android names the files in its CA store <subject_hash_old>.0
HASH=$(openssl x509 -inform PEM -subject_hash_old -noout -in "$CA_PEM")
if [ -z "$HASH" ]; then
    echo "[ca] could not compute the subject hash of $CA_PEM" >&2
    exit 1
fi

# Root shell on the emulator
"$ADB" wait-for-device
if [ "$("$ADB" shell id -u | tr -d '\r')" != "0" ]; then
    "$ADB" root > /dev/null
    sleep 3
    "$ADB" wait-for-device
fi
while [ "$("$ADB" shell getprop sys.boot_completed | tr -d '\r')" != "1" ]; do
    sleep 5
done
if [ "$("$ADB" shell id -u | tr -d '\r')" != "0" ]; then
    echo "[ca] adb root is not available (use a google_apis image, not google_apis_playstore)" >&2
    exit 1
fi

# Script that runs on the device. $1 = hash, $2 = "check" or "install"
read -r -d '' DEVICE_SCRIPT <<'EOS'
HASH=$1
MODE=$2
CERT=/data/local/tmp/$HASH.0
SYS=/system/etc/security/cacerts
APEX=/apex/com.android.conscrypt/cacerts
ZYGOTES="$(pidof zygote) $(pidof zygote64)"

is_installed() {
    [ -f "$SYS/$HASH.0" ] || return 1
    if [ -d "$APEX" ]; then
        for Z in $ZYGOTES; do
            nsenter --mount=/proc/$Z/ns/mnt -- ls "$APEX/$HASH.0" > /dev/null 2>&1 || return 1
        done
    fi
    return 0
}

if is_installed; then
    echo "installed"
    exit 0
fi
if [ "$MODE" = "check" ]; then
    echo "missing"
    exit 1
fi

if [ ! -f "$SYS/$HASH.0" ]; then
    TMP=/data/local/tmp/parrot-cacerts
    rm -rf $TMP && mkdir -m 700 $TMP
    if [ -d "$APEX" ]; then cp $APEX/* $TMP/; else cp $SYS/* $TMP/; fi
    mount -t tmpfs tmpfs $SYS || exit 1
    cp $TMP/* $SYS/
    cp "$CERT" $SYS/
    rm -rf $TMP
    chown root:root $SYS $SYS/*
    chmod 755 $SYS
    chmod 644 $SYS/*
    chcon u:object_r:system_file:s0 $SYS $SYS/*
fi

if [ -d "$APEX" ]; then
    for Z in $ZYGOTES; do
        nsenter --mount=/proc/$Z/ns/mnt -- /bin/mount --bind $SYS $APEX
        for P in $(ps -o PID -P $Z | grep -v PID); do
            nsenter --mount=/proc/$P/ns/mnt -- /bin/mount --bind $SYS $APEX 2> /dev/null &
        done
    done
    wait
fi

if is_installed; then echo "installed"; exit 0; fi
echo "failed"
exit 1
EOS

TMP_SCRIPT=$(mktemp)
printf '%s\n' "$DEVICE_SCRIPT" > "$TMP_SCRIPT"
"$ADB" push "$TMP_SCRIPT" /data/local/tmp/parrot_install_ca.sh > /dev/null 2>&1
rm -f "$TMP_SCRIPT"

if [ "$CHECK_ONLY" = "yes" ]; then
    STATUS=$("$ADB" shell sh /data/local/tmp/parrot_install_ca.sh "$HASH" check | tr -d '\r')
else
    "$ADB" push "$CA_PEM" "/data/local/tmp/${HASH}.0" > /dev/null 2>&1
    STATUS=$("$ADB" shell sh /data/local/tmp/parrot_install_ca.sh "$HASH" install | tr -d '\r')
fi

API=$("$ADB" shell getprop ro.build.version.sdk | tr -d '\r')
if [ "$STATUS" = "installed" ]; then
    echo "[ca] mitmproxy CA ${HASH}.0 is in the system trust store (API ${API})"
    if [ "$CHECK_ONLY" = "no" ]; then
        # Android validates the Wi-Fi right after boot, often before the CA is
        # installed: its HTTPS probe fails, the network gets "partial
        # connectivity", and Android disconnects it and disables auto-join.
        # Reconnect if the Wi-Fi was dropped, then wait until it is validated with
        # the CA in place. While it is connected, do not reconnect: that would
        # restart the validation, which can take minutes on slow networks.
        LAST_RECONNECT=-100
        for i in $(seq 1 36); do   # up to 3 minutes (slow networks, e.g. eduroam)
            CONN=$("$ADB" shell dumpsys connectivity | tr -d '\r')
            WIFI=$(grep -E "^ *NetworkAgentInfo.*WIFI CONNECTED" <<< "$CONN")
            if [ -n "$WIFI" ] && grep -q "IS_VALIDATED" <<< "$WIFI"; then
                echo "[ca] Wi-Fi of the AVD is connected and validated"
                exit 0
            fi
            if [ -z "$WIFI" ] && [ $((i - LAST_RECONNECT)) -ge 6 ]; then
                echo "[ca] Wi-Fi of the AVD is disconnected, reconnecting to AndroidWifi..."
                "$ADB" shell cmd wifi connect-network AndroidWifi open > /dev/null 2>&1
                LAST_RECONNECT=$i
            elif [ -n "$WIFI" ] && [ $((i % 6)) -eq 1 ]; then
                echo "[ca] Wi-Fi of the AVD is connected, waiting for Android to validate it..."
            fi
            sleep 5
        done
        echo "[ca] WARNING: the Wi-Fi of the AVD is not validated after 3 minutes. Android may still" >&2
        echo "[ca] validate it later; the capture script checks the network again before capturing." >&2
    fi
    exit 0
fi
echo "[ca] mitmproxy CA ${HASH}.0 is NOT in the system trust store (API ${API}): ${STATUS}" >&2
exit 1
