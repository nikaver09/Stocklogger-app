param(
    [ValidateSet('debug', 'release')]
    [string]$BuildMode = 'release'
)

$ErrorActionPreference = 'Stop'
$workspacePath = Split-Path -Parent $PSScriptRoot
Push-Location (Join-Path $workspacePath 'web_app')
try {
    & npm.cmd ci
    if ($LASTEXITCODE -ne 0) { throw 'Web dependency installation failed.' }
    & npm.cmd test
    if ($LASTEXITCODE -ne 0) { throw 'Web tests failed.' }
    & npm.cmd run build
    if ($LASTEXITCODE -ne 0) { throw 'Web build failed.' }
} finally {
    Pop-Location
}

Push-Location $workspacePath
try {
    & flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'Flutter dependency installation failed.' }
    & flutter analyze --no-pub
    if ($LASTEXITCODE -ne 0) { throw 'Flutter analysis failed.' }
    & flutter test --no-pub
    if ($LASTEXITCODE -ne 0) { throw 'Flutter tests failed.' }
    # Let Flutter regenerate mode-specific plugin registration after tests.
    # --no-pub can retain integration_test in a release registrant on this SDK.
    & flutter build apk "--$BuildMode"
    if ($LASTEXITCODE -ne 0) { throw 'Android build failed.' }
    $artifactDirectory = Join-Path $workspacePath 'artifacts'
    New-Item -ItemType Directory -Path $artifactDirectory -Force | Out-Null
    if ($BuildMode -eq 'release') {
        Copy-Item -LiteralPath "build/app/outputs/flutter-apk/app-release.apk" `
            -Destination (Join-Path $artifactDirectory 'Stocklogger.apk') -Force
    } else {
        Copy-Item -LiteralPath "build/app/outputs/flutter-apk/app-debug.apk" `
            -Destination (Join-Path $artifactDirectory 'StockLogger-debug.apk') -Force
    }
} finally {
    Pop-Location
}
