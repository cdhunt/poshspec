<#
.SYNOPSIS
    Run the tests in a YAML, TOML, JSON or PSD1 file.
.DESCRIPTION
    Runs data files with Pester, without a spec in PowerShell. See
    https://github.com/cdhunt/poshspec/blob/main/docs/data-files.md for the format.

    Needs the module Import-ConfigData. A file with a mistake counts as failed.
.PARAMETER Path
    The path of one or more data files. Accepts wildcards.
.PARAMETER Output
    How much Pester shows. The default is Detailed, or the value in Configuration.
.PARAMETER PassThru
    Return the result object of Pester.
.PARAMETER Configuration
    A Pester configuration, from New-PesterConfiguration, for all other options. The files to run always come from Path.
.EXAMPLE
    Invoke-Poshspec ./web.yaml
.EXAMPLE
    Invoke-Poshspec ./servers/*.toml -Output Normal
.EXAMPLE
    Invoke-Poshspec ./web.yaml -Configuration @{ Run = @{ Exit = $true }; TestResult = @{ Enabled = $true } }

    Writes the file testResults.xml, and ends PowerShell with an exit code that is not 0 if a test failed. Use this in a
    build pipeline.
#>
function Invoke-Poshspec {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path,

        [ValidateSet('None', 'Normal', 'Detailed', 'Diagnostic')]
        [string]$Output,

        [switch]$PassThru,

        [PesterConfiguration]$Configuration = (New-PesterConfiguration)
    )

    $run = @{
        Container = @(
            foreach ($file in Resolve-PoshspecDataFile $Path) {
                New-PesterContainer -Data @{ File = $file } -ScriptBlock {
                    param($File)
                    Import-PoshspecTest -Path $File
                }
            }
        )
    }
    if ($PassThru) { $run.PassThru = $true }
    $settings = @{ Run = $run }
    if ($Output) { $settings.Output = @{ Verbosity = $Output } }
    elseif (-not $Configuration.Output.Verbosity.IsModified) { $settings.Output = @{ Verbosity = 'Detailed' } }

    # Merge makes a new object, so the configuration of the caller stays as it is.
    Invoke-Pester -Configuration ([PesterConfiguration]::Merge($Configuration, (New-PesterConfiguration $settings)))
}
