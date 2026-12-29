<#
.SYNOPSIS
    Test a network interface in Azure.
.DESCRIPTION
    Test that a network interface exists, or test a property of the output of Get-AzNetworkInterface. Needs the module Az.Network.

    Without an operator the test passes if the network interface, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the network interface.
.PARAMETER ResourceGroupName
    The resource group of the network interface.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzNetworkInterface nic-web01 rg-prod
.EXAMPLE
    AzNetworkInterface nic-web01 rg-prod EnableIPForwarding -Be $false
.EXAMPLE
    AzNetworkInterface nic-web01 rg-prod -NotExist
#>
function AzNetworkInterface {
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
        Invoke-AzureTest -Keyword AzNetworkInterface -Module Az.Network -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
