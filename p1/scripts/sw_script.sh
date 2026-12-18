#!/bin/sh
set -eu

# Update and install curl
apt-get update -qq && apt-get install -qqy curl net-tools

export K3S_TOKEN

# Add /sbin to PATH for root user otherwise `ifconfig eth1` will not work
echo 'export PATH=$PATH:/sbin' > /etc/profile.d/sbin.sh

curl -sfL https://get.k3s.io | sh -
