#!/system/bin/sh
# WebRTC Block Module - Service Script
# Runs after system boot to apply iptables rules

MODDIR=${0%/*}
MODPATH=$MODDIR
LOG="$MODPATH/logs/webrtc_block.log"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] WebRTC Block service starting..." >> "$LOG"

# Wait for system to be fully booted
sleep 30

# Function to block ports
block_ports() {
    # STUN (Session Traversal Utilities for NAT)
    iptables -A OUTPUT -p udp --dport 3478 -j DROP 2>/dev/null
    iptables -A OUTPUT -p tcp --dport 3478 -j DROP 2>/dev/null
    
    # TURN (Traversal Using Relays around NAT)
    iptables -A OUTPUT -p udp --dport 3479 -j DROP 2>/dev/null
    iptables -A OUTPUT -p tcp --dport 3479 -j DROP 2>/dev/null
    
    # Google STUN servers (alternative)
    iptables -A OUTPUT -p udp --dport 19302 -j DROP 2>/dev/null
    iptables -A OUTPUT -p tcp --dport 19302 -j DROP 2>/dev/null
    
    # WebRTC data channel ports (ephemeral range)
    iptables -A OUTPUT -p udp --dport 10000:20000 -m statistic --mode random --probability 0.1 -j DROP 2>/dev/null
    
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] iptables rules applied successfully" >> "$LOG"
}

# Function to block DNS queries for WebRTC services
block_dns() {
    # Block common STUN/TURN server domains
    if [ -f "/etc/hosts" ]; then
        {
            echo "0.0.0.0 stun.l.google.com"
            echo "0.0.0.0 stun1.l.google.com"
            echo "0.0.0.0 stun2.l.google.com"
            echo "0.0.0.0 stun3.l.google.com"
            echo "0.0.0.0 stun4.l.google.com"
            echo "0.0.0.0 turn.services.mozilla.com"
            echo "0.0.0.0 stun.services.mozilla.com"
        } >> /etc/hosts
    fi
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] DNS blocking configured" >> "$LOG"
}

# Apply blocking rules
block_ports
block_dns

# Verify rules
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Verification:" >> "$LOG"
iptables -L OUTPUT | grep DROP >> "$LOG" 2>&1

echo "[$(date '+%Y-%m-%d %H:%M:%S')] WebRTC Block service completed" >> "$LOG"
