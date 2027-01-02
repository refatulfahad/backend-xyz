
using '../main.bicep'

param environment = 'xyz-dev'

param appLocation = 'southeastasia'

param monitoringLocation = 'canadacentral'

param resourceGroupName = 'learning-dev-rg'

param staticWebAppLocation = 'eastasia'

param appServiceName = 'learning-api-dev-xyz'

param appServicePlanName = 'learning-plan-dev'

param appInsightsName = 'learning-api-dev-insights'

param appServicePlanSkuName = 'F1'

param appServicePlanSkuTier = 'Free'

param isLinux = true

param linuxFxVersion = 'DOTNETCORE|10.0'

param aspNetCoreEnvironment = 'Development'

param postgresServerName = 'learning-postgres-dev'

param appDatabaseName = 'app-db-dev'

param keycloakDatabaseName = 'keycloak-db-dev'

param postgresAdminUsername = 'postgresDev'

param postgresAdminPassword = readEnvironmentVariable('POSTGRES_ADMIN_PASSWORD','')

param containerAppsEnvironmentName = 'containerapps-dev'

param keycloakAppName = 'keycloak-dev'

param keycloakDatabaseUsername = postgresAdminUsername

param keycloakDatabasePassword = postgresAdminPassword

param keycloakAdminUsername = 'adminDev'

param keycloakAdminPassword = readEnvironmentVariable('KEYCLOAK_ADMIN_PASSWORD','')

param storageAccountName = 'storage313dev'

param imageContainerName = 'imagesdev'

param serviceBusNamespaceName = 'learningServicebus-dev'

param notificationQueueName = 'notifications-dev'
