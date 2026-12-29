<#
.SYNOPSIS
    Test a persistent volume in Kubernetes.
.DESCRIPTION
    Test that a persistent volume exists, or test one of its properties.

    Capacity is in bytes. GB in PowerShell is the same as Gi in Kubernetes.

    Without an operator the test passes if the persistent volume, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the persistent volume.
.PARAMETER Property
    An optional property to test: Phase, Capacity, StorageClass, ReclaimPolicy, AccessModes, Name, Namespace, Labels
    and Annotations, or a path in the complete resource, such as Metadata.CreationTimestamp.
.PARAMETER Context
    The context in the kubeconfig file. Defaults to the current context.
.PARAMETER KubeConfig
    The path of the kubeconfig file. Defaults to $env:KUBECONFIG, or else ~/.kube/config.
.EXAMPLE
    KubePersistentVolume pv-data
.EXAMPLE
    KubePersistentVolume pv-data ReclaimPolicy -Be Retain
.EXAMPLE
    KubePersistentVolume pv-data -NotExist
#>
function KubePersistentVolume {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Name')]
        [string]$Target,

        [Parameter(Position = 2)]
        [string]$Property,

        [string]$Context,

        [string]$KubeConfig
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end { Invoke-KubeTest -Keyword KubePersistentVolume -BoundParameters $PSBoundParameters }
}
