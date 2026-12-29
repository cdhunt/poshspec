<#
.SYNOPSIS
    Test a TCP port.
.DESCRIPTION
    Test a property of the Test-NetConnection result for a TCP port.

    Linux does not have Test-NetConnection. There, Test-Connection is used, and only the properties TcpTestSucceeded,
    PingSucceeded, ComputerName, RemoteAddress and RemotePort are available.

    Without an operator the test passes if the result has the property. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan and -BeLessThan. Add -Because to give a reason.
.PARAMETER Target
    The DNS name or IP address of the computer.
.PARAMETER Qualifier
    The TCP port number.
.PARAMETER Property
    The property of the result to test.
.EXAMPLE
    TcpPort localhost 80 TcpTestSucceeded -Be $true
.EXAMPLE
    TcpPort localhost 80 PingSucceeded -Be $true
#>
function TcpPort {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('ComputerName')]
        [string]$Target,

        [Parameter(Mandatory, Position = 2)]
        [Alias('Port')]
        [string]$Qualifier,

        [Parameter(Mandatory, Position = 3)]
        [ValidateSet('AllNameResolutionResults', 'BasicNameResolution', 'ComputerName', 'Detailed', 'DNSOnlyRecords', 'InterfaceAlias',
            'InterfaceDescription', 'InterfaceIndex', 'IsAdmin', 'LLMNRNetbiosRecords', 'MatchingIPsecRules', 'NameResolutionSucceeded',
            'NetAdapter', 'NetRoute', 'NetworkIsolationContext', 'PingReplyDetails', 'PingSucceeded', 'RemoteAddress', 'RemotePort',
            'SourceAddress', 'TcpClientSocket', 'TcpTestSucceeded', 'TraceRoute')]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter }
    end {
        Invoke-PoshspecTest -Keyword TcpPort -CrossPlatform -BoundParameters $PSBoundParameters -Getter {
            param($Bound)
            if (-not $IsWindows) {
                return Get-PoshspecTcpConnection -ComputerName $Bound.Target -Port $Bound.Qualifier -Property $Bound.Property
            }

            $ProgressPreference = 'SilentlyContinue'
            $test = @{ ComputerName = $Bound.Target }
            # With a port, Test-NetConnection only sends a ping if the port is closed.
            if ($Bound.Property -notin 'PingSucceeded', 'PingReplyDetails') { $test.Port = $Bound.Qualifier }
            Test-NetConnection @test -WarningAction SilentlyContinue -ErrorAction Stop
        }
    }
}
