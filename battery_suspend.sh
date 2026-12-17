
#!/bin/bash

BATTERY_DIR="/sys/class/power_supply/BAT1"
CAPACITY_FILE="$BATTERY_DIR/capacity"
STATUS_FILE="$BATTERY_DIR/status"

THRESHOLD=35
VERBOSE=0

# Logging function
log() {
    if (( VERBOSE )); then
        echo "[battery-suspend] $1"
    fi
}

# Display usage
usage() {
    echo "Usage: $0 [-v|--verbose] [-t|--threshold VALUE]"
    echo
    echo "Options:"
    echo "  -v, --verbose          Enable verbose logging"
    echo "  -t, --threshold VALUE  Set battery threshold (0-100)"
    echo "  -h, --help             Display this help message"
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        -v|--verbose)
            VERBOSE=1
            shift
            ;;
        -t|--threshold)
            if [[ -z "${2:-}" ]]; then
                echo "Error: Missing threshold value." >&2
                usage >&2
                exit 1
            fi
            THRESHOLD="$2"
            shift 2
            ;;
        --threshold=*)
            THRESHOLD="${1#*=}"
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Error: Unknown argument: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
done

# Validate threshold
if ! [[ "$THRESHOLD" =~ ^[0-9]+$ ]] || (( THRESHOLD > 100 )); then
    echo "Error: Threshold must be an integer between 0 and 100." >&2
    exit 1
fi

# Check battery files
if [[ ! -r "$CAPACITY_FILE" || ! -r "$STATUS_FILE" ]]; then
    log "Error: Cannot read battery information."
    exit 1
fi

# Read battery information
BATTERY=$(<"$CAPACITY_FILE")
STATUS=$(<"$STATUS_FILE")

# Validate battery capacity
if ! [[ "$BATTERY" =~ ^[0-9]+$ ]] || (( BATTERY > 100 )); then
    log "Error: Invalid battery capacity: $BATTERY"
    exit 1
fi

log "Battery: ${BATTERY}%"
log "Status: $STATUS"
log "Threshold: ${THRESHOLD}%"

# Skip if charging
if [[ "$STATUS" == "Charging" ]]; then
    log "Battery is charging. Skipping suspend."
    exit 0
fi

# Check battery threshold
if (( BATTERY < THRESHOLD )); then
    echo "[battery-suspend] Battery at ${BATTERY}% (${STATUS}), below threshold ${THRESHOLD}%. Suspending system..."
    /usr/bin/systemctl suspend
else
    log "Battery level is sufficient. No action required."
fi

