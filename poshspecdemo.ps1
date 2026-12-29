#Requires -Version 7.4
#Requires -Modules poshspec

Describe 'Services' {
    Service w32time Status -Be Running
    Service bits Status -Be Stopped
    Service Telnet -NotExist
}

Describe 'Files' {
    File C:\inetpub\wwwroot\iisstart.htm
    File C:\inetpub\wwwroot\iisstart.htm -ContentMatch 'text-align:center'
}

Describe 'Registry' {
    Registry HKLM:\SOFTWARE\Microsoft\Rpc\ClientProtocols
    Registry HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\ 'SyncDomainWithMembership' -Be 1
    Registry 'HKLM:\SOFTWARE\Callahan Auto\' -NotExist
}

Describe 'Http' {
    TcpPort localhost 80 PingSucceeded -Be $true
    TcpPort localhost 80 TcpTestSucceeded -Be $true
    Http http://localhost StatusCode -Be 200
    Http http://localhost RawContent -Match 'X-Powered-By: ASP.NET'
    Http http://localhost RawContent -NotMatch 'X-Powered-By: Cobal'
}

Describe 'Hotfix' {
    Hotfix KB3116900
    Hotfix KB1112233 -NotExist
}

Describe 'CimObject' {
    CimObject Win32_OperatingSystem SystemDirectory -Be C:\WINDOWS\system32
    CimObject root/Microsoft/Windows/Defender/MSFT_MpComputerStatus AntivirusEnabled -Be $true
}

Describe 'Firewall' {
    Firewall putty.exe Enabled -Be $true
    Firewall putty.exe Action -Be Allow
    Firewall putty.exe Profile -Be Private
}

Describe 'Volume' {
    Volume C DriveType -Be Fixed
    Volume C FileSystem -Be NTFS
    Volume C SizeRemaining -BeGreaterThan 1GB
    Volume ShouldNotExist -NotExist
}
