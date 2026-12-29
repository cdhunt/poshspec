# AppPool

Tests an IIS application pool.

- **Tests:** the output of `Get-IISAppPool`
- **Needs:** Windows with the IIS management tools (the `IISAdministration` module).

## Syntax

```text
AppPool <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Path` | The name of the application pool. |
| `Property` |  | The property to test, or a path such as Bindings.Count. Defaults to State. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The pool is started. `State` is the default property.

```powershell
AppPool TestSite -Be Started
```

The pool uses the integrated pipeline.

```powershell
AppPool TestSite ManagedPipelineMode -Be Integrated
```

A nested property, reached with a path.

```powershell
AppPool TestSite ProcessModel.IdentityType -Be ApplicationPoolIdentity
```

The pool does not exist.

```powershell
AppPool OldSite -NotExist
```
