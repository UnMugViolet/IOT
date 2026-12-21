#!/bin/sh
set -eu

# Update and install dependencies
apt-get update
apt-get install -y curl net-tools

# Wait for the server to publish its token
for _ in $(seq 150); do
  [ -s /shared/k3s-token ] && break
  sleep 2
done
[ -s /shared/k3s-token ] || { echo "Unable to retrieve K3s token" >&2; exit 1; }

K3S_TOKEN="$(cat /shared/k3s-token)"
rm -f /shared/k3s-token

# Add /sbin to PATH for root user otherwise `ifconfig eth1` will not work
echo 'export PATH=$PATH:/sbin' > /etc/profile.d/sbin.sh

curl -sfL https://get.k3s.io | \
    K3S_URL="https://${SERVER_NODE_IP}:6443" \
    K3S_TOKEN="${K3S_TOKEN}" \
    INSTALL_K3S_EXEC="--node-ip ${WORKER_NODE_IP} --flannel-iface eth1" \
    sh -
