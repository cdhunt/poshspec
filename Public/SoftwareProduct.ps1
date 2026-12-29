<#
.SYNOPSIS
    Test installed software by a name pattern.
.DESCRIPTION
    Test that software is installed for the machine, or test one of its properties. When several products match,
    -Be must hold for all of them.

    Without an operator the test passes if the software is installed. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    Regular expression that the display name must match.
.PARAMETER Property
    The property to test.
.EXAMPLE
    SoftwareProduct 'Microsoft .NET Framework 4.6.1'
.EXAMPLE
    SoftwareProduct 'Microsoft SQL Server 2016' DisplayVersion -Be 13.0.1100.286
.EXAMPLE
    SoftwareProduct 'IIS 10.0 Express' InstallLocation -Match 'C:\\Program Files'
#>
function SoftwareProduct {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Path')]
        [string]$Target,

        [Parameter(Position = 2)]
        [ValidateSet('DisplayVersion', 'InstallLocation', 'EstimatedSize')]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        Invoke-PoshspecTest -Keyword SoftwareProduct -BoundParameters $PSBoundParameters -Getter {
            param($Bound)
            Get-PoshspecInstalledProgram | Where-Object DisplayName -Match $Bound.Target
        }
    }
}
