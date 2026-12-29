# Service

Tests a Windows service.

- **Tests:** the output of `Get-Service`
- **Needs:** Windows.

## Syntax

```text
Service <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Name` | The service name. |
| `Property` |  | The property to test. Defaults to Status. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The service is running. `Status` is the default property.

```powershell
Service w32time -Be Running
```

The service is stopped.

```powershell
Service bits -Be Stopped
```

The service starts automatically.

```powershell
Service w32time StartType -Be Automatic
```

The service does not exist.

```powershell
Service Telnet -NotExist
```

## Notes

`Service w32time` without an operator only tests that the service exists, not that it is running.

Linux has no `Get-Service`. Use [RunningProcess](RunningProcess.md) there.
