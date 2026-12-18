
param location string
param keyVaultName string
param tenantId string

resource vault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: keyVaultName
  location: location

  properties: {
    tenantId: tenantId

    sku: {
      family: 'A'
      name: 'standard'
    }

    enableRbacAuthorization: true
    enableSoftDelete: true
    softDeleteRetentionInDays: 7
    enablePurgeProtection: true

    publicNetworkAccess: 'Enabled'
  }

  tags: {
    managedBy: 'bicep'
  }
}

output keyVaultName string = vault.name
output keyVaultId string = vault.id
