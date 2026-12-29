<#
.SYNOPSIS
    Test a web app in Azure.
.DESCRIPTION
    Test that a web app exists, or test a property of the output of Get-AzWebApp. Needs the module Az.Websites.

    Without an operator the test passes if the web app, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the web app.
.PARAMETER ResourceGroupName
    The resource group of the web app.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzWebApp app-web rg-prod
.EXAMPLE
    AzWebApp app-web rg-prod State -Be Running
.EXAMPLE
    AzWebApp app-web rg-prod -NotExist
#>
function AzWebApp {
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
        Invoke-AzureTest -Keyword AzWebApp -Module Az.Websites -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
