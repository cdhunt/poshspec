<#
.SYNOPSIS
    Test a service.
.DESCRIPTION
    Test that a service exists, or test one of its properties. An operator without a property tests Status.

    Without an operator the test passes if the service exists. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The service name.
.PARAMETER Property
    The property to test. Defaults to Status.
.EXAMPLE
    Service w32time -Be Running
.EXAMPLE
    Service w32time StartType -Be Automatic
.EXAMPLE
    Service Telnet -NotExist
#>
function Service {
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
        Invoke-PoshspecTest -Keyword Service -BoundParameters $PSBoundParameters -DefaultProperty Status -Getter {
            param($Bound)
            Get-Service -Name $Bound.Target -ErrorAction Stop
        }
    }
}
