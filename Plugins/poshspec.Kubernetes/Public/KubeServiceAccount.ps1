<#
.SYNOPSIS
    Test a service account in Kubernetes.
.DESCRIPTION
    Test that a service account exists, or test one of its properties.

    Without an operator the test passes if the service account, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the service account.
.PARAMETER Namespace
    The namespace of the service account.
.PARAMETER Property
    An optional property to test: Name, Namespace, Labels and Annotations, or a path in the complete resource, such as
    Metadata.CreationTimestamp.
.PARAMETER Context
    The context in the kubeconfig file. Defaults to the current context.
.PARAMETER KubeConfig
    The path of the kubeconfig file. Defaults to $env:KUBECONFIG, or else ~/.kube/config.
.EXAMPLE
    KubeServiceAccount web shop
.EXAMPLE
    KubeServiceAccount web shop Labels.app -Be web
.EXAMPLE
    KubeServiceAccount web shop -NotExist
#>
function KubeServiceAccount {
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
    end { Invoke-KubeTest -Keyword KubeServiceAccount -BoundParameters $PSBoundParameters }
}
