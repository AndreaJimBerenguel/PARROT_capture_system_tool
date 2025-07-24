#!/bin/bash

################################
# This script deploy the docker container with the AVD and the mitmproxy.
# Input parameters: 
#   * the name of the APP that you want to install.
#   * optional flag: The path to the APK you want to install
#   * optional flag: uninstall the app.
################################

# Check if at least one argument is provided
if [ "$#" -lt 1 ]; then
    echo "Usage: $0 <Name of APK> [-p Path to APK] [-u for uninstall]"
    echo "  -p: Optional path to the APK you want to install"
    echo "  -u: Optional flag to uninstall the app after capturing the traffic"
    exit 1
fi

CONTAINER_NAME="traffic_capture"

NAME_APK="$1"
PATH_APK=""
UNINSTALL="no"

# APK argument out of the way
shift

while [ "$#" -gt 0 ]; do
    case "$1" in
        -p) # Path parameter
            PATH_APK="$2"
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

echo "Press any key to start capturing if certificate install and Private DNS configured in AVD"
read -n 1

DAY_OF_CAPTURE=$(date +"%Y-%m-%d-%H%M")

if [ -f ./output/sslkeylog.txt ]; then
    touch ./output/sslkeylog.txt
    echo "./output/sslkeylog.txt deleted"
else
    echo "No SSL key log file found."
fi

START_CAPTURE=$(cat <<EOF
echo "starting traffic capture"
tcpdump -i any not port 8080 -w "/output/${NAME_APK}_${DAY_OF_CAPTURE}.pcap" &
echo \$! > /tmp/tcpdump_pid.txt
EOF
)

START_TIME=$(date +%s)

docker exec ${CONTAINER_NAME} /bin/bash -c "$START_CAPTURE"

echo "Press any key to stop"
read -n 1

# Check if mitmproxy is enabled before stopping it
CHECK_MITM_ENABLED=$(cat <<EOF
if [ "\$ENABLE_MITM" = "yes" ]; then
    echo "mitm_enabled"
else
    echo "mitm_disabled"
fi
EOF
)

MITM_STATUS=$(docker exec ${CONTAINER_NAME} /bin/bash -c "$CHECK_MITM_ENABLED")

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
mv "./output/${NAME_APK}_${DAY_OF_CAPTURE}.pcap" "./PCAPs/${NAME_APK}_${DAY_OF_CAPTURE}_${DURATION}.pcap"

if [ -f ./output/sslkeylog.txt ]; then
    if [ "$MITM_STATUS" = "mitm_enabled" ]; then
        echo "moving sslkeylog to final storage"
        mv ./output/sslkeylog.txt "./PCAPs/sslkeylog_${NAME_APK}_${DAY_OF_CAPTURE}_${DURATION}.txt"
        echo "resetting sslkeylog file for next capture..."
        touch ./output/sslkeylog.txt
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
mitmweb --listen-host 0.0.0.0 --listen-port 8080 --web-host 0.0.0.0 --web-port 8081 > /dev/null 2>&1 &
echo \$! > /tmp/mitmweb_pid.txt
EOF
)

    docker exec ${CONTAINER_NAME} /bin/bash -c "$RESTART_MITMPROXY"
fi

UNINSTALL_APP=$(cat <<EOF
cd /opt/android-sdk/platform-tools
EMULATOR_ID=\$(./adb devices | grep 'emulator' | awk '{print \$1}')
./adb -s "$EMULATOR_ID" uninstall $NAME_APK
echo "uninstall app"
EOF
)

if [ "$UNINSTALL" = "yes" ]; then
    docker exec ${CONTAINER_NAME} /bin/bash -c "$UNINSTALL_APP"  
fi