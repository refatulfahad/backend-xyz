
@description('Azure region')
param location string

@description('Globally unique Service Bus namespace name')
param serviceBusNamespaceName string

@description('Queue name')
param queueName string

@description('Backend App Service managed identity principal ID')
param backendPrincipalId string

// 1. Create Service Bus Namespace
resource serviceBusNamespace 'Microsoft.ServiceBus/namespaces@2022-10-01-preview' = {
  name: serviceBusNamespaceName
  location: location
  sku: {
    name: 'Basic'
    tier: 'Basic'
  }
  properties: {
    minimumTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    disableLocalAuth: true
  }
}

// 2. Create Queue
resource notificationQueue 'Microsoft.ServiceBus/namespaces/queues@2022-10-01-preview' = {
  parent: serviceBusNamespace
  name: queueName
  properties: {
    lockDuration: 'PT1M'
    maxSizeInMegabytes: 1024
    defaultMessageTimeToLive: 'P14D'
    deadLetteringOnMessageExpiration: true
    maxDeliveryCount: 10
    requiresDuplicateDetection: false
    requiresSession: false
  }
}

// 3. Azure Service Bus Data Sender role
var serviceBusDataSenderRoleId = subscriptionResourceId(
  'Microsoft.Authorization/roleDefinitions',
  '69a216fc-b8fb-44d8-bc22-1f3c2cd27a39'
)

// 4. Give backend permission to publish messages
resource backendSenderRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(
    notificationQueue.id,
    backendPrincipalId,
    serviceBusDataSenderRoleId
  )
  scope: notificationQueue
  properties: {
    roleDefinitionId: serviceBusDataSenderRoleId
    principalId: backendPrincipalId
    principalType: 'ServicePrincipal'
  }
}

// Outputs
output namespaceName string = serviceBusNamespace.name

output queueName string = notificationQueue.name

output fullyQualifiedNamespace string = '${serviceBusNamespace.name}.servicebus.windows.net'
