<#
.SYNOPSIS
    Test an IIS web site.
.DESCRIPTION
    Test that a web site exists, or test one of its properties. An operator without a property tests State.

    Without an operator the test passes if the site exists. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the web site.
.PARAMETER Property
    The property to test, or a path such as Bindings.Count. Defaults to State.
.EXAMPLE
    WebSite TestSite -Be Started
.EXAMPLE
    WebSite TestSite 'Applications["/"].Path' -Be /
.EXAMPLE
    WebSite TestSite Bindings.Count -Be 1
#>
function WebSite {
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
        Invoke-PoshspecTest -Keyword WebSite -BoundParameters $PSBoundParameters -DefaultProperty State -Getter {
            param($Bound)
            Import-PoshspecCommand -Name Get-IISSite -Module IISAdministration -Hint 'Install the IIS management tools.'
            Get-IISSite -Name $Bound.Target -WarningAction SilentlyContinue -ErrorAction Stop
        }
    }
}
