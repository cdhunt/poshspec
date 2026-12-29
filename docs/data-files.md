# Tests in data files

You can write tests as data, in a YAML, TOML, JSON or PSD1 file. That is useful if another tool generates the tests, or for people who do not write PowerShell. The tests are the same as those of the [keywords](README.md#keywords) in a script.

Data files need the module [Import-ConfigData](https://github.com/cdhunt/Import-ConfigData). It is not installed with poshspec:

```powershell
Install-PSResource Import-ConfigData
```

## Write a file

This is `web.yaml`:

```yaml
Describe: Web server
Tests:
  - Service: w32time
    Be: Running

  - TcpPort: localhost
    Port: 443
    Property: TcpTestSucceeded
    Be: true

  - Describe: Disk
    Tests:
      - Volume: C
        Property: SizeRemaining
        BeGreaterThan: 10GB
        Because: logs need room
```

It does the same as this script:

```powershell
Describe 'Web server' {
    Service w32time -Be Running
    TcpPort localhost 443 TcpTestSucceeded -Be $true
    Describe 'Disk' {
        Volume C SizeRemaining -BeGreaterThan 10GB -Because 'logs need room'
    }
}
```

## Run it

```powershell
Import-Module poshspec
Invoke-Poshspec ./web.yaml
```

You can give several files, and wildcards such as `./servers/*.toml`. All options of Pester are in `-Configuration`. This writes a result file, and sets the exit code for a build pipeline:

```powershell
Invoke-Poshspec ./web.yaml -Configuration @{
    Run        = @{ Exit = $true }
    TestResult = @{ Enabled = $true }
}
```

To use a data file next to other tests, import it in a `.Tests.ps1` file:

```powershell
Import-Module poshspec

Import-PoshspecTest $PSScriptRoot/web.yaml

Describe 'More tests' {
    It 'has a connected adapter' {
        Get-NetAdapter | Where-Object Status -EQ Up | Should-BePresent
    }
}
```

## Format

The file, and every group in it, has these fields:

| Field | Meaning |
|---|---|
| `Tests` | The list of tests and groups. They run in this order. |
| `Describe` | The name of the group. The file itself can do without; then its name is the file name. |
| `Tags` | Tags for the Pester filter. Optional. |
| `Plugins` | Names of the [plugins](README.md#plugins) that the file uses, such as `poshspec.Sql`. Optional, and only at the top of the file. They must be installed. |

A test has these fields:

- **One keyword**, with the target as its value.
- **`Property`**, if you want to test a property.
- **One [operator](writing-tests.md#operators)**, such as `Be` or `BeGreaterThan`. Write `NotExist: true` for `-NotExist`.
- **Other parameters** of the keyword, such as `Port` or `ContentMatch`. The page of the keyword shows them.
- **`Because`**, to give a reason.

Upper and lower case do not matter in the names of fields.

## The other formats

TOML:

```toml
Describe = "Web server"

[[Tests]]
Service = "w32time"
Be = "Running"

[[Tests]]
TcpPort = "localhost"
Port = 443
Property = "TcpTestSucceeded"
Be = true

[[Tests]]
Describe = "Disk"

  [[Tests.Tests]]
  Volume = "C"
  Property = "SizeRemaining"
  BeGreaterThan = "10GB"
  Because = "logs need room"
```

JSON:

```json
{
  "Describe": "Web server",
  "Tests": [
    { "Service": "w32time", "Be": "Running" },
    { "TcpPort": "localhost", "Port": 443, "Property": "TcpTestSucceeded", "Be": true },
    {
      "Describe": "Disk",
      "Tests": [
        { "Volume": "C", "Property": "SizeRemaining", "BeGreaterThan": "10GB", "Because": "logs need room" }
      ]
    }
  ]
}
```

PSD1:

```psd1
@{
    Describe = 'Web server'
    Tests    = @(
        @{ Service = 'w32time'; Be = 'Running' }
        @{ TcpPort = 'localhost'; Port = 443; Property = 'TcpTestSucceeded'; Be = $true }
        @{
            Describe = 'Disk'
            Tests    = @(
                @{ Volume = 'C'; Property = 'SizeRemaining'; BeGreaterThan = 10GB; Because = 'logs need room' }
            )
        }
    )
}
```

## Good to know

- **Mistakes:** a file with a mistake fails, and none of its tests run. The message shows every mistake, with the number of the test. `test 3.1` is the first test in the group that is third in the list.
- **Only keywords:** a data file cannot run other commands, and cannot use variables. Use a script for tests that need those.
- **`true` and `false` in YAML:** `yes` and `no` are normal text.
- **Numbers in YAML:** `1.10` is read as 1.1, and `0644` as 644. Use quotes to keep them as text: `'1.10'`.
- **Backslashes:** TOML and JSON need two in a normal string: `"C:\\Temp"`. In TOML you can also use single quotes: `'C:\Temp'`.
- **Sizes:** `10GB` works for properties that are whole numbers, such as `SizeRemaining`. For a property with decimals, write the number.
- **Null:** TOML has no null, so `-Be $null` is not possible there.
