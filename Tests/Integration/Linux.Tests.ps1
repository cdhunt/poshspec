# Tests the keywords that work on Linux against the real system, without mocks and without root. See
# Initialize-Runner.ps1 for the setup.

BeforeAll { . $PSScriptRoot/../Setup.ps1 }
BeforeDiscovery { . $PSScriptRoot/../Setup.ps1 }

Describe 'Linux' {
    RunningProcess poshspecd
    RunningProcess poshspecd WorkingSet64 -BeLessThan 100MB
    RunningProcess poshspec-none -NotExist

    File /etc/passwd
    File /etc/passwd -ContentMatch '^root:'
    File /etc/passwd UnixMode -Be '-rw-r--r--'
    File /etc/passwd User -Be root
    File /etc/PASSWD -NotExist
    File /etc/shadow UnixMode -Be '-rw-r-----'
    Folder /etc
    Folder /poshspec-none -NotExist

    Http http://localhost:8080 StatusCode -Be 200
    Http http://localhost:8080 Content -Match '<h1>poshspec</h1>'
    Http http://localhost:8080/none StatusCode -Be 404

    Ping localhost
    Ping localhost Latency -BeLessThan 1000
    Ping 192.0.2.1 PingSucceeded -Be $false
    TcpPort localhost 8080 TcpTestSucceeded -Be $true
    TcpPort localhost 8080 RemotePort -Be 8080
    TcpPort localhost 8080 PingSucceeded -Be $true
    TcpPort localhost 1 TcpTestSucceeded -Be $false

    Volume / Size -BeGreaterThan 1GB
    Volume / SizeRemaining -BeGreaterThan 100MB
}

Describe 'Failures' {
    It 'fails with the actual value' {
        $tests = Invoke-Spec {
            Describe d {
                File /etc/passwd UnixMode -Be '-rwxrwxrwx'
                Http http://localhost:8080 StatusCode -Be 404
                TcpPort localhost 8080 TcpTestSucceeded -Be $false
                Volume / Size -Be 1
            }
        }
        $tests.Count | Should-Be 4
        foreach ($test in $tests) { "$($test.ErrorRecord)" | Should-MatchString '^Expected property .* but got ' }
    }

    It 'fails, instead of reporting no match, for a file it may not read' {
        $test = Invoke-Spec { Describe d { File /etc/shadow -NotContentMatch poshspec } }
        "$($test.ErrorRecord)" | Should-MatchString 'denied'
    }
}
