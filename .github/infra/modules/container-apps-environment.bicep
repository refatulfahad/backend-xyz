param containerAppsEnvironmentName string
param location string

resource acaEnvironment 'Microsoft.App/managedEnvironments@2024-03-01' = {
  name: containerAppsEnvironmentName
  location: location
  properties: {}
}

output environmentId string = acaEnvironment.id
output domainName string = acaEnvironment.properties.defaultDomain
