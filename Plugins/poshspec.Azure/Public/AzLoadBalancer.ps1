<#
.SYNOPSIS
    Test a load balancer in Azure.
.DESCRIPTION
    Test that a load balancer exists, or test a property of the output of Get-AzLoadBalancer. Needs the module Az.Network.

    Without an operator the test passes if the load balancer, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the load balancer.
.PARAMETER ResourceGroupName
    The resource group of the load balancer.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzLoadBalancer lb-web rg-prod
.EXAMPLE
    AzLoadBalancer lb-web rg-prod Sku.Name -Be Standard
.EXAMPLE
    AzLoadBalancer lb-web rg-prod -NotExist
#>
function AzLoadBalancer {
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
        Invoke-AzureTest -Keyword AzLoadBalancer -Module Az.Network -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
