param(
    [string]$Version = "latest",
    [string]$Repo = $(if ($env:CALIBLOOD_REPO) { $env:CALIBLOOD_REPO } else { "SV-stark/caliblood" }),
    [string]$InstallDir = $(Join-Path $env:LOCALAPPDATA "Programs\caliblood\bin")
)

$ErrorActionPreference = "Stop"

if ($Version -eq "latest") {
    $latest = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" -Headers @{ "User-Agent" = "caliblood-installer" }
    $Version = $latest.tag_name
}
if (-not $Version.StartsWith("v")) { $Version = "v$Version" }

$asset = "caliblood-windows-x86_64.exe"
$base = "https://github.com/$Repo/releases/download/$Version"
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("caliblood-install-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null

try {
    Write-Host "Downloading caliblood $Version ($asset)..."
    $binPath = Join-Path $tmp $asset
    $sumsPath = Join-Path $tmp "SHA256SUMS.txt"
    Invoke-WebRequest -Uri "$base/$asset" -OutFile $binPath -UseBasicParsing
    Invoke-WebRequest -Uri "$base/SHA256SUMS.txt" -OutFile $sumsPath -UseBasicParsing

    $expected = $null
    foreach ($line in Get-Content $sumsPath) {
        $parts = ($line.Trim() -split "\s+", 2)
        if ($parts.Length -eq 2 -and $parts[1].TrimStart("*") -eq $asset) { $expected = $parts[0].ToLower(); break }
    }
    if (-not $expected) { throw "SHA256SUMS.txt has no entry for $asset" }
    $actual = (Get-FileHash -Path $binPath -Algorithm SHA256).Hash.ToLower()
    if ($actual -ne $expected) { throw "SHA-256 mismatch for $asset (expected $expected, got $actual)" }

    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
    $target = Join-Path $InstallDir "caliblood.exe"
    Copy-Item -Path $binPath -Destination $target -Force
    Write-Host "Installed: $target"

    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $entries = @()
    if ($userPath) { $entries = $userPath -split ";" | Where-Object { $_ -ne "" } }
    if (-not ($entries -contains $InstallDir)) {
        [Environment]::SetEnvironmentVariable("Path", (($entries + $InstallDir) -join ";"), "User")
        Write-Host "Added $InstallDir to the user PATH (restart your shell)."
    }
    & $target --version
} finally {
    Remove-Item -Recurse -Force -Path $tmp -ErrorAction SilentlyContinue
}
