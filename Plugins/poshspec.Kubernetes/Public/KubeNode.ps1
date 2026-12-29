<#
.SYNOPSIS
    Test a node in Kubernetes.
.DESCRIPTION
    Test that a node exists, or test one of its properties.

    Without an operator the test passes if the node, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the node.
.PARAMETER Property
    An optional property to test: Ready, Schedulable, KubeletVersion, OSImage, Architecture, Name, Namespace, Labels
    and Annotations, or a path in the complete resource, such as Metadata.CreationTimestamp.
.PARAMETER Context
    The context in the kubeconfig file. Defaults to the current context.
.PARAMETER KubeConfig
    The path of the kubeconfig file. Defaults to $env:KUBECONFIG, or else ~/.kube/config.
.EXAMPLE
    KubeNode node01
.EXAMPLE
    KubeNode node01 Ready -Be $true
.EXAMPLE
    KubeNode node01 -NotExist
#>
function KubeNode {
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
    end { Invoke-KubeTest -Keyword KubeNode -BoundParameters $PSBoundParameters }
}
