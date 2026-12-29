<#
.SYNOPSIS
    Test a local user.
.DESCRIPTION
    Test that a local user exists, or test one of its properties.

    Without an operator the test passes if the user exists. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the local user.
.PARAMETER Property
    An optional property of the user to test.
.EXAMPLE
    LocalUser Guest
.EXAMPLE
    LocalUser Guest Disabled -Be $true
#>
function LocalUser {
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
        Invoke-PoshspecTest -Keyword LocalUser -BoundParameters $PSBoundParameters -Getter {
            param($Bound)
            $name = ConvertTo-PoshspecWqlString $Bound.Target
            Get-CimInstance -ClassName Win32_UserAccount -Filter "LocalAccount = True AND Name = '$name'" -ErrorAction Stop
        }
    }
}
