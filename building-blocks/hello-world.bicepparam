using 'hello-world.bicep'

param appName = 'helloworld'
param environment = readEnvironmentVariable('environment', '')
