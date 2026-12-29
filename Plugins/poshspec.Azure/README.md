# poshspec.Azure

A [poshspec](https://github.com/cdhunt/poshspec) plugin that tests Azure resources with the `Get-Az*` commands of the Az modules, on Windows and Linux.

```powershell
Install-PSResource poshspec.Azure
```

Connect to Azure first, for example with `Connect-AzAccount`. The tests use the current subscription.

```powershell
Import-Module poshspec.Azure

Describe 'Production' {
    AzResourceGroup rg-prod Location -Be westeurope
    AzVM web01 rg-prod PowerState -Be 'VM running'
    AzStorageAccount stprod rg-prod EnableHttpsTrafficOnly -Be $true
    AzSqlDatabase orders sql-prod rg-prod Status -Be Online
    AzPublicIpAddress pip-old rg-prod -NotExist
}
```

## Syntax

```text
<Keyword> <Name> <ResourceGroupName> [<Property>] [operator] [-Because <reason>]
```

The [operators](https://github.com/cdhunt/poshspec/blob/main/docs/writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`. Without one, the test passes if the resource or property exists.

A property is one from the output of the command, or a path such as `Sku.Name`. To see them, run for example `Get-AzDisk disk-data rg-prod | Format-List *`.

## Keywords

Each keyword is the name of the command without `Get-`. Install only the Az modules that you need. A test tells you if one is missing.

| Keyword | Tests | Module |
|---|---|---|
| `AzAksCluster` | Kubernetes (AKS) cluster | Az.Aks |
| `AzAppServicePlan` | App Service plan | Az.Websites |
| `AzContainerRegistry` | Container registry | Az.ContainerRegistry |
| `AzCosmosDBAccount` | Cosmos DB account | Az.CosmosDB |
| `AzDisk` | Managed disk | Az.Compute |
| `AzFunctionApp` | Function app | Az.Functions |
| `AzKeyVault` | Key vault | Az.KeyVault |
| `AzLoadBalancer` | Load balancer | Az.Network |
| `AzNetworkInterface` | Network interface | Az.Network |
| `AzNetworkSecurityGroup` | Network security group | Az.Network |
| `AzOperationalInsightsWorkspace` | Log Analytics workspace | Az.OperationalInsights |
| `AzPublicIpAddress` | Public IP address | Az.Network |
| `AzResource` | Any other resource, optionally with `-ResourceType` | Az.Resources |
| `AzResourceGroup` | Resource group. It has no `ResourceGroupName` parameter. | Az.Resources |
| `AzSqlDatabase` | Azure SQL database: `AzSqlDatabase <Name> <ServerName> <ResourceGroupName>` | Az.Sql |
| `AzSqlServer` | Azure SQL server | Az.Sql |
| `AzStorageAccount` | Storage account | Az.Storage |
| `AzVirtualNetwork` | Virtual network | Az.Network |
| `AzVM` | Virtual machine, with the extra property `PowerState` | Az.Compute |
| `AzWebApp` | Web app | Az.Websites |

## Notes

- `-NotExist` passes only if Azure answers that the resource, or its resource group, does not exist. It fails if you are not connected, may not read the resource, or use a wrong subscription. Only for `AzKeyVault` and `AzAppServicePlan`, a subscription that does not exist also counts as missing, because the Az commands do not report it.
- `AzResource` searches a list. Azure leaves out resources that you may not read, so there `-NotExist` can also mean "not visible to you".
- `AzWebApp` also reads the app settings and connection strings, so the account needs permission for that.
