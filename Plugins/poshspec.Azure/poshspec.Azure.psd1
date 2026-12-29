@{
    RootModule           = 'poshspec.Azure.psm1'
    ModuleVersion        = '1.0.0'
    GUID                 = 'd153a7a6-4a67-44c6-bcf3-267c7c7e97a9'
    Author               = 'Chris Hunt'
    Copyright            = '(c) Chris Hunt. All rights reserved.'
    Description          = 'poshspec plugin that tests Azure resources, using the Az modules'

    PowerShellVersion    = '7.4'
    CompatiblePSEditions = @('Core')
    # The Az modules are not listed, because no spec needs all of them. A keyword tells which one is missing.
    RequiredModules      = @(@{ ModuleName = 'poshspec'; ModuleVersion = '3.2.0' })

    FunctionsToExport    = @(
        'AzAksCluster'
        'AzAppServicePlan'
        'AzContainerRegistry'
        'AzCosmosDBAccount'
        'AzDisk'
        'AzFunctionApp'
        'AzKeyVault'
        'AzLoadBalancer'
        'AzNetworkInterface'
        'AzNetworkSecurityGroup'
        'AzOperationalInsightsWorkspace'
        'AzPublicIpAddress'
        'AzResource'
        'AzResourceGroup'
        'AzSqlDatabase'
        'AzSqlServer'
        'AzStorageAccount'
        'AzVirtualNetwork'
        'AzVM'
        'AzWebApp'
    )
    AliasesToExport      = @()
    CmdletsToExport      = @()
    VariablesToExport    = @()

    PrivateData          = @{
        PSData = @{
            Tags       = @('poshspec-plugin', 'poshspec', 'Pester', 'Azure', 'Az', 'Testing', 'Windows', 'Linux', 'PSEdition_Core')
            ProjectUri = 'https://github.com/cdhunt/poshspec'
        }
    }
}
