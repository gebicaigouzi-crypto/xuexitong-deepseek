$ErrorActionPreference = 'Stop'
$dir = $PSScriptRoot
$scriptPath = Join-Path $dir 'xuexitong-console.js'

if (-not (Test-Path $scriptPath)) {
    Write-Host "找不到 xuexitong-console.js，得和这个脚本放在一个文件夹里。" -ForegroundColor Red
    exit 1
}

$keyFile = Join-Path $dir 'api-key.txt'
if (-not (Test-Path $keyFile) -or (Get-Content -Raw $keyFile).Trim() -eq '') {
    Write-Host 'api-key.txt 是空的（或不存在），里面得先放 DeepSeek 的 API Key。' -ForegroundColor Red
    Write-Host '把 api-key.example.txt 改名成 api-key.txt，再把你自己的 key 写进去。' -ForegroundColor Yellow
    exit 1
}

function Get-ScriptToken {
    $src = [IO.File]::ReadAllText($scriptPath, [Text.Encoding]::UTF8)
    if ($src -match "const LOCAL_TOKEN = '([a-f0-9]{48})'") { return $Matches[1] }
    return ''
}

function Test-ServiceAlive([string]$token) {
    if (-not $token) { return $false }
    try {
        $r = Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:37841/health' `
            -Headers @{ 'X-Xuexitong-Token' = $token; 'Origin' = 'https://mooc1.chaoxing.com' } -TimeoutSec 2
        return ($r.StatusCode -eq 200)
    } catch {
        return $false
    }
}

$token = Get-ScriptToken
$reused = $false

if (Test-ServiceAlive $token) {
    Write-Host '本地服务已经在跑了，直接复用（不重复开窗口）。' -ForegroundColor Green
    $reused = $true
} else {
    $nodeCandidates = @(
        (Join-Path $env:USERPROFILE '.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\node\bin\node.exe'),
        (Join-Path $env:ProgramFiles 'nodejs\node.exe'),
        (Join-Path $env:LOCALAPPDATA 'Programs\nodejs\node.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'nodejs\node.exe')
    )
    $node = $nodeCandidates | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
    if (-not $node) {
        $cmd = Get-Command node.exe -ErrorAction SilentlyContinue
        if ($cmd) { $node = $cmd.Source }
    }
    if (-not $node) {
        Write-Host '没找到 node.exe，先装个 Node.js（https://nodejs.org）再来。' -ForegroundColor Red
        exit 1
    }

    Write-Host "正在启动 DeepSeek 本地服务（$node）…"
    $svc = Start-Process -FilePath $node -ArgumentList 'deepseek-local.mjs' -WorkingDirectory $dir -PassThru
    Start-Sleep -Milliseconds 1200

    $ok = $false
    for ($i = 0; $i -lt 80; $i++) {
        Start-Sleep -Milliseconds 250
        $token = Get-ScriptToken
        if (Test-ServiceAlive $token) { $ok = $true; break }
    }
    if (-not $ok) {
        Write-Host '服务没起来。可能是端口被占了：看看有没有一个 “DeepSeek Local Service” 的黑窗口还开着。' -ForegroundColor Red
        exit 1
    }
}

Set-Clipboard -Value ([IO.File]::ReadAllText($scriptPath, [Text.Encoding]::UTF8))
Write-Host ''
if ($reused) {
    Write-Host '最新脚本已复制到剪贴板。' -ForegroundColor Green
} else {
    Write-Host '服务已启动，最新脚本已复制到剪贴板。' -ForegroundColor Green
}
Write-Host '接下来：学习通课程页 → Ctrl+Shift+J → 输入 允许粘贴 回车 → Ctrl+V → 回车。'
Write-Host '刷完要停：关掉那个 “DeepSeek Local Service” 黑窗口，再把课程页刷新一下。'
