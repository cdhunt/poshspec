<#
.SYNOPSIS
    Test a container registry in Azure.
.DESCRIPTION
    Test that a container registry exists, or test a property of the output of Get-AzContainerRegistry. Needs the module Az.ContainerRegistry.

    Without an operator the test passes if the registry, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the registry.
.PARAMETER ResourceGroupName
    The resource group of the registry.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzContainerRegistry crprod rg-prod
.EXAMPLE
    AzContainerRegistry crprod rg-prod AdminUserEnabled -Be $false
.EXAMPLE
    AzContainerRegistry crprod rg-prod -NotExist
#>
function AzContainerRegistry {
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
        Invoke-AzureTest -Keyword AzContainerRegistry -Module Az.ContainerRegistry -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
