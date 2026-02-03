// Main Bicep Template - VPN Gateway Infrastructure
// This is the main orchestrator that deploys all resources for the VPN Gateway solution

targetScope = 'resourceGroup'

// ============================================================================
// PARAMETERS
// ============================================================================

@description('Azure region for all resources')
param location string = resourceGroup().location

// Network Security Group Parameters
@description('Network Security Group name')
param nsgName string = 'vpn-demo-nsg'

// Virtual Network Parameters
@description('Virtual Network name')
param vnetName string = 'vnet-vpn-gateway-demo'

// Public IP Parameters
@description('Primary Public IP name')
param primaryPublicIpName string = 'PrimaryPublicIP'

@description('Secondary Public IP name')
param secondaryPublicIpName string = 'SecondaryPublicIP'

@description('Point-to-Site Public IP name')
param pointToSitePublicIpName string = 'PointToSitePublicIP'

// VPN Gateway Parameters
@description('VPN Gateway name')
param vpnGatewayName string = 'vpn-gateway-demo'

// ============================================================================
// MODULE DEPLOYMENTS
// ============================================================================

// Deploy Network Security Group
module nsg '../modules/network/nsg.bicep' = {
  name: 'deploy-nsg-${uniqueString(resourceGroup().id)}'
  params: {
    name: nsgName
    location: location
    securityRules: []
  }
}

// Deploy Virtual Network with subnets
module vnet '../modules/network/vnet.bicep' = {
  name: 'deploy-vnet-${uniqueString(resourceGroup().id)}'
  params: {
    name: vnetName
    location: location
    addressPrefixes: ['10.0.0.0/16']
    subnets: [
      {
        name: 'inbounddns'
        addressPrefix: '10.0.0.0/24'
        addressPrefixes: ['10.0.0.0/24']
        enableNsg: true
        privateEndpointNetworkPolicies: 'NetworkSecurityGroupEnabled'
        privateLinkServiceNetworkPolicies: 'Enabled'
        defaultOutboundAccess: false
      }
      {
        name: 'outbounddns'
        addressPrefix: '10.0.1.0/24'
        addressPrefixes: ['10.0.1.0/24']
        enableNsg: true
        privateEndpointNetworkPolicies: 'NetworkSecurityGroupEnabled'
        privateLinkServiceNetworkPolicies: 'Enabled'
        defaultOutboundAccess: false
      }
      {
        name: 'privatelink'
        addressPrefix: '10.0.2.0/24'
        addressPrefixes: ['10.0.2.0/24']
        enableNsg: true
        privateEndpointNetworkPolicies: 'NetworkSecurityGroupEnabled'
        privateLinkServiceNetworkPolicies: 'Enabled'
        defaultOutboundAccess: false
      }
      {
        name: 'GatewaySubnet'
        addressPrefix: '10.0.255.0/27'
        addressPrefixes: []
        enableNsg: false
        privateEndpointNetworkPolicies: 'Disabled'
        privateLinkServiceNetworkPolicies: 'Enabled'
        defaultOutboundAccess: false
      }
    ]
    nsgId: nsg.outputs.id
    dnsServers: ['10.0.0.20']
  }
}

// Deploy Primary Public IP
module primaryPublicIp '../modules/network/public-ip.bicep' = {
  name: 'deploy-primary-pip-${uniqueString(resourceGroup().id)}'
  params: {
    name: primaryPublicIpName
    location: location
    sku: {
      name: 'Standard'
      tier: 'Regional'
    }
    zones: ['1', '2', '3']
  }
}

// Deploy Secondary Public IP (for active-active)
module secondaryPublicIp '../modules/network/public-ip.bicep' = {
  name: 'deploy-secondary-pip-${uniqueString(resourceGroup().id)}'
  params: {
    name: secondaryPublicIpName
    location: location
    sku: {
      name: 'Standard'
      tier: 'Regional'
    }
    zones: ['1', '2', '3']
  }
}

// Deploy Point-to-Site Public IP
module pointToSitePublicIp '../modules/network/public-ip.bicep' = {
  name: 'deploy-p2s-pip-${uniqueString(resourceGroup().id)}'
  params: {
    name: pointToSitePublicIpName
    location: location
    sku: {
      name: 'Standard'
      tier: 'Regional'
    }
    zones: ['1', '2', '3']
  }
}

// Deploy VPN Gateway
module vpnGateway '../modules/gateway/vpn-gateway.bicep' = {
  name: 'deploy-vpn-gateway-${uniqueString(resourceGroup().id)}'
  params: {
    name: vpnGatewayName
    location: location
    sku: {
      name: 'VpnGw2AZ'
      tier: 'VpnGw2AZ'
    }
    activeActive: true
    enableBgp: true
    bgpConfiguration: {
      asn: 65515
      peerWeight: 0
    }
    vpnGatewayGeneration: 'Generation2'
    gatewaySubnetId: vnet.outputs.subnetResources[3].id // GatewaySubnet is fourth in array (index 3)
    primaryPublicIpId: primaryPublicIp.outputs.id
    secondaryPublicIpId: secondaryPublicIp.outputs.id
  }
}

// ============================================================================
// OUTPUTS
// ============================================================================

@description('Network Security Group resource ID')
output nsgId string = nsg.outputs.id

@description('Virtual Network resource ID')
output vnetId string = vnet.outputs.id

@description('Subnet IDs')
output subnetIds array = vnet.outputs.subnetIds

@description('Primary Public IP address')
output primaryPublicIpAddress string = primaryPublicIp.outputs.ipAddress

@description('Secondary Public IP address')
output secondaryPublicIpAddress string = secondaryPublicIp.outputs.ipAddress

@description('Point-to-Site Public IP address')
output pointToSitePublicIpAddress string = pointToSitePublicIp.outputs.ipAddress

@description('VPN Gateway resource ID')
output vpnGatewayId string = vpnGateway.outputs.id

@description('VPN Gateway BGP peering address')
output vpnGatewayBgpPeeringAddress string = vpnGateway.outputs.bgpPeeringAddress
