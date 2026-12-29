# Fast tests without a cluster. Tests/Integration uses a real one.

BeforeAll {
    . $PSScriptRoot/../../Setup.ps1 poshspec.Kubernetes

    # Makes a resource of the client library from JSON, and adds the short properties.
    function Get-Resource([string]$Kind, [string]$Json) {
        InModuleScope poshspec.Kubernetes -Parameters @{ Kind = $Kind; Json = $Json } {
            $library = Get-KubeLibrary
            $method = $library.GetType('k8s.KubernetesJson').GetMethods() |
                Where-Object { $_.Name -eq 'Deserialize' -and $_.GetParameters()[0].ParameterType -eq [string] }
            Add-KubeProperty $Kind $method.MakeGenericMethod($library.GetType("k8s.Models.V1$Kind")).Invoke($null, @($Json, $null))
        }
    }
}

Describe 'Client library' {
    It 'is loaded apart from other modules, and only once' {
        InModuleScope poshspec.Kubernetes { [object]::ReferenceEquals((Get-KubeLibrary), (Get-KubeLibrary)) } | Should-BeTrue
        [System.Runtime.Loader.AssemblyLoadContext]::Default.Assemblies.GetName().Name | Where-Object { $_ -in 'KubernetesClient', 'YamlDotNet', 'Fractions' } | Should-BeNull
    }
}

Describe 'Ready' {
    It '<Kind> is <Ready> when <Name>' -ForEach @(
        @{ Kind = 'Deployment'; Ready = $true; Name = 'all are available'; Spec = '"replicas":2'; Status = '"observedGeneration":3,"replicas":2,"updatedReplicas":2,"availableReplicas":2' }
        @{ Kind = 'Deployment'; Ready = $true; Name = 'scaled to 0'; Spec = '"replicas":0'; Status = '"observedGeneration":3' }
        @{ Kind = 'Deployment'; Ready = $false; Name = 'the change is not seen yet'; Spec = '"replicas":2'; Status = '"observedGeneration":2,"replicas":2,"updatedReplicas":2,"availableReplicas":2' }
        @{ Kind = 'Deployment'; Ready = $false; Name = 'one is old'; Spec = '"replicas":2'; Status = '"observedGeneration":3,"replicas":2,"updatedReplicas":1,"availableReplicas":2' }
        @{ Kind = 'Deployment'; Ready = $false; Name = 'an old one still runs'; Spec = '"replicas":2'; Status = '"observedGeneration":3,"replicas":3,"updatedReplicas":2,"availableReplicas":2' }
        @{ Kind = 'Deployment'; Ready = $false; Name = 'none is available'; Spec = '"replicas":2'; Status = '"observedGeneration":3,"replicas":2,"updatedReplicas":2' }
        @{ Kind = 'StatefulSet'; Ready = $true; Name = 'a partition holds one back'; Spec = '"replicas":3,"updateStrategy":{"type":"RollingUpdate","rollingUpdate":{"partition":1}}'; Status = '"observedGeneration":3,"readyReplicas":3,"updatedReplicas":2' }
        @{ Kind = 'StatefulSet'; Ready = $false; Name = 'one is old'; Spec = '"replicas":3,"updateStrategy":{"type":"RollingUpdate"}'; Status = '"observedGeneration":3,"readyReplicas":3,"updatedReplicas":2' }
        @{ Kind = 'StatefulSet'; Ready = $true; Name = 'updates wait for a delete'; Spec = '"replicas":3,"updateStrategy":{"type":"OnDelete"}'; Status = '"observedGeneration":3,"readyReplicas":3' }
        @{ Kind = 'DaemonSet'; Ready = $true; Name = 'on every node'; Spec = '"updateStrategy":{"type":"RollingUpdate"}'; Status = '"observedGeneration":3,"desiredNumberScheduled":2,"updatedNumberScheduled":2,"numberAvailable":2' }
        @{ Kind = 'DaemonSet'; Ready = $false; Name = 'missing on a node'; Spec = '"updateStrategy":{"type":"RollingUpdate"}'; Status = '"observedGeneration":3,"desiredNumberScheduled":2,"updatedNumberScheduled":2,"numberAvailable":1' }
        @{ Kind = 'Pod'; Ready = $false; Name = 'the condition is false'; Spec = '"nodeName":"a"'; Status = '"conditions":[{"type":"Ready","status":"False"}]' }
        @{ Kind = 'Node'; Ready = $false; Name = 'the state is unknown'; Spec = '"unschedulable":true'; Status = '"conditions":[{"type":"Ready","status":"Unknown"}]' }
    ) {
        $resource = Get-Resource $Kind "{`"metadata`":{`"name`":`"x`",`"generation`":3},`"spec`":{$Spec},`"status`":{$Status}}"
        $resource.Ready | Should-Be $Ready
    }
}

Describe 'Keys' {
    It 'has only the names, also for an entry with the name Keys' {
        (Get-Resource ConfigMap '{"metadata":{"name":"x"},"data":{"a":"1","Keys":"2"}}').Keys -join ',' | Should-Be 'a,Keys'
        (Get-Resource Secret '{"metadata":{"name":"x"},"data":{"a":"MQ==","Keys":"Mg=="}}').Keys -join ',' | Should-Be 'a,Keys'
        @((Get-Resource ConfigMap '{"metadata":{"name":"x"}}').Keys).Count | Should-Be 0
    }
}

Describe 'Errors' {
    It '<Name>' -ForEach @(
        @{ Name = 'a missing resource is absent'; Status = 'NotFound'; Content = '{"kind":"Status","reason":"NotFound","message":"pods \"x\" not found"}'; Result = 'Passed' }
        @{ Name = 'a 404 of another web server is an error'; Status = 'NotFound'; Content = '404 page not found'; Result = 'Failed' }
        @{ Name = 'access denied is an error'; Status = 'Forbidden'; Content = '{"reason":"Forbidden","message":"User \"me\" cannot get"}'; Result = 'Failed'; Message = '^Kubernetes answered: User "me" cannot get$' }
    ) {
        $test = Invoke-Spec -Data @{ S = $Status; C = $Content } {
            param($S, $C)
            Describe d {
                BeforeAll {
                    Mock Get-KubeClient -ModuleName poshspec.Kubernetes { [System.IO.MemoryStream]::new() }
                    Mock Read-KubeObject -ModuleName poshspec.Kubernetes {
                        $exception = [Exception]::new('Operation returned an invalid status code')
                        $exception | Add-Member Response ([PSCustomObject]@{ StatusCode = $S; Content = $C })
                        throw $exception
                    }
                }
                KubePod x shop -NotExist
            }
        }
        $test.Result | Should-Be $Result
        if ($Message) { "$($test.ErrorRecord)" | Should-MatchString $Message }
    }
}

Describe 'Names' {
    It 'show the namespace and the context' {
        $tests = Invoke-Spec {
            Describe d {
                BeforeAll { Mock Get-KubeResource -ModuleName poshspec.Kubernetes { [PSCustomObject]@{ Phase = "$Kind $Name $Namespace $Context" } } }
                KubePod db-0 shop Phase -Be 'Pod db-0 shop '
                KubeNode a Phase -Be 'Node a  staging' -Context staging
                KubePod db-0 shop -Context staging
            }
        }
        "$($tests.ErrorRecord)" | Should-Be ''
        $tests.ExpandedName | Should-BeCollection @(
            "KubePod property 'Phase' for 'shop/db-0' should be 'Pod db-0 shop '"
            "KubeNode property 'Phase' for 'a in staging' should be 'Node a  staging'"
            "KubePod 'shop/db-0 in staging' should exist"
        )
    }
}
