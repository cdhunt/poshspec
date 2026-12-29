<#
.SYNOPSIS
    Test an App Service plan in Azure.
.DESCRIPTION
    Test that an App Service plan exists, or test a property of the output of Get-AzAppServicePlan. Needs the module Az.Websites.

    Without an operator the test passes if the plan, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the plan.
.PARAMETER ResourceGroupName
    The resource group of the plan.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzAppServicePlan plan-web rg-prod
.EXAMPLE
    AzAppServicePlan plan-web rg-prod Sku.Tier -Be Standard
.EXAMPLE
    AzAppServicePlan plan-web rg-prod -NotExist
#>
function AzAppServicePlan {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Name')]
        [string]$Target,

        [Parameter(Mandatory, Position = 2)]
        [string]$ResourceGroupName,

        [Parameter(Position = 3)]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        Invoke-AzureTest -Keyword AzAppServicePlan -Module Az.Websites -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
