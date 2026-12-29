<#
.SYNOPSIS
    Test any resource in Azure.
.DESCRIPTION
    Test that a resource exists, or test a property of the output of Get-AzResource. Use it for resources that have no
    keyword of their own. Needs the module Az.Resources.

    Without an operator the test passes if the resource, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the resource.
.PARAMETER ResourceGroupName
    The resource group of the resource.
.PARAMETER Property
    An optional property to test. The settings of the resource are in Properties, such as Properties.provisioningState.
.PARAMETER ResourceType
    The type of the resource. Use it when resources of different types have the same name.
.EXAMPLE
    AzResource sb-orders rg-prod
.EXAMPLE
    AzResource sb-orders rg-prod Properties.minimumTlsVersion -ResourceType Microsoft.ServiceBus/namespaces -Be 1.2
#>
function AzResource {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Name')]
        [string]$Target,

        [Parameter(Mandatory, Position = 2)]
        [string]$ResourceGroupName,

        [Parameter(Position = 3)]
        [string]$Property,

        [string]$ResourceType
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        $parameters = @{ Name = $Target; ResourceGroupName = $ResourceGroupName; ExpandProperties = $true }
        if ($ResourceType) { $parameters.ResourceType = $ResourceType }
        Invoke-AzureTest -Keyword AzResource -Module Az.Resources -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters $parameters
    }
}
