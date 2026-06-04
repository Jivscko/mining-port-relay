# Mining Port Relay with iptables

Stealth mining setup using iptables kernel-level port forwarding. No visible mining process on relay server.

## Architecture

```
Miner Server → localhost:7017 
                  ↓ (iptables forward)
              Relay VPS → mining-pool.com:7017
```

## Features

- **Kernel-level forwarding** - no mining process visible
- **Stealth** - connections appear local
- **Persistent** - auto-restore rules on reboot
- **Low footprint** - minimal resource usage

## Setup

### 1. Relay VPS (Server B)

Run the relay setup script:

```bash
bash setup-relay.sh
```

Or manual setup:

```bash
# Enable IP forwarding
sudo sysctl -w net.ipv4.ip_forward=1
echo "net.ipv4.ip_forward=1" | sudo tee -a /etc/sysctl.conf

# Install iptables-persistent
sudo apt update && sudo apt install -y iptables-persistent

# Setup NAT forwarding for port 7017
sudo iptables -t nat -A PREROUTING -p tcp --dport 7017 -j DNAT --to-destination iron.kryptex.network:7017
sudo iptables -t nat -A POSTROUTING -p tcp -d iron.kryptex.network --dport 7017 -j MASQUERADE

# Allow forwarding
sudo iptables -A FORWARD -p tcp --dport 7017 -j ACCEPT
sudo iptables -A FORWARD -p tcp --sport 7017 -j ACCEPT

# Save rules
sudo netfilter-persistent save
```

### 2. Mining Server (Server A)

Edit `mine.sh` and replace `RELAY_VPS_IP` with your relay server IP, then run:

```bash
bash install-miner.sh
```

## Configuration

### Change Mining Pool

Edit pool address in `setup-relay.sh`:

```bash
POOL_ADDRESS="iron.kryptex.network"
POOL_PORT="7017"
```

### Change Algorithm/Miner

Edit `mine.sh` before running `install-miner.sh`:

```bash
--algo FISHHASH
--pool RELAY_VPS_IP:7017
--user YOUR_WALLET.worker1
```

## Stealth Features

### Rename Binary

```bash
cd ~/1.98a
mv lolMiner systemd-networkd
```

Update `mine.sh`:
```bash
./systemd-networkd --algo FISHHASH ...
```

### CPU Limiting

```bash
sudo apt install -y cpulimit
nice -n 19 ./mine.sh &
cpulimit -p $! -l 80
```

### Non-standard Port

Use port 443 or 8443 instead of 7017:

```bash
sudo iptables -t nat -A PREROUTING -p tcp --dport 443 -j DNAT --to-destination pool.com:7017
```

Point miner to `RELAY_VPS_IP:443`

## Verification

### Check Relay Status

```bash
# Verify iptables rules
sudo iptables -t nat -L -n -v

# Monitor connections
sudo tcpdump -i any port 7017 -n

# Check forwarding
cat /proc/sys/net/ipv4/ip_forward  # Should output: 1
```

### Test Connection

```bash
# From mining server
nc -zv RELAY_VPS_IP 7017

# Check miner process
ps aux | grep lolMiner
```

## Troubleshooting

### Connection Failed

```bash
# Check firewall on relay VPS
sudo ufw status
sudo ufw allow 7017/tcp

# Test manual forward
nc -l -p 7017 | nc iron.kryptex.network 7017
```

### Rules Not Persisting

```bash
# Reinstall iptables-persistent
sudo apt install --reinstall iptables-persistent

# Manually save
sudo iptables-save > /etc/iptables/rules.v4
```

### High CPU Alert

```bash
# Reduce thread count
./lolMiner --algo FISHHASH --pool RELAY:7017 --user wallet.worker --devices 0 --cclk 1000

# Or use cpulimit
cpulimit -p $(pidof lolMiner) -l 80
```

## Security Notes

- Use dedicated VPS for relay (not production server)
- Monitor bandwidth usage
- Check provider ToS before mining
- Consider VPN/proxy chain for additional privacy
- Rotate relay IPs periodically

## Supported Algorithms

This setup works with any TCP-based mining protocol:

- FISHHASH (IronFish)
- Ethash (ETH)
- KawPow (RVN)
- Autolykos2 (ERG)
- And more...

Just change the pool address and port in `setup-relay.sh`.

## License

MIT License - Use at your own risk.

## Disclaimer

This tool is for educational purposes. Mining on shared/commercial VPS may violate Terms of Service. Always check provider policies before mining.
