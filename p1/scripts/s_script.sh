#!/bin/sh
set -eu

# Update and install required packages
apt-get update -qq
apt-get install -qqy curl net-tools python3

curl -sfL https://get.k3s.io | sh -

# Add /sbin to PATH for root user otherwise `ifconfig eth1` will not work
echo 'export PATH=$PATH:/sbin' > /etc/profile.d/sbin.sh

token_file=/var/lib/rancher/k3s/server/node-token
token_dir=/srv/k3s-token

mkdir -p "$token_dir"
install -m 600 "$token_file" "$token_dir/node-token"

# Let workers retrieve the token even while Vagrant provisions both machines.
nohup python3 -m http.server 8081 \
  --bind 192.168.56.110 \
  --directory "$token_dir" >/var/log/k3s-token-server.log 2>&1 &
