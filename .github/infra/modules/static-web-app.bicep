param staticWebAppLocation string 

// Generate a globally unique name for the Static Web App.
var staticWebAppName = 'learning-frontend-dev-${uniqueString(resourceGroup().id)}'

resource staticWebApp 'Microsoft.Web/staticSites@2022-09-01' = {
  name: staticWebAppName
  location: staticWebAppLocation
  sku: {
    name: 'Free'
    tier: 'Free'
  }
  properties: {}
}

output name string = staticWebApp.name
output defaultHostname string = staticWebApp.properties.defaultHostname
