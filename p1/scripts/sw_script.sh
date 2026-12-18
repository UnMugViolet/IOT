#!/bin/sh
set -eu

# Update and install dependencies
apt-get update -qq
apt-get install -qqy curl net-tools

# Wait for the server to publish its token
TOKEN_FILE="/shared/k3s-token"

# Retrieve the token
export K3S_TOKEN="$(cat "$TOKEN_FILE")"

echo "K3s token successfully retrieved."

# Add /sbin to PATH
echo 'export PATH=$PATH:/sbin' > /etc/profile.d/sbin.sh

# Install K3s agent
curl -sfL https://get.k3s.io | sh -
