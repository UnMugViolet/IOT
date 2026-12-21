
#!/bin/sh
set -eu

# Update and install curl and net-tools
apt-get update
apt-get install -y curl net-tools

curl -sfL https://get.k3s.io | \
  K3S_KUBECONFIG_MODE="644" \
  INSTALL_K3S_EXEC="--node-ip=${SERVER_NODE_IP} --flannel-iface=eth1" \
  sh -

# Add /sbin to PATH for root user otherwise `ifconfig eth1` will not work
echo 'export PATH=$PATH:/sbin' > /etc/profile.d/sbin.sh

cp /var/lib/rancher/k3s/server/node-token /shared/k3s-token
chmod 600 /shared/k3s-token
