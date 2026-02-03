# VPN Gateway Demo - Azure Infrastructure

[![Azure](https://img.shields.io/badge/Azure-IaC-0078D4?logo=microsoft-azure)](https://azure.microsoft.com/)
[![Bicep](https://img.shields.io/badge/Bicep-Latest-blue)](https://learn.microsoft.com/azure/azure-resource-manager/bicep/)

Enterprise-level Azure VPN Gateway infrastructure deployment using Bicep with modular design, type safety, and multi-environment support.

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
- [Deployment](#deployment)
- [Configuration](#configuration)
- [Environments](#environments)
- [Resources Deployed](#resources-deployed)
- [Best Practices](#best-practices)

## 🎯 Overview

This project provides an infrastructure-as-code solution for deploying Azure VPN Gateway infrastructure. It follows Microsoft's recommended practices and utilizes modern Bicep features including user-defined types, modular architecture, and environment-specific configurations.

### Key Features

✅ **Modular Design** - Reusable Bicep modules for each resource type  
✅ **Type Safety** - User-defined types for strong typing and validation  
✅ **Multi-Environment** - Separate parameter files for dev, test, and prod  
✅ **Active-Active Configuration** - High availability VPN Gateway setup  
✅ **BGP Support** - Border Gateway Protocol for dynamic routing  
✅ **Zone Redundancy** - Availability zone support for resilience  
✅ **Security Best Practices** - NSG integration and secure defaults

## 🏗️ Architecture

The solution deploys the following Azure resources:

- **Virtual Network** with configurable subnets
- **Network Security Group** with customizable rules
- **Public IP Addresses** (Primary, Secondary, Point-to-Site) with zone redundancy
- **VPN Gateway** with active-active configuration and BGP support

```
┌─────────────────────────────────────────────┐
│         Virtual Network (10.0.0.0/16)       │
│  ┌────────────────┐  ┌──────────────────┐   │
│  │ Default Subnet │  │  Gateway Subnet  │   │
│  │  (with NSG)    │  │  (10.0.255.0/27) │   │
│  └────────────────┘  └──────────────────┘   │
│                            │                │
│                      ┌─────▼─────┐          │
│                      │ VPN       │          │
│                      │ Gateway   │          │
│                      │(Active-   │          │
│                      │ Active)   │          │
│                      └───────────┘          │
│                       │         │           │
└───────────────────────┼─────────┼───────────┘
                  ┌─────▼───┐ ┌───▼─────┐
                  │Primary  │ │Secondary│
                  │Public IP│ │Public IP│
                  └─────────┘ └─────────┘
```

## 📁 Project Structure

```
vpn-gateway-demo/
├── main/
│   ├── main.bicep              # Main orchestrator
│   └── main.bicepparam         # Default parameters
├── modules/
│   ├── network/
│   │   ├── nsg.bicep          # Network Security Group
│   │   ├── vnet.bicep         # Virtual Network
│   │   └── public-ip.bicep    # Public IP Address
│   └── gateway/
│       └── vpn-gateway.bicep  # VPN Gateway
├── parameters/
│   ├── dev.bicepparam         # Development environment
│   ├── test.bicepparam        # Test environment
│   └── prod.bicepparam        # Production environment
├── bicepconfig.json           # Bicep configuration
├── .gitignore
└── README.md
```

## ✅ Prerequisites

- **Azure CLI** (version 2.50.0 or later)
- **Bicep CLI** (version 0.20.0 or later)
- **Azure Subscription** with appropriate permissions
- **PowerShell** 7.0+ or **Bash** for deployment scripts

### Install Azure CLI and Bicep

```bash
# Install Azure CLI
# Windows (PowerShell)
winget install -e --id Microsoft.AzureCLI

# macOS
brew install azure-cli

# Linux
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# Install/Update Bicep
az bicep install
az bicep upgrade
```

## 🚀 Getting Started

### 1. Clone the Repository

```bash
git clone <repository-url>
cd vpn-gateway-demo
```

### 2. Authenticate with Azure

```bash
az login
az account set --subscription "<your-subscription-id>"
```

### 3. Review and Customize Parameters

Edit the appropriate parameter file for your environment:
- `parameters/dev.bicepparam` for development
- `parameters/test.bicepparam` for test
- `parameters/prod.bicepparam` for production

## 📦 Deployment

### Deploy to Development Environment

```bash
# Create resource group
az group create --name rg-vpn-gateway-dev --location eastus

# Deploy infrastructure
az deployment group create \
  --resource-group rg-vpn-gateway-dev \
  --template-file main/main.bicep \
  --parameters parameters/dev.bicepparam
```

### Deploy to Test Environment

```bash
# Create resource group
az group create --name rg-vpn-gateway-test --location centralus

# Deploy infrastructure
az deployment group create \
  --resource-group rg-vpn-gateway-test \
  --template-file main/main.bicep \
  --parameters parameters/test.bicepparam
```

### Deploy to Production Environment

```bash
# Create resource group
az group create --name rg-vpn-gateway-prod --location westus2

# Deploy infrastructure
az deployment group create \
  --resource-group rg-vpn-gateway-prod \
  --template-file main/main.bicep \
  --parameters parameters/prod.bicepparam
```

### Validate Before Deployment

```bash
az deployment group validate \
  --resource-group <resource-group-name> \
  --template-file main/main.bicep \
  --parameters parameters/<environment>.bicepparam
```

### What-If Analysis

```bash
az deployment group what-if \
  --resource-group <resource-group-name> \
  --template-file main/main.bicep \
  --parameters parameters/<environment>.bicepparam
```

## ⚙️ Configuration

### Key Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `location` | Azure region | `westus2` |
| `environment` | Environment name (dev/test/prod) | `dev` |
| `projectName` | Project identifier | `vpn-gateway-demo` |
| `vnetAddressPrefixes` | Virtual network address space | `['10.0.0.0/16']` |
| `enableActiveActive` | Enable active-active VPN | `true` |
| `enableBgp` | Enable BGP | `true` |
| `vpnGatewaySkuConfig` | VPN Gateway SKU | `VpnGw2AZ` |

### Customizing Security Rules

Edit the `nsgSecurityRules` parameter in your environment file:

```bicep
param nsgSecurityRules = [
  {
    name: 'AllowHTTPS'
    priority: 100
    direction: 'Inbound'
    access: 'Allow'
    protocol: 'Tcp'
    sourcePortRange: '*'
    destinationPortRange: '443'
    sourceAddressPrefix: 'Internet'
    destinationAddressPrefix: 'VirtualNetwork'
    description: 'Allow HTTPS traffic'
  }
]
```

## 🌍 Environments

### Development (`dev.bicepparam`)
- Lower SKU for cost savings (VpnGw1AZ)
- Address space: `10.10.0.0/16`
- Region: `eastus`

### Test (`test.bicepparam`)
- Mid-tier SKU (VpnGw2AZ)
- Address space: `10.20.0.0/16`
- Region: `centralus`

### Production (`prod.bicepparam`)
- High-performance SKU (VpnGw3AZ)
- Address space: `10.0.0.0/16`
- Region: `westus2`
- Additional security rules

## 📦 Resources Deployed

| Resource | Type | Purpose |
|----------|------|---------|
| Virtual Network | `Microsoft.Network/virtualNetworks` | Network isolation |
| NSG | `Microsoft.Network/networkSecurityGroups` | Network security |
| Public IPs (3x) | `Microsoft.Network/publicIPAddresses` | Gateway connectivity |
| VPN Gateway | `Microsoft.Network/virtualNetworkGateways` | VPN connectivity |

## 🏆 Best Practices

This project follows Bicep and Azure best practices:

✅ Modular design with reusable components  
✅ User-defined types for strong typing  
✅ Resource-derived types for parameters/outputs  
✅ Parent-child relationships using `parent` property  
✅ Symbolic references instead of `resourceId()` functions  
✅ Safe-dereference operators (`.?`) for null safety  
✅ Environment-specific configurations  
✅ Comprehensive tagging strategy  
✅ Zone redundancy for high availability  
✅ Secure defaults and explicit parameters

## 🔒 Security Considerations

- **NSG Rules**: Customize security rules per environment
- **Public IPs**: Consider using Azure Firewall or NAT Gateway
- **BGP**: Configure ASN according to your organization's routing policy
- **Tags**: Include cost center and owner for governance
- **Access Control**: Use Azure RBAC for deployment permissions

## 📝 Notes

- VPN Gateway deployment typically takes 30-45 minutes
- If creating Public IP for the first time, you may need to register the feature:
  ```bash
  az feature register --namespace Microsoft.Network --name AllowBringYourOwnPublicIpAddress
  az provider register --namespace Microsoft.Network
  ```
