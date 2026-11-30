# TipTop - setup.ps1 - signed: Claude Sonnet 5.5 2026-11-30
$ErrorActionPreference = "Stop"
$proj = "C:\Projects\Baby3D"
$log = "C:\Projects\TipTop\logs\tvsetup.log"
New-Item -ItemType Directory -Force -Path (Split-Path $log) | Out-Null
Start-Transcript -Path $log -Force | Out-Null
try {
  $ver = "4.7.2.stable"
  $zip = "$env:APPDATA\Godot\export_templates\$ver\android_source.zip"
  if (-not (Test-Path $zip)) { throw "android_source.zip missing: $zip" }
  $b = "$proj\android\build"
  if (-not (Test-Path "$b\build.gradle")) {
    New-Item -ItemType Directory -Force -Path $b | Out-Null
    Expand-Archive $zip -DestinationPath $b -Force
  }
  [IO.File]::WriteAllText("$proj\android\.build_version", $ver, (New-Object Text.UTF8Encoding($false)))
  New-Item -ItemType File -Force -Path "$proj\android\.gdignore" | Out-Null
  $jd = "$b\src\main\java\com\tiptop\toddler"
  New-Item -ItemType Directory -Force -Path $jd | Out-Null
  Copy-Item "$proj\tvplugin\TvPlugin.java" "$jd\TvPlugin.java" -Force
  $mf = "$b\src\main\AndroidManifest.xml"
  $t = Get-Content $mf -Raw -Encoding UTF8
  if ($t -notmatch "TipTopTV") {
    $meta = '<meta-data android:name="org.godotengine.plugin.v2.TipTopTV" android:value="com.tiptop.toddler.TvPlugin" />'
    $t = $t -replace "</application>", ($meta + "`r`n    </application>")
    [IO.File]::WriteAllText($mf, $t, (New-Object Text.UTF8Encoding($false)))
  }
  $bp = "C:\Projects\TipTop\tools\build-apk.ps1"
  $s = Get-Content $bp -Raw -Encoding UTF8
  $s = $s.Replace("gradle_build/use_gradle_build=false", "gradle_build/use_gradle_build=true")
  if ($s -notmatch "permissions/internet") { $s = $s.Replace("permissions/custom_permissions=PackedStringArray()", "permissions/custom_permissions=PackedStringArray()`r`npermissions/internet=true") }
  [IO.File]::WriteAllText($bp, $s, (New-Object Text.UTF8Encoding($false)))
  Write-Host "SETUP OK"
} catch { Write-Host ("ERROR: " + $_) }
Stop-Transcript | Out-Null
