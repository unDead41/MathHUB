# Start the local preview plus its TURN credential endpoint. No secrets enter Flutter.
param(
    [string]$WebRoot = (Join-Path $PSScriptRoot '../build/impl5-rtc-web'),
    [switch]$CredentialsOnly
)
$ErrorActionPreference = 'Stop'
$secretFile = Join-Path $env:LOCALAPPDATA 'MathHUB\royale-turn.dpapi'
if (-not (Test-Path -LiteralPath $secretFile)) {
    throw 'No local TURN configuration for this Windows user.'
}
$protected = [IO.File]::ReadAllText($secretFile) | ConvertTo-SecureString
$entry = [System.Net.NetworkCredential]::new('', $protected).Password | ConvertFrom-Json
$oldId, $oldSecret, $oldOrigin = $env:TURN_KEY_ID, $env:TURN_KEY_API_TOKEN, $env:ROYALE_ORIGIN
try {
    $env:TURN_KEY_ID = $entry.uid
    $env:TURN_KEY_API_TOKEN = $entry.secret
    $env:ROYALE_ORIGIN = 'http://127.0.0.1:54125'
    $server = Join-Path $PSScriptRoot 'royale_turn_server.mjs'
    if ($CredentialsOnly) {
        node $server
    } else {
        node $server (Resolve-Path -LiteralPath $WebRoot).Path
    }
} finally {
    $env:TURN_KEY_ID, $env:TURN_KEY_API_TOKEN, $env:ROYALE_ORIGIN = $oldId, $oldSecret, $oldOrigin
}
