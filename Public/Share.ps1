<#
.SYNOPSIS
    Test a file share.
.DESCRIPTION
    Test that a share exists, or test one of its properties.

    Without an operator the test passes if the share exists. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the share.
.PARAMETER Property
    An optional property of the share to test, such as Path.
.EXAMPLE
    Share MyShare
.EXAMPLE
    Share MyShare Path -Be D:\Shared
.EXAMPLE
    Share BadShare -NotExist
#>
function Share {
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
        Invoke-PoshspecTest -Keyword Share -BoundParameters $PSBoundParameters -Getter {
            param($Bound)
            $name = ConvertTo-PoshspecWqlString $Bound.Target
            Get-CimInstance -ClassName Win32_Share -Filter "Name = '$name'" -ErrorAction Stop
        }
    }
}
