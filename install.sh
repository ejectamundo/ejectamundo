#!/bin/bash
# Builds Ejectamundo, installs it to ~/Applications, and registers a
# LaunchAgent so it starts at login. Safe to re-run to upgrade.
set -euo pipefail

cd "$(dirname "$0")"

APP_NAME="Ejectamundo"
LABEL="com.mikemabey.ejectamundo"
INSTALL_DIR="${HOME}/Applications"
APP_PATH="${INSTALL_DIR}/${APP_NAME}.app"
AGENT_PLIST="${HOME}/Library/LaunchAgents/${LABEL}.plist"
LOG_PATH="${HOME}/Library/Logs/${APP_NAME}.log"
DOMAIN="gui/$(id -u)"

if [[ "$(uname)" != "Darwin" ]]; then
    echo "Ejectamundo only runs on macOS." >&2
    exit 1
fi

if ! command -v swift >/dev/null 2>&1; then
    echo "The Swift toolchain wasn't found. Install the Xcode Command Line Tools with:" >&2
    echo "    xcode-select --install" >&2
    exit 1
fi

if command -v brew >/dev/null 2>&1 && brew list --formula ejectamundo >/dev/null 2>&1; then
    echo "Ejectamundo is already installed with Homebrew. Use 'brew upgrade ejectamundo'" >&2
    echo "instead, or run 'brew uninstall ejectamundo' first to switch to this script." >&2
    exit 1
fi

./build-app.sh

# Stop any running copy before replacing it.
launchctl bootout "${DOMAIN}/${LABEL}" 2>/dev/null || true
pkill -x ejectamundo 2>/dev/null || true

mkdir -p "${INSTALL_DIR}" "$(dirname "${AGENT_PLIST}")" "$(dirname "${LOG_PATH}")"
rm -rf "${APP_PATH}"
cp -R "${APP_NAME}.app" "${APP_PATH}"

cat > "${AGENT_PLIST}" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>${LABEL}</string>
    <key>ProgramArguments</key>
    <array>
        <string>${APP_PATH}/Contents/MacOS/ejectamundo</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <false/>
    <key>StandardOutPath</key>
    <string>${LOG_PATH}</string>
    <key>StandardErrorPath</key>
    <string>${LOG_PATH}</string>
</dict>
</plist>
PLIST

launchctl bootstrap "${DOMAIN}" "${AGENT_PLIST}"

echo
echo "Installed ${APP_PATH}"
echo "Ejectamundo is running and will start automatically at login."
echo "The eject icon appears in the menu bar only while something ejectable is mounted."
