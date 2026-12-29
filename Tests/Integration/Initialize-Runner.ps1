<#
.SYNOPSIS
    Prepares a GitHub Actions runner for the integration tests.
.DESCRIPTION
    Installs IIS, changes audit policies and creates users, shares, firewall rules and so on, without cleaning up. It
    therefore refuses to run anywhere but on a GitHub-hosted runner, which is deleted after the job.
#>
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted') {
    throw 'This script changes the system. It only runs on a GitHub-hosted runner.'
}

if ($IsLinux) {
    # A process with a known name, and a web server.
    Set-Content /tmp/poshspecd '#!/bin/bash', 'while true; do sleep 60; done'
    chmod +x /tmp/poshspecd
    Start-Process nohup -ArgumentList '/tmp/poshspecd' -RedirectStandardOutput /dev/null
    $null = New-Item /tmp/poshspec-web -ItemType Directory
    Set-Content /tmp/poshspec-web/index.html '<h1>poshspec</h1>'
    Start-Process nohup -ArgumentList 'python3', '-m', 'http.server', '8080', '--directory', '/tmp/poshspec-web' -RedirectStandardOutput /dev/null
    for ($i = 0; $i -lt 20 -and -not (Test-Connection localhost -TcpPort 8080); $i++) { Start-Sleep -Milliseconds 500 }
    return
}

Install-WindowsFeature Web-Server -IncludeManagementTools | Format-List Success, RestartNeeded
Start-Service W3SVC

foreach ($policy in @{ Name = 'Security System Extension'; Success = 'enable'; Failure = 'disable' },
    @{ Name = 'Logon'; Success = 'enable'; Failure = 'enable' },
    @{ Name = 'Logoff'; Success = 'disable'; Failure = 'enable' },
    @{ Name = 'File System'; Success = 'disable'; Failure = 'disable' }) {
    auditpol.exe /set "/subcategory:$($policy.Name)" "/success:$($policy.Success)" "/failure:$($policy.Failure)"
    if ($LASTEXITCODE) { throw "auditpol.exe failed for $($policy.Name)." }
}

$null = New-Item HKLM:\SOFTWARE\poshspec
$null = New-ItemProperty HKLM:\SOFTWARE\poshspec -Name 'log.level' -Value 3
$null = New-LocalUser poshspec-user -NoPassword -Disabled
$null = New-LocalGroup poshspec-group
$null = New-Item C:\poshspec-share -ItemType Directory
$null = New-SmbShare -Name poshspec-share -Path C:\poshspec-share
# Two rules with the same display name, which is common for real programs.
foreach ($protocol in 'TCP', 'UDP') {
    $null = New-NetFirewallRule -DisplayName 'poshspec rule' -Protocol $protocol -LocalPort 9 -Action Block -Direction Inbound -Profile Private
}
