$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (!(Test-Path config.json)) { throw 'Renseigne config.json sur la base de config.example.json.' }
$cfg = Get-Content config.json -Raw | ConvertFrom-Json
$a = $cfg.ads
if ($a.productionReady -ne $true) { throw 'AdMob doit etre approuve avant de passer productionReady a true.' }
if ($a.appId -notmatch '^ca-app-pub-[0-9]+~[0-9]+$' -or $a.appId -match '^ca-app-pub-3940256099942544~') { throw 'Vrai app ID AdMob requis.' }
$names = @('banner','interstitial','rewarded','rewardedInterstitial','appOpen','native')
$publisher = ($a.appId -split '~')[0]
foreach ($name in $names) {
  $v = $a.$name
  if ($v -notmatch '^ca-app-pub-[0-9]+/[0-9]+$' -or !$v.StartsWith($publisher + '/')) { throw "ID reel et valide requis pour $name." }
}
if ((@($names | ForEach-Object {$a.$_} | Select-Object -Unique)).Count -ne 6) { throw 'Les six blocs doivent avoir des IDs distincts.' }
if (!(Test-Path 'android/app/src/main/AndroidManifest.xml')) { throw 'Lance d abord INSTALLER_ANDROID.cmd pour creer et tester le projet.' }
$manifest = Join-Path $PSScriptRoot 'android/app/src/main/AndroidManifest.xml'
$m = Get-Content $manifest -Raw
if ($m -notmatch 'com.google.android.gms.ads.APPLICATION_ID') { throw 'Configuration Android manquante.' }
$m = $m -replace '(?s)<meta-data\s+android:name="com.google.android.gms.ads.APPLICATION_ID"\s+android:value="[^"]*"\s*/>', ('<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="' + $a.appId + '" />')
if ($m -notmatch [regex]::Escape($a.appId)) { throw 'App ID non installe.' }
$publicConfig = @{url=$cfg.url;key=$cfg.key;ads=@{productionReady=$true}}
$js = 'window.JG_CONFIG = ' + ($publicConfig | ConvertTo-Json -Depth 5 -Compress) + ';'
[System.IO.File]::WriteAllText((Join-Path $PSScriptRoot 'assets/web/config.js'),$js,[System.Text.UTF8Encoding]::new($false))
[System.IO.File]::WriteAllText($manifest,$m,[System.Text.UTF8Encoding]::new($false))
$defines = @("--dart-define=JG_ADS_PRODUCTION_READY=true","--dart-define=JG_SUPABASE_URL=$($cfg.url)","--dart-define=JG_SUPABASE_KEY=$($cfg.key)","--dart-define=JG_AD_BANNER=$($a.banner)","--dart-define=JG_AD_INTERSTITIAL=$($a.interstitial)","--dart-define=JG_AD_REWARDED=$($a.rewarded)","--dart-define=JG_AD_REWARDED_INTERSTITIAL=$($a.rewardedInterstitial)","--dart-define=JG_AD_APP_OPEN=$($a.appOpen)","--dart-define=JG_AD_NATIVE=$($a.native)","--dart-define=JG_ENABLE_APP_OPEN=$(([bool]$a.enableAppOpen).ToString().ToLowerInvariant())")
Write-Host 'Configuration preparee. Aucune compilation ou publication automatique.'
Write-Host 'Verifier signature de publication, versionCode, declarations Play et appareil de test AdMob.'
Write-Host ('Commande a executer uniquement apres validation : flutter build appbundle --release ' + (($defines | ForEach-Object {'"' + $_ + '"'}) -join ' '))
