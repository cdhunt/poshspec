<#
.SYNOPSIS
    Test a daemon set in Kubernetes.
.DESCRIPTION
    Test that a daemon set exists, or test one of its properties.

    Ready is $true when the newest version is available on every node that should have it.

    Without an operator the test passes if the daemon set, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the daemon set.
.PARAMETER Namespace
    The namespace of the daemon set.
.PARAMETER Property
    An optional property to test: Ready, Replicas, ReadyReplicas, UpdatedReplicas, AvailableReplicas, Images, Name,
    Namespace, Labels and Annotations, or a path in the complete resource, such as Metadata.CreationTimestamp.
.PARAMETER Context
    The context in the kubeconfig file. Defaults to the current context.
.PARAMETER KubeConfig
    The path of the kubeconfig file. Defaults to $env:KUBECONFIG, or else ~/.kube/config.
.EXAMPLE
    KubeDaemonSet agent shop
.EXAMPLE
    KubeDaemonSet agent shop Ready -Be $true
.EXAMPLE
    KubeDaemonSet agent shop -NotExist
#>
function KubeDaemonSet {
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
    end { Invoke-KubeTest -Keyword KubeDaemonSet -BoundParameters $PSBoundParameters }
}
