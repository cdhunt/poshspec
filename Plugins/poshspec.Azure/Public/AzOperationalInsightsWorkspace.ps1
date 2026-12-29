<#
.SYNOPSIS
    Test a Log Analytics workspace in Azure.
.DESCRIPTION
    Test that a Log Analytics workspace exists, or test a property of the output of Get-AzOperationalInsightsWorkspace. Needs the module Az.OperationalInsights.

    Without an operator the test passes if the workspace, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the workspace.
.PARAMETER ResourceGroupName
    The resource group of the workspace.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzOperationalInsightsWorkspace log-prod rg-prod
.EXAMPLE
    AzOperationalInsightsWorkspace log-prod rg-prod RetentionInDays -BeGreaterThan 89
.EXAMPLE
    AzOperationalInsightsWorkspace log-prod rg-prod -NotExist
#>
function AzOperationalInsightsWorkspace {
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
        Invoke-AzureTest -Keyword AzOperationalInsightsWorkspace -Module Az.OperationalInsights -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
