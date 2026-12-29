<#
.SYNOPSIS
    Test a persistent volume claim in Kubernetes.
.DESCRIPTION
    Test that a persistent volume claim exists, or test one of its properties.

    Capacity is in bytes. GB in PowerShell is the same as Gi in Kubernetes.

    Without an operator the test passes if the claim, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the claim.
.PARAMETER Namespace
    The namespace of the claim.
.PARAMETER Property
    An optional property to test: Phase, Capacity, StorageClass, VolumeName, AccessModes, Name, Namespace, Labels and
    Annotations, or a path in the complete resource, such as Metadata.CreationTimestamp.
.PARAMETER Context
    The context in the kubeconfig file. Defaults to the current context.
.PARAMETER KubeConfig
    The path of the kubeconfig file. Defaults to $env:KUBECONFIG, or else ~/.kube/config.
.EXAMPLE
    KubePersistentVolumeClaim data shop
.EXAMPLE
    KubePersistentVolumeClaim data shop Phase -Be Bound
.EXAMPLE
    KubePersistentVolumeClaim data shop -NotExist
#>
function KubePersistentVolumeClaim {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Name')]
        [string]$Target,

        [Parameter(Mandatory, Position = 2)]
        [string]$Namespace,

        [Parameter(Position = 3)]
        [string]$Property,

        [string]$Context,

        [string]$KubeConfig
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end { Invoke-KubeTest -Keyword KubePersistentVolumeClaim -BoundParameters $PSBoundParameters }
}
