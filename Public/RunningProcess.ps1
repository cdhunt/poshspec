<#
.SYNOPSIS
    Test a running process.
.DESCRIPTION
    Test that a process is running, or test one of its properties. Works on Windows and Linux. When several processes
    have the same name, -Be must hold for all of them.

    The name is not just Process, because PowerShell reserves that word at the start of a script block.

    Without an operator the test passes if the process is running. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the process, without .exe.
.PARAMETER Property
    An optional property of the process to test.
.EXAMPLE
    RunningProcess sshd
.EXAMPLE
    RunningProcess telnetd -NotExist
.EXAMPLE
    RunningProcess nginx WorkingSet64 -BeLessThan 500MB
#>
function RunningProcess {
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
        Invoke-PoshspecTest -Keyword RunningProcess -CrossPlatform -BoundParameters $PSBoundParameters -Getter {
            param($Bound)
            Get-Process -Name $Bound.Target -ErrorAction Stop
        }
    }
}
