# Offline reconciliation of matrix.md against the canonical transcription.
# Source of truth: tests/matrix-canonical.txt (our own format, facts only; values reconciled
#   with www.altshuller.ru/triz/technique2.asp on 2026-11-25; the page snapshot SHA256
#   84FF4E1439EE9F291791C2974C4E80A77E9E4C5077DEFF9907044B123D915962 is a provenance pointer
#   and is NOT redistributed: the Foundation allows citation with a link, full republication
#   requires a written contract - see tests/README.md).
# Re-reconcile deliberately: fetch the page, extract cells, full diff, update the hash below.
# Run after ANY edit of matrix.md. No network. Exit 1 on any diff.
param([string]$Dir = $PSScriptRoot)
Write-Output 'TOOLVER=1.0.0'
$ErrorActionPreference = 'Stop'
$canonPath = Join-Path $Dir 'tests\matrix-canonical.txt'
if ((Get-FileHash $canonPath -Algorithm SHA256).Hash -ne '95BAD5FA9C43B5C1C3C9AD02A37F39AC7BE4A772BB0AA01A74BFC6C756989D4E') {
  Write-Output 'CANONICAL HASH MISMATCH - the source of truth changed; re-reconcile deliberately'
  exit 1
}
$grid = @{}
foreach ($ln in [System.IO.File]::ReadAllLines($canonPath)) {
  if ($ln -notmatch '^(\d{1,2}),(\d{1,2})\s*:\s*(.+)$') { continue }
  $A = [int]$Matches[1]; $B = [int]$Matches[2]
  $v = $Matches[3].Trim()
  $grid["$A,$B"] = if ($v -eq '-') { $null } else { $v }
}
if ($grid.Count -ne 1521) { Write-Output "GRID keys=$($grid.Count) expected 1521"; exit 1 }
$mdRows = @( [System.IO.File]::ReadAllLines((Join-Path $Dir 'matrix.md')) | Where-Object { $_ -match '^\s*\d{1,2}\s{2,}' } )
if ($mdRows.Count -ne 39) { Write-Output "MD rows=$($mdRows.Count)"; exit 1 }
$diff = 0
foreach ($ln in $mdRows) {
  $tok = ($ln.Trim() -split '\s+'); $A = [int]$tok[0]
  for ($k=0; $k -lt 39; $k++) {
    $gU = $grid["$A,$($k+1)"]
    if ($null -eq $gU) { $gU = '-' }
    if ($gU -ne $tok[$k+1]) { $diff++; Write-Output "DIFF $A x $($k+1): canonical='$gU' matrix.md='$($tok[$k+1])'" }
  }
}
Write-Output "MATRIXDIFF=$diff / 1521"
if ($diff -gt 0) { exit 1 }
exit 0
