BeforeAll { . $PSScriptRoot/../../Setup.ps1 poshspec.Sql }

Describe 'Sql' {
    It 'does not show the connection string in the name' {
        $tests = Invoke-Spec {
            Describe d {
                BeforeAll { Mock Get-SqlConnectionInfo -ModuleName poshspec.Sql { [PSCustomObject]@{ State = 'Open'; Database = 'a' } } }
                Sql server60
                Sql server60 'User ID=x;Password=secret' Database -Be a
                Sql server60 'Data Source=server60;Password=secret' -Be Open
                Sql server60 'Data Source=other,1433;Password=secret' State -Be Closed
            }
        }
        $tests.ExpandedName | Should-BeCollection @(
            "Sql 'server60' should exist"
            "Sql property 'Database' for 'server60' should be 'a'"
            "Sql property 'State' for 'server60' should be 'Open'"
            "Sql property 'State' for 'server60 (other,1433)' should be 'Closed'"
        )
        $tests.Result -join ',' | Should-Be 'Passed,Passed,Passed,Failed'
    }

    It 'fails when it cannot connect, whatever is expected' {
        $tests = Invoke-Spec {
            Describe d {
                Sql '127.0.0.1,1' 'User ID=x;Password=secret;Connect Timeout=1'
                Sql '127.0.0.1,1' 'User ID=x;Password=secret;Connect Timeout=1' State -NotBe Open
            }
        }
        $tests.Result -join ',' | Should-Be 'Failed,Failed'
        foreach ($test in $tests) {
            "$($test.ErrorRecord)" | Should-MatchString 'establishing a connection to SQL Server'
            "$($test.ErrorRecord)" | Should-NotMatchString 'secret'
        }
    }

    It 'fails only the test for a connection string that is not valid' {
        $test = Invoke-Spec { Describe d { Sql server60 'State' } }
        $test.Result | Should-Be 'Failed'
        "$($test.ErrorRecord)" | Should-MatchString 'initialization string'
    }

    It 'only accepts properties that are safe to show' {
        (Get-Command Sql).Parameters.Property.Attributes.ValidValues | Where-Object { $_ -match 'Token|Credential|ConnectionString' } | Should-BeNull
    }
}
