<#
.SYNOPSIS
  Sets the app version everywhere it lives: QuickPanel.csproj (Version,
  FileVersion, AssemblyVersion), installer.iss (MyAppVersion) and
  QuickPanel.Package\Package.appxmanifest (Identity Version, 4th digit = 0).

.EXAMPLE
  .\store\bump-version.ps1 -Version 1.0.19
#>
param([Parameter(Mandatory)] [ValidatePattern('^\d+\.\d+\.\d+$')] [string]$Version)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$v4 = "$Version.0"

function Update-File([string]$rel, [scriptblock]$transform) {
  $p = Join-Path $repo $rel
  $bytes = [IO.File]::ReadAllBytes($p)
  $bom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
  $text = [IO.File]::ReadAllText($p)
  $new = & $transform $text
  if ($new -eq $text) { "  (sin cambios) $rel" } else { [IO.File]::WriteAllText($p, $new, (New-Object Text.UTF8Encoding $bom)); "  actualizado  $rel" }
}

Update-File 'QuickPanel.csproj' {
  param($t)
  $t = [regex]::Replace($t, '<Version>[^<]+</Version>', "<Version>$Version</Version>")
  $t = [regex]::Replace($t, '<FileVersion>[^<]+</FileVersion>', "<FileVersion>$v4</FileVersion>")
  [regex]::Replace($t, '<AssemblyVersion>[^<]+</AssemblyVersion>', "<AssemblyVersion>$v4</AssemblyVersion>")
}
Update-File 'installer.iss' { param($t) [regex]::Replace($t, '#define MyAppVersion "[^"]*"', "#define MyAppVersion `"$Version`"") }
Update-File 'QuickPanel.Package\Package.appxmanifest' {
  param($t) [regex]::Replace($t, '(<Identity[^>]*?\sVersion=")[^"]+(")', "`${1}$v4`${2}")
}
"Version -> $Version ($v4)"
