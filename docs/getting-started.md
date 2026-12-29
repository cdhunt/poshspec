# Getting started

## Install

You need PowerShell 7.4 or later, on Windows or Linux. This also installs Pester:

```powershell
Install-PSResource poshspec
```

You can also download a version from the [releases page](https://github.com/ticketmaster/poshspec/releases).

## Write a test

Create a file whose name ends in `.Tests.ps1`, for example `Server.Tests.ps1`:

```powershell
Import-Module poshspec

Describe 'Time service' {
    Service w32time
    Service w32time StartType -Be Automatic
}

Describe 'System' {
    Volume C FileSystem -Be NTFS
    Volume C SizeRemaining -BeGreaterThan 1GB
    Registry 'HKLM:\SOFTWARE\Callahan Auto\' -NotExist
}
```

Always start with `Import-Module poshspec`. Without it, PowerShell reads `Service w32time` as `Get-Service w32time`.

## Run it

```powershell
Invoke-Pester ./Server.Tests.ps1 -Output Detailed
```

PoshSpec turns every line into a Pester test with a readable name:

```text
Describing Time service
  [+] Service 'w32time' should exist 93ms
  [+] Service property 'StartType' for 'w32time' should be 'Automatic' 26ms

Describing System
  [+] Volume property 'FileSystem' for 'C' should be 'NTFS' 2.34s
  [+] Volume property 'SizeRemaining' for 'C' should be greater than '1073741824' 93ms
  [+] Registry 'Callahan Auto' should not exist 29ms
Tests Passed: 5, Failed: 0, Skipped: 0, Inconclusive: 0, NotRun: 0
```

Everything else is normal Pester. You can use `Context`, tags, and your own `It` blocks next to the keywords, and all the [output formats and options](https://pester.dev/docs/usage/configuration) of Pester.

## Next

- [Writing tests](writing-tests.md) explains the operators.
- The [list of keywords](README.md#keywords) shows what you can test.
- [poshspecdemo.ps1](../poshspecdemo.ps1) has more examples in one file.
- `Get-Help Service -Full` shows the help for a keyword in PowerShell.
