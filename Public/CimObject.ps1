<#
.SYNOPSIS
    Test a CIM object.
.DESCRIPTION
    Test a property of the instances of a CIM class.

    Without an operator the test passes if the property exists. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The CIM class name, optionally with its namespace: namespace/className.
.PARAMETER Property
    The property to test. Paths such as Prop.SubProp and Items[0].Name are supported.
.EXAMPLE
    CimObject Win32_OperatingSystem SystemDirectory -Be C:\WINDOWS\system32
.EXAMPLE
    CimObject root/Microsoft/Windows/Defender/MSFT_MpComputerStatus AntivirusEnabled -Be $true
#>
function CimObject {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('ClassName')]
        [string]$Target,

        [Parameter(Mandatory, Position = 2)]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        $bound = @{} + $PSBoundParameters
        $slash = $Target.LastIndexOf('/')
        if ($slash -ge 0) {
            $bound.Target = $Target.Substring($slash + 1)
            $bound.Qualifier = $Target.Substring(0, $slash)
        }

        Invoke-PoshspecTest -Keyword CimObject -BoundParameters $bound -Getter {
            param($Bound)
            $query = @{ ClassName = $Bound.Target }
            if ($Bound.Qualifier) { $query.Namespace = $Bound.Qualifier }
            Get-CimInstance @query -ErrorAction Stop
        }
    }
}
