<#
.SYNOPSIS
    Test a secret in Kubernetes.
.DESCRIPTION
    Test that a secret exists, or test one of its properties.

    The values are never read into the test, because a failing test would show them. Test the names in Keys instead.

    Without an operator the test passes if the secret, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the secret.
.PARAMETER Namespace
    The namespace of the secret.
.PARAMETER Property
    An optional property to test: Type, Keys, Immutable, Name, Namespace, Labels and Annotations.
.PARAMETER Context
    The context in the kubeconfig file. Defaults to the current context.
.PARAMETER KubeConfig
    The path of the kubeconfig file. Defaults to $env:KUBECONFIG, or else ~/.kube/config.
.EXAMPLE
    KubeSecret web-tls shop
.EXAMPLE
    KubeSecret web-tls shop Keys -Match '^tls\.crt$'
.EXAMPLE
    KubeSecret web-tls shop -NotExist
#>
function KubeSecret {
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
    end { Invoke-KubeTest -Keyword KubeSecret -BoundParameters $PSBoundParameters }
}
