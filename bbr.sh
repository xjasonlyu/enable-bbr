#!/usr/bin/env bash
# Enable TCP BBR on Linux (kernel >= 4.9). Usage: sudo ./bbr.sh
set -e

SYSCTL_CONF=/etc/sysctl.d/99-bbr.conf

die() { echo "Error: $*" >&2; exit 1; }

# Check root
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

# Apply sysctl (persistent)
cat > "$SYSCTL_CONF" <<EOF
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
EOF
sysctl -p "$SYSCTL_CONF" || die "Failed to apply sysctl settings."
echo "BBR enabled."
