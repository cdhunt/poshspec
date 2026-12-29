# Returns the setting of an audit policy subcategory, for example "Success and Failure".
function Get-PoshspecAuditPolicy([string]$Category, [string]$Subcategory) {
    if (-not (Test-RunAsAdmin)) { throw 'You must run as Administrator to test AuditPolicy.' }

    $output = auditpol.exe /get "/category:$Category"
    if ($LASTEXITCODE) { throw "auditpol.exe failed with exit code $LASTEXITCODE." }

    foreach ($line in $output) {
        $name, $setting = $line.Trim() -split '\s{2,}'
        if ($name -eq $Subcategory -and $setting) { return $setting }
    }
    throw "Audit policy subcategory '$Subcategory' was not found in category '$Category'."
}
