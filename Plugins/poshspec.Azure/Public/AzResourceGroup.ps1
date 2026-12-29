<#
.SYNOPSIS
    Test a resource group in Azure.
.DESCRIPTION
    Test that a resource group exists, or test a property of the output of Get-AzResourceGroup. Needs the module
    Az.Resources.

    Without an operator the test passes if the resource group, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the resource group.
.PARAMETER Property
    An optional property to test. It can be a path, such as Tags.environment.
.EXAMPLE
    AzResourceGroup rg-prod
.EXAMPLE
    AzResourceGroup rg-prod Location -Be westeurope
.EXAMPLE
    AzResourceGroup rg-old -NotExist
#>
function AzResourceGroup {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Name')]
        [string]$Target,

        [Parameter(Position = 2)]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        Invoke-AzureTest -Keyword AzResourceGroup -Module Az.Resources -BoundParameters $PSBoundParameters -Path $Target -Parameters @{
            Name = $Target
        } -Getter { param($Bound) Get-AzureResourceGroup $Bound.Azure }
    }
}
