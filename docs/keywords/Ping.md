# Ping

Tests that a computer answers a ping, or tests a property of the reply.

- **Tests:** the output of `Test-Connection`
- **Needs:** Windows or Linux. On Linux without root, the `ping` tool.

## Syntax

```text
Ping <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `ComputerName` | The DNS name or IP address of the computer. |
| `Property` |  | The property to test. The default is `PingSucceeded`. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan` and `-BeLessThan`. This keyword does not have `-NotExist`.

## Examples

The computer answers.

```powershell
Ping localhost
```

The computer answers within 50 milliseconds.

```powershell
Ping localhost Latency -BeLessThan 50
```

The computer does not answer.

```powershell
Ping 192.0.2.1 PingSucceeded -Be $false
```

## Notes

- A firewall can block pings, so a computer that does not answer can still be running. Use [TcpPort](TcpPort.md) to test a service.
- A name that cannot be resolved fails the test, also with `PingSucceeded -Be $false`. Otherwise a typing error would make that test pass.
- While poshspec is loaded, `ping` in PowerShell is this keyword. On Windows, use `ping.exe` for the command-line tool. On Linux, use its path, such as `/usr/bin/ping`.

## Properties

Only these properties can be tested:

- `PingSucceeded`
- `Status`, such as `Success` or `TimedOut`
- `Address`, only if the computer answers
- `Latency` in milliseconds, only if the computer answers
