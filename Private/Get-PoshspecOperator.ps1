<#
.SYNOPSIS
    Finds the comparison operator in a set of bound parameters.
.OUTPUTS
    An object with Name, Expected and Phrase ("be", "not match", ...), or nothing if no operator was used.
#>
function Get-PoshspecOperator {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [System.Collections.IDictionary]$BoundParameters
    )

    $phrases = [ordered]@{
        Be            = 'be'
        NotBe         = 'not be'
        Match         = 'match'
        NotMatch      = 'not match'
        BeGreaterThan = 'be greater than'
        BeLessThan    = 'be less than'
    }

    foreach ($name in $phrases.Keys) {
        if ($BoundParameters.ContainsKey($name)) {
            return [PSCustomObject]@{
                Name     = $name
                Expected = $BoundParameters[$name]
                Phrase   = $phrases[$name]
            }
        }
    }
}
