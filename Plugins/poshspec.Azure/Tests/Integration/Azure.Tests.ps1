# Runs the real commands of the Az modules against a stand-in for Azure. That shows that the parameters are right, that
# the properties in the examples exist, and that a missing resource is told apart from every other error.

BeforeDiscovery {
    . $PSScriptRoot/../../../Setup.ps1 poshspec.Azure
    $examples = foreach ($command in (Get-Command -Module poshspec.Azure).Name) {
        foreach ($example in (Get-Help $command -Full).examples.example) {
            if ($example.code -notmatch '-NotExist') { @{ Keyword = $command; Example = $example.code } }
        }
    }
    $keywords = (Get-Command -Module poshspec.Azure).Name
}

BeforeAll {
    . $PSScriptRoot/../../../Setup.ps1 poshspec.Azure
    & $PSScriptRoot/Start-FakeAzure.ps1

    # The parameters after the name: a resource group for most, a server and a resource group, or nothing.
    function Get-Scope($Keyword) {
        switch ($Keyword) { AzResourceGroup { , @() } AzSqlDatabase { , @('poshspecsql', 'rg') } default { , @('rg') } }
    }
}

AfterAll { Get-Job FakeAzure -ErrorAction Ignore | Remove-Job -Force }

Describe 'With the real Az commands' {
    It 'passes the example: <Example>' -ForEach $examples {
        $test = Invoke-Spec -Data @{ C = $Example } { param($C) Describe d { & ([scriptblock]::Create($C)) } }
        "$($test.ErrorRecord)" | Should-Be ''
        $test.Result | Should-Be 'Passed'
    }

    It '<_> tells a missing resource from an error' -ForEach $keywords {
        $tests = Invoke-Spec -Data @{ K = $_; S = (Get-Scope $_) } {
            param($K, $S)
            Describe d {
                & $K poshspecfound @S
                & $K poshspecfound @S -NotExist
                & $K poshspecnone @S
                & $K poshspecnone @S -NotExist
                & $K poshspecdenied @S
                & $K poshspecdenied @S -NotExist
                & $K poshspecnosub @S -NotExist
            }
        }
        # These two commands hide every 404, so a wrong subscription cannot be told apart. The README mentions it.
        $wrongSubscription = $_ -in 'AzKeyVault', 'AzAppServicePlan' ? 'Passed' : 'Failed'
        $tests.Result -join ',' | Should-Be "Passed,Failed,Failed,Passed,Failed,Failed,$wrongSubscription"
        foreach ($i in 4, 5) { "$($tests[$i].ErrorRecord)" | Should-MatchString 'authorization|Forbidden|AuthorizationFailed' }
    }
}
