targetScope = 'subscription'

resource resourceGroup 'Microsoft.Resources/resourceGroups@2025-04-01' = {
  name: '${appName}-${environment}'
  location: deployment().location
}

module storage 'modules/storage.bicep' = {
  scope: resourceGroup
  params: {
    name: appName
    location: deployment().location
    githubRunnersSubnetResourceId: githubRunnersSubnetResourceId
    allowedPublicIpAddress: allowedPublicIpAddress
  }
}

param appName string
param environment string
param githubRunnersSubnetResourceId string
param allowedPublicIpAddress string

output GitHubEnvironmentVariables object = {
  storageName: storage.outputs.name
}
output GitHubActionsVariables object = {
  storageName: storage.outputs.name
}
output GitHubRepositoryVariables object = {}
