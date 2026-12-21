# 张宇基础30讲。普通版与做题本使用 dist 同名的正式文件名。
# 输出名由 shared/build/build-edition.py 定义；编译写入独立运行目录，不覆盖 dist。
[CmdletBinding()]
param(
    [ValidateSet('book','workbook')][string]$Mode='book',
    [Alias('Volume')][ValidateSet('calculus','linear','probability','zero-foundation','core-calculation','all')][string]$Book='all',
    [string]$OutputDirectory,
    [switch]$WithoutProjectInformation
)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$Python=Get-Command python.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if ($null -eq $Python) { throw '请先安装 Python 3.10+ 并加入 PATH。运行依赖见 shared/build/requirements.txt。' }
$null=Get-Command xelatex.exe -CommandType Application -ErrorAction Stop
$Root=(Resolve-Path -LiteralPath $PSScriptRoot).ProviderPath
if (-not $OutputDirectory) {
    $OutputDirectory=Join-Path $Root '编译输出'
} else {
    $OutputDirectory=$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
}
$Program=Join-Path $Root 'shared/build/build-edition.py'
$Extra=@()
if ($WithoutProjectInformation) { $Extra += "--without-project-information" }
& $Python.Source -X utf8 -u -B $Program --mode $Mode.ToLowerInvariant() --book $Book.ToLowerInvariant() --output $OutputDirectory @Extra
if ($LASTEXITCODE -ne 0) { throw "编译失败（退出码 $LASTEXITCODE）。正式 dist 未变；请看上面的日志路径。" }
