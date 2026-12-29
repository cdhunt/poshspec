<#
.SYNOPSIS
    Test a local group.
.DESCRIPTION
    Test that a local group exists, or test one of its properties.

    Without an operator the test passes if the group exists. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the local group.
.PARAMETER Property
    An optional property of the group to test.
.EXAMPLE
    LocalGroup Administrators
.EXAMPLE
    LocalGroup BadGroup -NotExist
#>
function LocalGroup {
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
        Invoke-PoshspecTest -Keyword LocalGroup -BoundParameters $PSBoundParameters -Getter {
            param($Bound)
            $name = ConvertTo-PoshspecWqlString $Bound.Target
            Get-CimInstance -ClassName Win32_Group -Filter "LocalAccount = True AND Name = '$name'" -ErrorAction Stop
        }
    }
}
