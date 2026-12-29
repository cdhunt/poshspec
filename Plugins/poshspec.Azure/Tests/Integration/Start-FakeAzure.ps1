<#
.SYNOPSIS
    Starts a stand-in for Azure Resource Manager, and connects the Az modules to it.
.DESCRIPTION
    The real Az commands then run without an Azure account, for this process only. The name of a resource decides the
    answer: poshspecnone does not exist, poshspecdenied may not be read, and any other name exists.
#>
param([int]$Port = 8099)
$ErrorActionPreference = 'Stop'

$null = Start-ThreadJob -Name FakeAzure -ArgumentList $Port {
    param($Port)
    $listener = [System.Net.HttpListener]::new()
    $listener.Prefixes.Add("http://localhost:$Port/")
    $listener.Start()
    while ($true) {
        # Waiting in small steps lets Stop-Job end this loop.
        $request = $listener.GetContextAsync()
        while (-not $request.Wait(200)) { }
        $context = $request.Result
        $path = $context.Request.Url.AbsolutePath.TrimEnd('/')
        $query = [uri]::UnescapeDataString($context.Request.Url.Query)
        $name = ($path -split '/')[-1]
        $sku = @{ name = 'Standard'; tier = 'Standard' }
        # The Az modules check the data they get, so every type has the properties it needs.
        $properties = @(switch -Regex ($path) {
            '/managedClusters/' { @{ kubernetesVersion = '1.33.1' } }
            '/serverfarms/' { @{ status = 'Ready' } }
            '/registries/' { @{ adminUserEnabled = $false } }
            '/databaseAccounts/' {
                @{
                    enableAutomaticFailover = $true; documentEndpoint = 'https://localhost/'; databaseAccountOfferType = 'Standard'
                    consistencyPolicy = @{ defaultConsistencyLevel = 'Session' }; locations = @(); readLocations = @(); writeLocations = @()
                    failoverPolicies = @(); capabilities = @(); ipRules = @(); virtualNetworkRules = @(); cors = @()
                    backupPolicy = @{ type = 'Periodic'; periodicModeProperties = @{ backupIntervalInMinutes = 240; backupRetentionIntervalInHours = 8 } }
                }
            }
            '/disks/' { @{ diskSizeGB = 128; creationData = @{ createOption = 'Empty' } } }
            '/vaults/' { @{ enablePurgeProtection = $true; tenantId = '00000000-0000-0000-0000-000000000001'; accessPolicies = @(); sku = @{ name = 'standard'; family = 'A' } } }
            '/networkInterfaces/' { @{ enableIPForwarding = $false } }
            '/networkSecurityGroups/' { @{ securityRules = @(@{ name = 'AllowHttps'; properties = @{ access = 'Allow' } }) } }
            '/workspaces/' { @{ retentionInDays = 90; customerId = '00000000-0000-0000-0000-000000000003'; sku = @{ name = 'PerGB2018' }; features = @{}; workspaceCapping = @{ dailyQuotaGb = -1 } } }
            '/publicIPAddresses/' { @{ publicIPAllocationMethod = 'Static' } }
            '/databases/' {
                @{
                    status = 'Online'; creationDate = '2026-01-01T00:00:00Z'; databaseId = '00000000-0000-0000-0000-000000000002'
                    currentServiceObjectiveName = 'S0'; requestedServiceObjectiveName = 'S0'; collation = 'x'; maxSizeBytes = 1073741824
                    zoneRedundant = $false; catalogCollation = 'x'; readScale = 'Disabled'; currentSku = @{ name = 'Standard'; tier = 'Standard'; capacity = 10 }
                }
            }
            '/Microsoft.Sql/servers/' { @{ minimalTlsVersion = '1.2' } }
            '/storageAccounts/' { @{ supportsHttpsTrafficOnly = $true } }
            '/virtualNetworks/' { @{ addressSpace = @{ addressPrefixes = @('10.0.0.0/16') } } }
            '/virtualMachines/' { @{ hardwareProfile = @{ vmSize = 'Standard_D2s_v5' }; instanceView = @{ disks = @(); extensions = @(); statuses = @(@{ code = 'PowerState/running'; level = 'Info'; displayStatus = 'VM running' }) } } }
            '/sites/' { @{ state = 'Running'; siteConfig = @{}; resourceGroup = 'rg'; serverFarmId = ($path -replace '/sites/.*', '/serverfarms/plan') } }
            '/namespaces' { @{ minimumTlsVersion = '1.2' } }
            default { @{} }
        })[0]
        $properties.provisioningState = 'Succeeded'
        $resource = @{
            id = $path; name = $name; location = 'westeurope'; type = 'Microsoft.Test/things'; kind = 'functionapp'
            tags = @{ env = 'test' }; sku = $sku; properties = $properties
        }
        $status = 200
        if ("$path$query" -match 'poshspecnone') {
            # A list is empty instead.
            if ($path -match '/resources$') { $body = @{ value = @() } }
            else { $status = 404; $body = @{ error = @{ code = 'ResourceNotFound'; message = "The resource '$name' was not found." } } }
        }
        elseif ("$path$query" -match 'poshspecdenied') { $status = 403; $body = @{ error = @{ code = 'AuthorizationFailed'; message = 'The client does not have authorization.' } } }
        elseif ("$path$query" -match 'poshspecnosub') { $status = 404; $body = @{ error = @{ code = 'SubscriptionNotFound'; message = 'The subscription could not be found.' } } }
        elseif ($path -match '/providers/[^/]+$') { $body = @{ id = $path; namespace = $name; resourceTypes = @(@{ resourceType = 'namespaces'; locations = @('West Europe'); apiVersions = @('2024-01-01') }) } }
        elseif ($path -match '/resources$') { $resource.name = 'poshspecfound'; $resource.id = "$path/poshspecfound"; $body = @{ value = @($resource) } }
        elseif ($path -match '/config/[^/]+/list$') { $body = @{ name = 'x'; properties = @{} } }
        elseif ($path -match '/virtualNetworkConnections$') { $body = @() }
        elseif ($path -match '/(subscriptions|providers|functionAppStacks|locations)$') { $body = @{ value = @() } }
        else { $body = $resource }

        $bytes = [System.Text.Encoding]::UTF8.GetBytes((ConvertTo-Json $body -Depth 9))
        $context.Response.StatusCode = $status
        $context.Response.ContentType = 'application/json'
        $context.Response.OutputStream.Write($bytes)
        $context.Response.Close()
    }
}

$ready = $false
for ($i = 0; $i -lt 50 -and -not $ready; $i++) {
    Start-Sleep -Milliseconds 100
    $ready = Test-Connection localhost -TcpPort $Port -Quiet
}
if (-not $ready) { throw "The stand-in for Azure did not start: $(Receive-Job FakeAzure 2>&1)" }
# Process scope: never write this fake account to the profile of the user.
$null = Disable-AzContextAutosave -Scope Process
$url = "http://localhost:$Port/"
$id = '00000000-0000-0000-0000-000000000001'
$null = Add-AzEnvironment -Name FakeAzure -Scope Process -ResourceManagerEndpoint $url -ActiveDirectoryEndpoint $url -ActiveDirectoryServiceEndpointResourceId $url -GraphEndpoint $url -AzureKeyVaultDnsSuffix vault.fake -SqlDatabaseDnsSuffix .sql.fake -StorageEndpoint storage.fake
$claims = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes("{`"tid`":`"$id`",`"oid`":`"x`",`"exp`":4102444800}")).TrimEnd('=')
$null = Connect-AzAccount -Environment FakeAzure -AccessToken "e30.$claims.x" -AccountId fake -Tenant $id -Subscription $id -SkipValidation -Scope Process
