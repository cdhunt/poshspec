# Runs a Get-Az* command. Returns nothing if the resource does not exist. Any other error is thrown.
function Get-AzureResource([string]$Command, [string]$Module, [hashtable]$Parameters) {
    if (-not (Get-Command $Command -ErrorAction Ignore)) {
        throw "$Command was not found. Install its module with: Install-PSResource $Module"
    }
    try { & $Command @Parameters -ErrorAction Stop }
    catch { if (-not (Test-AzureNotFound $_)) { throw } }
}

# The Az modules report a missing resource in different ways, and never as the PowerShell error ObjectNotFound. Most
# have an exception with the HTTP response, sometimes as an inner exception. Az.Functions only has the error id.
function Test-AzureNotFound([System.Management.Automation.ErrorRecord]$ErrorRecord) {
    $notFound = $ErrorRecord.FullyQualifiedErrorId -match '^(ResourceNotFound|ResourceGroupNotFound|NotFound),'
    $text = "$($ErrorRecord.FullyQualifiedErrorId) $($ErrorRecord.Exception.Message)"
    for ($exception = $ErrorRecord.Exception; $exception; $exception = $exception.InnerException) {
        # Reading a property that an exception does not have gives $null.
        if ('NotFound' -in "$($exception.Response.StatusCode)", "$($exception.StatusCode)") { $notFound = $true }
        $text += " $($exception.Body.Code) $($exception.Body.Error.Code) $($exception.Code)"
    }
    # A wrong subscription is also a 404, but says nothing about the resource.
    $notFound -and $text -notmatch 'SubscriptionNotFound|InvalidSubscriptionId'
}
