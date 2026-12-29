# Escapes text for use between single quotes in a WQL filter.
function ConvertTo-PoshspecWqlString([string]$Text) {
    $Text -replace "(['\\])", '\$1'
}
