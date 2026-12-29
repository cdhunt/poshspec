<#
.SYNOPSIS
    Test a job in Kubernetes.
.DESCRIPTION
    Test that a job exists, or test one of its properties.

    Without an operator the test passes if the job, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the job.
.PARAMETER Namespace
    The namespace of the job.
.PARAMETER Property
    An optional property to test: Complete, Failed, Active, Succeeded, Images, Name, Namespace, Labels and
    Annotations, or a path in the complete resource, such as Metadata.CreationTimestamp.
.PARAMETER Context
    The context in the kubeconfig file. Defaults to the current context.
.PARAMETER KubeConfig
    The path of the kubeconfig file. Defaults to $env:KUBECONFIG, or else ~/.kube/config.
.EXAMPLE
    KubeJob migrate shop
.EXAMPLE
    KubeJob migrate shop Complete -Be $true
.EXAMPLE
    KubeJob migrate shop -NotExist
#>
function KubeJob {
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
    end { Invoke-KubeTest -Keyword KubeJob -BoundParameters $PSBoundParameters }
}
