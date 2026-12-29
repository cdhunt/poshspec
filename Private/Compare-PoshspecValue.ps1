<#
.SYNOPSIS
    Applies one comparison operator to the actual values and returns $true or $false.
.DESCRIPTION
    An empty Actual is treated as a single $null.

    When there are several actual values:
      Be             every value equals Expected; if Expected is a list, both lists are equal and in the same order
      NotBe          no value equals Expected; if Expected is a list, the lists differ
      Match          at least one value matches
      NotMatch       no value matches
      BeGreaterThan  every value is greater
      BeLessThan     every value is less
#>
function Compare-PoshspecValue {
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [AllowNull()]
        [AllowEmptyCollection()]
        [object[]]$Actual,

        [Parameter(Mandatory)]
        [ValidateSet('Be', 'NotBe', 'Match', 'NotMatch', 'BeGreaterThan', 'BeLessThan')]
        [string]$Operator,

        [Parameter(Mandatory)]
        [AllowNull()]
        [AllowEmptyString()]
        [AllowEmptyCollection()]
        [object]$Expected
    )

    function Test-Equal($Left, $Right) {
        if ($null -eq $Left -or $null -eq $Right) {
            return ($null -eq $Left -and $null -eq $Right)
        }
        # Any non-empty string converts to $true, so $true -eq 'False' would be true. Compare as text instead.
        if (($Left -is [bool] -and $Right -is [string]) -or ($Left -is [string] -and $Right -is [bool])) {
            return "$Left" -eq "$Right"
        }
        return [bool]($Left -eq $Right)
    }

    $expectsList = $Expected -is [System.Collections.IList]
    if ($Operator -in 'Be', 'NotBe' -and $expectsList) {
        $items = @($Actual)
        $equal = $items.Count -eq $Expected.Count
        for ($i = 0; $equal -and $i -lt $items.Count; $i++) {
            $equal = Test-Equal $items[$i] $Expected[$i]
        }
        return $equal -eq ($Operator -eq 'Be')
    }

    $values = if ($null -eq $Actual -or $Actual.Count -eq 0) { , @($null) } else { , $Actual }

    foreach ($value in $values) {
        switch ($Operator) {
            'Be'       { if (-not (Test-Equal $value $Expected)) { return $false } }
            'NotBe'    { if (Test-Equal $value $Expected) { return $false } }
            'Match'    { if ("$value" -match $Expected) { return $true } }
            'NotMatch' { if ("$value" -match $Expected) { return $false } }
            # $null -lt 5 is true in PowerShell, but a missing value is neither greater nor less.
            'BeGreaterThan' { if ($null -eq $value -or -not ($value -gt $Expected)) { return $false } }
            'BeLessThan'    { if ($null -eq $value -or -not ($value -lt $Expected)) { return $false } }
        }
    }

    return $Operator -ne 'Match'
}
