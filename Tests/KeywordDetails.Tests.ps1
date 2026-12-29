BeforeAll { . $PSScriptRoot\Setup.ps1 }

Describe 'File content' {
    It '<Name>' -ForEach @(
        @{ Name = 'finds a line'; Arguments = @{ ContentMatch = '^two$' }; Result = 'Passed' }
        @{ Name = 'does not find a line'; Arguments = @{ ContentMatch = 'three' }; Result = 'Failed' }
        @{ Name = 'confirms no line matches'; Arguments = @{ NotContentMatch = 'three' }; Result = 'Passed' }
        @{ Name = 'reports a line that matches'; Arguments = @{ NotContentMatch = 'one' }; Result = 'Failed' }
    ) {
        $path = Join-Path $TestDrive 'a[1].txt'
        Set-Content -LiteralPath $path 'one', 'two'
        (Invoke-Spec -Data @{ P = $path; A = $Arguments } { param($P, $A) Describe d { File $P @A } }).Result | Should-Be $Result
    }

    It 'fails for a missing file' {
        (Invoke-Spec { Describe d { File C:\none\a.txt -NotContentMatch x } }).Result | Should-Be 'Failed'
    }
}

Describe 'Registry value' {
    BeforeAll {
        # The nested run gets its own TestRegistry drive, so pass the real path.
        $key = (New-Item TestRegistry:\Key).PSPath
        New-ItemProperty -LiteralPath $key -Name 'a.b' -Value 5
    }

    It 'compares, finds and misses a value' {
        $tests = Invoke-Spec -Data @{ P = $key } {
            param($P)
            Describe d { Registry $P a.b -Be 5; Registry $P a.b -NotExist; Registry $P c -NotExist; Registry $P c -NotBe 1 }
        }
        $tests.Result -join ',' | Should-Be 'Passed,Failed,Passed,Failed'
    }
}

Describe 'Administrator checks' {
    It 'fails only the test when not elevated' {
        $tests = Invoke-Spec {
            Describe d {
                BeforeAll { Mock Test-RunAsAdmin -ModuleName poshspec { $false } }
                AuditPolicy System 'System Integrity' -Be Success
                UserRightsAssignment ByAccount x -Be y
                SecurityOption 'Accounts: Guest account status' -Be Disabled
            }
        }
        $tests.Result | Should-BeCollection 'Failed', 'Failed', 'Failed'
        foreach ($test in $tests) { "$($test.ErrorRecord)" | Should-MatchString 'You must run as Administrator' }
    }
}

Describe 'Security options' {
    BeforeAll {
        Mock Test-RunAsAdmin -ModuleName poshspec { $true }
        Mock Get-PoshspecSecurityPolicy -ModuleName poshspec {
            @{ 'System Access' = @{ NewAdministratorName = '"Boss"' }; 'Registry Values' = @{} }
        }
    }

    It 'returns free text without quotes' {
        InModuleScope poshspec { Get-PoshspecSecurityOption 'Accounts: Rename administrator account' } | Should-Be 'Boss'
    }

    It 'returns null when not configured' {
        InModuleScope poshspec { Get-PoshspecSecurityOption 'Accounts: Block Microsoft accounts' } | Should-BeNull
    }

    It 'has a definition for every accepted name' {
        $names = (Get-Command SecurityOption).Parameters.Target.Attributes.ValidValues
        $data = Import-PowerShellDataFile (Join-Path (Split-Path $ManifestPath) 'Public\SecurityOptionData.psd1')
        $names | Where-Object { -not $data.ContainsKey($_.Replace(':', '').Replace(' ', '_')) } | Should-BeNull
    }

}

Describe 'Security policy export' {
    It 'parses the policy file and deletes it' {
        Mock secedit.exe -ModuleName poshspec {
            Set-Content $args[2] '[System Access]', 'EnableGuestAccount = 0', '[Registry Values]', 'MACHINE\A\B=4,1'
        }
        $policy = InModuleScope poshspec { Get-PoshspecSecurityPolicy }
        $policy['System Access'].EnableGuestAccount | Should-Be '0'
        $policy['Registry Values'].'MACHINE\A\B' | Should-Be '4,1'
        Get-ChildItem ([IO.Path]::GetTempPath()) -Filter 'poshspec-*.inf' | Should-BeNull
    }
}
