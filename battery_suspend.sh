#!/bin/bash

BATTERY_DIR="/sys/class/power_supply/BAT1"
CAPACITY_FILE="$BATTERY_DIR/capacity"
STATUS_FILE="$BATTERY_DIR/status"

THRESHOLD=35

# Check that both files are readable
if [[ ! -r "$CAPACITY_FILE" || ! -r "$STATUS_FILE" ]]; then
    echo "Error: Cannot read battery information."
    exit 1
fi

# Read battery information
BATTERY=$(<"$CAPACITY_FILE")
STATUS=$(<"$STATUS_FILE")

# Validate battery capacity
if ! [[ "$BATTERY" =~ ^[0-9]+$ ]]; then
    echo "Error: Invalid battery capacity: $BATTERY"
    exit 1
fi

echo "Battery: ${BATTERY}%"
echo "Status: $STATUS"

# Check charging status
if [[ "$STATUS" == "Charging" ]]; then
    echo "Battery is charging. Skipping suspend."
    exit 0
fi

# Check battery threshold
if (( BATTERY < THRESHOLD )); then
    echo "Battery below ${THRESHOLD}%. Suspending system..."
    /usr/bin/systemctl suspend
else
    echo "Battery level is sufficient. No action required."
fi
