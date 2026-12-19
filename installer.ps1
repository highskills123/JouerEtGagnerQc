$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (!(Get-Command flutter -ErrorAction SilentlyContinue)) { throw 'Flutter est absent du PATH. Installe Flutter et le SDK Android.' }
if (!(Test-Path config.json)) { Copy-Item config.example.json config.json }
$cfg = Get-Content config.json -Raw | ConvertFrom-Json
if ($cfg.url -and $cfg.url -notmatch '^https://[a-z0-9-]+\.supabase\.co$') { throw 'URL Supabase invalide.' }
if ($cfg.key -and $cfg.key -notmatch '^sb_publishable_[A-Za-z0-9_-]+$') { throw 'Utilise seulement la cle publishable sb_publishable_.' }
# Debug installer always uses Google sample IDs, never live inventory.
$publicConfig = @{url=$cfg.url;key=$cfg.key;ads=@{productionReady=$false}}
$js = 'window.JG_CONFIG = ' + ($publicConfig | ConvertTo-Json -Depth 5 -Compress) + ';'
[System.IO.File]::WriteAllText((Join-Path $PSScriptRoot 'assets/web/config.js'),$js,[System.Text.UTF8Encoding]::new($false))
if (!(Test-Path android)) {
  $temp = Join-Path ([System.IO.Path]::GetTempPath()) ('jg_scaffold_' + [guid]::NewGuid().ToString('N'))
  try {
    flutter create --platforms=android --org com.bproy --project-name joueretgagner $temp
    if ($LASTEXITCODE -ne 0) { throw 'Echec scaffolding Android.' }
    Copy-Item (Join-Path $temp 'android') -Destination . -Recurse
    Copy-Item (Join-Path $temp '.metadata') -Destination . -Force
  } finally { if (Test-Path $temp) { Remove-Item $temp -Recurse -Force } }
}
$iconDir = Join-Path $PSScriptRoot 'android/app/src/main/res/drawable'
New-Item -ItemType Directory -Path $iconDir -Force | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'android_resources/play_earn_icon.xml') -Destination $iconDir -Force
$manifest = Join-Path $PSScriptRoot 'android/app/src/main/AndroidManifest.xml'
$m = Get-Content $manifest -Raw
if ($m -notmatch 'android.permission.INTERNET') { $m = $m -replace '(<manifest[^>]*>)', '$1<uses-permission android:name="android.permission.INTERNET" />' }
$m = $m -replace 'android:icon="@mipmap/ic_launcher"', 'android:icon="@drawable/play_earn_icon"'
$m = $m -replace 'android:label="jouer_?et_?gagner"', 'android:label="Play &amp; Earn"'
$sampleId = 'ca-app-pub-3940256099942544~3347511713'
if ($m -match 'com.google.android.gms.ads.APPLICATION_ID') {
  $m = $m -replace '(?s)<meta-data\s+android:name="com.google.android.gms.ads.APPLICATION_ID"\s+android:value="[^"]*"\s*/>', ('<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="' + $sampleId + '" />')
} else {
  $m = $m -replace '(<application\b[^>]*>)', ('$1<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="' + $sampleId + '" />')
}
if ($m -notmatch [regex]::Escape($sampleId)) { throw 'AdMob Android manifest configuration failed.' }
[System.IO.File]::WriteAllText($manifest,$m,[System.Text.UTF8Encoding]::new($false))
$gradle = Join-Path $PSScriptRoot 'android/app/build.gradle.kts'
if (Test-Path $gradle) {
  $g = Get-Content $gradle -Raw
  if ($g -notmatch 'applicationId\s*=\s*["'']com\.bproy\.joueretgagner["'']') { throw 'Identifiant Android different. Extraire cette version dans un nouveau dossier; ne pas ecraser le projet existant.' }
  $g = $g -replace 'minSdk\s*=\s*flutter.minSdkVersion','minSdk = 24'
  [System.IO.File]::WriteAllText($gradle,$g,[System.Text.UTF8Encoding]::new($false))
} else {
  $gradle = Join-Path $PSScriptRoot 'android/app/build.gradle'
  if(Test-Path $gradle){$g=Get-Content $gradle -Raw;if($g -notmatch 'applicationId\s*(?:=\s*)?["'']com\.bproy\.joueretgagner["'']'){throw 'Identifiant Android different. Extraire cette version dans un nouveau dossier.'};$g=$g -replace 'minSdkVersion\s+flutter.minSdkVersion','minSdkVersion 24';[System.IO.File]::WriteAllText($gradle,$g,[System.Text.UTF8Encoding]::new($false))}
}
flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'Echec dependances.' }
flutter analyze --no-fatal-infos
if ($LASTEXITCODE -ne 0) { throw 'Analyse Flutter echouee.' }
flutter build apk --debug "--dart-define=JG_SUPABASE_URL=$($cfg.url)" "--dart-define=JG_SUPABASE_KEY=$($cfg.key)"
if ($LASTEXITCODE -ne 0) { throw 'Compilation APK echouee.' }
$apk = Join-Path $PSScriptRoot 'build/app/outputs/flutter-apk/app-debug.apk'
Write-Host "APK: $apk"
if (Get-Command adb -ErrorAction SilentlyContinue) {
  $devices = @(adb devices | Select-String '\sdevice$')
  if ($devices.Count -eq 1) {
    $installed = @(adb shell pm path com.bproy.joueretgagner 2>$null | Select-String '^package:')
    if ($installed.Count -gt 0) { Write-Host 'Une application avec cet identifiant est deja installee. Aucun remplacement automatique effectue.' }
    else { adb install $apk; if ($LASTEXITCODE -ne 0) { throw 'Installation ADB echouee.' } }
  }
  else { Write-Host 'Connecte un seul telephone avec debogage USB pour installation automatique.' }
}
