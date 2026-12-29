<#
.SYNOPSIS
    Test a deployment in Kubernetes.
.DESCRIPTION
    Test that a deployment exists, or test one of its properties.

    Ready is $true when all replicas run the newest version and are available, like in kubectl rollout status.

    Without an operator the test passes if the deployment, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the deployment.
.PARAMETER Namespace
    The namespace of the deployment.
.PARAMETER Property
    An optional property to test: Ready, Replicas, ReadyReplicas, UpdatedReplicas, AvailableReplicas, Images, Name,
    Namespace, Labels and Annotations, or a path in the complete resource, such as Metadata.CreationTimestamp.
.PARAMETER Context
    The context in the kubeconfig file. Defaults to the current context.
.PARAMETER KubeConfig
    The path of the kubeconfig file. Defaults to $env:KUBECONFIG, or else ~/.kube/config.
.EXAMPLE
    KubeDeployment web shop
.EXAMPLE
    KubeDeployment web shop Ready -Be $true
.EXAMPLE
    KubeDeployment web shop -NotExist
#>
function KubeDeployment {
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
    end { Invoke-KubeTest -Keyword KubeDeployment -BoundParameters $PSBoundParameters }
}
