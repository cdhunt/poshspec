<#
.SYNOPSIS
    Test a pod in Kubernetes.
.DESCRIPTION
    Test that a pod exists, or test one of its properties.

    Without an operator the test passes if the pod, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the pod.
.PARAMETER Namespace
    The namespace of the pod.
.PARAMETER Property
    An optional property to test: Phase, Ready, RestartCount, Images, NodeName, PodIP, Name, Namespace, Labels and
    Annotations, or a path in the complete resource, such as Metadata.CreationTimestamp.
.PARAMETER Context
    The context in the kubeconfig file. Defaults to the current context.
.PARAMETER KubeConfig
    The path of the kubeconfig file. Defaults to $env:KUBECONFIG, or else ~/.kube/config.
.EXAMPLE
    KubePod db-0 shop
.EXAMPLE
    KubePod db-0 shop RestartCount -BeLessThan 3
.EXAMPLE
    KubePod db-0 shop -NotExist
#>
function KubePod {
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
    end { Invoke-KubeTest -Keyword KubePod -BoundParameters $PSBoundParameters }
}
