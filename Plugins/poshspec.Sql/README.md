# poshspec.Sql

A [poshspec](https://github.com/cdhunt/poshspec) plugin that tests connections to SQL Server, on Windows and Linux.

```powershell
Install-PSResource poshspec.Sql
```

The keyword `Sql` opens a connection. It does not run a query, and needs no other SQL module.

```powershell
Import-Module poshspec.Sql

Describe 'Reporting database' {
    Sql server60
    Sql server60 'Integrated Security=SSPI;Initial Catalog=ReportingDB' Database -Be ReportingDB
    Sql server60 -Property ServerVersion -Match '^16\.'
}
```

## Syntax

```text
Sql <Target> [<ConnectionString>] [<Property>] [-Credential <credential>] [operator] [-Because <reason>]
```

| Parameter | Description |
|---|---|
| `Target` | The name of the server, with the instance or port if needed: `server60\reporting` or `'server60,1433'`. A comma needs the quotes. |
| `ConnectionString` | The connection string. The default uses the account that runs the test. Without a `Data Source`, `Target` is used. |
| `Property` | The property to test. The default is `State`. |
| `Credential` | A SQL Server login, to keep the password out of the connection string. |

The [operators](https://github.com/cdhunt/poshspec/blob/main/docs/writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan` and `-BeLessThan`.

The properties are `State`, `Database`, `DataSource`, `ServerVersion`, `ConnectionTimeout`, `PacketSize`, `WorkstationId` and `ClientConnectionId`.

## Notes

- If the connection does not open, the test always fails, with the error of SQL Server.
- The connection string is never shown, because it can contain a password.
- To test Azure SQL settings instead of a connection, use [poshspec.Azure](https://github.com/cdhunt/poshspec/tree/main/Plugins/poshspec.Azure).

Based on [a pull request](https://github.com/ticketmaster/poshspec/pull/45) by lordhelmut.
