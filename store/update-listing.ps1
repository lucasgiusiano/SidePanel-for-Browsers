<#
.SYNOPSIS
  Applies a version's Store listing texts (store/listing-X.Y.Z.json) to the CSV
  exported from Partner Center, producing a CSV ready for "Import listings".

.EXAMPLE
  .\store\update-listing.ps1 -ExportCsv "$env:USERPROFILE\Downloads\listingData-....csv" `
      -Data .\store\listing-1.0.18.json -OutCsv .\store\out\listing-import-1.0.18.csv

  Only Description, ReleaseNotes and the FeatureN rows named in the JSON change.
  Every other row (images, search terms, titles...) is copied as exported.
#>
param(
  [Parameter(Mandatory)] [string]$ExportCsv,
  [Parameter(Mandatory)] [string]$Data,
  [Parameter(Mandatory)] [string]$OutCsv
)
$ErrorActionPreference = 'Stop'

# Store limits (Partner Center)
$MaxDescription = 10000
$MaxReleaseNotes = 1500
$MaxFeature = 200

$rows = Import-Csv -Path $ExportCsv -Encoding UTF8
$json = [IO.File]::ReadAllText((Resolve-Path $Data)) | ConvertFrom-Json

function Get-Row([string]$field) {
  $r = $rows | Where-Object { $_.Field -eq $field }
  if (-not $r) { throw "Row '$field' not found in $ExportCsv" }
  return $r
}

$errors = @()
$descRow  = Get-Row 'Description'
$notesRow = Get-Row 'ReleaseNotes'
$langs = $json.languages.PSObject.Properties.Name

foreach ($lang in $langs) {
  $d = $json.languages.$lang
  if (-not ($descRow.PSObject.Properties.Name -contains $lang)) { throw "Language column '$lang' not in CSV" }

  $current = [string]$descRow.$lang
  $nl = if ($current.Contains("`r`n")) { "`r`n" } else { "`n" }

  if ($d.description) {
    $descRow.$lang = ($d.description -join $nl)
  }
  elseif ($d.descriptionAppend) {
    $lines = [Collections.Generic.List[string]]($current -split "`r?`n")
    $last = -1
    $bulletRx = '^\s*(-|' + [char]0x30FB + '|' + [char]0x2022 + ')'   # "-", katakana middle dot, bullet
    for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match $bulletRx) { $last = $i } }
    if ($last -lt 0) { throw "[$lang] no bullet list found in Description" }
    $new = @($d.descriptionAppend) | Where-Object { -not $lines.Contains($_) }   # idempotent
    $lines.InsertRange($last + 1, [string[]]$new)
    $descRow.$lang = ($lines -join $nl)
  }

  if ($d.releaseNotes) { $notesRow.$lang = (@($d.releaseNotes) -join $nl) }

  if ($d.features) {
    foreach ($p in $d.features.PSObject.Properties) {
      $row = Get-Row ("Feature" + $p.Name)
      $row.$lang = $p.Value
      if ($p.Value.Length -gt $MaxFeature) { $errors += "[$lang] Feature$($p.Name): $($p.Value.Length) > $MaxFeature" }
    }
  }

  if ($descRow.$lang.Length -gt $MaxDescription) { $errors += "[$lang] Description: $($descRow.$lang.Length) > $MaxDescription" }
  if ($notesRow.$lang.Length -gt $MaxReleaseNotes) { $errors += "[$lang] ReleaseNotes: $($notesRow.$lang.Length) > $MaxReleaseNotes" }
  $featCount = @(1..20 | Where-Object { (Get-Row "Feature$_").$lang }).Count
  "{0,-8} description={1,5}  releaseNotes={2,4}  features={3}" -f $lang, $descRow.$lang.Length, $notesRow.$lang.Length, $featCount
}

if ($errors) { $errors | ForEach-Object { Write-Error $_ -ErrorAction Continue }; throw "Store limits exceeded; CSV not written." }

$dir = Split-Path -Parent $OutCsv
if ($dir) { New-Item -ItemType Directory -Force $dir | Out-Null }
$rows | Export-Csv -Path $OutCsv -NoTypeInformation -Encoding UTF8
"OK -> $OutCsv"
