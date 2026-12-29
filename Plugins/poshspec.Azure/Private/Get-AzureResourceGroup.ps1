# Get-AzResourceGroup says "does not exist" for every error, also when access is denied. Ask Azure again to be sure.
function Get-AzureResourceGroup([hashtable]$Azure) {
    try { Get-AzureResource @Azure }
    catch {
        if ($_.Exception.Message -notmatch 'resource group does not exist') { throw }
        $path = "/subscriptions/$((Get-AzContext).Subscription.Id)/resourcegroups/$([uri]::EscapeDataString($Azure.Parameters.Name))"
        $response = Invoke-AzRestMethod -Method GET -Path "$($path)?api-version=2021-04-01" -ErrorAction Stop
        if ($response.StatusCode -ne 404 -or $response.Content -match 'SubscriptionNotFound') {
            throw "Could not read the resource group. Azure answered with status $($response.StatusCode): $($response.Content)"
        }
    }
}
