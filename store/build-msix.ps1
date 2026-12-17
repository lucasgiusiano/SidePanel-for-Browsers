<#
.SYNOPSIS
  Builds the Microsoft Store package (.appxbundle) without Visual Studio, using
  only the .NET SDK and the Windows SDK tools (makepri, makeappx).

.DESCRIPTION
  Reproduces what the .wapproj does in Visual Studio:
    1. dotnet publish (self-contained, win-x64) into <stage>\QuickPanel\
    2. AppxManifest.xml from QuickPanel.Package\Package.appxmanifest with the VS
       tokens resolved (Executable, EntryPoint, x-generate language) plus
       ProcessorArchitecture="x64"
    3. Images + resources.pri (makepri)
    4. makeappx pack -> .appx, then makeappx bundle -> .appxbundle
  The package is unsigned: Partner Center signs it. Upload the .appxbundle.
  (.appx/.appxbundle and not .msix: makeappx refuses .msix inside a bundle when
  MinVersion targets Windows 10 1607.)

.EXAMPLE
  .\store\build-msix.ps1                       # version from Package.appxmanifest
  .\store\build-msix.ps1 -OutDir C:\temp\msix
#>
param(
  [string]$OutDir = (Join-Path $env:TEMP "QuickPanel-msix")
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$pkgDir = Join-Path $repo 'QuickPanel.Package'
$manifestSrc = Join-Path $pkgDir 'Package.appxmanifest'

# --- Version checks: manifest (4 digits) must match the csproj Version ---
[xml]$mx = Get-Content $manifestSrc -Encoding UTF8
$version = $mx.Package.Identity.Version
$csproj = [IO.File]::ReadAllText((Join-Path $repo 'QuickPanel.csproj'))
if ($csproj -notmatch '<Version>([^<]+)</Version>') { throw 'Version not found in QuickPanel.csproj' }
if ("$($Matches[1]).0" -ne $version) { throw "Package.appxmanifest is $version but QuickPanel.csproj is $($Matches[1]). Run store\bump-version.ps1 first." }

# --- Sync secrets must be real, or the Store build ships with sync broken ---
$secrets = Join-Path $repo 'Services\CloudSync\CloudSyncSecrets.cs'
if (-not (Test-Path $secrets)) { throw 'Services\CloudSync\CloudSyncSecrets.cs is missing (see CloudSyncSecrets.example.cs).' }
$empty = Select-String -Path $secrets -Pattern 'const string \w+ = ""'
if ($empty) { throw 'CloudSyncSecrets.cs has empty values.' }

# --- Windows SDK tools (newest SDK that has x64 makeappx + makepri) ---
$kits = 'C:\Program Files (x86)\Windows Kits\10\bin'
$bin = Get-ChildItem $kits -Directory | Where-Object { $_.Name -match '^10\.' } | Sort-Object { [version]$_.Name } -Descending |
  ForEach-Object { Join-Path $_.FullName 'x64' } | Where-Object { (Test-Path "$_\makeappx.exe") -and (Test-Path "$_\makepri.exe") } | Select-Object -First 1
if (-not $bin) { throw "Windows SDK with makeappx/makepri not found under $kits" }
"SDK tools: $bin"

# --- Clean output ---
if (Test-Path $OutDir) { Remove-Item -Recurse -Force $OutDir }
$stage = Join-Path $OutDir 'stage'
$bundleIn = Join-Path $OutDir 'bundle-in'
New-Item -ItemType Directory -Force $stage, $bundleIn | Out-Null

# 1. Publish
"Publishing $version ..."
& dotnet publish (Join-Path $repo 'QuickPanel.csproj') -c Release -r win-x64 --self-contained true -o (Join-Path $stage 'QuickPanel') -nologo -v q
if ($LASTEXITCODE -ne 0) { throw 'dotnet publish failed' }
Remove-Item (Join-Path $stage 'QuickPanel\*.pdb') -Force -ErrorAction SilentlyContinue
$exe = Join-Path $stage 'QuickPanel\QuickPanel.exe'
if ((Get-Item $exe).VersionInfo.FileVersion -ne $version) { throw "QuickPanel.exe is $((Get-Item $exe).VersionInfo.FileVersion), expected $version" }

# 2. Manifest with VS tokens resolved
$m = [IO.File]::ReadAllText($manifestSrc)
$m = $m.Replace('Executable="$targetnametoken$.exe"', 'Executable="QuickPanel\QuickPanel.exe"')
$m = $m.Replace('EntryPoint="$targetentrypoint$"', 'EntryPoint="Windows.FullTrustApplication"')
$m = $m.Replace('<Resource Language="x-generate"/>', '<Resource Language="es-ES"/>')
$m = [regex]::Replace($m, '(Version="' + [regex]::Escape($version) + '")(\s*/>)', '$1 ProcessorArchitecture="x64"$2', 1)
if ($m -match '\$target') { throw 'Unresolved $target... token left in the manifest' }
[IO.File]::WriteAllText((Join-Path $stage 'AppxManifest.xml'), $m, (New-Object Text.UTF8Encoding $false))

# 3. Images + resources.pri
Copy-Item (Join-Path $pkgDir 'Images') (Join-Path $stage 'Images') -Recurse
$priCfg = Join-Path $OutDir 'priconfig.xml'
& "$bin\makepri.exe" createconfig /cf $priCfg /dq es-ES /pv 10.0.0 /o | Out-Null
& "$bin\makepri.exe" new /pr $stage /cf $priCfg /mn (Join-Path $stage 'AppxManifest.xml') /of (Join-Path $stage 'resources.pri') /o | Out-Null
if (-not (Test-Path (Join-Path $stage 'resources.pri'))) { throw 'makepri failed' }

# 4. Pack + bundle
$name = "QuickPanel.Package_${version}_x64"
& "$bin\makeappx.exe" pack /d $stage /p (Join-Path $bundleIn "$name.appx") /o | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'makeappx pack failed' }
$bundle = Join-Path $OutDir "$name.appxbundle"
& "$bin\makeappx.exe" bundle /d $bundleIn /p $bundle /bv $version /o | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'makeappx bundle failed' }

"OK -> $bundle ({0:N1} MB)" -f ((Get-Item $bundle).Length / 1MB)
