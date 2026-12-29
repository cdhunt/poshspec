<#
.SYNOPSIS
    Test a network security group in Azure.
.DESCRIPTION
    Test that a network security group exists, or test a property of the output of Get-AzNetworkSecurityGroup. Needs the module Az.Network.

    Without an operator the test passes if the network security group, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the network security group.
.PARAMETER ResourceGroupName
    The resource group of the network security group.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzNetworkSecurityGroup nsg-web rg-prod
.EXAMPLE
    AzNetworkSecurityGroup nsg-web rg-prod SecurityRules.Name -Match AllowHttps
.EXAMPLE
    AzNetworkSecurityGroup nsg-web rg-prod -NotExist
#>
function AzNetworkSecurityGroup {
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
        Invoke-AzureTest -Keyword AzNetworkSecurityGroup -Module Az.Network -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
