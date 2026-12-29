<#
.SYNOPSIS
    Test a local network interface.
.DESCRIPTION
    Test that a network adapter exists, or test one of its properties.

    Without an operator the test passes if the interface exists. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the network adapter.
.PARAMETER Property
    An optional property of the adapter to test.
.EXAMPLE
    Interface Ethernet0
.EXAMPLE
    Interface Ethernet0 Status -Be Up
.EXAMPLE
    Interface Ethernet0 LinkSpeed -Be '1 Gbps'
.EXAMPLE
    Interface Ethernet0 MacAddress -Be 00-0C-29-F2-69-DD
#>
function Interface {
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
        Invoke-PoshspecTest -Keyword Interface -BoundParameters $PSBoundParameters -Getter {
            param($Bound)
            Get-NetAdapter -Name $Bound.Target -ErrorAction Stop
        }
    }
}
