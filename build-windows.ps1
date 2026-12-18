# 一键构建 Windows 多架构二进制（x86 / x86_64 / arm64）
# 用法：.\build-windows.ps1
# 产物输出到脚本所在目录的 build\ 下：
#   downonly_windows_386.exe    (x86)
#   downonly_windows_amd64.exe  (x86_64)
#   downonly_windows_arm64.exe  (arm64)

$ErrorActionPreference = 'Stop'

# 以脚本所在目录为项目根目录，支持从任意路径调用
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

if (-not (Get-Command go -ErrorAction SilentlyContinue)) {
    Write-Error '未检测到 Go 工具链，请先安装 Go 1.22+ 并加入 PATH'
    exit 1
}

$outDir = Join-Path $root 'build'
if (-not (Test-Path -LiteralPath $outDir)) {
    New-Item -ItemType Directory -Path $outDir | Out-Null
}

$targets = @(
    @{ Name = 'x86';    GOARCH = '386';   OutFile = 'downonly_windows_386.exe' },
    @{ Name = 'x86_64'; GOARCH = 'amd64'; OutFile = 'downonly_windows_amd64.exe' },
    @{ Name = 'arm64';  GOARCH = 'arm64'; OutFile = 'downonly_windows_arm64.exe' }
)

# 保存并改写构建环境变量，结束后恢复当前会话原值
$savedEnv = @{
    GOOS        = $env:GOOS
    GOARCH      = $env:GOARCH
    CGO_ENABLED = $env:CGO_ENABLED
}

$exitCode = 0
try {
    $env:GOOS = 'windows'
    $env:CGO_ENABLED = '0'

    foreach ($t in $targets) {
        $env:GOARCH = $t.GOARCH
        $outPath = Join-Path $outDir $t.OutFile
        Write-Host ("[{0}] 构建 {1} -> {2}" -f $t.Name, $t.GOARCH, $t.OutFile)
        $prevErrorAction = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        & go build -trimpath -ldflags="-s -w" -o $outPath .
        $code = $LASTEXITCODE
        $ErrorActionPreference = $prevErrorAction
        if ($code -ne 0) {
            $exitCode = $code
            Write-Error ("[{0}] 构建失败（退出码 {1}）" -f $t.Name, $code)
            break
        }
        $sizeMB = [math]::Round((Get-Item -LiteralPath $outPath).Length / 1MB, 2)
        Write-Host ("  -> 完成，大小 {0} MB" -f $sizeMB)
    }
} finally {
    if ($null -eq $savedEnv.GOOS) { Remove-Item Env:GOOS -ErrorAction SilentlyContinue } else { $env:GOOS = $savedEnv.GOOS }
    if ($null -eq $savedEnv.GOARCH) { Remove-Item Env:GOARCH -ErrorAction SilentlyContinue } else { $env:GOARCH = $savedEnv.GOARCH }
    if ($null -eq $savedEnv.CGO_ENABLED) { Remove-Item Env:CGO_ENABLED -ErrorAction SilentlyContinue } else { $env:CGO_ENABLED = $savedEnv.CGO_ENABLED }
}

if ($exitCode -ne 0) {
    exit $exitCode
}
Write-Host ("全部构建完成，产物位于: {0}" -f $outDir)
