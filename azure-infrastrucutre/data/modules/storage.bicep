targetScope = 'resourceGroup'

param name string
param location string
param githubRunnersSubnetResourceId string
param allowedPublicIpAddress string

var uniqueGuid = take(guid(resourceGroup().id),5)


resource storageAccount 'Microsoft.Storage/storageAccounts@2025-06-01' = {
  name: '${name}${uniqueGuid}'
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    allowSharedKeyAccess: false
    allowCrossTenantReplication: false
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    defaultToOAuthAuthentication: true
    networkAcls: {
      defaultAction: 'Deny'
      virtualNetworkRules: [
        {
          id: githubRunnersSubnetResourceId
        }
      ]
      ipRules: [
        {
          value: allowedPublicIpAddress
        }
      ]
    }
    minimumTlsVersion: 'TLS1_2'
  }
  resource container 'blobServices' = {
    name: 'default'
    resource abc 'containers' = {
      name: 'mycontainer'
      properties: {}
    }
  }
}

output name string = storageAccount.name
