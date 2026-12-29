BeforeAll { . $PSScriptRoot\Setup.ps1 }

Describe 'Generated tests' {
    It 'treats <_> as plain text' -ForEach @(
        "it's", 'a "quoted" name', '$(throw 1)', '$HOME', 'a <b> c', '<$(throw 1)>', 'back`tick', 'two  spaces', '%s {0}'
    ) {
        $test = Invoke-Spec -Data @{ Target = $_ } {
            param($Target)
            Describe d {
                BeforeAll { Mock Get-Process -ModuleName poshspec { [PSCustomObject]@{ Name = $Name; Status = 'Running' } } }
                RunningProcess $Target Name -Be $Target
            }
        }
        $test.Result | Should-Be 'Passed'
        $test.ExpandedName | Should-BeString "RunningProcess property 'Name' for '$_' should be '$_'"
    }

    It 'names the expected value <Expected>' -ForEach @(
        @{ Value = $null; Expected = '$null' }
        @{ Value = $true; Expected = '$True' }
        @{ Value = 5; Expected = "'5'" }
        @{ Value = 'a', 'b'; Expected = "@('a', 'b')" }
    ) {
        InModuleScope poshspec -Parameters @{ v = $Value } { Format-PoshspecValue $v } | Should-Be $Expected
    }

    It 'works with -ForEach on the block' {
        $tests = Invoke-Spec { Describe d -ForEach 'a', 'b' { RunningProcess "poshspec-none-$_" -NotExist } }
        $tests.Result | Should-BeCollection 'Passed', 'Passed'
    }

    It 'passes -Because to the failure message' {
        (Invoke-Spec { Describe d { RunningProcess poshspec-none -Because 'we need it' } }).ErrorRecord[0].Exception.Message |
            Should-Be 'Expected the object to exist, because we need it, but it was not found.'
    }

    It 'fails with the real error, also for -NotExist, when the resource cannot be read' {
        $test = Invoke-Spec {
            Describe d {
                BeforeAll { Mock Get-Process -ModuleName poshspec { throw [UnauthorizedAccessException]'Access denied' } }
                RunningProcess x -NotExist
            }
        }
        $test.Result | Should-Be 'Failed'
        $test.ErrorRecord[0].Exception.Message | Should-Be 'Access denied'
    }

    It 'fails, also for -NotExist, when the command is missing' {
        $test = Invoke-Spec {
            Describe d {
                BeforeAll { Mock Get-Process -ModuleName poshspec { poshspec-no-such-command } }
                RunningProcess x -NotExist
            }
        }
        $test.Result | Should-Be 'Failed'
    }

    It 'explains how to migrate a { Should ... } block' {
        { Service w32time { Should -Be Running } } | Should-Throw -ExceptionMessage '*no longer accepts a { Should ... } block*'
    }

    It 'rejects an operator without a property' {
        { Volume C -Be x } | Should-Throw -ExceptionMessage '*-Be needs a property*'
    }
}
