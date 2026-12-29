# RunningProcess

Tests that a process is running, or tests one of its properties.

- **Tests:** the output of `Get-Process`
- **Needs:** Windows or Linux.

## Syntax

```text
RunningProcess <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Name` | The name of the process, without .exe. |
| `Property` |  | An optional property of the process to test. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The process is running.

```powershell
RunningProcess sshd
```

The process is not running.

```powershell
RunningProcess telnetd -NotExist
```

The process uses less than 500 MB of memory.

```powershell
RunningProcess nginx WorkingSet64 -BeLessThan 500MB
```

## Notes

- When several processes have the same name, `-Be`, `-BeGreaterThan` and `-BeLessThan` must hold for each of them.
- The keyword is not called `Process`, because PowerShell reserves that word at the start of a script block.
