#!/bin/bash
# Stops Ejectamundo and removes the app, its LaunchAgent, and its log.
set -euo pipefail

APP_NAME="Ejectamundo"
LABEL="com.mikemabey.ejectamundo"
APP_PATH="${HOME}/Applications/${APP_NAME}.app"
AGENT_PLIST="${HOME}/Library/LaunchAgents/${LABEL}.plist"
LOG_PATH="${HOME}/Library/Logs/${APP_NAME}.log"

launchctl bootout "gui/$(id -u)/${LABEL}" 2>/dev/null || true
pkill -x ejectamundo 2>/dev/null || true

rm -f "${AGENT_PLIST}" "${LOG_PATH}"
rm -rf "${APP_PATH}"

echo "Ejectamundo has been uninstalled."
