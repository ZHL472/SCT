#!/bin/bash
# 模拟GCS网络中断 - iptables drop MQTT packets
set -euo pipefail

EMQX_IP=${1:-"10.0.1.100"}
DURATION=${2:-60}

echo "[$(date)] Injecting GCS network fault for ${DURATION}s"
sudo iptables -A OUTPUT -d $EMQX_IP -p tcp --dport 1883 -j DROP
sleep $DURATION
sudo iptables -D OUTPUT -d $EMQX_IP -p tcp --dport 1883 -j DROP
echo "[$(date)] Fault cleared"
