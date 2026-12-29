# Linux

PowerShell has fewer commands on Linux, so only some keywords work there:

| Keyword | Uses | Limits |
|---|---|---|
| [File](keywords/File.md), [Folder](keywords/Folder.md) | `Get-Item`, `Get-Content` | None. They can also test `UnixMode`, `User` and `Group`. |
| [Http](keywords/Http.md) | `Invoke-WebRequest` | None |
| [Ping](keywords/Ping.md) | `Test-Connection` | Without root, needs the `ping` tool |
| [RunningProcess](keywords/RunningProcess.md) | `Get-Process` | None |
| [TcpPort](keywords/TcpPort.md) | `Test-Connection` | Only some properties |
| [Volume](keywords/Volume.md) | `Get-PSDrive` | Only `/` and the temporary folder, and only the size and free space |

```powershell
Describe 'Web server' {
    RunningProcess nginx
    TcpPort localhost 443 TcpTestSucceeded -Be $true
    File /etc/nginx/nginx.conf User -Be root
    File /etc/nginx/nginx.conf -NotContentMatch 'TLSv1\.1'
    Volume / SizeRemaining -BeGreaterThan 1GB
}
```

All other keywords fail with "only supported on Windows", also with `-NotExist`. Otherwise a test like `Registry HKLM:\SOFTWARE\MyApp -NotExist` would pass only because Linux has no registry.

## One file for both platforms

```powershell
Describe 'Server' {
    Http http://localhost StatusCode -Be 200

    if ($IsWindows) {
        Service W3SVC -Be Running
    }
    else {
        RunningProcess nginx
    }
}
```

## Services and packages

There is no keyword for systemd services or for packages from apt or dnf. Use the native command in an `It` block:

```powershell
It 'runs nginx as a service' {
    systemctl is-active nginx | Should-HaveValue -Be active
}
```
