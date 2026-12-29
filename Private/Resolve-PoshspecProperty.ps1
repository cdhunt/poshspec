<#
.SYNOPSIS
    Reads a property from an object by name or by path, without evaluating the path as code.
.DESCRIPTION
    Supports dots and indexes: ProcessModel.IdentityType, Bindings.Count, Applications["/"].Path, Items[0].Name.
    The whole text is tried as a literal property name first, because registry value names can contain dots.
    Method calls and script blocks are not supported.
.OUTPUTS
    An object with Found and Value.
#>
function Resolve-PoshspecProperty {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [object]$InputObject,

        [Parameter(Mandatory)]
        [string]$Path
    )

    $notFound = [PSCustomObject]@{ Found = $false; Value = $null }

    function Get-MemberValue($Object, [string]$Name) {
        if ($null -eq $Object) { return $notFound }
        if ($Object -is [System.Collections.IDictionary]) {
            # Not Contains(), because PowerShell cannot call that on a Dictionary[string, string]. And not .Keys, because
            # that returns the value of an entry with the name Keys.
            $keys = @($Object.get_Keys())
            $key = @($keys -ceq $Name; $keys -eq $Name) | Select-Object -First 1
            if ($null -ne $key) { return [PSCustomObject]@{ Found = $true; Value = $Object[$key] } }
        }
        $property = $Object.PSObject.Properties[$Name]
        if ($property) {
            return [PSCustomObject]@{ Found = $true; Value = $property.Value }
        }
        # Like PowerShell itself, look at the items when a list does not have the property.
        if ($Object -is [System.Collections.IList] -and $Object.Count -gt 0) {
            $values = foreach ($item in $Object) {
                $result = Get-MemberValue $item $Name
                if (-not $result.Found) { return $notFound }
                $result.Value
            }
            return [PSCustomObject]@{ Found = $true; Value = $values }
        }
        return $notFound
    }

    $literal = Get-MemberValue $InputObject $Path
    if ($literal.Found) { return $literal }

    $token = '\G(?:(?:^|(?<!^)\.)(?<name>[^.\[\]]+)|\[\s*(?:"(?<key>[^"]*)"|''(?<key>[^'']*)''|(?<index>-?\d+))\s*\])'
    $steps = [regex]::Matches($Path, $token)
    if (($steps | Measure-Object -Property Length -Sum).Sum -ne $Path.Length) { return $notFound }

    $current = $InputObject
    foreach ($step in $steps) {
        if ($step.Groups['name'].Success) {
            $result = Get-MemberValue $current $step.Groups['name'].Value
            if (-not $result.Found) { return $notFound }
            $current = $result.Value
            continue
        }

        if ($null -eq $current) { return $notFound }
        $key = if ($step.Groups['index'].Success) { [int]$step.Groups['index'].Value } else { $step.Groups['key'].Value }
        # Indexing can throw or return $null for a missing item, depending on the collection.
        try { $current = $current[$key] } catch { return $notFound }
        if ($null -eq $current) { return $notFound }
    }

    [PSCustomObject]@{ Found = $true; Value = $current }
}
