// Public IP Address Module
// This module creates a Public IP Address with zone redundancy support

@description('Name of the Public IP Address')
param name string

@description('Azure region for the resource')
param location string

@description('SKU configuration for the Public IP')
param sku object = {
  name: 'Standard'
  tier: 'Regional'
}

@description('Availability zones for the Public IP')
param zones array = ['1', '2', '3']

@description('IP address version')
param publicIPAddressVersion ('IPv4' | 'IPv6') = 'IPv4'

@description('IP allocation method')
param publicIPAllocationMethod ('Static' | 'Dynamic') = 'Static'

@description('Idle timeout in minutes')
@minValue(4)
@maxValue(30)
param idleTimeoutInMinutes int = 4

// Public IP Address resource
resource publicIp 'Microsoft.Network/publicIPAddresses@2024-07-01' = {
  name: name
  location: location
  sku: sku
  zones: zones
  properties: {
    publicIPAddressVersion: publicIPAddressVersion
    publicIPAllocationMethod: publicIPAllocationMethod
    idleTimeoutInMinutes: idleTimeoutInMinutes
  }
}

@description('Resource ID of the Public IP Address')
output id string = publicIp.id

@description('IP address (if allocated)')
output ipAddress string = publicIp.properties.ipAddress
