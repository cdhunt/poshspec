# Linux counterpart of Test-NetConnection. Uses the same property names, so that a spec works on both platforms.
function Get-PoshspecTcpConnection([string]$ComputerName, [int]$Port, [string]$Property) {
    $tcp = Test-Connection -TargetName $ComputerName -TcpPort $Port -Detailed -TimeoutSeconds 5 -ErrorAction Stop
    $result = [ordered]@{
        ComputerName     = $ComputerName
        RemoteAddress    = $tcp.TargetAddress
        RemotePort       = $tcp.Port
        TcpTestSucceeded = $tcp.Connected
    }
    # A ping can need extra permissions, so only send one when it is tested.
    if ($Property -eq 'PingSucceeded') {
        $result.PingSucceeded = Test-Connection -TargetName $ComputerName -Count 1 -Quiet -ErrorAction Stop
    }
    [PSCustomObject]$result
}
