#!/bin/bash

echo "Inside start.sh capturing_system new"
echo "ENABLE_MITM is set to: $ENABLE_MITM"

# Conditionally start mitmproxy based on ENABLE_MITM flag
if [ "$ENABLE_MITM" = "yes" ]; then
    echo "Starting mitmproxy..."
    # The mitmproxy log records, per host, whether the app accepted the CA
    # ("client does not trust the proxy's certificate" = TLS handshake rejected)
    mitmweb --listen-host 0.0.0.0 --listen-port 8080 --web-host 0.0.0.0 --web-port 8081 >> /output/mitmproxy.log 2>&1 &
    ps aux | grep '[m]itmweb' | head -n 1 | awk '{print $2}' > /tmp/mitmweb_pid.txt
    echo "mitmproxy deployed"
else
    echo "Skipping mitmproxy deployment (ENABLE_MITM=$ENABLE_MITM)"
fi

sleep 5

cd /opt/android-sdk/emulator

# GPU mode for the emulator window. The default "auto" falls back to a software
# renderer that leaves the window grey inside Docker; swiftshader_indirect works.
EMULATOR_GPU=${EMULATOR_GPU:-swiftshader_indirect}
echo "Emulator GPU mode: $EMULATOR_GPU"

# DNS for the emulator. If EMULATOR_DNS is empty, use the real resolvers of the
# network the host is on. Forcing a public resolver such as 8.8.8.8 breaks on
# networks that block outside DNS (eduroam). Loopback resolvers (e.g. the
# systemd-resolved stub 127.0.0.53) do not work inside the emulator, so they are
# skipped and the upstream servers from systemd-resolved are used instead.
if [ -z "$EMULATOR_DNS" ]; then
    EMULATOR_DNS=$(cat /run/host-resolve/resolv.conf /etc/resolv.conf 2>/dev/null \
        | awk '$1 == "nameserver" && $2 !~ /^127\./ && $2 != "::1" && !seen[$2]++ { print $2 }' \
        | paste -sd, -)
fi
if [ -n "$EMULATOR_DNS" ]; then
    DNS_ARG="-dns-server $EMULATOR_DNS"
else
    DNS_ARG=""
fi
echo "Emulator DNS: ${EMULATOR_DNS:-<network default>}"

PWD_container=$(pwd)
echo "pwd container $PWD_container"

# Lock files left by an emulator that did not shut down cleanly (container
# stopped with Ctrl+C / docker compose stop). When the container is started again
# the emulator finds them and quits with "Running multiple emulators with the
# same AVD". No emulator runs yet at this point, so they are stale.
rm -f /root/.android/avd/*.avd/*.lock
rm -rf /root/.android/avd/*.avd/*.lock.d 2>/dev/null

# Start emulator with or without proxy based on ENABLE_MITM flag
if [ "$ENABLE_MITM" = "yes" ]; then
    echo "Starting emulator with mitmproxy configuration (API Level: $AVD_API_LEVEL)..."
    nohup ./emulator -avd avd-android-${AVD_API_LEVEL}-withoutplaystore -http-proxy http://127.0.0.1:8080 -gpu ${EMULATOR_GPU} -no-snapshot-load $DNS_ARG -netdelay none -netspeed full -verbose -show-kernel > /tmp/emulator.log 2>&1 &
else
    echo "Starting emulator without mitmproxy configuration (API Level: $AVD_API_LEVEL)..."
    nohup ./emulator -avd avd-android-${AVD_API_LEVEL}-withoutplaystore -gpu ${EMULATOR_GPU} -no-snapshot-load $DNS_ARG -netdelay none -netspeed full -verbose -show-kernel > /tmp/emulator.log 2>&1 &
fi

cd /opt/android-sdk/platform-tools
while [ "$(./adb shell getprop sys.boot_completed | tr -d '\r')" != "1" ]; do
    if ! pgrep -f "qemu-system|emulator -avd" > /dev/null; then
        echo "ERROR: the emulator stopped. Last lines of /tmp/emulator.log:"
        grep -v "^INFO\|^DEBUG\|^VERBOSE" /tmp/emulator.log | tail -n 15
        if grep -q "Authorization required\|could not connect to display" /tmp/emulator.log; then
            echo "The container cannot open the X display. On the host run:  xhost +SI:localuser:root"
            echo "(once per login session) and start the container again."
        fi
        exit 1
    fi
    echo "Waiting for emulator to fully boot..."
    sleep 30
done


# Only perform mitmproxy certificate installation if ENABLE_MITM is yes
# MITM_CA_STORE=system (default): the CA is installed automatically in the
#   system trust store (scripts/install_system_ca.sh), trusted by all apps that
#   use the platform trust store, including apps targeting Android 7+.
# MITM_CA_STORE=user: the CA is only copied to /sdcard/Download and must be
#   installed by hand in the user store (behaviour of the PARROT2025_mitmproxy
#   campaign). Apps targeting Android 7+ ignore it unless their network
#   security config trusts user CAs.
MITM_CA_STORE=${MITM_CA_STORE:-system}
if [ "$ENABLE_MITM" = "yes" ]; then
    echo "Downloading mitmproxy certificate..."
    if ! curl -sf --proxy http://127.0.0.1:8080 http://mitm.it/cert/pem > /opt/android-sdk/mitmproxy-ca-cert.pem; then
        echo "Failed to download certificate"
        exit 1
    fi
    if [ "$MITM_CA_STORE" = "system" ]; then
        echo "Installing the mitmproxy CA in the system trust store..."
        if flock /tmp/parrot_ca.lock /install_system_ca.sh /opt/android-sdk/mitmproxy-ca-cert.pem; then
            echo "system" > /tmp/mitm_ca_status
        else
            echo "failed" > /tmp/mitm_ca_status
            echo "WARNING: automatic CA installation failed, install it by hand (see README)"
        fi
    else
        echo "Gaining root access on the emulator..."
        ./adb root
        sleep 5
        ./adb wait-for-device
        # Copy for the manual installation (Settings > Security > Install a certificate)
        ./adb push /opt/android-sdk/mitmproxy-ca-cert.pem /sdcard/Download/mitmproxy-ca-cert.pem
        echo "user" > /tmp/mitm_ca_status
        echo "MITM_CA_STORE=user: install /sdcard/Download/mitmproxy-ca-cert.pem by hand in the AVD (see README)"
    fi
else
    echo "Skipping mitmproxy certificate installation (ENABLE_MITM=$ENABLE_MITM)"
fi

tail -f /dev/null
