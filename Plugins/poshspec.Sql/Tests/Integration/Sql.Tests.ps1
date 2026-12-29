# Tests against a real SQL Server. Set POSHSPEC_SQL_SERVER and POSHSPEC_SQL_PASSWORD, the password of sa.

BeforeDiscovery { . $PSScriptRoot/../../../Setup.ps1 poshspec.Sql }
BeforeAll { . $PSScriptRoot/../../../Setup.ps1 poshspec.Sql }

BeforeDiscovery {
    $server = $env:POSHSPEC_SQL_SERVER
    if (-not $server -or -not $env:POSHSPEC_SQL_PASSWORD) { throw 'Set POSHSPEC_SQL_SERVER and POSHSPEC_SQL_PASSWORD.' }
    $connection = "User ID=sa;Password=$env:POSHSPEC_SQL_PASSWORD;Initial Catalog=msdb"
    $credential = [pscredential]::new('sa', (ConvertTo-SecureString $env:POSHSPEC_SQL_PASSWORD -AsPlainText -Force))
}

Describe 'Sql' {
    Sql $server $connection
    Sql $server $connection -Be Open
    Sql $server $connection Database -Be msdb
    Sql $server $connection ServerVersion -Match '^1\d\.'
    Sql poshspec-alias "Data Source=$server;$connection" DataSource -Be $server
    Sql $server -Credential $credential -Property Database -Be master
}

Describe 'Failures' {
    It 'fails for a wrong password and a missing database' {
        $tests = Invoke-Spec -Data @{ S = $env:POSHSPEC_SQL_SERVER; P = $env:POSHSPEC_SQL_PASSWORD } {
            param($S, $P)
            Describe d {
                Sql $S 'User ID=sa;Password=wrong' State -NotBe Open
                Sql $S "User ID=sa;Password=$P;Initial Catalog=poshspec-none"
                Sql $S "User ID=sa;Password=$P" Database -Be msdb
            }
        }
        $tests.Result -join ',' | Should-Be 'Failed,Failed,Failed'
        "$($tests[0].ErrorRecord)" | Should-MatchString 'Login failed'
        "$($tests[1].ErrorRecord)" | Should-MatchString 'poshspec-none'
        "$($tests[2].ErrorRecord)" | Should-MatchString 'to be .*msdb.*, but got .*master'
        "$($tests.ErrorRecord)".Contains($env:POSHSPEC_SQL_PASSWORD) | Should-BeFalse
    }
}
