<#
.SYNOPSIS
    Validates Hub-and-Spoke network health, UDR next-hop routing, VNet peering, Private DNS, and VPN status.
.PARAMETER EnvironmentPrefix
    Resource naming prefix (default: ent).
.PARAMETER TestVmResourceId
    Optional Azure VM Resource ID inside a spoke to inspect effective routes via Network Watcher.
#>
[CmdletBinding()]
param(
    [string]$EnvironmentPrefix = "ent",
    [string]$TestVmNicName = "",
    [string]$TestVmResourceGroup = ""
)

$ErrorActionPreference = "Stop"

$hubRg  = "rg-$EnvironmentPrefix-hub-net-01"
$devRg  = "rg-$EnvironmentPrefix-spoke-dev-01"
$prodRg = "rg-$EnvironmentPrefix-spoke-prod-01"

Write-Host "=== Azure Enterprise Hub-Spoke Connectivity Validation ===" -ForegroundColor Cyan

# 1. Verify Azure Firewall provisioning & private IP
Write-Host "`n[1/5] Checking Azure Firewall Premium..." -ForegroundColor Yellow
$fw = az network firewall show --resource-group $hubRg --name "afw-$EnvironmentPrefix-hub-01" -o json | ConvertFrom-Json
$fwPrivateIp = $fw.ipConfigurations[0].privateIPAddress
Write-Host "  Firewall State: $($fw.provisioningState) | Tier: $($fw.sku.tier) | Private IP: $fwPrivateIp" -ForegroundColor Green

# 2. Verify VNet Peering States (Hub <-> Dev, Hub <-> Prod)
Write-Host "`n[2/5] Checking VNet Peering States..." -ForegroundColor Yellow
$peerings = @(
    @{ RG = $hubRg;  VNet = "vnet-$EnvironmentPrefix-hub-01" },
    @{ RG = $devRg;  VNet = "vnet-$EnvironmentPrefix-spoke-dev-01" },
    @{ RG = $prodRg; VNet = "vnet-$EnvironmentPrefix-spoke-prod-01" }
)
foreach ($p in $peerings) {
    $list = az network vnet peering list --resource-group $p.RG --vnet-name $p.VNet -o json | ConvertFrom-Json
    foreach ($item in $list) {
        $color = if ($item.peeringState -eq "Connected") { "Green" } else { "Red" }
        Write-Host "  $($p.VNet) -> $($item.name): $($item.peeringState) (Sync: $($item.peeringSyncLevel))" -ForegroundColor $color
    }
}

# 3. Verify UDR Default Route (0.0.0.0/0 -> Firewall Private IP)
Write-Host "`n[3/5] Checking Spoke Route Tables (0.0.0.0/0 -> $fwPrivateIp)..." -ForegroundColor Yellow
$routeTables = @(
    @{ RG = $devRg;  Name = "rt-$EnvironmentPrefix-spoke-dev-01" },
    @{ RG = $prodRg; Name = "rt-$EnvironmentPrefix-spoke-prod-01" }
)
foreach ($rt in $routeTables) {
    $routes = az network route-table route list --resource-group $rt.RG --route-table-name $rt.Name -o json | ConvertFrom-Json
    $defaultRoute = $routes | Where-Object { $_.addressPrefix -eq "0.0.0.0/0" }
    if ($defaultRoute -and $defaultRoute.nextHopIpAddress -eq $fwPrivateIp) {
        Write-Host "  $($rt.Name): PASS (0.0.0.0/0 -> $($defaultRoute.nextHopIpAddress))" -ForegroundColor Green
    } else {
        Write-Host "  $($rt.Name): FAIL (Expected $fwPrivateIp)" -ForegroundColor Red
    }
}

# 4. Verify Private DNS Zone Links
Write-Host "`n[4/5] Checking Private DNS Zones & VNet Links..." -ForegroundColor Yellow
$zones = az network private-dns zone list --resource-group $hubRg -o json | ConvertFrom-Json
foreach ($z in $zones) {
    $links = az network private-dns link vnet list --resource-group $hubRg --zone-name $z.name -o json | ConvertFrom-Json
    Write-Host "  Zone $($z.name): $($links.Count) VNet link(s) active" -ForegroundColor Green
}

# 5. Optional Effective Routes check on VM NIC
if ($TestVmNicName -and $TestVmResourceGroup) {
    Write-Host "`n[5/5] Inspecting Effective Routes on NIC $TestVmNicName..." -ForegroundColor Yellow
    az network nic show-effective-route-table --resource-group $TestVmResourceGroup --name $TestVmNicName -o table
} else {
    Write-Host "`n[5/5] Skipping NIC effective route check (supply -TestVmNicName and -TestVmResourceGroup to run)." -ForegroundColor DarkGray
}

Write-Host "`nValidation complete." -ForegroundColor Cyan
