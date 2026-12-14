function set-proxy {
    $port = 7897
    $env:HTTP_PROXY = "http://127.0.0.1:$port"
    $env:HTTPS_PROXY = "http://127.0.0.1:$port"
    $env:http_proxy = "http://127.0.0.1:$port"
    $env:https_proxy = "http://127.0.0.1:$port"
    $env:ALL_PROXY = "socks5://127.0.0.1:$port"
    $env:all_proxy = "socks5://127.0.0.1:$port"
    Write-Host "Terminal Proxy ON: 127.0.0.1:$port" -ForegroundColor Green
}

function unset-proxy {
    Remove-Item env:HTTP_PROXY -ErrorAction SilentlyContinue
    Remove-Item env:HTTPS_PROXY -ErrorAction SilentlyContinue
    Remove-Item env:http_proxy -ErrorAction SilentlyContinue
    Remove-Item env:https_proxy -ErrorAction SilentlyContinue
    Remove-Item env:ALL_PROXY -ErrorAction SilentlyContinue
    Remove-Item env:all_proxy -ErrorAction SilentlyContinue
    Write-Host "Terminal Proxy OFF" -ForegroundColor Yellow
}