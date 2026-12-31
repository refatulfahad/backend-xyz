@description('Application database name')
param appDatabaseName string

@description('Keycloak database name')
param keycloakDatabaseName string

@description('PostgreSQL server name. Must be globally unique.')
param serverName string

@description('Azure region')
param location string

@description('PostgreSQL administrator username')
param administratorLogin string

@secure()
@description('PostgreSQL administrator password')
param administratorPassword string

@description('PostgreSQL version')
param postgresVersion string = '17'

@description('Compute SKU for learning environment')
param skuName string = 'Standard_B1ms'

@description('Storage size in GB')
param storageSizeGB int = 32

resource postgresServer 'Microsoft.DBforPostgreSQL/flexibleServers@2024-08-01' = {
  name: serverName
  location: location

  sku: {
    name: skuName
    tier: 'Burstable'
  }

  properties: {
    version: postgresVersion

    administratorLogin: administratorLogin
    administratorLoginPassword: administratorPassword

    storage: {
      storageSizeGB: storageSizeGB
      autoGrow: 'Disabled'
    }

    backup: {
      backupRetentionDays: 7
      geoRedundantBackup: 'Disabled'
    }

    network: {
      publicNetworkAccess: 'Enabled'
    }

  }
}

// Application database
resource appDatabase 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2024-08-01' = {
  parent: postgresServer
  name: appDatabaseName
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

// Keycloak database
resource keycloakDatabase 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2024-08-01' = {
  parent: postgresServer
  name: keycloakDatabaseName
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

output serverName string = postgresServer.name

output serverFqdn string = postgresServer.properties.fullyQualifiedDomainName

output appDatabaseName string = appDatabase.name

output keycloakDatabaseName string = keycloakDatabase.name

output postgresHost string = postgresServer.properties.fullyQualifiedDomainName
