<#
.SYNOPSIS
    Test a registry key or value.
.DESCRIPTION
    Test that a registry key or one of its values exists, or test the data of a value.

    Without an operator the test passes if the key or value exists. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The path of the registry key.
.PARAMETER Property
    The name of a value in the key.
.EXAMPLE
    Registry HKLM:\SOFTWARE\Microsoft\Rpc\ClientProtocols
.EXAMPLE
    Registry HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\ 'NV Domain' -Be mybiz.local
.EXAMPLE
    Registry 'HKLM:\SOFTWARE\Callahan Auto\' -NotExist
.EXAMPLE
    Registry HKLM:\SOFTWARE\MyApp DebugMode -NotExist
#>
function Registry {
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
        $name = Split-Path -Path $Target -Leaf

        Invoke-PoshspecTest -Keyword Registry -BoundParameters $PSBoundParameters -FriendlyName $name -Getter {
            param($Bound)
            $key = Get-PoshspecItem -Path $Bound.Target
            if ($Bound.Property) { Get-ItemProperty -LiteralPath $key.PSPath -ErrorAction Stop } else { $key }
        }
    }
}
