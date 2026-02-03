// Network Security Group Module
// This module creates a Network Security Group with optional security rules

@description('Name of the Network Security Group')
param name string

@description('Azure region for the resource')
param location string

@description('Security rules for the NSG')
param securityRules array = []

// Network Security Group resource
resource nsg 'Microsoft.Network/networkSecurityGroups@2024-07-01' = {
  name: name
  location: location
  properties: {
    securityRules: [for rule in securityRules: {
      name: rule.name
      properties: {
        priority: rule.priority
        direction: rule.direction
        access: rule.access
        protocol: rule.protocol
        sourcePortRange: rule.sourcePortRange
        destinationPortRange: rule.destinationPortRange
        sourceAddressPrefix: rule.sourceAddressPrefix
        destinationAddressPrefix: rule.destinationAddressPrefix
        description: rule.?description
      }
    }]
  }
}

@description('Resource ID of the Network Security Group')
output id string = nsg.id
