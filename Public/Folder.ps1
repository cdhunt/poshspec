<#
.SYNOPSIS
    Test a folder.
.DESCRIPTION
    Test that a folder exists, or test one of its properties.

    Without an operator the test passes if the folder exists. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The path of the folder.
.PARAMETER Property
    An optional property of the folder to test.
.EXAMPLE
    Folder $env:ProgramData
.EXAMPLE
    Folder C:\badfolder -NotExist
#>
function Folder {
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
        Invoke-PoshspecTest -Keyword Folder -CrossPlatform -BoundParameters $PSBoundParameters -Getter {
            param($Bound)
            Get-PoshspecItem -Path $Bound.Target
        }
    }
}
