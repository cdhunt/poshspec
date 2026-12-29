<#
.SYNOPSIS
    Test a stateful set in Kubernetes.
.DESCRIPTION
    Test that a stateful set exists, or test one of its properties.

    Ready is $true when all replicas are ready and updated, except those held back by the update strategy.

    Without an operator the test passes if the stateful set, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the stateful set.
.PARAMETER Namespace
    The namespace of the stateful set.
.PARAMETER Property
    An optional property to test: Ready, Replicas, ReadyReplicas, UpdatedReplicas, Images, Name, Namespace, Labels and
    Annotations, or a path in the complete resource, such as Metadata.CreationTimestamp.
.PARAMETER Context
    The context in the kubeconfig file. Defaults to the current context.
.PARAMETER KubeConfig
    The path of the kubeconfig file. Defaults to $env:KUBECONFIG, or else ~/.kube/config.
.EXAMPLE
    KubeStatefulSet db shop
.EXAMPLE
    KubeStatefulSet db shop ReadyReplicas -Be 1
.EXAMPLE
    KubeStatefulSet db shop -NotExist
#>
function KubeStatefulSet {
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
    end { Invoke-KubeTest -Keyword KubeStatefulSet -BoundParameters $PSBoundParameters }
}
