#!/bin/sh

# colors 
YELLOW='\033[0;93m'
CYAN='\033[0;96m'
RESET='\033[0m'

set -eu

echo "${YELLOW}==> Installing base packages...${RESET}"
apt-get update
apt-get install -y ca-certificates

echo "${YELLOW}==> Installing Docker Engine...${RESET}"
apt-get install -y docker.io
systemctl enable --now docker
usermod -aG docker "$SUDO_USER"

echo "${YELLOW}==> Installing kubectl...${RESET}"
KUBECTL_VERSION="$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
curl -Lo kubectl "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl"
curl -Lo kubectl.sha256 "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl.sha256"
echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check -
install -m 0755 kubectl /usr/local/bin/kubectl
rm -f kubectl kubectl.sha256

echo "${YELLOW}==> Installing K3d...${RESET}"
curl -fsSL https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash

echo "${YELLOW}==> Verifying installations...${RESET}"
echo "${CYAN}==> Curl version:${RESET}"
curl --version | grep "curl"
echo "${CYAN}==> Git version:${RESET}"
git --version
echo "${CYAN}==> Docker version:${RESET}"
docker --version
echo "${CYAN}==> Kubectl version:${RESET}"
kubectl version --client
echo "${CYAN}==> K3d version:${RESET}"
k3d version
echo "${YELLOW}==> Docker access:${RESET}"
echo "$SUDO_USER was added to the docker group."
echo "Group changes do not affect existing terminals; log out and back in, or run 'newgrp docker'".
echo "${YELLOW}==> Installation complete.${RESET}"
echo "Run 'source ~/.bashrc' and 'make up' to start the setup."
