# Writing tests

A test has a keyword, the thing to test, and usually a property and an operator:

```text
Keyword Target [Property] [operator]
```

```powershell
Service w32time StartType -Be Automatic
```

A few keywords also have a `Qualifier`, such as the port number for [TcpPort](keywords/TcpPort.md).

## Operators

| Operator | The test passes when |
|---|---|
| none | the target exists, or the property if you name one |
| `-NotExist` | the target, or the property if you name one, does not exist |
| `-Be` | the value is equal |
| `-NotBe` | the value is not equal |
| `-Match` | the value matches a regular expression |
| `-NotMatch` | the value does not match a regular expression |
| `-BeGreaterThan` | the value is greater |
| `-BeLessThan` | the value is less |

Use one operator per test. To check two things, write two lines. Comparisons are not case-sensitive.

Add `-Because` to give a reason. Pester shows it when the test fails:

```powershell
Volume C SizeRemaining -BeGreaterThan 10GB -Because 'the logs need room'
```

## Properties

Some keywords have a default property, so `Service w32time -Be Running` is short for `Service w32time Status -Be Running`. The page of each keyword shows it.

A property can be a path, with dots and indexes. Use quotes if it has brackets:

```powershell
AppPool TestSite ProcessModel.IdentityType -Be ApplicationPoolIdentity
WebSite TestSite 'Applications["/"].Path' -Be /
WebSite TestSite 'Bindings[0].Protocol' -Be http
```

Method calls do not work in a path. Use an [assertion](assertions.md) for those.

## Several values

Sometimes there is more than one value: two firewall rules with the same name, or a list of accounts.

| Operator | The test passes when |
|---|---|
| `-Be`, `-BeGreaterThan`, `-BeLessThan` | it is true for all values |
| `-Match` | at least one value matches |
| `-NotBe`, `-NotMatch` | no value is equal, or matches |

`-Be` with a list compares the lists item by item, in the same order:

```powershell
UserRightsAssignment ByRight SeNetworkLogonRight -Be 'BUILTIN\Users', 'BUILTIN\Administrators'
```

## When the target is missing

If the target or the property does not exist, every comparison fails, also `-NotBe` and `-NotMatch`. So `Service w32time -NotBe Stopped` does not pass because someone removed the service.

A test also fails when poshspec cannot find out, for example because access is denied or a command is not installed. This includes `-NotExist`.

A property that exists but has no value is `$null`:

```powershell
SecurityOption 'Accounts: Block Microsoft accounts' -Be $null
```

## Many similar tests

Use `-ForEach` on a block:

```powershell
Describe 'Service <_>' -ForEach 'w32time', 'Dhcp', 'Dnscache' {
    Service $_ -Be Running
    Service $_ StartType -Be Automatic
}
```

Pester runs the keywords while it looks for tests, before any `BeforeAll` block. To use a variable in a keyword, set it in `BeforeDiscovery`:

```powershell
Describe 'Shared folder' {
    BeforeDiscovery {
        $root = Join-Path $env:SystemDrive 'Shared'
    }

    Folder $root
}
```
