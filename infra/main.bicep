@description('Lowercase letters and digits only; globally unique prefix.')
@minLength(4)
@maxLength(12)
param prefix string
param location string = resourceGroup().location
@description('Enable only after adding and testing the OpenTelemetry npm dependency.')
param enableTelemetry bool = false
var suffix = uniqueString(resourceGroup().id)
var stem = '${prefix}-${suffix}'
var tags = { project: 'azure-devops-lab', managedBy: 'bicep' }
resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: 'log-${stem}'
  location: location
  tags: tags
  properties: {
    sku: { name: 'PerGB2018' }
    retentionInDays: 30
  }
}
resource insights 'Microsoft.Insights/components@2020-02-02' = {
  name: 'appi-${stem}'
  location: location
  kind: 'web'
  tags: tags
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: workspace.id
  }
}
resource vault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: 'kv-${prefix}-${take(suffix, 8)}'
  location: location
  tags: tags
  properties: {
    tenantId: tenant().tenantId
    sku: { family: 'A', name: 'standard' }
    enableRbacAuthorization: true
    enablePurgeProtection: true
    softDeleteRetentionInDays: 90
    accessPolicies: []
    publicNetworkAccess: 'Enabled'
  }
}
resource plan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: 'plan-${stem}'
  location: location
  kind: 'linux'
  tags: tags
  sku: { name: 'B1', tier: 'Basic', capacity: 1 }
  properties: { reserved: true }
}
var environments = ['staging', 'production']
resource apps 'Microsoft.Web/sites@2023-12-01' = [for env in environments: {
  name: '${stem}-${env}'
  location: location
  kind: 'app,linux'
  tags: union(tags, { environment: env })
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    clientAffinityEnabled: false
    siteConfig: {
      linuxFxVersion: 'NODE|24-lts'
      appCommandLine: 'npm start'
      minTlsVersion: '1.2'
      scmMinTlsVersion: '1.2'
      ftpsState: 'Disabled'
      alwaysOn: true
      healthCheckPath: '/api/health'
      appSettings: concat([
        { name: 'SCM_DO_BUILD_DURING_DEPLOYMENT', value: 'false' }
        { name: 'NODE_ENV', value: 'production' }
      ], enableTelemetry ? [
        { name: 'APPLICATIONINSIGHTS_CONNECTION_STRING', value: insights.properties.ConnectionString }
      ] : [])
    }
  }
}]
resource scmPolicies 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2023-12-01' = [for (env, i) in environments: {
  parent: apps[i]
  name: 'scm'
  properties: { allow: false }
}]
resource ftpPolicies 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2023-12-01' = [for (env, i) in environments: {
  parent: apps[i]
  name: 'ftp'
  properties: { allow: false }
}]
output stagingName string = apps[0].name
output productionName string = apps[1].name
output vaultName string = vault.name
output insightsName string = insights.name
