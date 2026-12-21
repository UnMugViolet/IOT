#!/bin/sh

#Colors
CYAN='\033[0;96m'
RESET='\033[0m' 

set -eu

if [ -z "${CLUSTER_NAME:-}" ]; then
    echo "Error: CLUSTER_NAME is not set" >&2
    exit 1
fi

if ! command -v k3d >/dev/null 2>&1; then
    echo "Error: k3d is not installed or not available in PATH" >&2
    exit 1
fi

echo "${CYAN}==> Cleaning up the environment...${RESET}"
clusters="$(k3d cluster list "$CLUSTER_NAME" --no-headers)"
if [ -z "$clusters" ]; then
    echo "No k3d cluster named '$CLUSTER_NAME' exists; nothing to clean."
    exit 0
fi

echo "${CYAN}==> Deleting the k3d cluster...${RESET}"
k3d cluster delete "$CLUSTER_NAME"
