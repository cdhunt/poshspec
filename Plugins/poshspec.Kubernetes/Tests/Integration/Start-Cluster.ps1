<#
.SYNOPSIS
    Starts a Kubernetes cluster (k3s) in Docker for the integration tests, and returns the path of its kubeconfig file.
.DESCRIPTION
    Set POSHSPEC_KUBECONFIG to the returned path to run the tests. Your own kubeconfig is not used or changed.
    The file has the contexts poshspec, limited (an account without permissions) and offline (no server).
    To remove the cluster: docker rm --force --volumes poshspec-k3s
#>
param(
    [int]$Port = 16443,
    [string]$Path = (Join-Path ([IO.Path]::GetTempPath()) 'poshspec-kubeconfig.json')
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

$null = docker run --detach --name poshspec-k3s --privileged --publish "127.0.0.1:$($Port):6443" rancher/k3s:v1.37.4-k3s1 server --node-name node01 --disable traefik --disable metrics-server

function Wait-Until([string]$What, [scriptblock]$Test) {
    for ($i = 0; $i -lt 60; $i++) {
        try { if (& $Test 2>$null) { return } } catch { Write-Debug "$_" }
        Start-Sleep -Seconds 2
    }
    throw "Timed out waiting for $What."
}
Wait-Until 'the default service account' { docker exec poshspec-k3s kubectl get serviceaccount default }
Get-Content "$PSScriptRoot/resources.yaml" -Raw | docker exec --interactive poshspec-k3s kubectl apply --filename - | Out-Null
$null = docker exec poshspec-k3s kubectl --namespace shop rollout status deployment/web statefulset/db daemonset/agent --timeout 120s
$null = docker exec poshspec-k3s kubectl --namespace shop wait job/migrate --for condition=complete --timeout 60s
$null = docker exec poshspec-k3s kubectl --namespace shop wait pvc/data --for 'jsonpath={.status.phase}=Bound' --timeout 60s

$config = docker exec poshspec-k3s kubectl config view --raw --output json | ConvertFrom-Json
$server = $config.clusters[0].cluster
$server.server = "https://127.0.0.1:$Port"
$token = docker exec poshspec-k3s kubectl --namespace shop create token web --duration 8h
$offline = @{ name = 'offline'; cluster = @{ server = 'https://127.0.0.1:1' } }
[ordered]@{
    apiVersion        = 'v1'
    kind              = 'Config'
    'current-context' = 'poshspec'
    clusters          = @(@{ name = 'k3s'; cluster = $server }, $offline)
    users             = @(@{ name = 'admin'; user = $config.users[0].user }, @{ name = 'limited'; user = @{ token = $token } })
    contexts          = @(
        @{ name = 'poshspec'; context = @{ cluster = 'k3s'; user = 'admin' } }
        @{ name = 'staging'; context = @{ cluster = 'k3s'; user = 'admin' } }
        @{ name = 'limited'; context = @{ cluster = 'k3s'; user = 'limited' } }
        @{ name = 'offline'; context = @{ cluster = 'offline'; user = 'admin' } }
    )
} | ConvertTo-Json -Depth 9 | Set-Content $Path
$Path
