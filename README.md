# Enable BBR

A minimal shell script to enable TCP BBR on Linux without modifying the kernel.

## Requirements

- Linux kernel 4.9 or newer, with BBR support (built in or as the `tcp_bbr` module)
- Root access

## Usage

```bash
curl -fsSL https://raw.githubusercontent.com/xjasonlyu/setup-bbr/main/bbr.sh | sudo bash
```

Or download it and run it locally:

```bash
curl -fsSLO https://raw.githubusercontent.com/xjasonlyu/setup-bbr/main/bbr.sh
sudo bash bbr.sh
```

## What it does

1. Checks that it is running as root.
2. Checks that the kernel is 4.9 or newer.
3. Loads the `tcp_bbr` module and checks that BBR is available.
4. Writes `/etc/sysctl.d/99-bbr.conf` and applies it:

   ```text
   net.core.default_qdisc = fq
   net.ipv4.tcp_congestion_control = bbr
   ```

The settings are kept across reboots.

## Verify

```bash
sudo sysctl net.ipv4.tcp_available_congestion_control
sudo sysctl net.ipv4.tcp_congestion_control
```

The first should list `bbr`, and the second should print `net.ipv4.tcp_congestion_control = bbr`.

## Uninstall

```bash
sudo rm /etc/sysctl.d/99-bbr.conf
sudo sysctl -w net.ipv4.tcp_congestion_control=cubic
```
