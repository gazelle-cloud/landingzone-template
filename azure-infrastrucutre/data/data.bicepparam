using 'main.bicep'

param appName = 'helloworld'
param environment = readEnvironmentVariable('environment', '')
param githubRunnersSubnetResourceId = readEnvironmentVariable('githubRunnersSubnetResourceId', '')
param allowedPublicIpAddress = readEnvironmentVariable('LANDING_ZONE_ALLOWED_PUBLIC_IP', '')
