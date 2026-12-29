# Tests the other Windows keywords against the real system, without mocks. See Initialize-Runner.ps1 for the setup.

BeforeDiscovery {
    . $PSScriptRoot\..\Setup.ps1
    # Take names and expected values from the runner where they differ per image, in another way than the keyword does.
    $adapter = [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() |
        Where-Object { $_.OperationalStatus -eq 'Up' -and $_.NetworkInterfaceType -eq 'Ethernet' -and $_.Name -notlike 'vEthernet*' } |
        Select-Object -First 1
    $hotfix = (Get-CimInstance Win32_QuickFixEngineering | Select-Object -First 1).HotFixID
    $gitVersion = (git --version) -replace '^git version (\d+\.\d+\.\d+).*', '$1'
    if (-not $adapter -or -not $hotfix -or -not $gitVersion) { throw 'The runner has no network adapter, hotfix or git to test with.' }
}
BeforeAll { . $PSScriptRoot\..\Setup.ps1 }

Describe 'Service and process' {
    Service W3SVC
    Service W3SVC -Be Running
    Service W3SVC StartType -Be Automatic
    Service poshspec-none -NotExist
    RunningProcess lsass
    RunningProcess poshspec-none -NotExist
}

Describe 'Files' {
    File C:\inetpub\wwwroot\iisstart.htm
    File C:\inetpub\wwwroot\iisstart.htm -ContentMatch 'text-align:center'
    File C:\inetpub\wwwroot\iisstart.htm -NotContentMatch 'poshspec'
    File C:\inetpub\wwwroot\poshspec.htm -NotExist
    Folder C:\inetpub\wwwroot
    Folder C:\poshspec-none -NotExist
}

Describe 'Registry' {
    Registry HKLM:\SOFTWARE\poshspec
    Registry HKLM:\SOFTWARE\poshspec log.level -Be 3
    Registry HKLM:\SOFTWARE\poshspec none -NotExist
    Registry HKLM:\SOFTWARE\poshspec\none -NotExist
}

Describe 'Network' {
    Http http://localhost StatusCode -Be 200
    Http http://localhost RawContent -Match 'Server: Microsoft-IIS'
    Http http://localhost/poshspec-none StatusCode -Be 404
    Ping localhost
    Ping localhost Latency -BeLessThan 1000
    Ping 192.0.2.1 PingSucceeded -Be $false
    TcpPort localhost 80 TcpTestSucceeded -Be $true
    TcpPort localhost 80 PingSucceeded -Be $true
    TcpPort localhost 1 TcpTestSucceeded -Be $false
    DnsHost github.com
    DnsHost poshspec-none.invalid -NotExist
    Interface $adapter.Name
    Interface $adapter.Name Status -Be Up
    Interface poshspec-none -NotExist
    Firewall 'poshspec rule' Action -Be Block
    Firewall 'poshspec rule' Enabled -Be $true
    Firewall 'poshspec rule' Profile -Be Private
    Firewall poshspec-none -NotExist
}

Describe 'Accounts and shares' {
    LocalUser poshspec-user
    LocalUser poshspec-user Disabled -Be $true
    LocalUser poshspec-none -NotExist
    LocalGroup poshspec-group
    LocalGroup poshspec-none -NotExist
    Share poshspec-share
    Share poshspec-share Path -Be C:\poshspec-share
    Share poshspec-none -NotExist
}

Describe 'System' {
    CimObject Win32_OperatingSystem SystemDirectory -Be C:\Windows\system32
    CimObject root/StandardCimv2/MSFT_NetFirewallProfile Name -Match Domain
    Volume C FileSystem -Be NTFS
    Volume C SizeRemaining -BeGreaterThan 1GB
    Volume poshspec-none -NotExist
    Hotfix $hotfix
    Hotfix KB0000001 -NotExist
    Package Git Version -Match "^$gitVersion"
    Package poshspec-none -NotExist
    SoftwareProduct '^Git$' DisplayVersion -Match "^$gitVersion"
    SoftwareProduct poshspec-none -NotExist
}

Describe 'Wrong values' {
    It 'fails with the actual value' {
        $tests = Invoke-Spec {
            Describe d {
                Service W3SVC -Be Stopped
                Registry HKLM:\SOFTWARE\poshspec log.level -Be 4
                Http http://localhost StatusCode -Be 404
                TcpPort localhost 80 TcpTestSucceeded -Be $false
                Firewall 'poshspec rule' Action -Be Allow
                LocalUser poshspec-user Disabled -Be $false
                Share poshspec-share Path -Be C:\
                Volume C FileSystem -Be FAT32
                Package Git Version -Be 0
            }
        }
        $tests.Count | Should-Be 9
        foreach ($test in $tests) { "$($test.ErrorRecord)" | Should-MatchString '^Expected property .* but got ' }
    }
}
