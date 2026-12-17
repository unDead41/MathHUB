#requires -Version 7.3
param(
    [Parameter(Mandatory)][string]$Site,
    [string]$Sdk = "$env:LOCALAPPDATA\Android\sdk",
    [string]$SigningDirectory = "$env:LOCALAPPDATA\MathHUB\android-signing"
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$site = (Resolve-Path -LiteralPath $Site).Path
$project = (Resolve-Path -LiteralPath "$PSScriptRoot\..\..").Path
$version = Get-Content -LiteralPath "$site\version.json" -Raw | ConvertFrom-Json
if ($version.package_name -ne 'mathhub' -or $version.version -notmatch '^\d+\.\d+\.\d+$' -or
    ![int]$version.build_number -or !(Select-String -LiteralPath "$site\index.html" -SimpleMatch '<base href="/MathHUB/">' -Quiet)) {
    throw 'Expected a MathHUB Pages build.'
}
$work = Join-Path $project ('build\android-' + [guid]::NewGuid().ToString('N'))
$tools = Join-Path $Sdk 'build-tools\36.0.0'
$android = Join-Path $Sdk 'platforms\android-36\android.jar'
$apk = "$project\output\MathHUB-v$($version.version).apk"
foreach ($dir in @("$work\classes", "$work\dex", "$project\output", $SigningDirectory)) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}
Copy-Item -LiteralPath "$PSScriptRoot\res" -Destination $work -Recurse
New-Item -ItemType Directory -Path "$work\res\drawable-nodpi" | Out-Null
Copy-Item -LiteralPath "$site\icons\Icon-512.png" -Destination "$work\res\drawable-nodpi\mathhub.png"
& "$tools\aapt2.exe" compile --dir "$work\res" -o "$work\res.zip"
& "$tools\aapt2.exe" link --manifest "$PSScriptRoot\AndroidManifest.xml" -I $android --min-sdk-version 26 --target-sdk-version 36 --version-code $version.build_number --version-name $version.version -o "$work\package.apk" "$work\res.zip"
& "$env:JAVA_HOME\bin\javac.exe" -encoding UTF-8 -source 8 -target 8 -bootclasspath "$android;$tools\core-lambda-stubs.jar" -d "$work\classes" "$PSScriptRoot\MainActivity.java"
& "$env:JAVA_HOME\bin\jar.exe" cf "$work\classes.jar" -C "$work\classes" .
& "$tools\d8.bat" --release --min-api 26 --lib $android --output "$work\dex" "$work\classes.jar"

# Package only the deployed runtime. Never include the release checkout's
# .git directory, signing material, debug symbols or development files.
$files = @('index.html','manifest.json','model.js','THREE-LICENSE.txt','favicon.png',
    'main.dart.js','main.dart.mjs','main.dart.wasm','flutter_bootstrap.js',
    'flutter.js','flutter_service_worker.js','version.json')
foreach ($folder in @('assets','icons','canvaskit')) {
    $files += Get-ChildItem -LiteralPath "$site\$folder" -Recurse -File |
        Where-Object Extension -NotIn '.symbols','.map' |
        ForEach-Object { [IO.Path]::GetRelativePath($site,$_.FullName).Replace('\','/') }
}
$zip = [IO.Compression.ZipFile]::Open("$work\package.apk", 'Update')
try {
    [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,"$work\dex\classes.dex",'classes.dex') | Out-Null
    foreach ($file in $files) {
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, (Join-Path $site $file), "assets/site/$file") | Out-Null
    }
} finally { $zip.Dispose() }
& "$tools\zipalign.exe" -f 4 "$work\package.apk" "$work\aligned.apk"

# Retain the same app identity on subsequent builds. DPAPI protects the
# keystore password for the current Windows user outside the repository.
$keystore = "$SigningDirectory\mathhub-release.p12"
$protected = "$SigningDirectory\storepass.dpapi"
if ((Test-Path -LiteralPath $keystore) -ne (Test-Path -LiteralPath $protected)) {
    throw 'Restore the existing signing key and its password before building.'
}
try {
    if (!(Test-Path -LiteralPath $keystore)) {
        $env:MATHHUB_APK_PASS = [Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(36))
        & "$env:JAVA_HOME\bin\keytool.exe" -genkeypair -keystore $keystore -storetype PKCS12 -storepass:env MATHHUB_APK_PASS -alias mathhub -keyalg RSA -keysize 3072 -validity 11000 -dname 'CN=MathHUB, O=MathHUB, C=MY'
        ConvertTo-SecureString $env:MATHHUB_APK_PASS -AsPlainText -Force | ConvertFrom-SecureString | Set-Content -LiteralPath $protected
    } else {
        $secure = Get-Content -LiteralPath $protected | ConvertTo-SecureString
        $env:MATHHUB_APK_PASS = [Net.NetworkCredential]::new('', $secure).Password
    }
    & "$tools\apksigner.bat" sign --ks $keystore --ks-key-alias mathhub --ks-pass env:MATHHUB_APK_PASS --v4-signing-enabled false --out "$work\signed.apk" "$work\aligned.apk"
} finally { $env:MATHHUB_APK_PASS = $null }
& "$tools\apksigner.bat" verify --verbose "$work\signed.apk"
& "$tools\zipalign.exe" -c 4 "$work\signed.apk"
Copy-Item -LiteralPath "$work\signed.apk" -Destination $apk
Get-FileHash -LiteralPath $apk | Format-List
