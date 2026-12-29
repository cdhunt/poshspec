# Assertions

The keywords use assertions that you can also use yourself, in a Pester `It` block. Use them when there is no keyword for what you want to test, or when you need to filter first. The object to test is on the left of the pipeline, and the assertion on the right.

```powershell
It 'has a connected network adapter' {
    Get-NetAdapter | Where-Object Status -EQ Up | Should-BePresent
}
```

| Assertion | Passes when |
|---|---|
| `Should-BePresent` | the pipeline has at least one object |
| `Should-BeAbsent` | the pipeline has no object |
| `Should-HaveProperty <path> [operator]` | the object has the property, and its value is as expected |
| `Should-NotHaveProperty <path>` | the object does not have the property, or there is no object |
| `Should-HaveValue <operator>` | the value itself is as expected |

`Should-HaveProperty` and `Should-HaveValue` have the same [operators](writing-tests.md#operators) as the keywords, except `-NotExist`. `$null` does not count as an object.

## Examples

```powershell
Describe 'Backup' {
    It 'runs the backup task as SYSTEM' {
        Get-ScheduledTask Backup | Should-HaveProperty Principal.UserId -Be SYSTEM
    }

    It 'has no failed jobs' {
        Get-Job -State Failed | Should-BeAbsent
    }

    It 'uses HTTPS' {
        (Get-Content C:\backup\settings.json | ConvertFrom-Json).url | Should-HaveValue -Match '^https://'
    }
}
```

Write the full name of a command in an `It` block. For example, `Get-Service` instead of `Service`, because `Service` is a poshspec keyword.

You can also use the [assertions of Pester](https://pester.dev/docs/assertions/) itself, such as `Should-Be`.
