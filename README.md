# Enable BBR

A minimal shell script to enable TCP BBR on Linux without modifying the kernel.

## Why BBR

Traditional congestion control algorithms such as Reno and CUBIC treat packet loss as the main sign of congestion and cut their sending rate sharply when it happens. On long-distance or lossy links, this leaves much of the bandwidth unused.

BBR (Bottleneck Bandwidth and Round-trip propagation time) works differently:

- Measures the bottleneck bandwidth and minimum RTT to model what the link can carry
- Probes for available bandwidth to keep the pipe full
- Doesn't rely on packet loss as its main congestion signal
- Keeps queues short, so latency stays low while throughput stays near the link's limit

The result is usually higher throughput on high-latency or cross-network links.

## Requirements

- Linux kernel >= 4.9
- Root or sudo access
- Bash and curl

## Usage

```bash
curl -fsSL https://raw.githubusercontent.com/xjasonlyu/enable-bbr/main/bbr.sh | sudo bash
```

Or download it and run it locally:

```bash
curl -fsSLO https://raw.githubusercontent.com/xjasonlyu/enable-bbr/main/bbr.sh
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

## Disable

```bash
sudo rm /etc/sysctl.d/99-bbr.conf
sudo sysctl -w net.ipv4.tcp_congestion_control=cubic
```
