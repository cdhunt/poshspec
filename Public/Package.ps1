<#
.SYNOPSIS
    Test an installed program by its exact name.
.DESCRIPTION
    Test that a program is installed, or test one of its properties. Reads the machine and user uninstall registry keys,
    because PowerShell 7 has no package provider for installed programs. NuGet and PowerShell packages are not included.

    Without an operator the test passes if the program is installed. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The display name of the program. Wildcards are allowed; the first match is used.
.PARAMETER Property
    An optional property to test: Name, Version, or any value of the uninstall registry key.
.EXAMPLE
    Package 'Microsoft Visual Studio Code'
.EXAMPLE
    Package 'Microsoft Visual Studio Code' Version -Be 1.1.0
.EXAMPLE
    Package NonExistentPackage -NotExist
#>
function Package {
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
        Invoke-PoshspecTest -Keyword Package -BoundParameters $PSBoundParameters -Getter {
            param($Bound)
            Get-PoshspecInstalledProgram -IncludeUser |
                Where-Object { $_.DisplayName -eq $Bound.Target -or $_.DisplayName -like $Bound.Target } |
                Select-Object -First 1 -Property *, @{ n = 'Name'; e = 'DisplayName' }, @{ n = 'Version'; e = 'DisplayVersion' }
        }
    }
}
