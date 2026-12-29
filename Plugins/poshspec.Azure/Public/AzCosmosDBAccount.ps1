<#
.SYNOPSIS
    Test a Cosmos DB account in Azure.
.DESCRIPTION
    Test that a Cosmos DB account exists, or test a property of the output of Get-AzCosmosDBAccount. Needs the module Az.CosmosDB.

    Without an operator the test passes if the account, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the account.
.PARAMETER ResourceGroupName
    The resource group of the account.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzCosmosDBAccount cosmos-prod rg-prod
.EXAMPLE
    AzCosmosDBAccount cosmos-prod rg-prod EnableAutomaticFailover -Be $true
.EXAMPLE
    AzCosmosDBAccount cosmos-prod rg-prod -NotExist
#>
function AzCosmosDBAccount {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Name')]
        [string]$Target,

        [Parameter(Mandatory, Position = 2)]
        [string]$ResourceGroupName,

        [Parameter(Position = 3)]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        Invoke-AzureTest -Keyword AzCosmosDBAccount -Module Az.CosmosDB -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
