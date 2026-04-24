#!/usr/bin/env bash
set -euo pipefail

if ! command -v az >/dev/null 2>&1; then
  echo "Error: Azure CLI ('az') is not installed or not in PATH."
  exit 1
fi

RESOURCE_GROUP="office-aks-rg"
LOCATION="westus3"
CLUSTER_NAME="office-aks"
NODE_COUNT="1"
NODE_VM_SIZE="Standard_A4_v2"
MIN_COUNT="1"
MAX_COUNT="5"
KUBECONFIG_FILE="./$CLUSTER_NAME-kubeconfig"

if ! az account show >/dev/null 2>&1; then
  echo "Not logged in to Azure. Running 'az login'..."
  az login >/dev/null
fi

if [[ "$(az group exists --name "$RESOURCE_GROUP")" != "true" ]]; then
  echo "Creating resource group '$RESOURCE_GROUP' in '$LOCATION'..."
  az group create \
    --name "$RESOURCE_GROUP" \
    --location "$LOCATION" >/dev/null
else
  echo "Resource group '$RESOURCE_GROUP' already exists."
fi

if az aks show --resource-group "$RESOURCE_GROUP" --name "$CLUSTER_NAME" >/dev/null 2>&1; then
  echo "AKS cluster '$CLUSTER_NAME' already exists in resource group '$RESOURCE_GROUP'."
else
  echo "Creating AKS cluster '$CLUSTER_NAME' in resource group '$RESOURCE_GROUP'..."
  az aks create \
    --resource-group "$RESOURCE_GROUP" \
    --name "$CLUSTER_NAME" \
    --location "$LOCATION" \
    --node-count "$NODE_COUNT" \
    --node-vm-size "$NODE_VM_SIZE" \
    --vm-set-type VirtualMachineScaleSets \
    --load-balancer-sku standard \
    --network-plugin azure \
    --tier free \
    --generate-ssh-keys \
    --enable-cluster-autoscaler \
    --min-count "$MIN_COUNT" \
    --max-count "$MAX_COUNT" \
    --cluster-autoscaler-profile scan-interval=30s,scale-down-unneeded-time=5m,scale-down-delay-after-add=5m \
    --enable-gateway-api
fi

mkdir -p "$(dirname "$KUBECONFIG_FILE")"
echo "Fetching kubeconfig to '$KUBECONFIG_FILE'..."
az aks get-credentials \
  --resource-group "$RESOURCE_GROUP" \
  --name "$CLUSTER_NAME" \
  --file "$KUBECONFIG_FILE" \
  --overwrite-existing

echo "Done."
