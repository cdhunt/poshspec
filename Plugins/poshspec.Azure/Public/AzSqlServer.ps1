<#
.SYNOPSIS
    Test an Azure SQL server in Azure.
.DESCRIPTION
    Test that an Azure SQL server exists, or test a property of the output of Get-AzSqlServer. Needs the module Az.Sql.

    Without an operator the test passes if the server, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the server.
.PARAMETER ResourceGroupName
    The resource group of the server.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzSqlServer sql-prod rg-prod
.EXAMPLE
    AzSqlServer sql-prod rg-prod MinimalTlsVersion -Be 1.2
.EXAMPLE
    AzSqlServer sql-prod rg-prod -NotExist
#>
function AzSqlServer {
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
        Invoke-AzureTest -Keyword AzSqlServer -Module Az.Sql -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            ServerName        = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
