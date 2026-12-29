<#
.SYNOPSIS
    Test an IIS application pool.
.DESCRIPTION
    Test that an application pool exists, or test one of its properties. An operator without a property tests State.

    Without an operator the test passes if the application pool exists. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the application pool.
.PARAMETER Property
    The property to test, or a path such as Bindings.Count. Defaults to State.
.EXAMPLE
    AppPool TestSite -Be Started
.EXAMPLE
    AppPool TestSite ManagedPipelineMode -Be Integrated
.EXAMPLE
    AppPool TestSite ProcessModel.IdentityType -Be ApplicationPoolIdentity
#>
function AppPool {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Path')]
        [string]$Target,

        [Parameter(Position = 2)]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        Invoke-PoshspecTest -Keyword AppPool -BoundParameters $PSBoundParameters -DefaultProperty State -Getter {
            param($Bound)
            Import-PoshspecCommand -Name Get-IISAppPool -Module IISAdministration -Hint 'Install the IIS management tools.'
            Get-IISAppPool -Name $Bound.Target -WarningAction SilentlyContinue -ErrorAction Stop
        }
    }
}
