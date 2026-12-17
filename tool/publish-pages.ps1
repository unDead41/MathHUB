#requires -Version 7.3
[CmdletBinding()]
param([switch]$Publish, [switch]$PublicSignup)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$target = Join-Path $root ('build/release-' + [guid]::NewGuid().ToString('N'))
$remote = 'https://github.com/unDead41/MathHUB.git'
Push-Location $root
try {
    $signup = $PublicSignup.IsPresent.ToString().ToLowerInvariant()
    flutter build web --wasm --no-web-resources-cdn --base-href '/MathHUB/' --dart-define="MATHHUB_PUBLIC_SIGNUP=$signup" --output $target
    if (!(Select-String -Quiet -SimpleMatch '<base href="/MathHUB/">' -Path "$target/index.html")) {
        throw 'Unexpected base URL'
    }
    # Flutter selects the renderer at runtime, so ship both entry points.
    foreach ($asset in 'main.dart.mjs', 'main.dart.wasm', 'main.dart.js', 'canvaskit/skwasm.wasm', 'canvaskit/canvaskit.wasm') {
        if (!(Test-Path -LiteralPath (Join-Path $target $asset) -PathType Leaf)) {
            throw "Missing Flutter web asset $asset"
        }
    }
    # Pages caches stable URLs. Stamp the entry points first so the loader's
    # own digest changes when either renderer gets a new executable.
    function Set-MathHubAssetVersions([string]$file, [string[]]$assets) {
        $path = Join-Path $target $file
        $body = Get-Content -LiteralPath $path -Raw
        foreach ($asset in $assets) {
            $link = '"' + $asset + '"'
            if (!$body.Contains($link)) { throw "Missing $asset reference in $file" }
            $hash = (Get-FileHash -LiteralPath (Join-Path $target $asset) -Algorithm SHA256).Hash.Substring(0, 16)
            $body = $body.Replace($link, '"' + $asset + '?v=' + $hash + '"')
        }
        Set-Content -LiteralPath $path -Value $body -NoNewline -Encoding utf8NoBOM
    }
    Set-MathHubAssetVersions 'flutter_bootstrap.js' @('main.dart.mjs', 'main.dart.wasm', 'main.dart.js')
    Set-MathHubAssetVersions 'index.html' @('model.js', 'flutter_bootstrap.js')
    New-Item -ItemType File -Path "$target/.nojekyll" | Out-Null
    Copy-Item -LiteralPath "$PSScriptRoot/pages-readme.md" -Destination "$target/README.md"
    git -C $target init -q -b main
    git -C $target config core.autocrlf false
    git -C $target remote add origin $remote
    git -C $target fetch --quiet --depth 1 origin main
    git -C $target reset --soft origin/main
    git -C $target add -- .nojekyll README.md assets canvaskit icons favicon.png flutter_bootstrap.js flutter_service_worker.js flutter.js index.html main.dart.js main.dart.mjs main.dart.wasm manifest.json model.js THREE-LICENSE.txt version.json ':!*.symbols'
    $changes = git -C $target diff --cached --name-status
    if (!$changes) {
        Write-Output 'No changes to publish.'
        return
    }
    $changes
    if ($changes -match '^D\s') { throw 'Review files removed from the published site manually.' }
    if (!$Publish) {
        Write-Output "Preview prepared at $target"
        return
    }
    git -C $target -c user.name=unDead41 -c user.email=121752339+unDead41@users.noreply.github.com commit -m 'Update MathHUB web app'
    git -C $target push origin main
} finally {
    Pop-Location
}
