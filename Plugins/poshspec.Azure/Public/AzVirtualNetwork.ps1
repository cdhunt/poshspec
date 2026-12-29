<#
.SYNOPSIS
    Test a virtual network in Azure.
.DESCRIPTION
    Test that a virtual network exists, or test a property of the output of Get-AzVirtualNetwork. Needs the module Az.Network.

    Without an operator the test passes if the virtual network, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the virtual network.
.PARAMETER ResourceGroupName
    The resource group of the virtual network.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzVirtualNetwork vnet-prod rg-prod
.EXAMPLE
    AzVirtualNetwork vnet-prod rg-prod AddressSpace.AddressPrefixes -Be 10.0.0.0/16
.EXAMPLE
    AzVirtualNetwork vnet-prod rg-prod -NotExist
#>
function AzVirtualNetwork {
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
        Invoke-AzureTest -Keyword AzVirtualNetwork -Module Az.Network -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
