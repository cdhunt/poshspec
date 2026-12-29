<#
.SYNOPSIS
    Test a namespace in Kubernetes.
.DESCRIPTION
    Test that a namespace exists, or test one of its properties.

    Without an operator the test passes if the namespace, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the namespace.
.PARAMETER Property
    An optional property to test: Phase, Name, Namespace, Labels and Annotations, or a path in the complete resource,
    such as Metadata.CreationTimestamp.
.PARAMETER Context
    The context in the kubeconfig file. Defaults to the current context.
.PARAMETER KubeConfig
    The path of the kubeconfig file. Defaults to $env:KUBECONFIG, or else ~/.kube/config.
.EXAMPLE
    KubeNamespace shop
.EXAMPLE
    KubeNamespace shop Phase -Be Active
.EXAMPLE
    KubeNamespace shop -NotExist
#>
function KubeNamespace {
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
    end { Invoke-KubeTest -Keyword KubeNamespace -BoundParameters $PSBoundParameters }
}
