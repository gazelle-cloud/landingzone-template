targetScope = 'subscription'

param principalId string
param roleDefinitionId string
@allowed(['ServicePrincipal', 'Group'])
param principalType string

resource rbacAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(roleDefinitionId, subscription().id, principalId)
  properties: {
    principalId: principalId
    roleDefinitionId: roleDefinitionId
    principalType: principalType
  }
}
