// VPN Gateway Module
// This module creates a VPN Gateway with active-active configuration and BGP support

@description('Name of the VPN Gateway')
param name string

@description('Azure region for the resource')
param location string

@description('SKU configuration for the VPN Gateway')
param sku object = {
  name: 'VpnGw2AZ'
  tier: 'VpnGw2AZ'
}

@description('Gateway type')
param gatewayType ('Vpn' | 'ExpressRoute') = 'Vpn'

@description('VPN type')
param vpnType ('RouteBased' | 'PolicyBased') = 'RouteBased'

@description('VPN Gateway generation')
param vpnGatewayGeneration ('Generation1' | 'Generation2' | 'None') = 'Generation2'

@description('Enable BGP')
param enableBgp bool = true

@description('BGP settings')
param bgpConfiguration object = {
  asn: 65515
  peerWeight: 0
}

@description('Enable active-active configuration')
param activeActive bool = true

@description('Gateway subnet ID')
param gatewaySubnetId string

@description('Primary public IP address resource ID')
param primaryPublicIpId string

@description('Secondary public IP address resource ID (required for active-active)')
param secondaryPublicIpId string = ''

@description('Enable private IP address')
param enablePrivateIpAddress bool = false

@description('Allow remote VNet traffic')
param allowRemoteVnetTraffic bool = false

@description('Allow virtual WAN traffic')
param allowVirtualWanTraffic bool = false

@description('Disable IPSec replay protection')
param disableIPSecReplayProtection bool = false

// VPN Gateway resource
resource vpnGateway 'Microsoft.Network/virtualNetworkGateways@2024-07-01' = {
  name: name
  location: location
  properties: {
    enablePrivateIpAddress: enablePrivateIpAddress
    virtualNetworkGatewayMigrationStatus: {
      state: 'None'
      phase: 'None'
    }
    ipConfigurations: activeActive ? [
      {
        name: 'default'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: primaryPublicIpId
          }
          subnet: {
            id: gatewaySubnetId
          }
        }
      }
      {
        name: 'activeActive'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: secondaryPublicIpId
          }
          subnet: {
            id: gatewaySubnetId
          }
        }
      }
    ] : [
      {
        name: 'default'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: primaryPublicIpId
          }
          subnet: {
            id: gatewaySubnetId
          }
        }
      }
    ]
    natRules: []
    virtualNetworkGatewayPolicyGroups: []
    enableBgpRouteTranslationForNat: false
    disableIPSecReplayProtection: disableIPSecReplayProtection
    sku: sku
    gatewayType: gatewayType
    vpnType: vpnType
    enableBgp: enableBgp
    activeActive: activeActive
    bgpSettings: enableBgp ? {
      asn: bgpConfiguration.asn
      bgpPeeringAddress: bgpConfiguration.?bgpPeeringAddress
      peerWeight: bgpConfiguration.peerWeight
      bgpPeeringAddresses: []
    } : null
    vpnGatewayGeneration: vpnGatewayGeneration
    allowRemoteVnetTraffic: allowRemoteVnetTraffic
    allowVirtualWanTraffic: allowVirtualWanTraffic
  }
}

@description('Resource ID of the VPN Gateway')
output id string = vpnGateway.id

@description('BGP peering address')
output bgpPeeringAddress string = enableBgp ? vpnGateway.properties.bgpSettings.bgpPeeringAddress : ''
