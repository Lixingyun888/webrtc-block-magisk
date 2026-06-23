#!/system/bin/sh
# WebRTC Block Module - Post-FS-Data Script
# This script runs early during boot to set up blocking rules

MODDIR=${0%/*}
MODPATH=$MODDIR

# Create log file
mkdir -p "$MODPATH/logs"
LOG="$MODPATH/logs/webrtc_block.log"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] WebRTC Block Module initialized" > "$LOG"

# Ensure scripts are executable
chmod +x "$MODPATH/system/bin/webrtc_blocker.sh"
chmod +x "$MODPATH/service.sh"
