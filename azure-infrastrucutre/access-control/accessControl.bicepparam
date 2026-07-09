using 'main.bicep'

param applicationEngineersGroupId = readEnvironmentVariable('APPLICATION_ENGINEERS_GROUP_ID', '')

param jobFunctionBasedAccess = [
  {
    roleName: 'hello world'
    actions: [
      '*/read'
    ]
    dataActions: [
      'Microsoft.Storage/storageAccounts/blobServices/containers/blobs/read'
    ]
    principalId: applicationEngineersGroupId
  }
]
