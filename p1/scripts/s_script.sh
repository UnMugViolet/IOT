#!/bin/sh
set -eu

apt-get update -qq && apt-get install -qqy curl net-tools

# Detect the interface that carries the private IP
IFACE=$(ip -o -4 addr show | awk -v ip="$NODE_IP" '$4 ~ "^"ip"/" {print $2}')
export INSTALL_K3S_EXEC="server --node-ip=$NODE_IP --flannel-iface=$IFACE"
export K3S_KUBECONFIG_MODE

echo 'export PATH=$PATH:/sbin' > /etc/profile.d/sbin.sh

curl -sfL https://get.k3s.io | sh -
