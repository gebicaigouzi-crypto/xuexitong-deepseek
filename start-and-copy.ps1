$ErrorActionPreference = 'Stop'
$dir = $PSScriptRoot
$scriptPath = Join-Path $dir 'xuexitong-console.js'

$nodeCandidates = @(
    (Join-Path $env:USERPROFILE '.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\node\bin\node.exe'),
    (Join-Path $env:ProgramFiles 'nodejs\node.exe'),
    (Join-Path $env:LOCALAPPDATA 'Programs\nodejs\node.exe')
)
$node = $nodeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $node) {
    Write-Host '没找到 node.exe，先装个 Node.js 再来。' -ForegroundColor Red
    exit 1
}

$keyFile = Join-Path $dir 'api-key.txt'
if (-not (Test-Path $keyFile) -or (Get-Content -Raw $keyFile).Trim() -eq '') {
    Write-Host 'api-key.txt 是空的（或不存在），里面得先放 DeepSeek 的 API Key。' -ForegroundColor Red
    exit 1
}

Write-Host '正在启动 DeepSeek 本地服务…'
$svc = Start-Process -FilePath $node -ArgumentList 'deepseek-local.mjs' -WorkingDirectory $dir -PassThru
Start-Sleep -Milliseconds 1500

$ok = $false
$token = ''
for ($i = 0; $i -lt 60; $i++) {
    Start-Sleep -Milliseconds 250
    $src = Get-Content -Raw -Path $scriptPath
    if ($src -match "const LOCAL_TOKEN = '([a-f0-9]{48})'") {
        $token = $Matches[1]
        try {
            $r = Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:37841/health' `
                -Headers @{ 'X-Xuexitong-Token' = $token } -TimeoutSec 2
            if ($r.StatusCode -eq 200) { $ok = $true; break }
        } catch { }
    }
}

if (-not $ok) {
    Write-Host '服务没起来。看看是不是已经有个 “DeepSeek Local Service” 窗口开着（端口被占了）。' -ForegroundColor Red
    exit 1
}

Set-Clipboard -Value (Get-Content -Raw -Path $scriptPath)
Write-Host ''
Write-Host '服务已启动，最新脚本已复制到剪贴板。' -ForegroundColor Green
Write-Host '接下来：学习通课程页 → Ctrl+Shift+J → 输入 允许粘贴 回车 → Ctrl+V → 回车。'
Write-Host '刷完要停：关掉那个 “DeepSeek Local Service” 黑窗口，再把课程页刷新一下。'
