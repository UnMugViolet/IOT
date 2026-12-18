#!/bin/sh
set -eu

# Update and install required packages
apt-get update -qq
apt-get install -qqy curl net-tools

# Vagrant may provision the server and worker concurrently. Wait for the
# server to publish its generated node token before starting K3s as an agent.
server_url=http://192.168.56.110:8081/node-token
attempt=0
while [ "$attempt" -lt 120 ]; do
  if K3S_TOKEN="$(curl -fsS "$server_url")" && [ -n "$K3S_TOKEN" ]; then
    export K3S_TOKEN
    break
  fi
  attempt=$((attempt + 1))
  sleep 3
done

if [ -z "${K3S_TOKEN:-}" ]; then
  echo "Timed out waiting for the K3s token from $server_url" >&2
  exit 1
fi

# Add /sbin to PATH for root user otherwise `ifconfig eth1` will not work
echo 'export PATH=$PATH:/sbin' > /etc/profile.d/sbin.sh
curl -sfL https://get.k3s.io | sh -
