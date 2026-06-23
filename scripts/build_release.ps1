# Build script for ManKas Music Release
# Usage:
#   .\scripts\build_release.ps1                # Uses key.properties locally
#   .\scripts\build_release.ps1 -CI             # Uses environment variables
#   .\scripts\build_release.ps1 -CI -JamendoKey "your_key_here"

param(
    [switch]$CI,
    [string]$JamendoKey = ""
)

$projectRoot = Split-Path -Parent $PSScriptRoot | Split-Path -Parent
Set-Location -LiteralPath $projectRoot

if (-not $CI) {
    # Local build — key.properties already exists
    $jamendoDefine = if ($JamendoKey) { "--dart-define=JAMENDO_CLIENT_ID=$JamendoKey" } else { "" }
    flutter build apk --release $jamendoDefine.Split(" ", [System.StringSplitOptions]::RemoveEmptyEntries)
    exit $LASTEXITCODE
}

# CI build — check required env vars
$required = @("MANKAS_STORE_PASSWORD", "MANKAS_KEY_PASSWORD", "MANKAS_KEY_ALIAS", "MANKAS_STORE_FILE")
$missing = $required | Where-Object { -not (Test-Path "env:$_") }
if ($missing) {
    Write-Error "Missing env vars: $($missing -join ', ')"
    exit 1
}

$jamendoDefine = if ($JamendoKey) { "--dart-define=JAMENDO_CLIENT_ID=$JamendoKey" } else { "" }
flutter build apk --release $jamendoDefine.Split(" ", [System.StringSplitOptions]::RemoveEmptyEntries)
