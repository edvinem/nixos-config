#!/bin/sh

# Get local IPs
local_ips=$(ip -o -f inet addr show scope global | awk '{print $2 " " $4}' | paste -sd ' | ' -)

# Get Mullvad status
mullvad_status=$(mullvad status)

if echo "$mullvad_status" | grep -q "Connected"; then
    vpn_status="🔒 VPN: Connected"
    public_ip=$(echo "$mullvad_status" | grep "IPv4:" | awk '{print $NF}')
else
    vpn_status="🔓 VPN: Disconnected"
    public_ip=$(curl -s https://api.ipify.org)
fi

# Output formatted for Waybar
echo "$vpn_status | Public IP: $public_ip | $local_ips"
