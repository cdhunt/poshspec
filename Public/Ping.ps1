<#
.SYNOPSIS
    Test that a computer answers a ping.
.DESCRIPTION
    Test that a computer answers a ping, or test a property of the reply. Works on Windows and Linux.

    Without an operator the test passes if the computer answers. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan and -BeLessThan. Without a property they compare PingSucceeded. Add -Because to give a reason.

    A name that cannot be resolved fails the test, also with PingSucceeded -Be $false.
.PARAMETER Target
    The DNS name or IP address of the computer.
.PARAMETER Property
    The property to test: PingSucceeded (default), Status, Address or Latency, in milliseconds. Address and Latency
    exist only if the computer answers.
.EXAMPLE
    Ping localhost
.EXAMPLE
    Ping localhost Latency -BeLessThan 50
.EXAMPLE
    Ping 192.0.2.1 PingSucceeded -Be $false
#>
function Ping {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('ComputerName')]
        [string]$Target,

        [Parameter(Position = 2)]
        [ValidateSet('PingSucceeded', 'Status', 'Address', 'Latency')]
        [string]$Property = 'PingSucceeded'
    )
    dynamicparam { Get-PoshspecOperatorParameter }
    end {
        $bound = @{ Property = $Property }
        foreach ($key in $PSBoundParameters.Keys) { $bound[$key] = $PSBoundParameters[$key] }
        # PingSucceeded always exists, so testing only that would pass for a computer that does not answer.
        if ($Property -eq 'PingSucceeded' -and -not (Get-PoshspecOperator -BoundParameters $bound)) { $bound.Be = $true }

        Invoke-PoshspecTest -Keyword Ping -CrossPlatform -BoundParameters $bound -Getter {
            param($Bound)
            Get-PoshspecPing -ComputerName $Bound.Target
        }
    }
}
