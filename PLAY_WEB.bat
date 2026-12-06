@echo off
setlocal
cd /d "%~dp0"

set "PY_CMD="
where python >nul 2>nul && set "PY_CMD=python"
if "%PY_CMD%"=="" (
    where py >nul 2>nul && set "PY_CMD=py -3"
)

if not "%PY_CMD%"=="" (
    %PY_CMD% -c "import socket; s=socket.socket(); s.bind(('127.0.0.1',0)); p=s.getsockname()[1]; s.close(); open('_port.tmp','w').write(str(p))"
    set /p PORT=<_port.tmp
    del _port.tmp >nul 2>nul
    echo ============================================================
    echo   JASHU RAJ CASE 1 - Devanagari  [Local Web Runner]
    echo   URL: http://127.0.0.1:%PORT%/index.html
    echo   Close this window when done playing.
    echo ============================================================
    start "" "http://127.0.0.1:%PORT%/index.html"
    %PY_CMD% -c "import mimetypes, http.server; mimetypes.add_type('application/wasm','.wasm'); http.server.test(HandlerClass=http.server.SimpleHTTPRequestHandler, port=%PORT%, bind='127.0.0.1')"
    exit /b %ERRORLEVEL%
)

powershell -NoProfile -ExecutionPolicy Bypass -Command "$c = Get-Content -LiteralPath '%~f0' -Raw; $m = '###PS' + '_BODY###'; $i = $c.IndexOf($m); & ([ScriptBlock]::Create($c.Substring($i + $m.Length)))"
exit /b %ERRORLEVEL%

###PS_BODY###
$ErrorActionPreference = 'Stop'
$root = [System.IO.Path]::GetFullPath((Get-Location).Path)
$tcp = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0)
$tcp.Start(); $port = $tcp.LocalEndpoint.Port; $tcp.Stop()
$prefix = "http://127.0.0.1:$port/"
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)
$listener.Start()
$mimes = @{ '.html'='text/html; charset=utf-8'; '.js'='application/javascript; charset=utf-8'; '.wasm'='application/wasm'; '.pck'='application/octet-stream'; '.png'='image/png'; '.ico'='image/x-icon' }
$url = "${prefix}index.html"
Write-Host "Running JASHU RAJ CASE 1 - Devanagari at: $url" -ForegroundColor Green
Start-Process $url
try {
    while ($listener.IsListening) {
        $ctx = $listener.GetContext()
        $reqPath = $ctx.Request.Url.AbsolutePath
        if ($reqPath -eq '/' -or [string]::IsNullOrEmpty($reqPath)) { $reqPath = '/index.html' }
        $full = [System.IO.Path]::GetFullPath((Join-Path $root ($reqPath.TrimStart('/').Replace('/', '\'))))
        $res = $ctx.Response
        if (-not $full.StartsWith($root, [System.StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $full -PathType Leaf)) {
            $res.StatusCode = 404; $res.Close(); continue
        }
        $ext = [System.IO.Path]::GetExtension($full).ToLowerInvariant()
        $res.ContentType = if ($mimes.ContainsKey($ext)) { $mimes[$ext] } else { 'application/octet-stream' }
        $bytes = [System.IO.File]::ReadAllBytes($full)
        $res.ContentLength64 = $bytes.Length
        $res.StatusCode = 200
        $res.OutputStream.Write($bytes, 0, $bytes.Length)
        $res.Close()
    }
} finally {
    $listener.Stop()
}
