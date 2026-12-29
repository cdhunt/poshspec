BeforeDiscovery {
    . $PSScriptRoot\Setup.ps1
    $platforms = 'Any', $(if ($IsWindows) { 'Windows' } else { 'Linux' })
    $cases = & $PSScriptRoot\KeywordCases.ps1 | Where-Object { ($_.Platform ?? 'Windows') -in $platforms }
    $withMissing = $cases | Where-Object { $_.Present }
}

BeforeAll {
    . $PSScriptRoot\Setup.ps1
    $allCases = & $PSScriptRoot\KeywordCases.ps1
    $platforms = 'Any', $(if ($IsWindows) { 'Windows' } else { 'Linux' })
    $cases = $allCases | Where-Object { ($_.Platform ?? 'Windows') -in $platforms }

    # These commands do not exist on every computer, and only existing commands can be mocked.
    foreach ($name in 'Get-WindowsFeature', 'Get-IISSite', 'Get-IISAppPool') {
        if (-not (Get-Command $name -ErrorAction Ignore)) {
            Set-Item "function:global:$name" { [CmdletBinding()] param([string]$Name) }
        }
    }

    # Run every case once, in one nested run. The tests below look up the results.
    $results = @{}
    Invoke-Spec -Data @{ Cases = $cases } {
        param($Cases)
        Describe '<Keyword>' -ForEach $Cases {
            BeforeAll {
                Mock Test-RunAsAdmin -ModuleName poshspec { $true }
                Mock $Command -ModuleName poshspec { throw 'The command was called with the wrong arguments.' }
            }
            Context 'found' {
                BeforeAll { Mock $Command -ModuleName poshspec -ParameterFilter $Filter -MockWith $Output }
                Context 'Pass' { & $Pass }
                Context 'Fail' { & $Fail }
            }
            if ($Present) {
                Context 'missing' {
                    BeforeAll {
                        $error1 = switch ($Missing) {
                            'Empty' { { } }
                            'Dns' { { Write-Error 'x' -ErrorId DNS_ERROR_RCODE_NAME_ERROR -Category ResourceUnavailable -ErrorAction Stop } }
                            default { { Write-Error 'x' -Category ObjectNotFound -ErrorAction $(if ($ErrorActionPreference -eq 'SilentlyContinue') { 'SilentlyContinue' } else { 'Stop' }) } }
                        }
                        Mock $Command -ModuleName poshspec -ParameterFilter $Filter -MockWith $error1
                    }
                    Context 'Present' { & $Present }
                    Context 'Absent' { & $Absent }
                }
            }
        }
    } | ForEach-Object { $results["$($_.Block.Parent.Parent.Data.Keyword) $($_.Block.Name)"] = $_ }
}

Describe 'Keywords' {
    It 'covers every keyword' {
        $keywords = (Get-Command -Module poshspec -CommandType Function | Where-Object Name -NotLike 'Assert-*').Name | Sort-Object
        ($allCases.Keyword | Sort-Object -Unique) -join ',' | Should-Be ($keywords -join ',')
    }

    It '<Keyword> passes and has the right name' -ForEach $cases {
        $test = $results["$Keyword Pass"]
        "$($test.ErrorRecord)" | Should-Be ''
        $test.Result | Should-Be 'Passed'
        $test.ExpandedName | Should-Be $Name
    }

    It '<Keyword> fails for the right reason' -ForEach $cases {
        $test = $results["$Keyword Fail"]
        $test.Result | Should-Be 'Failed'
        "$($test.ErrorRecord)" | Should-MatchString '^(Expected |Audit policy subcategory)'
    }

    It '<Keyword> reports a missing resource' -ForEach $withMissing {
        $results["$Keyword Present"].Result | Should-Be 'Failed'
        "$($results["$Keyword Present"].ErrorRecord)" | Should-MatchString 'not found'
        "$($results["$Keyword Absent"].ErrorRecord)" | Should-Be ''
        $results["$Keyword Absent"].Result | Should-Be 'Passed'
    }
}
