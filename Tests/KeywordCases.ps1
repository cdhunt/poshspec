# One entry per keyword, or one per platform if it works differently on each.
#   Platform         'Windows' (default), 'Linux' or 'Any'
#   Command, Filter  the command the keyword must call, and the arguments it must pass
#   Output           what the mocked command returns
#   Pass, Name       a call that must pass, and the test name it must generate
#   Fail             a call that must fail with the same output
#   Present, Absent  calls that must fail and pass when the resource does not exist
#   Missing          how the command reports that: 'Error' (default) or 'Empty'
@(
    @{ Keyword = 'Service'; Command = 'Get-Service'; Filter = { $Name -eq 'w32time' }
        Output = { [PSCustomObject]@{ Status = 'Running' } }
        Pass = { Service w32time -Be Running }; Name = "Service property 'Status' for 'w32time' should be 'Running'"
        Fail = { Service w32time Status -Be Stopped }; Present = { Service w32time }; Absent = { Service w32time -NotExist }
    }
    @{ Keyword = 'File'; Platform = 'Any'; Command = 'Get-Item'; Filter = { $LiteralPath -eq '/none/a.txt' }
        Output = { [PSCustomObject]@{ Length = 5 } }
        Pass = { File /none/a.txt Length -BeGreaterThan 0 }; Name = "File property 'Length' for 'a.txt' should be greater than '0'"
        Fail = { File /none/a.txt -NotExist }; Present = { File /none/a.txt }; Absent = { File /none/a.txt -NotExist }
    }
    @{ Keyword = 'Folder'; Platform = 'Any'; Command = 'Get-Item'; Filter = { $LiteralPath -eq '/none' }
        Output = { [PSCustomObject]@{ Name = 'none' } }
        Pass = { Folder /none }; Name = "Folder '/none' should exist"
        Fail = { Folder /none -NotExist }; Present = { Folder /none }; Absent = { Folder /none -NotExist }
    }
    @{ Keyword = 'Registry'; Command = 'Get-Item'; Filter = { $LiteralPath -eq 'HKLM:\none\Key' }
        Output = { [PSCustomObject]@{ PSPath = 'x' } }
        Pass = { Registry HKLM:\none\Key }; Name = "Registry 'Key' should exist"
        Fail = { Registry HKLM:\none\Key -NotExist }; Present = { Registry HKLM:\none\Key Value }; Absent = { Registry HKLM:\none\Key -NotExist }
    }
    @{ Keyword = 'Http'; Platform = 'Any'; Command = 'Invoke-WebRequest'; Filter = { $Uri -eq 'http://localhost/' -and $SkipHttpErrorCheck }
        Output = { [PSCustomObject]@{ StatusCode = 404 } }
        Pass = { Http http://localhost StatusCode -Be 404 }; Name = "Http property 'StatusCode' for 'http://localhost' should be '404'"
        Fail = { Http http://localhost StatusCode -Be 200 }
    }
    @{ Keyword = 'TcpPort'; Command = 'Test-NetConnection'; Filter = { $ComputerName -eq 'localhost' -and $Port -eq 80 }
        Output = { [PSCustomObject]@{ TcpTestSucceeded = $true } }
        Pass = { TcpPort localhost 80 TcpTestSucceeded -Be $true }; Name = "TcpPort property 'TcpTestSucceeded' for 'localhost' at '80' should be `$True"
        Fail = { TcpPort localhost 80 TcpTestSucceeded -Be $false }
    }
    @{ Keyword = 'Hotfix'; Command = 'Get-HotFix'; Filter = { $Id -eq 'KB1' }
        Output = { [PSCustomObject]@{ HotFixID = 'KB1' } }
        Pass = { Hotfix KB1 }; Name = "Hotfix 'KB1' should exist"
        Fail = { Hotfix KB1 -NotExist }; Present = { Hotfix KB1 }; Absent = { Hotfix KB1 -NotExist }
    }
    @{ Keyword = 'CimObject'; Command = 'Get-CimInstance'; Filter = { $ClassName -eq 'MSFT_X' -and $Namespace -eq 'root/a' }
        Output = { [PSCustomObject]@{ Mode = 'On' } }
        Pass = { CimObject root/a/MSFT_X Mode -Be On }; Name = "CimObject property 'Mode' for 'MSFT_X' at 'root/a' should be 'On'"
        Fail = { CimObject root/a/MSFT_X Mode -Be Off }; Present = { CimObject root/a/MSFT_X Mode }; Absent = { CimObject root/a/MSFT_X Mode -NotExist }
        Missing = 'Empty'
    }
    @{ Keyword = 'DnsHost'; Command = 'Resolve-DnsName'; Filter = { $Name -eq 'a.test' -and $DnsOnly -and $NoHostsFile }
        Output = { [PSCustomObject]@{ IPAddress = '10.0.0.1' } }
        Pass = { DnsHost a.test IPAddress -Be 10.0.0.1 }; Name = "DnsHost property 'IPAddress' for 'a.test' should be '10.0.0.1'"
        Fail = { DnsHost a.test -NotExist }; Present = { DnsHost a.test }; Absent = { DnsHost a.test -NotExist }
        Missing = 'Dns'
    }
    @{ Keyword = 'Firewall'; Command = 'Get-NetFirewallRule'; Filter = { $DisplayName -eq 'putty.exe' }
        Output = { [PSCustomObject]@{ Action = 'Allow' }; [PSCustomObject]@{ Action = 'Allow' } }
        Pass = { Firewall putty.exe Action -Be Allow }; Name = "Firewall property 'Action' for 'putty.exe' should be 'Allow'"
        Fail = { Firewall putty.exe Action -Be Block }; Present = { Firewall putty.exe }; Absent = { Firewall putty.exe -NotExist }
    }
    @{ Keyword = 'Interface'; Command = 'Get-NetAdapter'; Filter = { $Name -eq 'eth0' }
        Output = { [PSCustomObject]@{ Status = 'Up' } }
        Pass = { Interface eth0 Status -Be up }; Name = "Interface property 'Status' for 'eth0' should be 'up'"
        Fail = { Interface eth0 Status -Be Down }; Present = { Interface eth0 }; Absent = { Interface eth0 -NotExist }
    }
    @{ Keyword = 'LocalGroup'; Command = 'Get-CimInstance'; Filter = { $ClassName -eq 'Win32_Group' -and $Filter -eq "LocalAccount = True AND Name = 'A\'B'" }
        Output = { [PSCustomObject]@{ Name = 'x' } }
        Pass = { LocalGroup "A'B" }; Name = "LocalGroup 'A'B' should exist"
        Fail = { LocalGroup "A'B" -NotExist }; Present = { LocalGroup "A'B" }; Absent = { LocalGroup "A'B" -NotExist }
        Missing = 'Empty'
    }
    @{ Keyword = 'LocalUser'; Command = 'Get-CimInstance'; Filter = { $ClassName -eq 'Win32_UserAccount' -and $Filter -eq "LocalAccount = True AND Name = 'Guest'" }
        Output = { [PSCustomObject]@{ Disabled = $true } }
        Pass = { LocalUser Guest Disabled -Be $true }; Name = "LocalUser property 'Disabled' for 'Guest' should be `$True"
        Fail = { LocalUser Guest Disabled -Be $false }; Present = { LocalUser Guest }; Absent = { LocalUser Guest -NotExist }
        Missing = 'Empty'
    }
    @{ Keyword = 'Share'; Command = 'Get-CimInstance'; Filter = { $ClassName -eq 'Win32_Share' -and $Filter -eq "Name = 'S'" }
        Output = { [PSCustomObject]@{ Path = 'D:\S' } }
        Pass = { Share S Path -Be D:\S }; Name = "Share property 'Path' for 'S' should be 'D:\S'"
        Fail = { Share S -NotExist }; Present = { Share S }; Absent = { Share S -NotExist }
        Missing = 'Empty'
    }
    @{ Keyword = 'Package'; Command = 'Get-PoshspecInstalledProgram'; Filter = { $IncludeUser }
        Output = { [PSCustomObject]@{ DisplayName = 'App 10'; DisplayVersion = '9' }; [PSCustomObject]@{ DisplayName = 'App [x]'; DisplayVersion = '1.1' } }
        Pass = { Package 'App [x]' Version -Be 1.1 }; Name = "Package property 'Version' for 'App [x]' should be '1.1'"
        Fail = { Package 'App*' Version -Be 1.1 }; Present = { Package App }; Absent = { Package App -NotExist }
        Missing = 'Empty'
    }
    @{ Keyword = 'SoftwareProduct'; Command = 'Get-PoshspecInstalledProgram'; Filter = { -not $IncludeUser }
        Output = { [PSCustomObject]@{ DisplayName = 'App 10'; DisplayVersion = '9' }; [PSCustomObject]@{ DisplayName = 'Other'; DisplayVersion = '1' } }
        Pass = { SoftwareProduct '^App' DisplayVersion -Be 9 }; Name = "SoftwareProduct property 'DisplayVersion' for '^App' should be '9'"
        Fail = { SoftwareProduct '^App' -NotExist }; Present = { SoftwareProduct App }; Absent = { SoftwareProduct App -NotExist }
        Missing = 'Empty'
    }
    @{ Keyword = 'Volume'; Command = 'Get-Volume'; Filter = { $DriveLetter -eq 'C' -or $FileSystemLabel -eq 'C' }
        Output = { [PSCustomObject]@{ DriveType = 'Fixed' } }
        Pass = { Volume C DriveType -Be Fixed }; Name = "Volume property 'DriveType' for 'C' should be 'Fixed'"
        Fail = { Volume C DriveType -Be CD-ROM }; Present = { Volume C }; Absent = { Volume C -NotExist }
    }
    @{ Keyword = 'ServerFeature'; Command = 'Get-WindowsFeature'; Filter = { $Name -eq 'Web-Server' }
        Output = { [PSCustomObject]@{ Installed = $false; InstallState = 'Available' } }
        Pass = { ServerFeature Web-Server -Be $false }; Name = "ServerFeature property 'Installed' for 'Web-Server' should be `$False"
        Fail = { ServerFeature Web-Server }; Present = { ServerFeature Web-Server }; Absent = { ServerFeature Web-Server -NotExist }
    }
    @{ Keyword = 'WebSite'; Command = 'Get-IISSite'; Filter = { $Name -eq 'Test' }
        Output = { [PSCustomObject]@{ State = 'Started'; Applications = @{ '/' = [PSCustomObject]@{ Path = '/' } } } }
        Pass = { WebSite Test 'Applications["/"].Path' -Be / }; Name = "WebSite property 'Applications[`"/`"].Path' for 'Test' should be '/'"
        Fail = { WebSite Test -Be Stopped }; Present = { WebSite Test }; Absent = { WebSite Test -NotExist }
        Missing = 'Empty'
    }
    @{ Keyword = 'AppPool'; Command = 'Get-IISAppPool'; Filter = { $Name -eq 'Test' }
        Output = { [PSCustomObject]@{ State = 'Started' } }
        Pass = { AppPool Test -Be Started }; Name = "AppPool property 'State' for 'Test' should be 'Started'"
        Fail = { AppPool Test State -Be Stopped }; Present = { AppPool Test }; Absent = { AppPool Test -NotExist }
        Missing = 'Empty'
    }
    @{ Keyword = 'AuditPolicy'; Command = 'auditpol.exe'; Filter = { "$args" -eq '/get /category:Logon/Logoff' }
        Output = { $global:LASTEXITCODE = 0; 'Category/Subcategory      Setting'; 'Logon/Logoff'; '  Logon Other             No Auditing'; '  Logon                   Success and Failure' }
        Pass = { AuditPolicy Logon/Logoff Logon -Be 'Success and Failure' }; Name = "AuditPolicy 'Logon' should be 'Success and Failure'"
        Fail = { AuditPolicy Logon/Logoff Logoff -NotBe x }
    }
    @{ Keyword = 'UserRightsAssignment'; Command = 'Get-AccountsWithUserRight'; Filter = { $Right -eq 'SeNetworkLogonRight' }
        Output = { [PSCustomObject]@{ Account = 'BUILTIN\Users', 'BUILTIN\Administrators' } }
        Pass = { UserRightsAssignment ByRight SeNetworkLogonRight -Be BUILTIN\Users, BUILTIN\Administrators }
        Name = "UserRightsAssignment 'SeNetworkLogonRight' should be @('BUILTIN\Users', 'BUILTIN\Administrators')"
        Fail = { UserRightsAssignment ByRight SeNetworkLogonRight -Be BUILTIN\Users }
    }
    @{ Keyword = 'SecurityOption'; Command = 'Get-PoshspecSecurityPolicy'; Filter = { $true }
        Output = { @{ 'System Access' = @{ EnableGuestAccount = '0'; NewAdministratorName = '"Boss"' }; 'Registry Values' = @{} } }
        Pass = { SecurityOption 'Accounts: Guest account status' -Be Disabled }; Name = "SecurityOption 'Accounts: Guest account status' should be 'Disabled'"
        Fail = { SecurityOption 'Accounts: Guest account status' -Be Enabled }
    }
    @{ Keyword = 'Ping'; Platform = 'Any'; Command = 'Test-Connection'; Filter = { $TargetName -eq 'a.test' -and $Count -eq 1 }
        Output = { [PSCustomObject]@{ Status = 'Success'; Address = '10.0.0.1'; Latency = 5 } }
        Pass = { Ping a.test }; Name = "Ping property 'PingSucceeded' for 'a.test' should be `$True"
        Fail = { Ping a.test Latency -BeLessThan 5 }
    }
    @{ Keyword = 'RunningProcess'; Platform = 'Any'; Command = 'Get-Process'; Filter = { $Name -eq 'sshd' }
        Output = { [PSCustomObject]@{ WorkingSet64 = 5 } }
        Pass = { RunningProcess sshd WorkingSet64 -BeLessThan 9 }; Name = "RunningProcess property 'WorkingSet64' for 'sshd' should be less than '9'"
        Fail = { RunningProcess sshd -NotExist }; Present = { RunningProcess sshd }; Absent = { RunningProcess sshd -NotExist }
    }
    @{ Keyword = 'TcpPort'; Platform = 'Linux'; Command = 'Test-Connection'; Filter = { $TargetName -eq 'localhost' -and $TcpPort -eq 80 -and $Detailed }
        Output = { [PSCustomObject]@{ TargetAddress = '::1'; Port = 80; Connected = $true } }
        Pass = { TcpPort localhost 80 TcpTestSucceeded -Be $true }; Name = "TcpPort property 'TcpTestSucceeded' for 'localhost' at '80' should be `$True"
        Fail = { TcpPort localhost 80 InterfaceAlias -Be x }
    }
    @{ Keyword = 'Volume'; Platform = 'Linux'; Command = 'Get-PSDrive'; Filter = { $PSProvider -eq 'FileSystem' }
        Output = { [PSCustomObject]@{ Root = '/'; Used = 2; Free = 3 } }
        Pass = { Volume / Size -Be 5 }; Name = "Volume property 'Size' for '/' should be '5'"
        Fail = { Volume / SizeRemaining -Be 5 }
    }
)
