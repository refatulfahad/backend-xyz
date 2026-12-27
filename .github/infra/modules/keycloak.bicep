
@description('Azure region')
param location string

@description('Existing Container Apps Environment')
param containerAppsEnvironmentName string

@description('Keycloak Container App name')
param keycloakAppName string

@description('Official Keycloak image')
param keycloakImage string = 'quay.io/keycloak/keycloak:26.8.4'

@description('PostgreSQL JDBC connection URL')
param databaseJdbcUrl string

@description('PostgreSQL username')
param databaseUsername string

@secure()
@description('PostgreSQL password')
param databasePassword string

@description('Initial Keycloak admin username')
param adminUsername string

@secure()
@description('Initial Keycloak admin password')
param adminPassword string

// Reference the existing Container Apps Environment.
resource acaEnvironment 'Microsoft.App/managedEnvironments@2024-03-01' existing = {
  name: containerAppsEnvironmentName
}

// ACA generates the default domain for its environment.
var keycloakHostname = 'https://${keycloakAppName}.${acaEnvironment.properties.defaultDomain}'

resource keycloak 'Microsoft.App/containerApps@2024-03-01' = {
  name: keycloakAppName
  location: location

  properties: {
    managedEnvironmentId: acaEnvironment.id

    configuration: {
      activeRevisionsMode: 'Single'

      secrets: [
        {
          name: 'keycloak-admin-password'
          value: adminPassword
        }
        {
          name: 'keycloak-db-password'
          value: databasePassword
        }
      ]

      ingress: {
        external: true
        targetPort: 8080
        transport: 'auto'
        allowInsecure: false
      }
    }

    template: {
      containers: [
        {
          name: 'keycloak'
          image: keycloakImage

          args: [
            'start'
          ]

          env: [
            {
              name: 'KC_DB'
              value: 'postgres'
            }
            {
              name: 'KC_DB_URL'
              value: databaseJdbcUrl
            }
            {
              name: 'KC_DB_USERNAME'
              value: databaseUsername
            }
            {
              name: 'KC_DB_PASSWORD'
              secretRef: 'keycloak-db-password'
            }
            {
              name: 'KC_BOOTSTRAP_ADMIN_USERNAME'
              value: adminUsername
            }
            {
              name: 'KC_BOOTSTRAP_ADMIN_PASSWORD'
              secretRef: 'keycloak-admin-password'
            }
            {
              name: 'KC_HOSTNAME'
              value: keycloakHostname
            }
            {
              name: 'KC_HTTP_ENABLED'
              value: 'true'
            }
            {
              name: 'KC_PROXY_HEADERS'
              value: 'xforwarded'
            }
          ]

          resources: {
            cpu: json('0.5')
            memory: '1Gi'
          }
        }
      ]

      // Keep one instance running for browser authentication.
      scale: {
        minReplicas: 1
        maxReplicas: 1
      }
    }
  }
}

output keycloakName string = keycloak.name
output keycloakUrl string = keycloakHostname
