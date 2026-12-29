<#
.SYNOPSIS
    Test a function app in Azure.
.DESCRIPTION
    Test that a function app exists, or test a property of the output of Get-AzFunctionApp. Needs the module Az.Functions.

    Without an operator the test passes if the function app, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the function app.
.PARAMETER ResourceGroupName
    The resource group of the function app.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzFunctionApp func-orders rg-prod
.EXAMPLE
    AzFunctionApp func-orders rg-prod State -Be Running
.EXAMPLE
    AzFunctionApp func-orders rg-prod -NotExist
#>
function AzFunctionApp {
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
        Invoke-AzureTest -Keyword AzFunctionApp -Module Az.Functions -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
