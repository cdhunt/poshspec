<h1>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <img src="assets/logo.svg" alt="poshspec" height="72">
  </picture>
</h1>

An infrastructure testing DSL running in Pester. One line describes one test, and poshspec writes the Pester `It` block for you.

[![Build](https://github.com/cdhunt/poshspec/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/cdhunt/poshspec/actions/workflows/test.yml)
[![PowerShell Gallery](https://img.shields.io/powershellgallery/v/poshspec)](https://www.powershellgallery.com/packages/poshspec)
[![Downloads](https://img.shields.io/powershellgallery/dt/poshspec)](https://www.powershellgallery.com/packages/poshspec)

```powershell
Import-Module poshspec

Describe 'Web server' {
    Service w32time -Be Running
    Service Telnet -NotExist
    File    C:\inetpub\wwwroot\iisstart.htm
    Http    http://localhost StatusCode -Be 200
    Volume  C SizeRemaining -BeGreaterThan 10GB -Because 'logs need room'
}
```

Save it as `WebServer.Tests.ps1` and run `Invoke-Pester ./WebServer.Tests.ps1`. With `-Output Detailed`, Pester shows every test. This is the output of a larger example, with one failure:

![Pester output with 13 passed tests and 1 failed test, which says: Expected property Status to be Running, but got Stopped](https://raw.githubusercontent.com/cdhunt/poshspec/main/exampleoutput.png)

## Install

```powershell
Install-PSResource poshspec
```

Needs PowerShell 7.4 or later, on Windows or Linux, and Pester 6.3.0 or later. For Windows PowerShell 5.1 or Pester 5 and earlier, stay on poshspec 2.2.8.

## Documentation

The [documentation](docs/README.md) has guides and a page for every keyword. This is a short version.

## Writing tests

`Keyword Target [Property] [operator]`

| Operator | The test passes when |
|---|---|
| none | the resource, or the property if you name one, exists |
| `-NotExist` | it does not exist |
| `-Be`, `-NotBe` | the value is, or is not, equal. Not case-sensitive. |
| `-Match`, `-NotMatch` | the value matches, or does not match, a regular expression |
| `-BeGreaterThan`, `-BeLessThan` | the value is greater or less |

Use one operator per test. Add `-Because` to explain a failure.

- **Import the module in every spec file.** Without it, PowerShell reads `Service w32time` as `Get-Service w32time`.
- If the resource or property is missing, every comparison fails, including `-NotBe` and `-NotMatch`.
- If there are several values, `-Be`, `-BeGreaterThan` and `-BeLessThan` must hold for all of them, and `-Match` for at least one. `-NotBe` and `-NotMatch` mean that none may be equal or match. `-Be` with a list compares item by item, in order.
- A property can be a path: `AppPool Site ProcessModel.IdentityType` or `WebSite Site 'Applications["/"].Path'`.

### Keywords

`AppPool`, `AuditPolicy`, `CimObject`, `DnsHost`, `File`, `Firewall`, `Folder`, `Hotfix`, `Http`, `Interface`, `LocalGroup`, `LocalUser`, `Package`, `Ping`, `Registry`, `RunningProcess`, `SecurityOption`, `ServerFeature`, `Service`, `Share`, `SoftwareProduct`, `TcpPort`, `UserRightsAssignment`, `Volume`, `WebSite`

Run `Get-Help <keyword> -Examples` for examples. Some have special needs:
- `AuditPolicy`, `SecurityOption` and `UserRightsAssignment` must run as Administrator.
- `WebSite` and `AppPool` need the IIS management tools.
- `ServerFeature` needs Windows Server.

### Linux

These keywords work on Linux, using the cmdlets that PowerShell has there:

| Keyword | Cmdlet | Notes |
|---|---|---|
| `File`, `Folder` | `Get-Item`, `Get-Content` | Can also test `UnixMode`, `User` and `Group` |
| `Http` | `Invoke-WebRequest` | |
| `Ping` | `Test-Connection` | Without root, needs the `ping` tool |
| `RunningProcess` | `Get-Process` | |
| `TcpPort` | `Test-Connection` | Only `TcpTestSucceeded`, `PingSucceeded`, `ComputerName`, `RemoteAddress` and `RemotePort`. Without root, `PingSucceeded` needs the `ping` tool. |
| `Volume` | `Get-PSDrive` | Only `/` and the temporary folder, and only `Size`, `SizeRemaining` and `Path` |

```powershell
Describe 'Linux server' {
    RunningProcess sshd
    File /etc/shadow UnixMode -Be '-rw-r-----'
    Volume / SizeRemaining -BeGreaterThan 1GB
}
```

All other keywords fail with "only supported on Windows", also with `-NotExist`. In a spec for both platforms, put them inside `if ($IsWindows) { ... }`. For anything else, pipe a command to an assertion in an `It` block.

## Using the assertions directly

The assertions behind the keywords take any object from the pipeline, in a normal `It` block:

```powershell
It 'has at least one connected adapter' {
    Get-NetAdapter | Where-Object Status -eq Up | Should-BePresent
}

It 'runs the time service' {
    Get-Service w32time | Should-HaveProperty Status -Be Running
}
```

They are `Should-BePresent`, `Should-BeAbsent`, `Should-HaveProperty`, `Should-NotHaveProperty` and `Should-HaveValue`. Write `Get-Service` in full here, because `Service` is a poshspec keyword.

## Tests in YAML, TOML, JSON or PSD1

The same tests can be data instead of a script:

```yaml
Describe: Web server
Tests:
  - Service: w32time
    Be: Running
  - Service: Telnet
    NotExist: true
```

Run it with `Invoke-Poshspec ./web.yaml`, or use `Import-PoshspecTest` in a normal spec. This needs the module `Import-ConfigData`. See [Tests in data files](docs/data-files.md).

## Plugins

Plugins are separate modules with more keywords:

- [poshspec.Sql](Plugins/poshspec.Sql/README.md) tests connections to SQL Server.
- [poshspec.Azure](Plugins/poshspec.Azure/README.md) tests Azure resources, with the Az modules.
- [poshspec.Kubernetes](Plugins/poshspec.Kubernetes/README.md) tests Kubernetes resources.

You can publish your own, without a release of poshspec. See [Create a plugin](docs/create-a-plugin.md).

## Upgrading from version 2

Version 3 does not accept `{ Should ... }` blocks. Replace the block with an operator:

| Version 2 | Version 3 |
|---|---|
| `Service w32time Status { Should -Be Running }` | `Service w32time Status -Be Running` |
| `Service w32time Status { Should -Not -Be Stopped }` | `Service w32time Status -NotBe Stopped` |
| `File C:\a.txt { Should -Exist }` | `File C:\a.txt` |
| `File C:\a.txt { Should -Not -Exist }` | `File C:\a.txt -NotExist` |
| `File C:\a.txt { Should -FileContentMatch 'x' }` | `File C:\a.txt -ContentMatch 'x'` |
| `Hotfix KB1 { Should -Not -BeNullOrEmpty }` | `Hotfix KB1` |
| `Hotfix KB1 { Should -BeNullOrEmpty }` | `Hotfix KB1 -NotExist` |
| `Http $url RawContent { Should -Not -Match 'x' }` | `Http $url RawContent -NotMatch 'x'` |
| `ServerFeature Web-Server { Should -Be $true }` | `ServerFeature Web-Server` |
| `CimObject MSFT_X 'Where({...}).Count' { Should -Be 2 }` | `It 'has two' { @(Get-CimInstance MSFT_X \| Where-Object {...}).Count \| Should-Be 2 }` |

The [changelog](CHANGELOG.md) lists the other changes in behavior.

## Build

`./Build.ps1 -Task Test` builds poshspec and the plugins to `Release` and tests those copies. The tests need the module `Import-ConfigData`. GitHub Actions runs the same tests on every push.

To publish a version to the PowerShell Gallery:

1. Set the version in `poshspec.psd1` and its release date in `CHANGELOG.md`, and push the commit.
2. Push a tag with the same version: `git tag v3.0.0`, then `git push origin v3.0.0`. `origin` is the remote for `cdhunt/poshspec`.

A plugin in `Plugins` has its own version and changelog. Its tag starts with its name: `poshspec.Sql-v1.0.0`. Publish the version of poshspec that it requires first.

The [Publish workflow](.github/workflows/publish.yml) checks the version, runs all tests, and then publishes. It uses the API key in the repository secret `NUGETAPIKEY`.

## Changelog and license

See the [changelog](CHANGELOG.md) for the changes in each version. Licensed under the [MIT License](LICENSE).
