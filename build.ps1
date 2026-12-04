# Builds LegendaryModTracker.ba2 (and a Nexus zip) from the game's current interface files + src\.
#   .\build.ps1                 -> dist\LegendaryModTracker.ba2 + dist\LegendaryModTracker-<Version>.zip
#   .\build.ps1 -Install        -> also copies the .ba2 into the game's Data folder
param(
    [string]$Version = "1.7",
    [string]$GameDir = "E:\SteamLibrary\steamapps\common\Fallout76",
    [string]$Java    = "C:\Program Files\Eclipse Adoptium\jre-21.0.13.9-hotspot\bin\java.exe",
    [string]$FFDec   = "C:\Program Files (x86)\FFDec\ffdec.jar",
    [string]$Python  = "py",
    [switch]$Install
)
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$work = Join-Path $root "work"
$dist = Join-Path $root "dist"
Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $work, $dist | Out-Null

$archive = Join-Path $GameDir "Data\SeventySix - Interface.ba2"
$pairs = @()
foreach ($menu in "examinemenu", "securetrade") {
    # 1. vanilla swf from the game archive
    & $Python (Join-Path $root "tools\ba2list.py") $archive "interface/$menu.swf" "$work\vanilla" | Out-Null
    $base = Get-ChildItem "$work\vanilla" -Recurse -Filter "$menu.swf" | Select-Object -First 1
    if (-not $base) { throw "interface/$menu.swf not found in $archive" }
    # 2. import our modified classes (src\<menu>\scripts\*.as) over it
    $out = "$work\$menu.swf"
    & $Java -jar $FFDec -importScript $base.FullName $out (Join-Path $root "src\$menu")
    if (-not (Test-Path $out)) { throw "FFDec import failed for $menu" }
    $pairs += "interface/$menu.swf=$out"
}

# 3. pack: uncompressed GNRL, flags 0x100100 (compressed records crash FO76 at startup)
$ba2 = Join-Path $dist "LegendaryModTracker.ba2"
& $Python (Join-Path $root "tools\ba2write.py") build $ba2 @pairs
$zip = Join-Path $dist "LegendaryModTracker-$Version.zip"
Compress-Archive -Path $ba2 -DestinationPath $zip -Force
Write-Host "Built $ba2 and $zip"

if ($Install) {
    Copy-Item $ba2 (Join-Path $GameDir "Data\LegendaryModTracker.ba2") -Force
    Write-Host "Installed to $GameDir\Data"
}
