#!/bin/bash

# set-static-ip.sh
# Sets a static IP using Netplan on a fresh Ubuntu Server.
# Usage: sudo ./set-static-ip.sh <IP_ADDRESS> [GATEWAY] [DNS1] [DNS2]
# Example: sudo ./set-static-ip.sh 192.168.122.30 192.168.122.1 8.8.8.8 8.8.4.4

if [ "$EUID" -ne 0 ]; then
  echo "Please run as root (use sudo ./set-static-ip.sh ...)"
  exit 1
fi

IP_ADDRESS=$1
GATEWAY=${2:-192.168.122.1}
DNS1=${3:-8.8.8.8}
DNS2=${4:-1.1.1.1}

if [ -z "$IP_ADDRESS" ]; then
    echo "Usage: $0 <IP_ADDRESS/CIDR> [GATEWAY] [DNS1] [DNS2]"
    echo "Example: $0 192.168.122.30/24 192.168.122.1"
    exit 1
fi

# Ensure CIDR notation
if [[ ! "$IP_ADDRESS" == *"/"* ]]; then
    IP_ADDRESS="${IP_ADDRESS}/24"
fi

# Get the primary network interface (ignoring lo and docker/docker bridges)
INTERFACE=$(ip route | grep default | awk '{print $5}' | head -n 1)

if [ -z "$INTERFACE" ]; then
    echo "Could not detect default network interface. Are you connected to a network?"
    exit 1
fi

echo "Configuring static IP ($IP_ADDRESS) on interface $INTERFACE..."

NETPLAN_FILE="/etc/netplan/01-netcfg.yaml"

# Backup existing netplan configs
mkdir -p /etc/netplan/backup
mv /etc/netplan/*.yaml /etc/netplan/backup/ 2>/dev/null

cat <<EOF > $NETPLAN_FILE
network:
  version: 2
  ethernets:
    $INTERFACE:
      dhcp4: false
      addresses:
        - $IP_ADDRESS
      routes:
        - to: default
          via: $GATEWAY
      nameservers:
        addresses:
          - $DNS1
          - $DNS2
EOF

echo "Applying netplan..."
chmod 600 $NETPLAN_FILE
netplan apply

echo "Static IP applied successfully."
echo "Note: If you changed your SSH IP from what you are currently using, your session might disconnect. Re-connect using the new IP."
