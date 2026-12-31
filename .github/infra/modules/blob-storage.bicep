
@description('Azure region')
param location string

@description('Globally unique storage account name')
@minLength(3)
@maxLength(24)
param storageAccountName string

@description('Blob container name')
param imageContainerName string

@description('Managed identity principal ID of the backend App Service')
param backendPrincipalId string

// 1. Create Storage Account
resource storageAccount 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageAccountName
  location: location
  kind: 'StorageV2'
  sku: {
    name: 'Standard_LRS'
  }
  properties: {
    accessTier: 'Hot'
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false
    publicNetworkAccess: 'Enabled'
  }
}

// 2. Create Blob Service
resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storageAccount
  name: 'default'
}

// 3. Create Private Blob Container
resource blobContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: blobService
  name: imageContainerName
  properties: {
    publicAccess: 'None'
  }
}

// 4. Storage Blob Data Contributor role
var blobDataContributorRoleId = subscriptionResourceId(
  'Microsoft.Authorization/roleDefinitions',
  'ba92f5b4-2d11-453d-a403-e96b0029c9fe'
)

// 5. Give backend permission to manage blobs
resource backendBlobRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(
    blobContainer.id,
    backendPrincipalId,
    blobDataContributorRoleId
  )
  scope: blobContainer
  properties: {
    roleDefinitionId: blobDataContributorRoleId
    principalId: backendPrincipalId
    principalType: 'ServicePrincipal'
  }
}

// Outputs
output storageAccountName string = storageAccount.name

output storageAccountId string = storageAccount.id

output blobContainerName string = blobContainer.name

output blobEndpoint string = storageAccount.properties.primaryEndpoints.blob
