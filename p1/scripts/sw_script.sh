#!/bin/sh
set -eu

apt-get update -qq && apt-get install -qqy curl net-tools

IFACE=$(ip -o -4 addr show | awk -v ip="$NODE_IP" '$4 ~ "^"ip"/" {print $2}')
export INSTALL_K3S_EXEC="agent --node-ip=$NODE_IP --flannel-iface=$IFACE"
export K3S_URL

[ -s /shared/k3s-token ] || { echo "token missing in /shared/k3s-token" >&2; exit 1; }
K3S_TOKEN=$(cat /shared/k3s-token)
export K3S_TOKEN

echo 'export PATH=$PATH:/sbin' > /etc/profile.d/sbin.sh

curl -sfL https://get.k3s.io | sh -
