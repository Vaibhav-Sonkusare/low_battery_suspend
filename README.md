# Setup
- Ensure that in the file `battery_suspend.sh`, the variables: BATTERY_DIR, CAPACITY_FILE, and STATUS_FILE, point to correct location for your battery/system.

# How to set it up:
- Copy `battery_suspend.sh` to `/usr/local/bin/` with permissions `-rwxr-xr-x`.
- Copy `battery-suspend.service` and `battery-suspend.timer` to `/etc/systemd/system/`
- Run `sudo systemctl daemon-reload`
- Run `sudo systemctl enable --now battery-suspend.timer`

# Logs:
- One of many ways to view logs is `sudo journalctl --unit="battery-suspend"`
