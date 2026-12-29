<#
.SYNOPSIS
    Test a hotfix.
.DESCRIPTION
    Test that a hotfix is installed.

    Without an operator the test passes if the hotfix is installed. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The hotfix ID, for example KB1112233.
.PARAMETER Property
    An optional property of the hotfix to test.
.EXAMPLE
    Hotfix KB3116900
.EXAMPLE
    Hotfix KB1112233 -NotExist
#>
function Hotfix {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Id')]
        [string]$Target,

        [Parameter(Position = 2)]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        Invoke-PoshspecTest -Keyword Hotfix -BoundParameters $PSBoundParameters -Getter {
            param($Bound)
            Get-HotFix -Id $Bound.Target -ErrorAction Stop
        }
    }
}
