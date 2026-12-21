#!/bin/sh

set -eu

RED='\033[0;91m'
BOLD='\033[1m'
RESET='\033[0m'

if [ -z "${CLUSTER_NAME:-}" ] || [ -z "${ARGOCD_PORT:-}" ]; then
    echo "$RED$BOLD Error: CLUSTER_NAME or ARGOCD_PORT is not set$RESET" >&2
    exit 1
fi

kubectl config use-context "k3d-$CLUSTER_NAME" >/dev/null

echo "==> Cluster"
k3d cluster list
kubectl get nodes -o wide

echo "==> Argo CD"
kubectl get namespace argocd dev
kubectl get application -n argocd
kubectl get pods -n argocd

echo "==> Deployed application"
kubectl get all -n dev

echo "==> Argo CD HTTP check"
curl -kfsSI "https://localhost:$ARGOCD_PORT" >/dev/null
echo "Argo CD is reachable at https://localhost:$ARGOCD_PORT"
