# Opens a connection, copies its properties and closes it again. Some properties only exist while it is open.
# The connection string, credential and access token are left out, because a failing test shows the value.
function Get-SqlConnectionInfo([string]$Server, [string]$ConnectionString, [pscredential]$Credential) {
    $settings = [System.Data.SqlClient.SqlConnectionStringBuilder]::new($ConnectionString)
    if (-not $settings.DataSource) { $settings.PSBase.DataSource = $Server }
    if (-not $ConnectionString -and -not $Credential) { $settings.PSBase.IntegratedSecurity = $true }

    $connection = [System.Data.SqlClient.SqlConnection]::new($settings.PSBase.ConnectionString)
    try {
        if ($Credential) {
            $password = $Credential.Password.Copy()
            $password.MakeReadOnly()
            $connection.Credential = [System.Data.SqlClient.SqlCredential]::new($Credential.UserName, $password)
        }
        $connection.Open()
        $connection | Select-Object ClientConnectionId, ConnectionTimeout, Database, DataSource, PacketSize, ServerVersion, State, WorkstationId
    }
    finally { $connection.Dispose() }
}
