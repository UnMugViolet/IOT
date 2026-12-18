#!/bin/sh
set -eu

# Update and install curl
apt-get update -qq && apt-get install -qqy curl net-tools

attempt=0
while [ "$attempt" -lt 120 ]; do
  if [ -s /shared/k3s-token ]; then
    K3S_TOKEN="$(cat /shared/k3s-token)"
    break
  fi
  attempt=$((attempt + 1))
  sleep 3
done

if [ -z "${K3S_TOKEN:-}" ]; then
  echo "Timed out waiting for the K3s token at /shared/k3s-token" >&2
  exit 1
fi

export K3S_TOKEN

# Add /sbin to PATH for root user otherwise `ifconfig eth1` will not work
echo 'export PATH=$PATH:/sbin' > /etc/profile.d/sbin.sh

curl -sfL https://get.k3s.io | sh -
