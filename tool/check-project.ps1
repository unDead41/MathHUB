#requires -Version 7.3
# Use the checked-in Flutter and npm lockfiles. No deployment or live chat calls.
[CmdletBinding()]
param([switch]$Install, [switch]$Browser)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
Push-Location (Join-Path $PSScriptRoot '..')
try {
    if ($Install) {
        flutter pub get --enforce-lockfile
        npm.cmd ci --prefix tool
    }
    dart analyze lib test packages
    flutter test --no-pub --concurrency=3 -r expanded
    npm.cmd test --prefix tool
    node tool/test_luna.mjs
    node tool/test_luna_budget.mjs
    npm.cmd run test:royale --prefix tool
    npm.cmd run test:royale:turn --prefix tool
    if ($Browser) {
        npm.cmd run test:royale:rtc --prefix tool
    }
} finally {
    Pop-Location
}
