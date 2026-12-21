@echo off
setlocal
cd /d "%~dp0"

set "PY_CMD="
where pythonw >nul 2>nul && set "PY_CMD=pythonw"
if "%PY_CMD%"=="" (
    where python >nul 2>nul && set "PY_CMD=python"
)
if "%PY_CMD%"=="" (
    where py >nul 2>nul && set "PY_CMD=py -3"
)

if not "%PY_CMD%"=="" (
    start "" /B %PY_CMD% -c "import mimetypes, socket, webbrowser, http.server, functools, os, threading, time; mimetypes.add_type('application/wasm','.wasm'); s=socket.socket(); s.bind(('127.0.0.1',0)); p=s.getsockname()[1]; s.close(); url=f'http://127.0.0.1:{p}/index.html'; h=functools.partial(http.server.SimpleHTTPRequestHandler, directory=os.getcwd()); srv=http.server.ThreadingHTTPServer(('127.0.0.1',p),h); threading.Thread(target=lambda:(time.sleep(0.35),webbrowser.open(url)),daemon=True).start(); srv.serve_forever()"
    exit /b 0
)

start "" /MIN powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -Command "$c=Get-Content -LiteralPath '%~f0' -Raw;$m='###PS'+'_BODY###';$i=$c.IndexOf($m);& ([ScriptBlock]::Create($c.Substring($i+$m.Length)))"
exit /b 0

###PS_BODY###
$ErrorActionPreference = 'Stop'
$root = [System.IO.Path]::GetFullPath((Get-Location).Path)
$tcp = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0)
$tcp.Start(); $port = $tcp.LocalEndpoint.Port; $tcp.Stop()
$prefix = "http://127.0.0.1:$port/"
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)
$listener.Start()
$mimes = @{ '.html'='text/html; charset=utf-8'; '.js'='application/javascript; charset=utf-8'; '.wasm'='application/wasm'; '.pck'='application/octet-stream'; '.png'='image/png'; '.webp'='image/webp'; '.ico'='image/x-icon' }
Start-Process "${prefix}index.html"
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
