// Virtual Network Module
// This module creates a Virtual Network with subnets and optional NSG associations

@description('Name of the Virtual Network')
param name string

@description('Azure region for the resource')
param location string

@description('Address space for the Virtual Network (CIDR notation)')
param addressPrefixes string[] = ['10.0.0.0/16']

@description('Enable DDoS protection')
param enableDdosProtection bool = false

@description('Enable encryption')
param enableEncryption bool = false

@description('Encryption enforcement')
param encryptionEnforcement ('AllowUnencrypted' | 'DropUnencrypted') = 'AllowUnencrypted'

@description('Subnet configurations')
param subnets array

@description('NSG resource ID for subnets that require NSG')
param nsgId string = ''

@description('Custom DNS server IP addresses')
param dnsServers string[] = []

// Virtual Network resource
resource vnet 'Microsoft.Network/virtualNetworks@2024-07-01' = {
  name: name
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: addressPrefixes
    }
    dhcpOptions: !empty(dnsServers) ? {
      dnsServers: dnsServers
    } : null
    encryption: {
      enabled: enableEncryption
      enforcement: encryptionEnforcement
    }
    privateEndpointVNetPolicies: 'Disabled'
    virtualNetworkPeerings: []
    enableDdosProtection: enableDdosProtection
  }
}

// Subnets as child resources using parent property
resource subnetResources 'Microsoft.Network/virtualNetworks/subnets@2024-07-01' = [for subnet in subnets: {
  parent: vnet
  name: subnet.name
  properties: {
    addressPrefix: subnet.addressPrefix
    addressPrefixes: subnet.?addressPrefixes
    networkSecurityGroup: subnet.enableNsg && !empty(nsgId) ? {
      id: nsgId
    } : null
    delegations: []
    privateEndpointNetworkPolicies: subnet.privateEndpointNetworkPolicies
    privateLinkServiceNetworkPolicies: subnet.privateLinkServiceNetworkPolicies
    defaultOutboundAccess: subnet.defaultOutboundAccess
  }
}]

@description('Resource ID of the Virtual Network')
output id string = vnet.id

@description('Subnet resource IDs')
output subnetIds array = [for (subnet, i) in subnets: subnetResources[i].id]

@description('Subnet resources')
output subnetResources array = [for (subnet, i) in subnets: {
  name: subnetResources[i].name
  id: subnetResources[i].id
}]
