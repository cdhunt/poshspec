# DnsHost

Tests that a host name resolves in DNS.

- **Tests:** the output of `Resolve-DnsName`
- **Needs:** Windows.

## Syntax

```text
DnsHost <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Name` | The host name to resolve. |
| `Property` |  | An optional property of the DNS records to test. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The name resolves.

```powershell
DnsHost www.google.com
```

The name does not resolve.

```powershell
DnsHost nonexistenthost.mymadeupdomain.tld -NotExist
```

One of the records has this address.

```powershell
DnsHost server1.example.com IPAddress -Match '^192\.0\.2\.10$'
```

## Notes

The hosts file and other name services are not used, only DNS.

A property must exist on every record. Names that are an alias also return a CNAME record, which has no `IPAddress`, so testing that property fails for them.
