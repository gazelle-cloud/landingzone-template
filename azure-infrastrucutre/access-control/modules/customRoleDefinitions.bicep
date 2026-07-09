targetScope = 'subscription'

param environment string
param roleName string
param actions array
param dataActions array

resource customRole 'Microsoft.Authorization/roleDefinitions@2022-04-01' = {
  name: guid(roleName, subscription().id)
  properties: {
    roleName: '${roleName} - ${environment}'
    assignableScopes: [
      subscription().id
    ]
    permissions: [
      {
        actions: actions
        notActions: []
        dataActions: dataActions
        notDataActions: []
      }
    ]
  }
}

output name string = customRole.properties.roleName
output roleResourceId string = customRole.id
