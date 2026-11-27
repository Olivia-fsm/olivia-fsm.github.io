#!/bin/bash
#
# Installs (or removes) a small daily task on this Mac that refreshes the Google Scholar
# numbers shown on the Research page. Google Scholar refuses requests from GitHub's servers,
# so the refresh has to come from an ordinary computer.
#
#   bash scripts/install_mac_updater.sh               install, or update after editing the scripts
#   bash scripts/install_mac_updater.sh --uninstall   remove everything again
#
# What it sets up:
#   ~/Library/Application Support/scholar-update/    copies of update_scholar.py and publish_scholar.sh
#   ~/Library/LaunchAgents/<label>.plist             runs the copy once a day at 10:30, or at the
#                                                    next wake-up if the Mac was asleep then
#   ~/Library/Logs/scholar-update.log                one or two lines per run
#
# The copies live outside the repository so the task keeps working wherever the repository
# folder is, and without needing access to it.

set -eu

LABEL="io.github.olivia-fsm.scholar-update"
HERE="$(cd "$(dirname "$0")" && pwd)"
APP_DIR="$HOME/Library/Application Support/scholar-update"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG="$HOME/Library/Logs/scholar-update.log"
DOMAIN="gui/$(id -u)"

# Stop a previous copy of the task, if there is one.
launchctl bootout "$DOMAIN/$LABEL" 2>/dev/null || true

if [ "${1:-}" = "--uninstall" ]; then
    rm -f "$PLIST"
    rm -rf "$APP_DIR"
    echo "Removed the daily Google Scholar update task (the log stays at $LOG)."
    exit 0
fi

mkdir -p "$APP_DIR" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
cp "$HERE/update_scholar.py" "$HERE/publish_scholar.sh" "$APP_DIR/"

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$LABEL</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>$APP_DIR/publish_scholar.sh</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>10</integer>
        <key>Minute</key>
        <integer>30</integer>
    </dict>
    <key>EnvironmentVariables</key>
    <dict>
        <key>PATH</key>
        <string>/usr/bin:/bin:/usr/sbin:/sbin:/opt/homebrew/bin:/usr/local/bin</string>
    </dict>
    <key>StandardOutPath</key>
    <string>$LOG</string>
    <key>StandardErrorPath</key>
    <string>$LOG</string>
</dict>
</plist>
EOF

launchctl bootstrap "$DOMAIN" "$PLIST"

echo "Installed the daily Google Scholar update task ($LABEL)."
echo "It runs every day at 10:30 and writes to $LOG."
echo "Run it now with:  launchctl kickstart $DOMAIN/$LABEL"
