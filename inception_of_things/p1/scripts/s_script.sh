#!/bin/sh
set -eu

# Update and install curl
apt-get update -qq&& apt-get install -qqy curl net-tools

curl -sfL https://get.k3s.io | sh -

# Add /sbin to PATH for root user otherwise `ifconfig eth1` will not work
echo 'export PATH=$PATH:/sbin' > /etc/profile.d/sbin.sh

token_file=/var/lib/rancher/k3s/server/node-token
shared_token=/shared/k3s-token

install -m 600 "$token_file" "${shared_token}.tmp"
mv "${shared_token}.tmp" "$shared_token"
