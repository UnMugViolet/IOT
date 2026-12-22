#!/bin/sh

set -e

RED='\033[0;91m'
BOLD='\033[1m'
RESET='\033[0m'

if [ -z "${CLUSTER_NAME:-}" ] || [ -z "${ARGOCD_PORT:-}" ]; then
    echo "$RED$BOLD Error: CLUSTER_NAME or ARGOCD_PORT is not set.$RESET" >&2
    echo "Run 'make install' to set them." >&2
    exit 1
fi

CONFIG="$(cd "$(dirname "$0")/../confs" && pwd)"

k3d cluster get "$CLUSTER_NAME" >/dev/null 2>&1 &&
    k3d cluster start "$CLUSTER_NAME" ||
    k3d cluster create "$CLUSTER_NAME" --agents 2

kubectl config use-context "k3d-$CLUSTER_NAME" >/dev/null
kubectl wait --for=condition=Ready node --all --timeout=120s

# Create the argocd and dev namespaces
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace dev --dry-run=client -o yaml | kubectl apply -f -

# Install Argo CD in the argocd namespace
kubectl apply --server-side --force-conflicts -n argocd \
    -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

kubectl wait --for=condition=available deployment/argocd-server -n argocd --timeout=300s
kubectl rollout status statefulset/argocd-application-controller -n argocd --timeout=300s

# Apply the application configuration and display the Argo CD credentials
kubectl apply -f "$CONFIG/application.yaml"
echo "Argo CD: https://localhost:$ARGOCD_PORT"
echo "Username: admin"
printf "Password: "
kubectl -n argocd get secret argocd-initial-admin-secret \
    -o jsonpath='{.data.password}' | base64 --decode
echo

# Argo CD syncs the application asynchronously after its Application is created.
kubectl wait --for=create service/playground -n dev --timeout=300s
kubectl rollout status deployment/playground -n dev --timeout=300s

# Keep both services reachable on the host at the same time.
# Case rollout playground service will be quit forwarding, we keep retrying to maintain accessibility
kubectl port-forward --address 0.0.0.0 svc/argocd-server -n argocd "$ARGOCD_PORT:443" &

while true; do
    if ! kubectl --context "k3d-$CLUSTER_NAME" port-forward \
        --address 0.0.0.0 -n dev svc/playground 8888:8888; then
        echo "Playground forward stopped; retrying..." >&2
    fi
    sleep 2
done
