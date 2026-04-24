#!/usr/bin/env bash
set -euo pipefail


if ! command -v az >/dev/null 2>&1; then
  echo "Error: Azure CLI ('az') is not installed or not in PATH."
  exit 1
fi

RESOURCE_GROUP="office-aks-rg"
CLUSTER_NAME="office-aks"
NO_WAIT="true"

if ! az account show >/dev/null 2>&1; then
  echo "Not logged in to Azure. Running 'az login'..."
  az login >/dev/null
fi

if [[ "$(az group exists --name "$RESOURCE_GROUP")" != "true" ]]; then
  echo "Resource group '$RESOURCE_GROUP' does not exist. Nothing to delete."
  exit 0
fi

if az aks show --resource-group "$RESOURCE_GROUP" --name "$CLUSTER_NAME" >/dev/null 2>&1; then
  echo "Deleting AKS cluster '$CLUSTER_NAME' from resource group '$RESOURCE_GROUP'..."
  if [[ "$NO_WAIT" == "true" ]]; then
    az aks delete \
      --resource-group "$RESOURCE_GROUP" \
      --name "$CLUSTER_NAME" \
      --yes --no-wait || true
  else
    az aks delete \
      --resource-group "$RESOURCE_GROUP" \
      --name "$CLUSTER_NAME" \
      --yes
  fi
else
  echo "AKS cluster '$CLUSTER_NAME' not found in resource group '$RESOURCE_GROUP'."
fi

echo "Deleting resource group '$RESOURCE_GROUP'..."
if [[ "$NO_WAIT" == "true" ]]; then
  az group delete \
    --name "$RESOURCE_GROUP" \
    --yes --no-wait
else
  az group delete \
    --name "$RESOURCE_GROUP" \
    --yes
fi

echo "Done."
