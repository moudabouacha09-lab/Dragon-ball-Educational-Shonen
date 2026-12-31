$ErrorActionPreference = "Stop"

$candidates = @(
    "iscc",
    "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
    "${env:ProgramFiles}\Inno Setup 6\ISCC.exe",
    "${env:LOCALAPPDATA}\Programs\Inno Setup 6\ISCC.exe"
)

$iscc = $null
foreach ($c in $candidates) {
    $cmd = Get-Command $c -ErrorAction SilentlyContinue
    if ($cmd) { $iscc = $cmd.Source; break }
    if (Test-Path $c) { $iscc = $c; break }
}

if (-not $iscc) {
    Write-Host "Inno Setup 6 not found. Install it with:"
    Write-Host "  winget install --id JRSoftware.InnoSetup -e"
    exit 1
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$issPath = Join-Path $scriptDir "KiScript-Setup.iss"
Write-Host "Using ISCC: $iscc"
& $iscc $issPath
