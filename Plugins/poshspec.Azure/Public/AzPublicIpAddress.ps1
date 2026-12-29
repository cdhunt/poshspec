<#
.SYNOPSIS
    Test a public IP address in Azure.
.DESCRIPTION
    Test that a public IP address exists, or test a property of the output of Get-AzPublicIpAddress. Needs the module Az.Network.

    Without an operator the test passes if the public IP address, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the public IP address.
.PARAMETER ResourceGroupName
    The resource group of the public IP address.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzPublicIpAddress pip-web rg-prod
.EXAMPLE
    AzPublicIpAddress pip-web rg-prod PublicIpAllocationMethod -Be Static
.EXAMPLE
    AzPublicIpAddress pip-web rg-prod -NotExist
#>
function AzPublicIpAddress {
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
        Invoke-AzureTest -Keyword AzPublicIpAddress -Module Az.Network -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
