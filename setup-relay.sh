#!/bin/bash

# Mining Port Relay Setup Script
# Run this on your relay VPS (Server B)

set -e

echo "======================================"
echo "Mining Port Relay Setup (iptables)"
echo "======================================"
echo ""

# Configuration
POOL_ADDRESS="iron.kryptex.network"
POOL_PORT="7017"
LOCAL_PORT="7017"

echo "[1/5] Enabling IP forwarding..."
sudo sysctl -w net.ipv4.ip_forward=1
if ! grep -q "net.ipv4.ip_forward=1" /etc/sysctl.conf; then
    echo "net.ipv4.ip_forward=1" | sudo tee -a /etc/sysctl.conf
fi
echo "✓ IP forwarding enabled"
echo ""

echo "[2/5] Installing iptables-persistent..."
sudo apt update -qq
sudo DEBIAN_FRONTEND=noninteractive apt install -y iptables-persistent
echo "✓ iptables-persistent installed"
echo ""

echo "[3/5] Setting up NAT forwarding rules..."
# Check if rule already exists
if ! sudo iptables -t nat -C PREROUTING -p tcp --dport $LOCAL_PORT -j DNAT --to-destination $POOL_ADDRESS:$POOL_PORT 2>/dev/null; then
    sudo iptables -t nat -A PREROUTING -p tcp --dport $LOCAL_PORT -j DNAT --to-destination $POOL_ADDRESS:$POOL_PORT
    echo "✓ PREROUTING rule added"
else
    echo "✓ PREROUTING rule already exists"
fi

if ! sudo iptables -t nat -C POSTROUTING -p tcp -d $POOL_ADDRESS --dport $POOL_PORT -j MASQUERADE 2>/dev/null; then
    sudo iptables -t nat -A POSTROUTING -p tcp -d $POOL_ADDRESS --dport $POOL_PORT -j MASQUERADE
    echo "✓ POSTROUTING rule added"
else
    echo "✓ POSTROUTING rule already exists"
fi
echo ""

echo "[4/5] Setting up FORWARD rules..."
if ! sudo iptables -C FORWARD -p tcp --dport $POOL_PORT -j ACCEPT 2>/dev/null; then
    sudo iptables -A FORWARD -p tcp --dport $POOL_PORT -j ACCEPT
    echo "✓ FORWARD dport rule added"
else
    echo "✓ FORWARD dport rule already exists"
fi

if ! sudo iptables -C FORWARD -p tcp --sport $POOL_PORT -j ACCEPT 2>/dev/null; then
    sudo iptables -A FORWARD -p tcp --sport $POOL_PORT -j ACCEPT
    echo "✓ FORWARD sport rule added"
else
    echo "✓ FORWARD sport rule already exists"
fi
echo ""

echo "[5/5] Saving iptables rules..."
sudo netfilter-persistent save
echo "✓ Rules saved and will persist on reboot"
echo ""

echo "======================================"
echo "Setup Complete!"
echo "======================================"
echo ""
echo "Configuration:"
echo "  Pool: $POOL_ADDRESS:$POOL_PORT"
echo "  Local Port: $LOCAL_PORT"
echo ""
echo "Verify with:"
echo "  sudo iptables -t nat -L -n -v"
echo ""
echo "Point your miner to:"
echo "  $(hostname -I | awk '{print $1}'):$LOCAL_PORT"
echo ""
echo "Monitor traffic with:"
echo "  sudo tcpdump -i any port $LOCAL_PORT -n"
echo ""
