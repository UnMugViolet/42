#!/bin/sh

set -eu

apt-get update -qq && apt-get install -qqy curl net-tools

if [ -z "${SERVER_NODE_NAME:-}" ] || [ -z "${SERVER_NODE_IP:-}" ]; then
    echo "Error: SERVER_NODE_NAME or SERVER_NODE_IP is not set" >&2
    exit 1
fi

export INSTALL_K3S_EXEC="server --write-kubeconfig-mode 644 --tls-san ${SERVER_NODE_NAME} --advertise-address=${SERVER_NODE_IP} --node-ip=${SERVER_NODE_IP} --bind-address=${SERVER_NODE_IP}"

# Install k3s
curl -sfL https://get.k3s.io | sh -

# Wait for k3s to be up and running 
until kubectl get nodes 2>/dev/null | grep -q .; do
    sleep 2
done

kubectl wait --for=condition=Ready node --all --timeout=120s

# Deploying 3 apps
kubectl apply -f /vagrant/confs
