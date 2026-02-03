// Main Parameters File
// This file provides default parameter values for the main.bicep deployment

using '../main/main.bicep'

param location = 'westus2'

param nsgName = 'vpn-demo-nsg'
param vnetName = 'vnet-vpn-gateway-demo'

param primaryPublicIpName = 'PrimaryPublicIP'
param secondaryPublicIpName = 'SecondaryPublicIP'
param pointToSitePublicIpName = 'PointToSitePublicIP'

param vpnGatewayName = 'vpn-gateway-demo'
