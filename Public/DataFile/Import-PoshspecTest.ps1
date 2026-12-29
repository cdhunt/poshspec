<#
.SYNOPSIS
    Create tests from a YAML, TOML, JSON or PSD1 file.
.DESCRIPTION
    Use this in a spec, next to normal Describe blocks. To run a data file without a spec, use Invoke-Poshspec.

    A data file has a list named Tests. In every test the keyword is a field with the target as its value, and the
    parameters of the keyword are the other fields. The tests are the same as those of the keywords in PowerShell. See
    https://github.com/cdhunt/poshspec/blob/main/docs/data-files.md for the format.

    Needs the module Import-ConfigData. A mistake in a file is an error that fails the spec.
.PARAMETER Path
    The path of one or more data files. Accepts wildcards.
.EXAMPLE
    Import-PoshspecTest $PSScriptRoot/web.yaml

    Creates the tests in web.yaml, in the folder of the spec.
.EXAMPLE
    Describe 'Production' {
        Import-PoshspecTest $PSScriptRoot/production/*.toml
    }

    Creates the tests of all TOML files in a folder, inside another block.
#>
function Import-PoshspecTest {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path
    )

    $problems = [System.Collections.Generic.List[string]]::new()
    foreach ($file in Resolve-PoshspecDataFile $Path) {
        $found = [System.Collections.Generic.List[string]]::new()
        try {
            $data = Import-PoshspecData $file
            if ($data -isnot [System.Collections.IDictionary]) { throw 'the file must have a list named Tests.' }
            if (-not $data.Contains('Describe')) { $data['Describe'] = [IO.Path]::GetFileNameWithoutExtension($file) }
            Add-PoshspecGroup -Group $data -Keyword (Get-PoshspecKeyword $data['Plugins']) -Problem $found
        }
        catch { $found.Add($_.Exception.GetBaseException().Message.Trim()) }
        foreach ($problem in $found) { $problems.Add("$(Split-Path $file -Leaf): $problem") }
    }
    if ($problems) { throw $problems -join [Environment]::NewLine }
}
