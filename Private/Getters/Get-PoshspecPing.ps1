# Sends a ping with Test-Connection. PingSucceeded has the same name as in the result of Test-NetConnection.
function Get-PoshspecPing([string]$ComputerName) {
    $ping = @{ TargetName = $ComputerName; Count = 1; TimeoutSeconds = 5 }
    $reply = Test-Connection @ping -ErrorAction SilentlyContinue -ErrorVariable failure
    if ($reply.Status -ne 'Success' -and -not ($ComputerName -as [ipaddress])) {
        # Test-Connection only tries the first address of a name. That can be IPv6, while only IPv4 works.
        $ipv4 = Test-Connection @ping -IPv4 -ErrorAction SilentlyContinue
        if ($ipv4.Status -eq 'Success') { $reply = $ipv4 }
    }
    if (-not $reply) { throw $failure[0] }

    $result = [ordered]@{
        PingSucceeded = $reply.Status -eq 'Success'
        Status        = $reply.Status
    }
    # Without an answer Test-Connection reports a latency of 0, which would look like a very fast reply.
    if ($result.PingSucceeded) {
        $result.Address = $reply.Address
        $result.Latency = $reply.Latency
    }
    [PSCustomObject]$result
}
