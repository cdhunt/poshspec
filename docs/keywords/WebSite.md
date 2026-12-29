# WebSite

Tests an IIS web site.

- **Tests:** the output of `Get-IISSite`
- **Needs:** Windows with the IIS management tools (the `IISAdministration` module).

## Syntax

```text
WebSite <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Path` | The name of the web site. |
| `Property` |  | The property to test, or a path such as Bindings.Count. Defaults to State. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The site is started. `State` is the default property.

```powershell
WebSite TestSite -Be Started
```

The number of bindings.

```powershell
WebSite TestSite Bindings.Count -Be 1
```

The protocol of the first binding.

```powershell
WebSite TestSite 'Bindings[0].Protocol' -Be http
```

The path of the root application.

```powershell
WebSite TestSite 'Applications["/"].Path' -Be /
```

The site does not exist.

```powershell
WebSite OldSite -NotExist
```

### Bindings

There is no separate keyword for bindings. Test them in an `It` block:

```powershell
It 'has an HTTPS binding' {
    Import-Module IISAdministration
    Get-IISSiteBinding TestSite -Protocol https | Should-BePresent
}
```

## Notes

To test what the site returns, use [Http](Http.md). To test its application pool, use [AppPool](AppPool.md).
