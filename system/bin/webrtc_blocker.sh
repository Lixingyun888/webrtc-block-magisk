#!/system/bin/sh
# WebRTC Blocker Utility Script
# Can be called to check or manage WebRTC blocking status

ACTION=${1:-status}

case "$ACTION" in
    status)
        echo "=== WebRTC Blocking Status ==="
        echo "iptables OUTPUT rules (DROP):"
        iptables -L OUTPUT -n | grep DROP
        echo ""
        echo "Via Browser info:"
        pm list packages | grep -i via
        ;;
    
    test)
        echo "=== Testing WebRTC Blocking ==="
        echo "Checking if WebRTC ports are blocked..."
        timeout 2 nc -zu 8.8.8.8 3478 2>/dev/null && echo "Port 3478 OPEN (FAIL)" || echo "Port 3478 BLOCKED (OK)"
        timeout 2 nc -zu 8.8.8.8 19302 2>/dev/null && echo "Port 19302 OPEN (FAIL)" || echo "Port 19302 BLOCKED (OK)"
        ;;
    
    disable)
        echo "Disabling WebRTC blocking rules..."
        iptables -D OUTPUT -p udp --dport 3478 -j DROP 2>/dev/null
        iptables -D OUTPUT -p tcp --dport 3478 -j DROP 2>/dev/null
        iptables -D OUTPUT -p udp --dport 3479 -j DROP 2>/dev/null
        iptables -D OUTPUT -p tcp --dport 3479 -j DROP 2>/dev/null
        iptables -D OUTPUT -p udp --dport 19302 -j DROP 2>/dev/null
        iptables -D OUTPUT -p tcp --dport 19302 -j DROP 2>/dev/null
        echo "WebRTC blocking disabled"
        ;;
    
    *)
        echo "Usage: webrtc_blocker.sh [status|test|disable]"
        ;;
esac
