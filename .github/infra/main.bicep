
targetScope = 'subscription'

param postgresServerName string
param appDatabaseName string
param keycloakDatabaseName string

param postgresAdminUsername string

@secure()
param postgresAdminPassword string

param keycloakAppName string

param containerAppsEnvironmentName string

param keycloakDatabaseUsername string

@secure()
param keycloakDatabasePassword string

param keycloakAdminUsername string

@secure()
param keycloakAdminPassword string

@description('Deployment environment')
param environment string

@description('Azure region for the resource group')
param location string = 'canadacentral'

@description('Azure region for the App Service')
param appLocation string = 'southeastasia'

@description('Azure region for monitoring applications (Log Analytics and Application Insights)')
param monitoringLocation string = 'canadacentral'

@description('Azure region for the Static Web App')
param staticWebAppLocation string = 'eastasia'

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

@description('Storage account name. Must be globally unique.')
param storageAccountName string

@description('Blob container name')
param imageContainerName string

@description('Globally unique Service Bus namespace name')
param serviceBusNamespaceName string

@description('Notification queue name')
param notificationQueueName string = 'notifications'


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


// 4. Deploy Static Web App
module staticWebApp './modules/static-web-app.bicep' = {
  name: 'static-web-app-dev'
  scope: rg
  params: {
    staticWebAppLocation: staticWebAppLocation
  }
}

// 5. Deploy PostgreSQL Flexible Server
module postgres './modules/postgres.bicep' = {
  name: 'postgres-dev'
  scope: rg

  params: {
    serverName: postgresServerName
    location: location

    administratorLogin: postgresAdminUsername
    administratorPassword: postgresAdminPassword

    appDatabaseName: appDatabaseName
    keycloakDatabaseName: keycloakDatabaseName

    postgresVersion: '17'
    skuName: 'Standard_B1ms'
    storageSizeGB: 32
  }
}

module containerAppsEnvironment './modules/container-apps-environment.bicep' = {
  name: 'container-apps-environment-deployment'
  scope: rg
  params: {
    containerAppsEnvironmentName: containerAppsEnvironmentName
    location: location
  }
}

module keycloak './modules/keycloak.bicep' = {
  name: 'keycloak-dev'
  scope: rg

  params: {
    keycloakAppName: keycloakAppName
    location: location
    keycloakHostname: containerAppsEnvironment.outputs.domainName
    acaEnvironmentId: containerAppsEnvironment.outputs.environmentId

    databaseJdbcUrl: 'jdbc:postgresql://${postgres.outputs.postgresHost}:5432/${keycloakDatabaseName}?sslmode=require'
    databaseUsername: keycloakDatabaseUsername
    databasePassword: keycloakDatabasePassword

    adminUsername: keycloakAdminUsername
    adminPassword: keycloakAdminPassword
  }
}

module blobStorage './modules/blob-storage.bicep' = {
  name: 'blob-storage-deployment'
  scope: rg
  params: {
    location: location
    storageAccountName: storageAccountName
    imageContainerName: imageContainerName

    // Connect App Service managed identity to storage
    backendPrincipalId: api.outputs.principalId
  }
}

module serviceBus './modules/service-bus.bicep' = {
  name: 'service-bus-deployment'
  scope: rg
  params: {
    location: location
    serviceBusNamespaceName: serviceBusNamespaceName
    queueName: notificationQueueName
    backendPrincipalId: api.outputs.principalId
  }
}

output keycloakUrl string = keycloak.outputs.keycloakUrl
output postgresServerFqdn string = postgres.outputs.serverFqdn
output blobContainerName string = blobStorage.outputs.blobContainerName
output serviceBusNamespaceName string = serviceBus.outputs.namespaceName
output notificationQueueName string = serviceBus.outputs.queueName
output fullyQualifiedServiceBusNamespace string = serviceBus.outputs.fullyQualifiedNamespace

// Outputs for future deployments
output resourceGroupName string = rg.name
output appServiceName string = api.outputs.appServiceName
output appServicePrincipalId string = api.outputs.principalId
output appInsightsName string = monitoring.outputs.appInsightsName
output frontendName string = staticWebApp.outputs.name
output frontendUrl string = 'https://${staticWebApp.outputs.defaultHostname}'
