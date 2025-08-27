targetScope = 'subscription'

param appName string
param environment string

resource rg 'Microsoft.Resources/resourceGroups@2025-04-01' = {
  name: 'rg-${appName}-${environment}'
  location: deployment().location
}

output GitHubEnvironmentVariables object = {
  rgName: rg.name
}
