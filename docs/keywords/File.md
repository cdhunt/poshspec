# File

Tests that a file exists, or tests its contents or properties.

- **Tests:** the output of `Get-Item`, and `Get-Content` for the contents
- **Needs:** Windows or Linux.

## Syntax

```text
File <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Path` | The path of the file. |
| `Property` |  | An optional property of the file to test, such as Length. On Linux also UnixMode, User and Group. |
| `-ContentMatch` | | A regular expression that at least one line must match. Use it instead of an operator. |
| `-NotContentMatch` | | A regular expression that no line may match. Use it instead of an operator. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The file exists.

```powershell
File C:\inetpub\wwwroot\iisstart.htm
```

At least one line matches a regular expression.

```powershell
File C:\inetpub\wwwroot\iisstart.htm -ContentMatch 'text-align:center'
```

No line matches.

```powershell
File C:\app\app.config -NotContentMatch 'debug="true"'
```

The file is not empty.

```powershell
File C:\inetpub\wwwroot\iisstart.htm Length -BeGreaterThan 0
```

The file does not exist.

```powershell
File C:\Temp\install.log -NotExist
```

The permissions of a file on Linux.

```powershell
File /etc/shadow UnixMode -Be '-rw-r-----'
```

## Notes

`-ContentMatch` and `-NotContentMatch` test one line at a time, so a pattern cannot span lines. If the file does not exist or cannot be read, both fail.

A folder at this path also counts as existing.
