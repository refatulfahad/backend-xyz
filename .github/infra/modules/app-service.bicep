
param appLocation string
param environment string

param appServiceName string
param appServicePlanName string

param appServicePlanSkuName string
param appServicePlanSkuTier string

param isLinux bool
param linuxFxVersion string
param aspNetCoreEnvironment string

param appInsightsConnectionString string

// App Service Plan
resource plan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: appServicePlanName
  location: appLocation
  kind: isLinux ? 'linux' : 'app'
  sku: {
    name: appServicePlanSkuName
    tier: appServicePlanSkuTier
    size: appServicePlanSkuName
    capacity: 1
  }
  properties: {
    reserved: isLinux
  }
  tags: {
    environment: environment
    managedBy: 'bicep'
  }
}

// App Service
resource app 'Microsoft.Web/sites@2023-12-01' = {
  name: appServiceName
  location: appLocation
  kind: isLinux ? 'app,linux' : 'app'

  // System-assigned Managed Identity
  identity: {
    type: 'SystemAssigned'
  }

  properties: {
    serverFarmId: plan.id
    httpsOnly: true

    siteConfig: {
      alwaysOn: appServicePlanSkuName != 'F1'

      linuxFxVersion: isLinux ? linuxFxVersion : null

      appSettings: [
        {
          name: 'ASPNETCORE_ENVIRONMENT'
          value: aspNetCoreEnvironment
        }
        {
          name: 'APPLICATIONINSIGHTS_CONNECTION_STRING'
          value: appInsightsConnectionString
        }
        {
          name: 'WEBSITE_RUN_FROM_PACKAGE'
          value: '1'
        }
      ]
    }
  }

  tags: {
    environment: environment
    managedBy: 'bicep'
  }
}

output appServiceName string = app.name

// Important for future RBAC role assignments
output principalId string = app.identity.principalId
