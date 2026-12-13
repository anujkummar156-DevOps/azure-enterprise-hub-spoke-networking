#!/usr/bin/env bash
set -euo pipefail

PREFIX="${1:-ent}"
HUB_RG="rg-${PREFIX}-hub-net-01"
DEV_RG="rg-${PREFIX}-spoke-dev-01"
PROD_RG="rg-${PREFIX}-spoke-prod-01"

echo "=== Azure Enterprise Hub-Spoke Connectivity Validation ==="

echo "[1/4] Checking Azure Firewall Premium..."
FW_IP=$(az network firewall show \
  --resource-group "${HUB_RG}" \
  --name "afw-${PREFIX}-hub-01" \
  --query "ipConfigurations[0].privateIPAddress" -o tsv)
echo "  Azure Firewall Private IP: ${FW_IP}"

echo "[2/4] Checking Hub & Spoke VNet Peerings..."
for PAIR in "${HUB_RG}:vnet-${PREFIX}-hub-01" "${DEV_RG}:vnet-${PREFIX}-spoke-dev-01" "${PROD_RG}:vnet-${PREFIX}-spoke-prod-01"; do
  RG="${PAIR%%:*}"
  VNET="${PAIR##*:}"
  echo "  Peering status for ${VNET}:"
  az network vnet peering list --resource-group "${RG}" --vnet-name "${VNET}" \
    --query "[].{Name:name, State:peeringState, Sync:peeringSyncLevel}" -o table
done

echo "[3/4] Checking Default UDR Next Hop (0.0.0.0/0 -> ${FW_IP})..."
for PAIR in "${DEV_RG}:rt-${PREFIX}-spoke-dev-01" "${PROD_RG}:rt-${PREFIX}-spoke-prod-01"; do
  RG="${PAIR%%:*}"
  RT="${PAIR##*:}"
  NEXT_HOP=$(az network route-table route show \
    --resource-group "${RG}" \
    --route-table-name "${RT}" \
    --name "udr-default-to-azfw" \
    --query "nextHopIpAddress" -o tsv)
  if [[ "${NEXT_HOP}" == "${FW_IP}" ]]; then
    echo "  PASS: ${RT} default route points to ${NEXT_HOP}"
  else
    echo "  FAIL: ${RT} default route points to ${NEXT_HOP} (expected ${FW_IP})" >&2
    exit 1
  fi
done

echo "[4/4] Checking Private DNS Zones & Private Endpoints..."
az network private-dns zone list --resource-group "${HUB_RG}" \
  --query "[].{Zone:name, Records:numberOfRecordSets, Links:numberOfVirtualNetworkLinks}" -o table
az network private-endpoint list --resource-group "${PROD_RG}" \
  --query "[].{Name:name, State:provisioningState}" -o table

echo "Validation completed successfully."
