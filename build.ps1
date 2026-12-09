<#
  Builds SOKL-Leshy-4z.dll and packages the release zip.

  .\build.ps1 -SPTDir "D:\Games\SPT"           # build + package into dist\
  .\build.ps1 -SPTDir "D:\Games\SPT" -Install  # also copy into that SPT's user\mods

  mod\ is the release folder exactly as it ships. The build drops the fresh DLL into it,
  then packages mod\ as-is, so the repo and the release zip never differ.
#>
param(
    [string]$SPTDir = $env:SPT_DIR,
    [switch]$Install
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$name = 'SOKL-Leshy-4z'

if (-not $SPTDir -or -not (Test-Path (Join-Path $SPTDir 'SPTarkov.Server.Core.dll'))) {
    throw "Pass -SPTDir (or set SPT_DIR) to your SPT folder, the one containing SPTarkov.Server.Core.dll."
}
if (-not (Test-Path (Join-Path $root 'mod\bundles\assets'))) {
    throw "mod\bundles\ is missing."
}

$version = (Select-String -Path (Join-Path $root 'src\Mod.cs') -Pattern 'new\("(\d+\.\d+\.\d+)"\)').Matches[0].Groups[1].Value
Write-Host "Building $name $version"

$out = Join-Path $root 'bin'
dotnet build (Join-Path $root "src\$name.csproj") -c Release -o $out "-p:SPTDir=$SPTDir"
if ($LASTEXITCODE -ne 0) { throw "dotnet build failed" }

# fresh DLL into mod\, then ship mod\ exactly as it is
Copy-Item (Join-Path $out "$name.dll") (Join-Path $root 'mod') -Force
$stage = Join-Path $root "dist\$name"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Force (Join-Path $root 'dist') | Out-Null
Copy-Item (Join-Path $root 'mod') $stage -Recurse

$zip = Join-Path $root "dist\$name-$version.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
# zip layout: user\mods\SOKL-Leshy-4z\... so it extracts straight into the SPT folder
$zroot = Join-Path $root 'dist\zip'
if (Test-Path $zroot) { Remove-Item $zroot -Recurse -Force }
New-Item -ItemType Directory -Force (Join-Path $zroot 'user\mods') | Out-Null
Copy-Item $stage (Join-Path $zroot 'user\mods') -Recurse
Compress-Archive -Path (Join-Path $zroot 'user') -DestinationPath $zip
Remove-Item $zroot -Recurse -Force
Write-Host "Packaged $zip"

if ($Install) {
    $dest = Join-Path $SPTDir "user\mods\$name"
    if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
    Copy-Item $stage $dest -Recurse
    Write-Host "Installed to $dest"
}
