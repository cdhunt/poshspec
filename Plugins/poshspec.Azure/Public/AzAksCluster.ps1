<#
.SYNOPSIS
    Test a Kubernetes (AKS) cluster in Azure.
.DESCRIPTION
    Test that a Kubernetes (AKS) cluster exists, or test a property of the output of Get-AzAksCluster. Needs the module Az.Aks.

    Without an operator the test passes if the cluster, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the cluster.
.PARAMETER ResourceGroupName
    The resource group of the cluster.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzAksCluster aks-prod rg-prod
.EXAMPLE
    AzAksCluster aks-prod rg-prod KubernetesVersion -Match '^1\.'
.EXAMPLE
    AzAksCluster aks-prod rg-prod -NotExist
#>
function AzAksCluster {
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
        Invoke-AzureTest -Keyword AzAksCluster -Module Az.Aks -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
