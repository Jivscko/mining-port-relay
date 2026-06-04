#!/bin/bash

# lolMiner Installation Script for FISHHASH
# Run this on your mining server (Server A)
# Edit RELAY_VPS_IP before running!

set -e

echo "======================================"
echo "lolMiner FISHHASH Installation"
echo "======================================"
echo ""

# CONFIGURATION - EDIT THIS!
RELAY_VPS_IP="YOUR_RELAY_VPS_IP"
RELAY_PORT="7017"
WALLET_ADDRESS="3579e6d048e1b09db11b60ae19d5ec8bd5c13f1dbed6d962ffb3456c5bb4b86d"
WORKER_NAME="worker1"

if [ "$RELAY_VPS_IP" = "YOUR_RELAY_VPS_IP" ]; then
    echo "ERROR: Please edit this script and set RELAY_VPS_IP first!"
    echo "Example: RELAY_VPS_IP=\"123.45.67.89\""
    exit 1
fi

echo "[1/4] Installing dependencies..."
apt update -y && apt install -y wget tar
echo "✓ Dependencies installed"
echo ""

echo "[2/4] Downloading lolMiner v1.98a..."
cd ~
rm -rf lolMiner* 1.98a
wget -q --show-progress https://github.com/Lolliedieb/lolMiner-releases/releases/download/1.98a/lolMiner_v1.98a_Lin64.tar.gz
tar -xzf lolMiner_v1.98a_Lin64.tar.gz
cd 1.98a
echo "✓ lolMiner extracted"
echo ""

echo "[3/4] Creating mine.sh script..."
cat > mine.sh << EOF
#!/bin/bash

./lolMiner \\
--algo FISHHASH \\
--pool $RELAY_VPS_IP:$RELAY_PORT \\
--user $WALLET_ADDRESS.$WORKER_NAME \\
--watchdog exit
EOF

chmod +x mine.sh
echo "✓ mine.sh created"
echo ""

echo "[4/4] Testing connection to relay..."
if command -v nc &> /dev/null; then
    if timeout 3 nc -zv $RELAY_VPS_IP $RELAY_PORT 2>&1 | grep -q "succeeded\|open"; then
        echo "✓ Relay connection OK"
    else
        echo "⚠ Warning: Cannot connect to relay at $RELAY_VPS_IP:$RELAY_PORT"
        echo "  Make sure relay VPS is running setup-relay.sh first"
    fi
else
    echo "⚠ nc not found, skipping connection test"
fi
echo ""

echo "======================================"
echo "Installation Complete!"
echo "======================================"
echo ""
echo "Configuration:"
echo "  Relay: $RELAY_VPS_IP:$RELAY_PORT"
echo "  Wallet: $WALLET_ADDRESS"
echo "  Worker: $WORKER_NAME"
echo ""
echo "Start mining with:"
echo "  cd ~/1.98a && ./mine.sh"
echo ""
echo "Run in background:"
echo "  cd ~/1.98a && nohup ./mine.sh > miner.log 2>&1 &"
echo ""
echo "Stop mining:"
echo "  pkill lolMiner"
echo ""
