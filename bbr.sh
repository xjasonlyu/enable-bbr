#!/usr/bin/env bash
# Enable TCP BBR on Linux (kernel >= 4.9).

set -e

readonly SYSCTL_CONF=/etc/sysctl.d/99-bbr.conf

die() { echo "Error: $*" >&2; exit 1; }

# Check platform and privileges
[[ $(uname -s) == Linux ]] || die "This script requires Linux."
[[ $EUID -eq 0 ]] || die "Please run as root (sudo ./bbr.sh)."

# Check kernel >= 4.9
kernel=$(uname -r)
IFS=. read -r major minor _ <<< "$kernel"
(( major > 4 || (major == 4 && minor >= 9) )) ||
  die "Kernel $kernel is too old; BBR needs 4.9 or newer."

# Load BBR module
modprobe tcp_bbr 2>/dev/null || true
grep -qw bbr /proc/sys/net/ipv4/tcp_available_congestion_control ||
  die "BBR is not available in this kernel."

# Write persistent configuration
if [[ -e $SYSCTL_CONF ]]; then action=Updated; else action=Created; fi

cat > "$SYSCTL_CONF" <<EOF
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
EOF

echo "$action $SYSCTL_CONF"

# Apply configuration
sysctl -p "$SYSCTL_CONF" || die "Failed to apply sysctl settings."
echo "BBR enabled."
