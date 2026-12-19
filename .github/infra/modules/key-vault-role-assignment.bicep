
targetScope = 'resourceGroup'

param keyVaultName string
param principalId string

// Key Vault Secrets User
param roleDefinitionGuid string = '4633458b-17de-408a-b874-0445c86b69e6'

resource vault 'Microsoft.KeyVault/vaults@2023-07-01' existing = {
  name: keyVaultName
}

resource roleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(vault.id, principalId, roleDefinitionGuid)

  scope: vault

  properties: {
    roleDefinitionId: subscriptionResourceId(
      'Microsoft.Authorization/roleDefinitions',
      roleDefinitionGuid
    )

    principalId: principalId
    principalType: 'ServicePrincipal'
  }
}
