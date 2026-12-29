<#
.SYNOPSIS
    Test a service in Kubernetes.
.DESCRIPTION
    Test that a service exists, or test one of its properties.

    Without an operator the test passes if the service, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the service.
.PARAMETER Namespace
    The namespace of the service.
.PARAMETER Property
    An optional property to test: Type, ClusterIP, Ports, Selector, Address, Name, Namespace, Labels and Annotations,
    or a path in the complete resource, such as Metadata.CreationTimestamp.
.PARAMETER Context
    The context in the kubeconfig file. Defaults to the current context.
.PARAMETER KubeConfig
    The path of the kubeconfig file. Defaults to $env:KUBECONFIG, or else ~/.kube/config.
.EXAMPLE
    KubeService web shop
.EXAMPLE
    KubeService web shop Ports -Be 80
.EXAMPLE
    KubeService web shop -NotExist
#>
function KubeService {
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
    end { Invoke-KubeTest -Keyword KubeService -BoundParameters $PSBoundParameters }
}
