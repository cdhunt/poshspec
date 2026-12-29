<#
.SYNOPSIS
    Test a storage account in Azure.
.DESCRIPTION
    Test that a storage account exists, or test a property of the output of Get-AzStorageAccount. Needs the module Az.Storage.

    Without an operator the test passes if the storage account, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the storage account.
.PARAMETER ResourceGroupName
    The resource group of the storage account.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzStorageAccount stprod rg-prod
.EXAMPLE
    AzStorageAccount stprod rg-prod EnableHttpsTrafficOnly -Be $true
.EXAMPLE
    AzStorageAccount stprod rg-prod -NotExist
#>
function AzStorageAccount {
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
        Invoke-AzureTest -Keyword AzStorageAccount -Module Az.Storage -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
