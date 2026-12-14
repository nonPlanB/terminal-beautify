function prompt {
    $e = [char]27
    $path = Get-Location
    Write-Host "$e[1;32mPS$e[0m " -NoNewline
    Write-Host "$e[1;34m$path$e[0m"
    return "$e[1;33m>$e[0m "
}
