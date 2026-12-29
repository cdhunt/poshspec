<#
.SYNOPSIS
    Test a firewall rule.
.DESCRIPTION
    Test that a firewall rule exists, or test one of its properties. When several rules share the display name,
    -Be must hold for all of them.

    Without an operator the test passes if the rule exists. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The display name of the firewall rule.
.PARAMETER Property
    The property of the rule to test.
.EXAMPLE
    Firewall putty.exe Enabled -Be $true
.EXAMPLE
    Firewall putty.exe Action -Be Allow
.EXAMPLE
    Firewall putty.exe Profile -Be Private
#>
function Firewall {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Name')]
        [string]$Target,

        [Parameter(Position = 2)]
        [ValidateSet('Name', 'DisplayName', 'Description', 'DisplayGroup', 'Group', 'Enabled', 'Profile', 'Direction', 'Action',
            'EdgeTraversalPolicy', 'LooseSourceMapping', 'LocalOnlyMapping', 'PrimaryStatus', 'Status', 'EnforcementStatus',
            'PolicyStoreSource', 'PolicyStoreSourceType')]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        Invoke-PoshspecTest -Keyword Firewall -BoundParameters $PSBoundParameters -Getter {
            param($Bound)
            Get-NetFirewallRule -DisplayName $Bound.Target -ErrorAction Stop
        }
    }
}
