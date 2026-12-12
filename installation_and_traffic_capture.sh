#!/bin/bash

################################
# This script deploy the docker container with the AVD and the mitmproxy.
# Input parameters: 
#   * the name of the APP that you want to install.
#   * optional flag: The path to the APK you want to install
#   * optional flag: download and install the app from Google Play (apkeep)
#   * optional flag: path to the Google Play credentials file
#   * optional flag: directory where the final PCAP/sslkeylog files are stored
#   * optional flag: uninstall the app.
################################

# Check if at least one argument is provided
if [ "$#" -lt 1 ]; then
    echo "Usage: $0 <Name of APK> [-p Path to APK | -g] [-c googleplay.conf] [-o output dir] [-u for uninstall]"
    echo "  -p: Optional path to the APK you want to install"
    echo "  -g: Optional flag to download and install the app from Google Play"
    echo "      (<Name of APK> must then be the package name, e.g. com.whatsapp)"
    echo "  -c: Optional path to the Google Play credentials file (default: scripts/googleplay.conf)"
    echo "  -o: Optional directory where the final PCAP/sslkeylog files are stored (default: ./PCAPs)"
    echo "  -u: Optional flag to uninstall the app after capturing the traffic"
    exit 1
fi

CONTAINER_NAME="traffic_capture"

NAME_APK="$1"
PATH_APK=""
UNINSTALL="no"
FROM_GPLAY="no"
GPLAY_CONF="$(dirname "$0")/scripts/googleplay.conf"
OUT_DIR="./PCAPs"

# APK argument out of the way
shift

while [ "$#" -gt 0 ]; do
    case "$1" in
        -p) # Path parameter
            PATH_APK="$2"
            shift 2
            ;;
        -g) # Download from Google Play flag
            FROM_GPLAY="yes"
            shift
            ;;
        -c) # Google Play credentials file
            GPLAY_CONF="$2"
            shift 2
            ;;
        -o) # Final storage directory
            OUT_DIR="$2"
            shift 2
            ;;
        -u) # Uninstall flag
            UNINSTALL="yes"
            shift
            ;;
        *) # Unknown option
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

if [ -n "$PATH_APK" ] && [ "$FROM_GPLAY" = "yes" ]; then
    echo "Options -p and -g are mutually exclusive"
    exit 1
fi

# Read a key from the [google] section of the credentials file
conf_get() {
    awk -v key="$1" '
        /^[ \t]*\[/ { sec=$0; gsub(/[][ \t\r]/, "", sec); next }
        sec == "google" && index($0, "=") {
            k = substr($0, 1, index($0, "=") - 1); gsub(/[ \t\r]/, "", k)
            if (k == key) {
                v = substr($0, index($0, "=") + 1); gsub(/^[ \t]+|[ \t\r]+$/, "", v)
                print v; exit
            }
        }' "$GPLAY_CONF"
}

if [ "$FROM_GPLAY" = "yes" ]; then
    if [ ! -f "$GPLAY_CONF" ]; then
        echo "Google Play credentials file not found: $GPLAY_CONF"
        echo "Create it from the template: cp scripts/googleplay.conf.example scripts/googleplay.conf"
        exit 1
    fi
    if [ -z "$(conf_get email)" ] || { [ -z "$(conf_get aas_token)" ] && [ -z "$(conf_get auth_token)" ]; }; then
        echo "$GPLAY_CONF must define 'email' and 'aas_token' (or 'auth_token') in a [google] section"
        exit 1
    fi
fi

echo "docker-compose finished"

if [ -n "$PATH_APK" ]; then
    docker cp "$PATH_APK" "${CONTAINER_NAME}:/tmp/${NAME_APK}.apk"
fi

WAITING_AVD=$(cat <<EOF
cd /opt/android-sdk/platform-tools
while [ "\$(./adb shell getprop sys.boot_completed | tr -d '\r')" != "1" ]; do
    echo "Waiting for emulator to fully boot..."
    sleep 30
done
echo "dentro del contenedor, emulador fully booted"

./adb shell pm clear com.android.chrome
./adb shell pm clear com.google.android.youtube

echo "clear cache from com.google.android.youtube and com.android.chrome"
EOF
)

docker exec ${CONTAINER_NAME} /bin/bash -c "$WAITING_AVD"

INSTALL=$(cat <<EOF
cd /opt/android-sdk/platform-tools
EMULATOR_ID=\$(./adb devices | grep 'emulator' | awk '{print \$1}')
./adb -s "\$EMULATOR_ID" install "/tmp/${NAME_APK}.apk"
EOF
)

if [ -n "$PATH_APK" ]; then
    docker exec ${CONTAINER_NAME} /bin/bash -c "$INSTALL"
fi

if [ "$FROM_GPLAY" = "yes" ]; then
    APKEEP_OPTS="split_apk=true"
    GPLAY_DEVICE=$(conf_get device)
    GPLAY_LOCALE=$(conf_get locale)
    [ -n "$GPLAY_DEVICE" ] && APKEEP_OPTS="${APKEEP_OPTS},device=${GPLAY_DEVICE}"
    [ -n "$GPLAY_LOCALE" ] && APKEEP_OPTS="${APKEEP_OPTS},locale=${GPLAY_LOCALE}"
    APKEEP_TOS=""
    case "$(conf_get accept_tos | tr '[:upper:]' '[:lower:]')" in
        yes|true|1) APKEEP_TOS="--accept-tos" ;;
    esac

    echo "Downloading ${NAME_APK} from Google Play with apkeep..."
    docker exec ${CONTAINER_NAME} /bin/bash -c "rm -rf /tmp/gplay && mkdir -p /tmp/gplay"
    # Credentials are copied in only for the download and removed right after
    docker cp "$GPLAY_CONF" "${CONTAINER_NAME}:/tmp/googleplay.conf"
    docker exec \
        -e APP_ID="$NAME_APK" -e APKEEP_OPTS="$APKEEP_OPTS" -e APKEEP_TOS="$APKEEP_TOS" \
        ${CONTAINER_NAME} /bin/bash -c '
            chmod 600 /tmp/googleplay.conf
            apkeep -a "$APP_ID" -d google-play -i /tmp/googleplay.conf -o "$APKEEP_OPTS" $APKEEP_TOS /tmp/gplay
            rm -f /tmp/googleplay.conf'

    INSTALL_GPLAY=$(cat <<'EOF'
cd /opt/android-sdk/platform-tools
EMULATOR_ID=$(./adb devices | grep 'emulator' | awk '{print $1}')
mapfile -t APKS < <(find /tmp/gplay -type f -name '*.apk' | sort)
if [ "${#APKS[@]}" -eq 0 ]; then
    echo "apkeep did not download any APK for ${APP_ID} (check the credentials, package name and region)"
    exit 1
elif [ "${#APKS[@]}" -eq 1 ]; then
    echo "Installing ${APKS[0]}"
    ./adb -s "$EMULATOR_ID" install "${APKS[0]}"
else
    echo "Installing split APK (${#APKS[@]} files): ${APKS[*]}"
    ./adb -s "$EMULATOR_ID" install-multiple "${APKS[@]}"
fi
EOF
)

    if ! docker exec -e APP_ID="$NAME_APK" ${CONTAINER_NAME} /bin/bash -c "$INSTALL_GPLAY"; then
        echo "Installation from Google Play failed"
        exit 1
    fi

    # Keep a copy of the exact APK(s) that were installed, for reproducibility
    mkdir -p "./APKs/${NAME_APK}"
    docker cp "${CONTAINER_NAME}:/tmp/gplay/." "./APKs/${NAME_APK}/"
    echo "APK(s) saved in ./APKs/${NAME_APK}/"
fi

# Check that the AVD has network. The emulator's Wi-Fi is provided by the netsimd
# process; if it dies, Android loses its Wi-Fi and only restarting the container helps.
CHECK_NETWORK=$(cat <<'EOF'
cd /opt/android-sdk/platform-tools
for _ in 1 2 3 4 5 6; do
    ./adb shell dumpsys connectivity | grep -q "Active default network: none" || exit 0
    sleep 10
done
exit 1
EOF
)
if ! docker exec ${CONTAINER_NAME} /bin/bash -c "$CHECK_NETWORK"; then
    echo "ERROR: the AVD has no network (no active default network)."
    echo "If 'docker exec ${CONTAINER_NAME} ps aux | grep netsimd' shows <defunct>, the emulator's"
    echo "Wi-Fi simulator died: restart the container (docker-compose down && docker-compose up)."
    exit 1
fi

# Check if mitmproxy is enabled and where its CA certificate goes
CHECK_MITM_ENABLED=$(cat <<EOF
if [ "\$ENABLE_MITM" = "yes" ]; then
    echo "mitm_enabled \${MITM_CA_STORE:-system}"
else
    echo "mitm_disabled"
fi
EOF
)

read -r MITM_STATUS MITM_CA_STORE <<< "$(docker exec ${CONTAINER_NAME} /bin/bash -c "$CHECK_MITM_ENABLED")"

if [ "$MITM_STATUS" = "mitm_enabled" ] && [ "$MITM_CA_STORE" = "system" ]; then
    # Installs the CA if it is missing (e.g. after an emulator reboot); no-op otherwise
    echo "Checking the mitmproxy CA in the AVD system trust store..."
    if ! docker exec ${CONTAINER_NAME} flock /tmp/parrot_ca.lock /install_system_ca.sh; then
        echo "The mitmproxy CA could not be installed in the system trust store."
        echo "Install it by hand (see README) or restart the container."
        exit 1
    fi
    echo "Press any key to start capturing"
elif [ "$MITM_STATUS" = "mitm_enabled" ]; then
    echo "MITM_CA_STORE=user: install /sdcard/Download/mitmproxy-ca-cert.pem in the AVD user store (see README)"
    echo "Press any key to start capturing once the certificate is installed"
else
    echo "Press any key to start capturing"
fi
read -n 1

# Version of the installed app, saved later in <apk>_<date>_<duration>_app-info.txt
if [ "$FROM_GPLAY" = "yes" ]; then
    APP_SOURCE="google-play"
elif [ -n "$PATH_APK" ]; then
    APP_SOURCE="local-apk"
else
    APP_SOURCE="already-installed"
fi
APP_PKG_INFO=$(docker exec ${CONTAINER_NAME} /opt/android-sdk/platform-tools/adb shell dumpsys package "$NAME_APK" 2>/dev/null | tr -d '\r')
APP_VERSION_CODE=$(grep -m1 -oE 'versionCode=[0-9]+' <<< "$APP_PKG_INFO" | cut -d= -f2)
APP_VERSION_NAME=$(grep -m1 -oE 'versionName=.*' <<< "$APP_PKG_INFO" | cut -d= -f2-)
if [ -z "$APP_VERSION_CODE" ]; then
    echo "WARNING: ${NAME_APK} is not installed in the AVD, its version is unknown"
fi

DAY_OF_CAPTURE=$(date +"%Y-%m-%d-%H%M")

if [ -f ./output/sslkeylog.txt ]; then
    touch ./output/sslkeylog.txt
    echo "./output/sslkeylog.txt deleted"
else
    echo "No SSL key log file found."
fi

# Start a fresh mitmproxy log for this capture
if [ "$MITM_STATUS" = "mitm_enabled" ]; then
    docker exec ${CONTAINER_NAME} /bin/bash -c ": > /output/mitmproxy.log"
fi

START_CAPTURE=$(cat <<EOF
echo "starting traffic capture"
# Capture on the container's network interface only (not loopback: adb, emulator console, app->mitmproxy)
IFACE=\$(ip route 2>/dev/null | awk '/^default/ {print \$5; exit}')
echo "capturing on interface \${IFACE:-any}"
tcpdump -i \${IFACE:-any} not port 8080 -w "/output/${NAME_APK}_${DAY_OF_CAPTURE}.pcap" &
echo \$! > /tmp/tcpdump_pid.txt
EOF
)

START_TIME=$(date +%s)

docker exec ${CONTAINER_NAME} /bin/bash -c "$START_CAPTURE"

echo "Press any key to stop"
read -n 1

STOP_CAPTURE=$(cat <<EOF
echo "stopping traffic capture"
if [ -f /tmp/tcpdump_pid.txt ] && [ -s /tmp/tcpdump_pid.txt ]; then
    kill \$(cat /tmp/tcpdump_pid.txt)
    rm /tmp/tcpdump_pid.txt
else
    echo "PID file is missing or empty." > /tmp/tcpdump_stop_error.log
fi
EOF
)

# Only stop mitmproxy if it was enabled
if [ "$MITM_STATUS" = "mitm_enabled" ]; then
    STOP_MITM=$(cat <<EOF
if [ -f /tmp/mitmweb_pid.txt ] && [ -s /tmp/mitmweb_pid.txt ]; then
    kill \$(cat /tmp/mitmweb_pid.txt)
    rm /tmp/mitmweb_pid.txt && echo "mitmweb stopped successfully."
else
    echo "PID file of mitmweb is missing or empty." > /tmp/mitmweb_stop_error.log
fi
EOF
)
    STOP_CAPTURE="$STOP_CAPTURE
$STOP_MITM"
fi

docker exec ${CONTAINER_NAME} /bin/bash -c "$STOP_CAPTURE"

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

echo "Packet capture stopped."

echo "moving pcap to final storage"
mkdir -p "$OUT_DIR"
mv "./output/${NAME_APK}_${DAY_OF_CAPTURE}.pcap" "${OUT_DIR}/${NAME_APK}_${DAY_OF_CAPTURE}_${DURATION}.pcap"

APP_INFO_FILE="${OUT_DIR}/${NAME_APK}_${DAY_OF_CAPTURE}_${DURATION}_app-info.txt"
cat > "$APP_INFO_FILE" <<EOF
package=${NAME_APK}
source=${APP_SOURCE}
versionCode=${APP_VERSION_CODE:-unknown}
versionName=${APP_VERSION_NAME:-unknown}
capture_start=${DAY_OF_CAPTURE}
duration_s=${DURATION}
EOF
echo "app info saved in ${APP_INFO_FILE}"

if [ -f ./output/sslkeylog.txt ]; then
    if [ "$MITM_STATUS" = "mitm_enabled" ]; then
        echo "moving sslkeylog to final storage"
        mv ./output/sslkeylog.txt "${OUT_DIR}/sslkeylog_${NAME_APK}_${DAY_OF_CAPTURE}_${DURATION}.txt"
        echo "resetting sslkeylog file for next capture..."
        touch ./output/sslkeylog.txt
        if [ -f ./output/mitmproxy.log ]; then
            # Per-host TLS handshake results: shows which hosts rejected the CA
            mv ./output/mitmproxy.log "${OUT_DIR}/mitmproxy_${NAME_APK}_${DAY_OF_CAPTURE}_${DURATION}.log"
        fi
    else
        echo mitmproxy not enabled
    fi
else   
    echo "No SSL key log file found."
fi 

echo "Capture process complete."

# Only restart mitmproxy if it was enabled
if [ "$MITM_STATUS" = "mitm_enabled" ]; then
    RESTART_MITMPROXY=$(cat <<EOF
echo "restarting the mitmproxy"
mitmweb --listen-host 0.0.0.0 --listen-port 8080 --web-host 0.0.0.0 --web-port 8081 >> /output/mitmproxy.log 2>&1 &
echo \$! > /tmp/mitmweb_pid.txt
EOF
)

    docker exec ${CONTAINER_NAME} /bin/bash -c "$RESTART_MITMPROXY"
fi

UNINSTALL_APP=$(cat <<EOF
cd /opt/android-sdk/platform-tools
EMULATOR_ID=\$(./adb devices | grep 'emulator' | awk '{print \$1}')
./adb -s "\$EMULATOR_ID" uninstall $NAME_APK
echo "uninstall app"
EOF
)

if [ "$UNINSTALL" = "yes" ]; then
    docker exec ${CONTAINER_NAME} /bin/bash -c "$UNINSTALL_APP"  
fi