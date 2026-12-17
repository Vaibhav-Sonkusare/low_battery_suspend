#!/bin/bash

BATTERY_DIR="/sys/class/power_supply/BAT1"
CAPACITY_FILE="$BATTERY_DIR/capacity"
STATUS_FILE="$BATTERY_DIR/status"

THRESHOLD=35
VERBOSE=0

# Parse command-line arguments
for arg in "$@"; do
    case "$arg" in
        -v|--verbose)
            VERBOSE=1
            ;;
        *)
            echo "Usage: $0 [-v|--verbose]" >&2
            exit 1
            ;;
    esac
done

# Logging function
log() {
    if (( VERBOSE )); then
        echo "[battery-suspend] $1"
    fi
}

# Check battery files
if [[ ! -r "$CAPACITY_FILE" || ! -r "$STATUS_FILE" ]]; then
    log "Error: Cannot read battery information."
    exit 1
fi

# Read battery information
BATTERY=$(<"$CAPACITY_FILE")
STATUS=$(<"$STATUS_FILE")

# Validate battery capacity
if ! [[ "$BATTERY" =~ ^[0-9]+$ ]]; then
    log "Error: Invalid battery capacity: $BATTERY"
    exit 1
fi

log "Battery: ${BATTERY}%"
log "Status: $STATUS"

# Skip if charging
if [[ "$STATUS" == "Charging" ]]; then
    log "Battery is charging. Skipping suspend."
    exit 0
fi

# Check battery threshold
if (( BATTERY < THRESHOLD )); then
    echo "[battery-suspend] Battery at ${BATTERY}% (${STATUS}). Suspending system..."
    /usr/bin/systemctl suspend
else
    log "Battery level is sufficient. No action required."
fi
