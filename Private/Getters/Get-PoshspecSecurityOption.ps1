# Returns the setting of a local security option, or $null if it is not configured.
function Get-PoshspecSecurityOption([string]$Name) {
    if (-not (Test-RunAsAdmin)) { throw 'You must run as Administrator to test SecurityOption.' }

    # The keys in the data file have no colons, and underscores for spaces.
    $key = $Name.Replace(':', '').Replace(' ', '_')
    $dataFile = Join-Path $script:ModuleRoot 'Public\SecurityOptionData.psd1'
    $definition = (Import-PowerShellDataFile -LiteralPath $dataFile)[$key]
    if (-not $definition) { throw "The security option '$Name' is not defined in SecurityOptionData.psd1." }

    $value = (Get-PoshspecSecurityPolicy)[$definition.Section].($definition.Value)
    if (-not $value) { return $null }

    if ($definition.Option.ContainsKey('String')) {
        # Free text, which secedit puts in quotes. The definition holds the prefix that marks the registry type.
        ($value -replace "^$($definition.Option.String)", '').Trim('"')
    }
    else {
        ($definition.Option.GetEnumerator() | Where-Object Value -EQ $value).Name
    }
}

# Exports the local security policy and returns it as a hashtable of sections.
function Get-PoshspecSecurityPolicy {
    $file = Join-Path ([System.IO.Path]::GetTempPath()) "poshspec-$([guid]::NewGuid()).inf"
    try {
        $null = secedit.exe /export /cfg $file /areas SECURITYPOLICY
        if (-not (Test-Path -LiteralPath $file)) { throw "secedit.exe failed with exit code $LASTEXITCODE." }

        $policy = @{}
        $section = $null
        switch -Regex -File $file {
            '^\[(.+)\]' {
                $section = $Matches[1]
                $policy[$section] = @{}
                continue
            }
            '^(.+?)\s*=(.*)' {
                $policy[$section][$Matches[1]] = $Matches[2].Replace('*', '').Trim()
            }
        }
        $policy
    }
    finally {
        Remove-Item -LiteralPath $file -Force -ErrorAction Ignore
    }
}
