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
        (Invoke-Spec { Describe d { File /none/a.txt -NotContentMatch x } }).Result | Should-Be 'Failed'
    }
}

Describe 'Registry value' -Skip:(-not $IsWindows) {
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

Describe 'Administrator checks' -Skip:(-not $IsWindows) {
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

Describe 'Security options' -Skip:(-not $IsWindows) {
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

Describe 'Security policy export' -Skip:(-not $IsWindows) {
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

Describe 'TcpPort ping' -Skip:(-not $IsWindows) {
    It 'tests the ping without the port, because Test-NetConnection skips it otherwise' {
        (Invoke-Spec {
            Describe d {
                BeforeAll {
                    Mock Test-NetConnection -ModuleName poshspec { [PSCustomObject]@{ PingSucceeded = -not $PSBoundParameters.ContainsKey('Port') } }
                }
                TcpPort localhost 80 PingSucceeded -Be $true
            }
        }).Result | Should-Be 'Passed'
    }
}

Describe 'Ping' {
    It 'fails every test that needs an answer when there is none' {
        $tests = Invoke-Spec {
            Describe d {
                BeforeAll { Mock Test-Connection -ModuleName poshspec { [PSCustomObject]@{ Status = 'TimedOut'; Latency = 0; Address = $null } } }
                Ping a.test
                Ping a.test PingSucceeded
                Ping a.test Latency
                Ping a.test Latency -BeLessThan 50
                Ping a.test Address -NotBe x
                Ping a.test -Be $false
                Ping a.test Status -Be TimedOut
            }
        }
        $tests.Result -join ',' | Should-Be 'Failed,Failed,Failed,Failed,Failed,Passed,Passed'
    }

    It 'tries IPv4 when the first address of a name does not answer' {
        (Invoke-Spec {
            Describe d {
                BeforeAll {
                    Mock Test-Connection -ModuleName poshspec { [PSCustomObject]@{ Status = 'TimedOut' } }
                    Mock Test-Connection -ModuleName poshspec -ParameterFilter { $IPv4 } { [PSCustomObject]@{ Status = 'Success' } }
                }
                Ping a.test
            }
        }).Result | Should-Be 'Passed'
    }

    It 'fails for a name that cannot be resolved, also when no answer is expected' {
        $test = Invoke-Spec { Describe d { Ping poshspec-none.invalid PingSucceeded -Be $false } }
        $test.Result | Should-Be 'Failed'
        "$($test.ErrorRecord)" | Should-MatchString 'poshspec-none\.invalid'
    }
}

Describe 'Linux' -Skip:$IsWindows {
    It 'finds a port that only listens on IPv4' {
        $listener = [System.Net.Sockets.TcpListener]::new([ipaddress]::Loopback, 0)
        $listener.Start()
        try {
            (Invoke-Spec -Data @{ Port = $listener.LocalEndpoint.Port } {
                param($Port)
                Describe d { TcpPort localhost $Port TcpTestSucceeded -Be $true }
            }).Result | Should-Be 'Passed'
        }
        finally { $listener.Stop() }
    }

    It 'fails every Windows-only keyword, also with -NotExist' {
        $tests = Invoke-Spec {
            Describe d {
                Service x -NotExist
                Registry HKLM:\x -NotExist
                Package x -NotExist
                SoftwareProduct x -NotExist
                Hotfix x -NotExist
                CimObject x y -NotExist
                DnsHost x -NotExist
                Firewall x -NotExist
                Interface x -NotExist
                LocalGroup x -NotExist
                LocalUser x -NotExist
                Share x -NotExist
                ServerFeature x -NotExist
                WebSite x -NotExist
                AppPool x -NotExist
                AuditPolicy System 'System Integrity' -NotBe x
                UserRightsAssignment ByAccount x -NotBe y
                SecurityOption 'Accounts: Guest account status' -NotBe x
            }
        }
        $tests.Count | Should-Be 18
        foreach ($test in $tests) { "$($test.ErrorRecord)" | Should-MatchString 'is only supported on Windows' }
    }

    It 'tests real resources' {
        $path = Join-Path $TestDrive 'a.txt'
        Set-Content $path 'one'
        chmod 640 $path
        $tests = Invoke-Spec -Data @{ P = $path } {
            param($P)
            Describe d {
                File $P UnixMode -Be '-rw-r-----'
                File "$P.none" -NotExist
                Folder /etc
                RunningProcess pwsh
                RunningProcess poshspec-none -NotExist
                Volume / SizeRemaining -BeGreaterThan 0
                TcpPort localhost 1 TcpTestSucceeded -Be $false
            }
        }
        $tests.Count | Should-Be 7
        $tests | Where-Object Result -NE Passed | ForEach-Object { "$($_.ExpandedName): $($_.ErrorRecord)" } | Should-BeNull
    }

    It 'does not report an unlisted mount as absent' {
        $test = Invoke-Spec { Describe d { Volume /poshspec-none -NotExist } }
        "$($test.ErrorRecord)" | Should-MatchString 'has no drive for'
    }
}
