<#
.SYNOPSIS
    Test an Azure SQL database.
.DESCRIPTION
    Test that a database exists, or test a property of the output of Get-AzSqlDatabase. Needs the module Az.Sql.

    Without an operator the test passes if the database, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the database.
.PARAMETER ServerName
    The name of the server, without .database.windows.net.
.PARAMETER ResourceGroupName
    The resource group of the server.
.PARAMETER Property
    An optional property to test.
.EXAMPLE
    AzSqlDatabase orders sql-prod rg-prod
.EXAMPLE
    AzSqlDatabase orders sql-prod rg-prod Status -Be Online
#>
function AzSqlDatabase {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Name')]
        [string]$Target,

        [Parameter(Mandatory, Position = 2)]
        [string]$ServerName,

        [Parameter(Mandatory, Position = 3)]
        [string]$ResourceGroupName,

        [Parameter(Position = 4)]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        Invoke-AzureTest -Keyword AzSqlDatabase -Module Az.Sql -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $ServerName, $Target -Parameters @{
            DatabaseName      = $Target
            ServerName        = $ServerName
            ResourceGroupName = $ResourceGroupName
        }
    }
}
