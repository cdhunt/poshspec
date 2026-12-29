<#
.SYNOPSIS
    Test an ingress in Kubernetes.
.DESCRIPTION
    Test that an ingress exists, or test one of its properties.

    Without an operator the test passes if the ingress, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the ingress.
.PARAMETER Namespace
    The namespace of the ingress.
.PARAMETER Property
    An optional property to test: ClassName, Hosts, TlsHosts, Address, Name, Namespace, Labels and Annotations, or a
    path in the complete resource, such as Metadata.CreationTimestamp.
.PARAMETER Context
    The context in the kubeconfig file. Defaults to the current context.
.PARAMETER KubeConfig
    The path of the kubeconfig file. Defaults to $env:KUBECONFIG, or else ~/.kube/config.
.EXAMPLE
    KubeIngress web shop
.EXAMPLE
    KubeIngress web shop Hosts -Be shop.example.com
.EXAMPLE
    KubeIngress web shop -NotExist
#>
function KubeIngress {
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
    end { Invoke-KubeTest -Keyword KubeIngress -BoundParameters $PSBoundParameters }
}
