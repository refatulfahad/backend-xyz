
targetScope = 'subscription'

@description('Deployment environment')
param environment string

@description('Azure region for the resource group')
param location string = 'canadacentral'

@description('Azure region for the App Service')
param appLocation string = 'southeastasia'

@description('Azure region for monitoring applications (Log Analytics and Application Insights)')
param monitoringLocation string = 'canadacentral'

@description('Azure region for the Static Web App')
param staticWebAppLocation string = 'southeastasia'

@description('Resource Group name')
param resourceGroupName string

@description('App Service name - must be globally unique')
param appServiceName string

@description('App Service Plan name')
param appServicePlanName string

@description('Application Insights name')
param appInsightsName string

@description('App Service Plan SKU')
param appServicePlanSkuName string = 'B1'

@description('App Service Plan SKU tier')
param appServicePlanSkuTier string = 'Basic'

@description('Deploy App Service on Linux')
param isLinux bool = true

@description('Linux .NET runtime stack')
param linuxFxVersion string = 'DOTNETCORE|10.0'

@description('ASP.NET Core environment')
param aspNetCoreEnvironment string = 'Development'

// 1. Create Resource Group
resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: resourceGroupName
  location: location
  tags: {
    environment: environment
    application: 'my-learning-app'
    managedBy: 'bicep'
  }
}

// 2. Deploy Application Insights
module monitoring './modules/app-insights.bicep' = {
  name: 'monitoring-${environment}'
  scope: rg
  params: {
    monitoringLocation: monitoringLocation
    appInsightsName: appInsightsName
    logAnalyticsWorkspaceName: '${appInsightsName}-law'
  }
}

// 3. Deploy App Service
module api './modules/app-service.bicep' = {
  name: 'app-service-${environment}'
  scope: rg
  params: {
    appLocation: appLocation
    environment: environment
    appServiceName: appServiceName
    appServicePlanName: appServicePlanName
    appServicePlanSkuName: appServicePlanSkuName
    appServicePlanSkuTier: appServicePlanSkuTier
    isLinux: isLinux
    linuxFxVersion: linuxFxVersion
    aspNetCoreEnvironment: aspNetCoreEnvironment
    appInsightsConnectionString: monitoring.outputs.connectionString
  }
}


module staticWebApp './modules/static-web-app.bicep' = {
  name: 'static-web-app-dev'
  scope: rg
  params: {
    staticWebAppLocation: staticWebAppLocation
  }
}


// Outputs for future deployments
output resourceGroupName string = rg.name
output appServiceName string = api.outputs.appServiceName
output appServicePrincipalId string = api.outputs.principalId
output appInsightsName string = monitoring.outputs.appInsightsName
output frontendName string = staticWebApp.outputs.name
output frontendUrl string = 'https://${staticWebApp.outputs.defaultHostname}'
