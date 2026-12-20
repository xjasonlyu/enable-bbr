#!/usr/bin/env bash
# Raise TCP buffer limits on Linux for high-bandwidth, high-latency links.

set -e

readonly SYSCTL_CONF=/etc/sysctl.d/99-tcp-tuning.conf

die() { echo "Error: $*" >&2; exit 1; }

# Check platform and privileges
[[ $(uname -s) == Linux ]] || die "This script requires Linux."
[[ $EUID -eq 0 ]] || die "Please run as root (sudo ./tcp-tuning.sh)."

# Write persistent configuration
if [[ -e $SYSCTL_CONF ]]; then action=Updated; else action=Created; fi

cat > "$SYSCTL_CONF" <<EOF
net.core.rmem_max = 33554432
net.core.wmem_max = 33554432
net.ipv4.tcp_rmem = 4096 131072 33554432
net.ipv4.tcp_wmem = 4096 16384 25165824
EOF

echo "$action $SYSCTL_CONF"

# Apply configuration
sysctl -p "$SYSCTL_CONF" || die "Failed to apply sysctl settings."
echo "TCP tuning applied."
