# CimObject

Tests a property of the instances of a CIM class.

- **Tests:** the output of `Get-CimInstance`
- **Needs:** Windows.

## Syntax

```text
CimObject <Target> <Property> [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `ClassName` | The CIM class name, optionally with its namespace: namespace/className. |
| `Property` |  | The property to test. Paths such as Prop.SubProp and Items[0].Name are supported. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

A class in the default namespace.

```powershell
CimObject Win32_OperatingSystem SystemDirectory -Be C:\WINDOWS\system32
```

A class in another namespace.

```powershell
CimObject root/Microsoft/Windows/Defender/MSFT_MpComputerStatus AntivirusEnabled -Be $true
```

## Notes

A class can have many instances. `-Be` must then hold for all of them. To test only some, or to count them, filter them in an `It` block:

```powershell
It 'has no disabled scheduled tasks for backups' {
    Get-CimInstance -Namespace root/Microsoft/Windows/TaskScheduler -ClassName MSFT_ScheduledTask |
        Where-Object { $_.TaskName -match 'backup' -and $_.State -eq 1 } |
        Should-BeAbsent
}
```
