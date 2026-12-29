BeforeAll {
    . $PSScriptRoot\Setup.ps1
    $service = [PSCustomObject]@{ Status = 'Running'; Count2 = 5; Note = $null; List = @('a', 'b') }
}

Describe 'Assertions that pass' {
    It 'Should-BePresent' { $service | Should-BePresent }
    It 'Should-BeAbsent for an empty pipeline' { @() | Should-BeAbsent }
    It 'Should-BeAbsent for null' { $null | Should-BeAbsent }
    It 'Should-HaveProperty without an operator' { $service | Should-HaveProperty Status }
    It 'Should-HaveProperty with an operator' { $service | Should-HaveProperty Status -Be Running }
    It 'Should-HaveProperty for a null value' { $service | Should-HaveProperty Note -Be $null }
    It 'Should-HaveProperty for a list' { $service | Should-HaveProperty List -Be a, b }
    It 'Should-NotHaveProperty' { $service | Should-NotHaveProperty Nope }
    It 'Should-NotHaveProperty without an object' { @() | Should-NotHaveProperty Nope }
    It 'Should-HaveValue' { 'a', 'b' | Should-HaveValue -Match b }
    It 'Should-HaveValue for an empty pipeline' { @() | Should-HaveValue -Be $null }
    It 'accepts -Actual' { Should-HaveProperty Status -Actual $service -Be Running }
}

Describe 'Assertions that fail' {
    It '<Message>' -ForEach @(
        @{ Test = { @() | Should-BePresent }; Message = 'Expected the object to exist, but it was not found.' }
        @{ Test = { $null | Should-BePresent -Because 'why' }; Message = 'Expected the object to exist, because why, but it was not found.' }
        @{ Test = { 'x' | Should-BeAbsent }; Message = "Expected the object not to exist, but found 'x'." }
        @{ Test = { $service | Should-HaveProperty Status -Be Stopped }; Message = "Expected property 'Status' to be 'Stopped', but got 'Running'." }
        @{ Test = { $service | Should-HaveProperty Count2 -BeGreaterThan 9 }; Message = "Expected property 'Count2' to be greater than 9, but got 5." }
        @{ Test = { $service | Should-HaveProperty Nope }; Message = "Expected property 'Nope' to exist, but it was not found." }
        @{ Test = { $service | Should-HaveProperty Nope -NotBe x }; Message = "Expected property 'Nope' to exist, but it was not found." }
        @{ Test = { $service | Should-HaveProperty Nope -NotMatch x }; Message = "Expected property 'Nope' to exist, but it was not found." }
        @{ Test = { @() | Should-HaveProperty Status -NotBe x }; Message = "Expected an object with property 'Status', but the object was not found." }
        @{ Test = { $service | Should-NotHaveProperty Status }; Message = "Expected property 'Status' not to exist, but it has the value 'Running'." }
        @{ Test = { 'a' | Should-HaveValue -NotMatch a }; Message = "Expected value to not match 'a', but got 'a'." }
        @{ Test = { 'a' | Should-HaveValue }; Message = '*needs an operator*' }
    ) {
        $Test | Should-Throw -ExceptionMessage $Message
    }

    It 'explains that method calls are not supported' {
        { $service | Should-HaveProperty 'ToString()' } | Should-Throw -ExceptionMessage '*Method calls*'
    }

    It 'rejects two operators' {
        { $service | Should-HaveProperty Status -Be a -Match b } | Should-Throw -ExceptionMessage 'Parameter set cannot be resolved*'
    }

    It 'supports soft assertions' {
        $test = Invoke-Spec {
            Describe d { It i { 1 | Should-HaveValue -Be 2 -ErrorAction Continue; 1 | Should-HaveValue -Be 3 -ErrorAction Continue } }
        }
        $test.Result | Should-Be 'Failed'
        $test.ErrorRecord.Count | Should-Be 2
    }
}
