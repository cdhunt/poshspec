# TcpPort

Tests the connection to a TCP port.

- **Tests:** the output of `Test-NetConnection`, or `Test-Connection` on Linux
- **Needs:** Windows or Linux.

## Syntax

```text
TcpPort <Target> <Qualifier> <Property> [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `ComputerName` | The DNS name or IP address of the computer. |
| `Qualifier` | `Port` | The TCP port number. |
| `Property` |  | The property of the result to test. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan` and `-BeLessThan`. This keyword does not have `-NotExist`.

## Examples

The port is open.

```powershell
TcpPort localhost 80 TcpTestSucceeded -Be $true
```

The port is closed.

```powershell
TcpPort localhost 23 TcpTestSucceeded -Be $false
```

The computer answers a ping.

```powershell
TcpPort localhost 80 PingSucceeded -Be $true
```

## Notes

- On Linux, only `TcpTestSucceeded`, `PingSucceeded`, `ComputerName`, `RemoteAddress` and `RemotePort` are available. Without root, `PingSucceeded` needs the `ping` tool.
- `PingSucceeded` and `PingReplyDetails` test the computer, not the port. To test only that, use [Ping](Ping.md).

## Properties

Only these properties can be tested:

- `AllNameResolutionResults`
- `BasicNameResolution`
- `ComputerName`
- `Detailed`
- `DNSOnlyRecords`
- `InterfaceAlias`
- `InterfaceDescription`
- `InterfaceIndex`
- `IsAdmin`
- `LLMNRNetbiosRecords`
- `MatchingIPsecRules`
- `NameResolutionSucceeded`
- `NetAdapter`
- `NetRoute`
- `NetworkIsolationContext`
- `PingReplyDetails`
- `PingSucceeded`
- `RemoteAddress`
- `RemotePort`
- `SourceAddress`
- `TcpClientSocket`
- `TcpTestSucceeded`
- `TraceRoute`
