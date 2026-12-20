# Enable BBR

A minimal shell script to enable TCP BBR on Linux without modifying the kernel, and a separate script for TCP tuning.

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

## TCP tuning

`tcp-tuning.sh` applies TCP tuning settings.

```bash
curl -fsSL https://raw.githubusercontent.com/xjasonlyu/enable-bbr/main/tcp-tuning.sh | sudo bash
```

It writes `/etc/sysctl.d/99-tcp-tuning.conf` and applies it. The settings are kept across reboots.

It currently raises the TCP buffer limits. On links with high bandwidth and high latency, the kernel's defaults can cap throughput.

- `tcp_rmem` / `tcp_wmem` set the minimum, default and maximum buffer sizes that the kernel auto-tunes between.
- `rmem_max` / `wmem_max` cap the buffer sizes that applications can request themselves with `SO_RCVBUF` / `SO_SNDBUF`.

Each connection only grows its buffers as far as it needs, but on hosts with little memory and many connections, large buffers add up.

Check the values:

```bash
sudo sysctl net.core.rmem_max net.core.wmem_max
sudo sysctl net.ipv4.tcp_rmem net.ipv4.tcp_wmem
```

To undo, remove the file. The kernel defaults come back after a reboot:

```bash
sudo rm /etc/sysctl.d/99-tcp-tuning.conf
```
