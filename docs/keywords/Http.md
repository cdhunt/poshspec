# Http

Tests the response of a web service.

- **Tests:** the output of `Invoke-WebRequest`
- **Needs:** Windows or Linux.

## Syntax

```text
Http <Target> <Property> [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Uri` | The URI to request. |
| `Property` |  | The property of the response to test. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan` and `-BeLessThan`. This keyword does not have `-NotExist`.

## Examples

The request succeeds.

```powershell
Http http://localhost StatusCode -Be 200
```

The response contains a header.

```powershell
Http http://localhost RawContent -Match 'X-Powered-By: ASP.NET'
```

The response does not contain a header.

```powershell
Http http://localhost RawContent -NotMatch 'X-Powered-By: Cobal'
```

A page is not available.

```powershell
Http http://localhost/admin StatusCode -Be 404
```

## Notes

- Error statuses such as 404 and 500 are tested like any other response. If there is no response at all, the test fails with the connection error.
- Redirects are followed, so `StatusCode` is the status of the last response.
- `BaseResponse` is an `HttpResponseMessage`, and the values in `Headers` are arrays of strings.

## Properties

Only these properties can be tested:

- `BaseResponse`
- `Content`
- `Headers`
- `RawContent`
- `RawContentLength`
- `RawContentStream`
- `StatusCode`
- `StatusDescription`
