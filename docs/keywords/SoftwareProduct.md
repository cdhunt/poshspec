# SoftwareProduct

Tests that software is installed, by a regular expression.

- **Tests:** the uninstall registry keys of the computer
- **Needs:** Windows.

## Syntax

```text
SoftwareProduct <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Path` | Regular expression that the display name must match. |
| `Property` |  | The property to test. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The software is installed.

```powershell
SoftwareProduct 'Microsoft \.NET Framework 4\.6\.1'
```

The version.

```powershell
SoftwareProduct '^Microsoft SQL Server 2016$' DisplayVersion -Be 13.0.1100.286
```

The folder. `-Match` takes a regular expression, so escape backslashes.

```powershell
SoftwareProduct 'IIS 10.0 Express' InstallLocation -Match 'C:\\Program Files'
```

## Notes

- Several products can match. `-Be` must then hold for all of them. Use `^` and `$` to match the whole name.
- Software that is installed only for the current user is not found. [Package](Package.md) does find it.

## Properties

Only these properties can be tested:

- `DisplayVersion`
- `InstallLocation`
- `EstimatedSize`
