BeforeAll { . $PSScriptRoot\Setup.ps1 }

Describe 'Compare-PoshspecValue' {
    It '<A> <Op> <E> is <R>' -ForEach @(
        @{ A = 'Running'; Op = 'Be'; E = 'running'; R = $true }
        @{ A = 'Running'; Op = 'Be'; E = 'Stopped'; R = $false }
        @{ A = 'Running'; Op = 'NotBe'; E = 'Stopped'; R = $true }
        @{ A = 'Running'; Op = 'NotBe'; E = 'Running'; R = $false }
        @{ A = 'Running'; Op = 'Match'; E = '^run'; R = $true }
        @{ A = 'Running'; Op = 'Match'; E = '^stop'; R = $false }
        @{ A = 'Running'; Op = 'NotMatch'; E = '^stop'; R = $true }
        @{ A = 'Running'; Op = 'NotMatch'; E = '^run'; R = $false }
        @{ A = 5; Op = 'BeGreaterThan'; E = 4; R = $true }
        @{ A = 5; Op = 'BeGreaterThan'; E = 5; R = $false }
        @{ A = 5; Op = 'BeLessThan'; E = 6; R = $true }
        @{ A = 5; Op = 'BeLessThan'; E = 5; R = $false }
        # Types
        @{ A = 1; Op = 'Be'; E = '1'; R = $true }
        @{ A = [DayOfWeek]::Monday; Op = 'Be'; E = 'Monday'; R = $true }
        @{ A = [DayOfWeek]::Monday; Op = 'Be'; E = 'NoDay'; R = $false }
        @{ A = $true; Op = 'Be'; E = 'False'; R = $false }
        @{ A = $true; Op = 'Be'; E = 'True'; R = $true }
        @{ A = 'False'; Op = 'Be'; E = $true; R = $false }
        # Null and empty
        @{ A = $null; Op = 'Be'; E = $null; R = $true }
        @{ A = @(); Op = 'Be'; E = $null; R = $true }
        @{ A = ''; Op = 'Be'; E = $null; R = $false }
        @{ A = 'x'; Op = 'NotBe'; E = $null; R = $true }
        @{ A = $null; Op = 'BeLessThan'; E = 5; R = $false }
        @{ A = $null; Op = 'Match'; E = 'x'; R = $false }
        # Several values
        @{ A = 'a', 'a'; Op = 'Be'; E = 'a'; R = $true }
        @{ A = 'a', 'b'; Op = 'Be'; E = 'a'; R = $false }
        @{ A = 'a', 'b'; Op = 'NotBe'; E = 'a'; R = $false }
        @{ A = 'a', 'b'; Op = 'Match'; E = 'b'; R = $true }
        @{ A = 'a', 'b'; Op = 'NotMatch'; E = 'b'; R = $false }
        @{ A = 5, 9; Op = 'BeGreaterThan'; E = 6; R = $false }
        @{ A = 'a', 'b'; Op = 'Be'; E = 'a', 'b'; R = $true }
        @{ A = 'a', 'b'; Op = 'Be'; E = 'b', 'a'; R = $false }
        @{ A = 'a', 'b'; Op = 'Be'; E = @('a'); R = $false }
        @{ A = 'a', 'b'; Op = 'NotBe'; E = 'b', 'a'; R = $true }
    ) {
        InModuleScope poshspec -Parameters $_ {
            Compare-PoshspecValue -Actual $A -Operator $Op -Expected $E | Should-Be $R
        }
    }
}
