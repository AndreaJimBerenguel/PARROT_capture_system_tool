#!/bin/bash

################################
# Batch traffic capture of apps downloaded from Google Play, with or without mitmproxy
# (it follows the ENABLE_MITM mode of the running container).
#
# For every package name in the list it runs installation_and_traffic_capture.sh, which
# downloads the app from Google Play (apkeep), installs it, captures one trace (you
# interact with the app and press a key to start/stop) and uninstalls it afterwards.
#
# Usage: ./scripts/batch_capture_googleplay.sh [apps list] [output dir] [googleplay.conf]
#   apps list:       file with one package name per line (default: scripts/apps_to_install.txt)
#   output dir:      where the traces are stored (default: ./PARROT2026_without-mitmproxy
#                    with ENABLE_MITM=no, ./PARROT2026_mitmproxy with ENABLE_MITM=yes)
#   googleplay.conf: Google Play credentials file (default: scripts/googleplay.conf)
# Relative paths are resolved from the directory you run the script from.
#
# Apps that already have a trace in the output dir are skipped, so the batch can be
# stopped (Ctrl+C) and resumed at any time. Apps that fail are listed in
# <output dir>/failed_apps.txt.
#
# The capture mode is recorded in <output dir>/capture_mode.txt, and the batch refuses
# to add traces of one mode to a directory captured in the other mode.
################################

SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPTS_DIR")"

# Resolve to absolute paths before changing directory
APPS_FILE="$(realpath -m "${1:-${SCRIPTS_DIR}/apps_to_install.txt}")"
OUT_DIR_ARG="${2:-}"
GPLAY_CONF="$(realpath -m "${3:-${SCRIPTS_DIR}/googleplay.conf}")"

CONTAINER_NAME="traffic_capture"
CAPTURE_SCRIPT="${REPO_DIR}/installation_and_traffic_capture.sh"

# installation_and_traffic_capture.sh works with paths relative to the repository root
cd "$REPO_DIR" || exit 1

if [ ! -f "$CAPTURE_SCRIPT" ]; then
    echo "Capture script not found: $CAPTURE_SCRIPT"
    exit 1
fi
if [ ! -f "$APPS_FILE" ]; then
    echo "Apps list not found: $APPS_FILE"
    exit 1
fi
if [ ! -f "$GPLAY_CONF" ]; then
    echo "Google Play credentials file not found: $GPLAY_CONF"
    echo "Create it from the template: cp scripts/googleplay.conf.example scripts/googleplay.conf"
    exit 1
fi
if [ -z "$(docker ps -q -f name="^${CONTAINER_NAME}$")" ]; then
    echo "Container ${CONTAINER_NAME} is not running. Start it first with docker compose up."
    exit 1
fi

# Capture mode of the running container
read -r CONTAINER_MITM CONTAINER_CA_STORE <<< "$(docker exec ${CONTAINER_NAME} /bin/bash -c 'echo "$ENABLE_MITM ${MITM_CA_STORE:-system}"')"
if [ "$CONTAINER_MITM" = "yes" ]; then
    MODE="mitmproxy (CA in the ${CONTAINER_CA_STORE} store)"
    DEFAULT_OUT="${REPO_DIR}/PARROT2026_mitmproxy"
else
    MODE="without mitmproxy"
    DEFAULT_OUT="${REPO_DIR}/PARROT2026_without-mitmproxy"
fi
OUT_DIR="$(realpath -m "${OUT_DIR_ARG:-$DEFAULT_OUT}")"
FAILED_FILE="${OUT_DIR}/failed_apps.txt"
MODE_FILE="${OUT_DIR}/capture_mode.txt"

# Never mix traces captured with and without mitmproxy in the same directory
if [ -f "$MODE_FILE" ]; then
    DIR_MODE="$(head -n 1 "$MODE_FILE")"
    if [ "$DIR_MODE" != "$MODE" ]; then
        echo "${OUT_DIR} holds traces captured ${DIR_MODE}, but the container runs ${MODE}."
        echo "Use another output directory, or restart the container in the mode of that directory."
        exit 1
    fi
elif compgen -G "${OUT_DIR}/*.pcap" > /dev/null; then
    case "$(basename "$OUT_DIR")" in
        *without-mitmproxy*) DIR_MODE="without mitmproxy" ;;
        *mitmproxy*) DIR_MODE="mitmproxy" ;;
        *) DIR_MODE="" ;;
    esac
    if [ -n "$DIR_MODE" ] && [ "${MODE%% (*}" != "$DIR_MODE" ]; then
        echo "${OUT_DIR} already holds traces and its name says '${DIR_MODE}', but the container runs ${MODE}."
        echo "Use another output directory, or restart the container in the mode of that directory."
        exit 1
    fi
fi

mkdir -p "$OUT_DIR"
[ -f "$MODE_FILE" ] || echo "$MODE" > "$MODE_FILE"
echo "Capture mode: ${MODE}"

# Read the list, ignoring comments, blank lines and Windows line endings
mapfile -t APPS < <(sed -e 's/\r$//' -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' "$APPS_FILE" | grep -v '^$')
TOTAL=${#APPS[@]}
echo "${TOTAL} apps to capture from ${APPS_FILE}. Traces will be stored in ${OUT_DIR}"

# Keep the failures of a previous run apart (the list may be that same file, already read above)
if [ -f "$FAILED_FILE" ]; then
    mv "$FAILED_FILE" "${OUT_DIR}/failed_apps_$(date +%Y-%m-%d-%H%M%S).txt"
fi

uninstall_app() {
    docker exec ${CONTAINER_NAME} /bin/bash -c \
        "/opt/android-sdk/platform-tools/adb uninstall '$1' > /dev/null 2>&1" || true
}

PREV_APP=""
DONE=0
SKIPPED=0
FAILED=0

for i in "${!APPS[@]}"; do
    APP="${APPS[$i]}"
    echo ""
    echo "=================================================================="
    echo " [$((i + 1))/${TOTAL}] ${APP}"
    echo "=================================================================="

    # Only one trace per app
    if compgen -G "${OUT_DIR}/${APP}_*.pcap" > /dev/null; then
        echo "A trace of ${APP} already exists in ${OUT_DIR}. Skipping."
        SKIPPED=$((SKIPPED + 1))
        continue
    fi

    # Make sure the previous app is gone, even if its capture was interrupted
    if [ -n "$PREV_APP" ]; then
        echo "Making sure the previous app (${PREV_APP}) is uninstalled..."
        uninstall_app "$PREV_APP"
    fi

    # -g: download from Google Play, -u: uninstall after the capture
    # stdin comes from the terminal so the "press any key" prompts keep working
    bash "$CAPTURE_SCRIPT" "$APP" -g -c "$GPLAY_CONF" -o "$OUT_DIR" -u < /dev/tty
    RC=$?
    # 126/127: the capture script could not be run at all, so stop instead of failing every app
    if [ "$RC" -eq 126 ] || [ "$RC" -eq 127 ]; then
        echo "Could not run ${CAPTURE_SCRIPT} (exit code ${RC}). Stopping the batch."
        exit 1
    fi

    if compgen -G "${OUT_DIR}/${APP}_*.pcap" > /dev/null; then
        DONE=$((DONE + 1))
    else
        echo "No trace was saved for ${APP}. Adding it to ${FAILED_FILE}"
        echo "$APP" >> "$FAILED_FILE"
        FAILED=$((FAILED + 1))
        uninstall_app "$APP"
    fi
    PREV_APP="$APP"
done

echo ""
echo "Batch finished: ${DONE} captured, ${SKIPPED} skipped (already captured), ${FAILED} failed."
[ "$FAILED" -gt 0 ] && echo "Failed apps listed in ${FAILED_FILE}. Retry them with: $0 ${FAILED_FILE} ${OUT_DIR}"
exit 0
