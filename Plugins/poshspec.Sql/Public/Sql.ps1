<#
.SYNOPSIS
    Test a connection to SQL Server.
.DESCRIPTION
    Open a connection to a SQL Server, and optionally test one of its properties. It does not run a query. Works on
    Windows and Linux.

    Without an operator the test passes if the connection opens. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan and -BeLessThan. Without a property they compare State. Add -Because to give a reason.

    If the connection does not open, the test always fails, with the error of SQL Server. The connection string is not
    shown in the test name, because it can contain a password.
.PARAMETER Target
    The name of the server. Include the instance or the port if needed: server60\reporting or 'server60,1433'.
    A comma needs the quotes.
.PARAMETER ConnectionString
    The connection string. The default uses the account that runs the test. Without a Data Source, Target is used.
.PARAMETER Property
    The property of the connection to test. Defaults to State.
.PARAMETER Credential
    A SQL Server login. Use this to keep the password out of the connection string.
.EXAMPLE
    Sql server60
.EXAMPLE
    Sql server60 'Integrated Security=SSPI;Initial Catalog=ReportingDB' Database -Be ReportingDB
.EXAMPLE
    Sql server60 -Property ServerVersion -Match '^16\.'
#>
function Sql {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('ComputerName')]
        [string]$Target,

        [Parameter(Position = 2)]
        [string]$ConnectionString,

        [Parameter(Position = 3)]
        [ValidateSet('ClientConnectionId', 'ConnectionTimeout', 'Database', 'DataSource', 'PacketSize', 'ServerVersion', 'State',
            'WorkstationId')]
        [string]$Property,

        [pscredential]$Credential
    )
    dynamicparam { Get-PoshspecOperatorParameter }
    end {
        # The connection string can point to another server than Target. Show both then.
        $name = $Target
        try {
            $source = [System.Data.SqlClient.SqlConnectionStringBuilder]::new($ConnectionString).DataSource
            if ($source -and $source -ne $Target) { $name = "$Target ($source)" }
        }
        catch { Write-Debug 'The connection string is not valid. The test reports that when it runs.' }

        Invoke-PoshspecTest -Keyword Sql -CrossPlatform -BoundParameters $PSBoundParameters -DefaultProperty State -FriendlyName $name -Getter {
            param($Bound)
            Get-SqlConnectionInfo -Server $Bound.Target -ConnectionString $Bound.ConnectionString -Credential $Bound.Credential
        }
    }
}
