# Tests against a real cluster. Start-Cluster.ps1 makes one. Set POSHSPEC_KUBECONFIG to the path that it returns.

BeforeDiscovery {
    . $PSScriptRoot/../../../Setup.ps1 poshspec.Kubernetes
    $keywords = (Get-Command -Module poshspec.Kubernetes).Name
    $examples = foreach ($keyword in $keywords) {
        foreach ($example in (Get-Help $keyword -Full).examples.example) {
            if ($example.code -notmatch '-NotExist') { @{ Example = $example.code } }
        }
    }
    foreach ($match in [regex]::Matches((Get-Content "$PSScriptRoot/../../README.md" -Raw), '(?m)^    (Kube\w+ .+?)\r?$')) {
        $examples += @{ Example = $match.Groups[1].Value }
    }
}

BeforeAll {
    . $PSScriptRoot/../../../Setup.ps1 poshspec.Kubernetes
    if (-not $env:POSHSPEC_KUBECONFIG) { throw 'Set POSHSPEC_KUBECONFIG. The tests never use your own kubeconfig.' }
    $kubeConfig = $env:KUBECONFIG
    $env:KUBECONFIG = $env:POSHSPEC_KUBECONFIG
}
AfterAll { $env:KUBECONFIG = $kubeConfig }

Describe 'With a real cluster' {
    It 'passes the example: <Example>' -ForEach $examples {
        $test = Invoke-Spec -Data @{ C = $Example } { param($C) Describe d { & ([scriptblock]::Create($C)) } }
        "$($test.ErrorRecord)" | Should-Be ''
        $test.Result | Should-Be 'Passed'
    }

    It '<_> tells a missing resource from an error' -ForEach $keywords {
        $scope = $_ -in 'KubeNamespace', 'KubeNode', 'KubePersistentVolume' ? @() : @('shop')
        $tests = Invoke-Spec -Data @{ K = $_; S = $scope } {
            param($K, $S)
            Describe d {
                & $K poshspec-none @S
                & $K poshspec-none @S -NotExist
                & $K poshspec-none @S -Context limited
                & $K poshspec-none @S -Context limited -NotExist
                & $K poshspec-none @S -Context offline -NotExist
            }
        }
        $tests.Result -join ',' | Should-Be 'Failed,Passed,Failed,Failed,Failed'
        foreach ($i in 2, 3) { "$($tests[$i].ErrorRecord)" | Should-MatchString 'Kubernetes answered: .* is forbidden' }
    }

    It 'has the short properties' {
        $tests = Invoke-Spec {
            Describe d {
                KubeNamespace shop Labels.none -NotExist
                KubeNode node01 Schedulable -Be $true
                KubeNode node01 KubeletVersion -Match '^v1\.'
                KubeNode node01 Architecture -Match '^a(md|rm)64$'
                KubePod db-0 shop Phase -Be Running
                KubePod db-0 shop Ready -Be $true
                KubePod db-0 shop NodeName -Be node01
                KubePod db-0 shop PodIP -Match '^10\.'
                KubeDeployment web shop Replicas -Be 2
                KubeDeployment web shop AvailableReplicas -Be 2
                KubeDeployment broken shop Ready -Be $false
                KubeDeployment broken shop ReadyReplicas -Be 0
                KubeDaemonSet agent shop AvailableReplicas -Be 1
                KubeStatefulSet db shop Ready -Be $true
                KubeJob migrate shop Succeeded -Be 1
                KubeJob migrate shop Failed -Be $false
                KubeCronJob cleanup shop Suspended -Be $false
                KubeCronJob cleanup shop LastScheduleTime -Be $null
                KubeCronJob cleanup shop Images -Be busybox:1.37
                KubeService web shop Type -Be ClusterIP
                KubeService web shop Selector.app -Be web
                KubeIngress web shop TlsHosts -Be shop.example.com
                KubeIngress web shop ClassName -Be example
                KubeConfigMap web-config shop Keys -Be app.conf, logo.png
                KubePersistentVolume pv-data Capacity -Be 1GB
                KubePersistentVolumeClaim data shop Capacity -Be 1GB
                KubePersistentVolumeClaim data shop VolumeName -Be pv-data
                KubePersistentVolumeClaim data shop AccessModes -Be ReadWriteOnce
                KubeSecret web-tls shop Type -Be Opaque
                KubeSecret web-tls shop 'Annotations["example.com/owner"]' -Be team-shop
            }
        }
        ($tests | Where-Object Result -NE Passed | ForEach-Object { "$($_.ExpandedName): $($_.ErrorRecord)" }) -join "`n" | Should-Be ''
        $tests.Count | Should-Be 30
    }

    It 'never returns the value of a secret' {
        $secret = InModuleScope poshspec.Kubernetes { Get-KubeResource -Kind Secret -Name web-tls -Namespace shop }
        $json = $secret | ConvertTo-Json -Depth 9
        $json | Should-MatchString 'tls\.crt'
        $json | Should-NotMatchString 'top-secret|last-applied|dG9wLXNlY3JldC'
        (Invoke-Spec { Describe d { KubeSecret web-tls shop Data -NotExist } }).Result | Should-Be 'Passed'
    }

    It 'uses the file in -KubeConfig' {
        $env:KUBECONFIG = Join-Path $TestDrive none
        try {
            $tests = Invoke-Spec -Data @{ F = $env:POSHSPEC_KUBECONFIG } {
                param($F)
                Describe d { KubeNamespace shop -KubeConfig $F; KubeNamespace shop -Context staging }
            }
        }
        finally { $env:KUBECONFIG = $env:POSHSPEC_KUBECONFIG }
        $tests.Result -join ',' | Should-Be 'Passed,Failed'
        "$($tests[1].ErrorRecord)" | Should-MatchString "The context 'staging' is not in"
    }
}
