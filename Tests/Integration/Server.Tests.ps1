# Tests the keywords that need Administrator rights, IIS or Windows Server against the real system, without mocks.
#
# The "integration" job in .github/workflows/test.yml runs this on a GitHub runner, after Initialize-Runner.ps1 has installed
# IIS and set known audit policies. Build.ps1 does not run it. The tests fail, rather than being skipped, when a requirement is missing.

BeforeDiscovery {
    . $PSScriptRoot\..\Setup.ps1
    # Read the expected value in a different way than the keyword does.
    $administrator = (Get-LocalUser | Where-Object { "$($_.SID)" -like 'S-1-5-21-*-500' }).Name
    $bindings = ([xml](Get-Content C:\Windows\System32\inetsrv\config\applicationHost.config)).SelectNodes('//site[@name="Default Web Site"]/bindings/binding').Count
}
BeforeAll { . $PSScriptRoot\..\Setup.ps1 }

Describe 'AuditPolicy' {
    AuditPolicy System 'Security System Extension' -Be Success
    AuditPolicy Logon/Logoff Logon -Be 'Success and Failure'
    AuditPolicy Logon/Logoff Logoff -Be Failure
    AuditPolicy 'Object Access' 'File System' -Be 'No Auditing'
    AuditPolicy 'Object Access' 'File System' -NotMatch Success

    It 'can read every subcategory it accepts' {
        $accepted = (Get-Command AuditPolicy).Parameters.Target.Attributes.ValidValues
        $actual = auditpol.exe /list '/subcategory:*' | ForEach-Object Trim
        $accepted | Where-Object { $_ -notin $actual } | Should-BeNull
    }
}

Describe 'SecurityOption' {
    SecurityOption 'Accounts: Guest account status' -Be Disabled
    SecurityOption 'Accounts: Rename administrator account' -Be $administrator
    SecurityOption 'Domain member: Maximum machine account password age' -Be 30
    SecurityOption 'Accounts: Limit local account use of blank passwords to console logon only' -Be Enabled
    SecurityOption 'Accounts: Block Microsoft accounts' -Be $null
}

Describe 'UserRightsAssignment' {
    UserRightsAssignment ByRight SeTakeOwnershipPrivilege -Be BUILTIN\Administrators
    UserRightsAssignment ByRight SeBackupPrivilege -Match '^BUILTIN\\Administrators$'
    UserRightsAssignment ByRight SeTrustedCredManAccessPrivilege -Be $null
    UserRightsAssignment ByAccount BUILTIN\Administrators -Match SeBackupPrivilege
    UserRightsAssignment ByAccount BUILTIN\Administrators -NotMatch SeTcbPrivilege
    UserRightsAssignment ByAccount BUILTIN\Guests -NotMatch SeBackupPrivilege
}

Describe 'ServerFeature' {
    ServerFeature Web-Server
    ServerFeature Web-Server -Be $true
    ServerFeature Web-Server InstallState -Be Installed
    ServerFeature Telnet-Client -NotExist
    ServerFeature Telnet-Client InstallState -NotBe Installed
    ServerFeature No-Such-Feature -NotExist
}

Describe 'WebSite' {
    WebSite 'Default Web Site'
    WebSite 'Default Web Site' -Be Started
    WebSite 'Default Web Site' Name -Be 'Default Web Site'
    WebSite 'Default Web Site' Bindings.Count -Be $bindings
    WebSite 'Default Web Site' 'Bindings[0].Protocol' -Be http
    WebSite 'Default Web Site' 'Applications["/"].Path' -Be /
    WebSite NoSuchSite -NotExist
}

Describe 'AppPool' {
    AppPool DefaultAppPool
    AppPool DefaultAppPool -Be Started
    AppPool DefaultAppPool ManagedPipelineMode -Be Integrated
    AppPool DefaultAppPool ProcessModel.IdentityType -Be ApplicationPoolIdentity
    AppPool NoSuchPool -NotExist
}

Describe 'Wrong values' {
    It 'fails with the actual value' {
        $tests = Invoke-Spec {
            Describe d {
                AuditPolicy System 'Security System Extension' -Be Failure
                SecurityOption 'Accounts: Guest account status' -Be Enabled
                UserRightsAssignment ByRight SeTakeOwnershipPrivilege -Be BUILTIN\Users
                ServerFeature Web-Server -Be $false
                WebSite 'Default Web Site' -Be Stopped
                AppPool DefaultAppPool -Be Stopped
            }
        }
        $tests.Count | Should-Be 6
        foreach ($test in $tests) { "$($test.ErrorRecord)" | Should-MatchString '^Expected .* but got ' }
    }

    It 'fails for a missing resource' {
        $tests = Invoke-Spec {
            Describe d {
                ServerFeature Telnet-Client
                WebSite NoSuchSite
                AppPool NoSuchPool -NotBe Stopped
            }
        }
        $tests.Count | Should-Be 3
        foreach ($test in $tests) { "$($test.ErrorRecord)" | Should-MatchString 'was not found' }
    }
}
