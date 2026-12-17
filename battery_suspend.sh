#!/bin/bash

BATTERY_FILE="/sys/class/power_supply/BAT1/capacity"
THRESHOLD=35

# Check that the battery capacity file exists
if [[ ! -r "$BATTERY_FILE" ]]; then
    echo "Cannot read battery capacity: $BATTERY_FILE"
    exit 1
fi

# Read battery percentage
BATTERY=$(cat "$BATTERY_FILE")

# Validate the value
if ! [[ "$BATTERY" =~ ^[0-9]+$ ]]; then
    echo "Invalid battery percentage: $BATTERY"
    exit 1
fi

echo "Current battery level: ${BATTERY}%"

# Suspend if battery is below threshold
if (( BATTERY < THRESHOLD )); then
    echo "Battery below ${THRESHOLD}%. Suspending system..."
    /usr/bin/systemctl suspend
fi
