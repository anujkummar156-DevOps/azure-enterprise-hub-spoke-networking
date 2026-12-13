<div align="center">

![Azure](https://img.shields.io/badge/Microsoft_Azure-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-1.7+-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![AzureRM](https://img.shields.io/badge/AzureRM_Provider-~%3E_4.0-00BCF2?style=for-the-badge&logo=terraform&logoColor=white)
![Azure Firewall](https://img.shields.io/badge/Azure_Firewall-Premium_IDPS-E11D48?style=for-the-badge&logo=microsoftazure&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-10B981?style=for-the-badge)

# Enterprise Azure Hub-and-Spoke Networking Architecture

**Production-grade Terraform (`azurerm ~> 4.0`) landing zone networking blueprint featuring centralized Azure Firewall Premium egress/east-west inspection, UDR traffic forcing, NSG micro-segmentation, Private Link/DNS isolation, and hybrid S2S/P2S VPN connectivity.**

</div>

---

## Architecture Overview

This repository implements an enterprise Microsoft Cloud Adoption Framework (CAF) Hub-and-Spoke network topology designed for zero-trust segmentation and centralized security telemetry:

- **Hub Virtual Network (`10.0.0.0/16`)**: Hosts shared security and connectivity planes (`AzureFirewallSubnet`, `GatewaySubnet`, `AzureBastionSubnet`, and `SharedServicesSubnet`).
- **Centralized Inspection**: **Azure Firewall Premium** (`AZFW_VNet` with IDPS in `Deny` mode, Threat Intelligence, and DNS Proxy) inspects all north-south internet egress and east-west spoke-to-spoke / hybrid traffic.
- **Forced Tunneling via UDRs**: Every spoke subnet enforces `0.0.0.0/0` and cross-spoke prefixes via `VirtualAppliance` next hop to the Hub Firewall private IP, with BGP route propagation disabled to prevent accidental bypass.
- **NSG Micro-Segmentation**: Tiered Network Security Groups isolate Web, App, Data, and Private Endpoint subnets in Production and Development spokes with explicit lateral deny rules.
- **Private Link & Private DNS**: Key Vault, Azure Storage, and Azure SQL are locked down (`public_network_access_enabled = false`) behind Private Endpoints integrated with Hub-hosted Private DNS Zones linked across all VNets.
- **Hybrid Connectivity**: Zone-redundant `VpnGw2AZ` supports BGP-enabled Site-to-Site IPsec tunnels (`GCMAES256`/`PFS2048`) and Microsoft Entra ID Point-to-Site OpenVPN access.

```mermaid
flowchart LR
    OnPrem["On-Premises DC (172.16.0.0/12)"] -->|"S2S IPsec + BGP"| VPNGW["Hub VPN Gateway (VpnGw2AZ)"]
    P2S["Remote Engineers (P2S OpenVPN / Entra ID)"] --> VPNGW

    subgraph Hub["Hub VNet (10.0.0.0/16)"]
        VPNGW --> AZFW["Azure Firewall Premium (IDPS Deny)"]
        Bastion["Azure Bastion Standard"]
        PDNS["Private DNS Zones (privatelink.*)"]
    end

    Internet["Curated Internet Egress"] <-->|"SNAT / TLS / FQDN Filtering"| AZFW

    subgraph SpokeProd["Prod Spoke VNet (10.20.0.0/16)"]
        ProdWeb["Web Subnet (10.20.1.0/24)"] --> ProdApp["App Subnet (10.20.2.0/24)"]
        ProdApp --> ProdData["Data Subnet (10.20.3.0/24)"]
        ProdApp --> ProdPE["Private Endpoints (Storage / KV / SQL)"]
    end

    subgraph SpokeDev["Dev Spoke VNet (10.10.0.0/16)"]
        DevApp["Dev App Subnet (10.10.1.0/24)"]
        DevPE["Dev PE Subnet (10.10.2.0/24)"]
    end

    AZFW <-->|"VNet Peering + UDR 0.0.0.0/0"| SpokeProd
    AZFW <-->|"VNet Peering + UDR 0.0.0.0/0"| SpokeDev
    ProdPE -.->|"Private DNS Resolution"| PDNS
    DevPE -.->|"Private DNS Resolution"| PDNS
```

---

## Repository Structure

```text
azure-enterprise-hub-spoke-networking/
├── .gitignore
├── README.md
├── main.tf
├── outputs.tf
├── providers.tf
├── terraform.tfvars.example
├── variables.tf
├── azure-firewall/
│   ├── main.tf
│   ├── outputs.tf
│   └── variables.tf
├── hub-vnet/
│   ├── main.tf
│   ├── outputs.tf
│   └── variables.tf
├── network-security-groups/
│   ├── main.tf
│   ├── outputs.tf
│   └── variables.tf
├── private-dns/
│   ├── main.tf
│   ├── outputs.tf
│   └── variables.tf
├── private-endpoints/
│   ├── main.tf
│   ├── outputs.tf
│   └── variables.tf
├── route-tables/
│   ├── main.tf
│   ├── outputs.tf
│   └── variables.tf
├── scripts/
│   ├── validate-connectivity.ps1
│   └── validate-connectivity.sh
├── spoke-dev/
│   ├── main.tf
│   ├── outputs.tf
│   └── variables.tf
├── spoke-prod/
│   ├── main.tf
│   ├── outputs.tf
│   └── variables.tf
└── vpn-gateway/
    ├── main.tf
    ├── outputs.tf
    └── variables.tf
```

---

## IPAM & Security Segmentation Matrix

| Component / Tier | CIDR Allocation | Key Controls | Next Hop / Routing |
| :--- | :--- | :--- | :--- |
| **Hub VNet** | `10.0.0.0/16` | Azure Firewall Premium, Bastion, VPN GW | Gateway transit enabled |
| **AzureFirewallSubnet** | `10.0.0.64/26` | IDPS `Deny`, Threat Intel `Deny`, DNS Proxy | Direct internet egress |
| **GatewaySubnet** | `10.0.0.0/27` | `VpnGw2AZ` BGP + Entra ID P2S OpenVPN | S2S IPsec & P2S pool `172.20.0.0/24` |
| **AzureBastionSubnet** | `10.0.0.128/26` | Standard SKU, native client tunneling | Hub-local management plane |
| **Spoke Dev VNet** | `10.10.0.0/16` | App & PE NSGs, blocked from Prod lateral traffic | UDR `0.0.0.0/0` via Hub Firewall |
| **Spoke Prod Web/App/Data** | `10.20.1-3.0/24` | 3-tier NSG micro-segmentation + explicit Deny-All | UDR `0.0.0.0/0` via Hub Firewall |
| **Spoke Prod Private Endpoints** | `10.20.4.0/24` | `private_endpoint_network_policies = "Enabled"` | Private Link to KV / Blob / SQL |

---

## Quick Start

```bash
# 1. Configure variables and supply sensitive inputs via environment variables
cp terraform.tfvars.example terraform.tfvars
export TF_VAR_vpn_shared_key="replace-with-strong-ipsec-psk"
export TF_VAR_sql_admin_password="replace-with-strong-sql-password"

# 2. Initialize, validate, and review the execution plan
terraform init
terraform validate
terraform plan -out=hub-spoke.tfplan

# 3. Apply infrastructure (when ready)
terraform apply hub-spoke.tfplan

# 4. Validate VNet peerings, UDR next-hop enforcement, and Private DNS links
chmod +x scripts/validate-connectivity.sh
./scripts/validate-connectivity.sh ent
```

```powershell
# PowerShell validation alternative (supports optional NIC effective-route audit)
pwsh ./scripts/validate-connectivity.ps1 -EnvironmentPrefix "ent"
```
