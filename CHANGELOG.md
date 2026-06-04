# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-06-04

### Added
- Initial release
- iptables-based port forwarding for mining pools
- Setup script for relay VPS (`setup-relay.sh`)
- Miner installation script (`install-miner.sh`)
- Stealth configuration options (`stealth-setup.sh`)
- Support for FISHHASH algorithm (IronFish)
- CPU limiting with cpulimit
- Process renaming for obfuscation
- Systemd service template
- Comprehensive documentation

### Features
- Kernel-level forwarding (no visible mining process)
- Persistent iptables rules across reboots
- Connection verification and troubleshooting
- Low resource footprint
- Compatible with any TCP-based mining protocol

### Security
- No credentials stored in scripts
- Generic process names for stealth operations
- CPU usage throttling to avoid detection
- Optional non-standard port usage
