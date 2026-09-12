targetScope = 'subscription'

param jobFunctionBasedAccess customType

type customType = {
  roleName: string
  actions: array
  dataActions: array
  principalId: string
}[]

module customDefinition './modules/customRoleDefinitions.bicep' = [
  for (item, i) in jobFunctionBasedAccess: {
    name: 'customRoleDefinition-${replace(item.roleName,' ', '')}-${deploymentNameSuffix}'
    params: {
      roleName: item.roleName
      actions: item.actions
      dataActions: item.dataActions
      environment: environment!
    }
  }
]

module assignRoleToCustomDefinition './modules/roleAssignment.bicep' = [
  for (item, i) in jobFunctionBasedAccess: {
    name: 'roleAssignment-${replace(item.roleName,' ', '')}-${deploymentNameSuffix}'
    params: {
      principalId: applicationEngineersGroupId
      principalType: 'Group'
      roleDefinitionId: customDefinition[i].outputs.roleResourceId
    }
  }
]

module serviceConnectionAccess 'modules/roleAssignment.bicep' = {
  params: {
    principalId: deployer().objectId
    principalType: 'ServicePrincipal'
    roleDefinitionId: roleDefinitions('Storage Blob Data Contributor').id
  }
}

param environment string?
param applicationEngineersGroupId string
param deploymentNameSuffix string = take(newGuid(), 4)

output GitHubActionsVariables object = {}
output GitHubRepositoryVariables object = {}
output GitHubEnvironmentVariables object = {}
