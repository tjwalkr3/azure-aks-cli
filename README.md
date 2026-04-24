# Azure AKS CLI Scripts

This repository includes two scripts:

- `create_aks_cluster.sh`: Creates an AKS cluster, creating the resource group first if needed.
- `destroy_aks_cluster.sh`: Deletes the AKS cluster and then deletes the resource group.

## Prerequisites

- Azure CLI installed (`az`)
- Logged in to Azure (`az login`) or let scripts trigger login

## Usage

Create cluster in a resource group (created if it does not exist):

```bash
./create_aks_cluster.sh my-aks-rg
```

Destroy cluster and delete its resource group:

```bash
./destroy_aks_cluster.sh my-aks-rg
```
