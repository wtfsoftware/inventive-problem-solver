# Integrity gate for demand-validation skill. Usage: -File check.ps1 [-Dir <path>]
# ASCII-only file: PS5.1 reads BOM-less ps1 as ANSI. Explicit exit 0 on green: a green run
# without it leaves the caller's $LASTEXITCODE unset (false-red baselines).
param([string]$Dir = $PSScriptRoot)
Write-Output 'TOOLVER=1.0.0'
$ErrorActionPreference = 'Stop'
$bad = 0
$files = 'SKILL.md','tests\CASES.md','tests\RESULTS.md'
foreach ($f in $files) {
  $p = Join-Path $Dir $f
  if (-not (Test-Path $p)) { Write-Output "MISSING $f"; $bad++; continue }
  try { [System.Text.Encoding]::GetEncoding('utf-8',[System.Text.EncoderFallback]::ExceptionFallback,[System.Text.DecoderFallback]::ExceptionFallback).GetString([System.IO.File]::ReadAllBytes($p)) | Out-Null }
  catch { Write-Output "INVALID-UTF8 $f"; $bad++ }
}
# generation-artifact gate: CJK must not appear in RU/EN skill text; fullwidth forms
# \uFF01-\uFFEF included (same range as the inventive-problem-solving gate, fixed 2026-11-25 there)
foreach ($f in $files) {
  $p = Join-Path $Dir $f
  if (-not (Test-Path $p)) { continue }
  $t = [System.IO.File]::ReadAllText($p)
  $cjk = [regex]::Matches($t, '[\u3000-\u9FFF\uAC00-\uD7AF\uF900-\uFAFF\uFF01-\uFFEF]')
  if ($cjk.Count -gt 0) { Write-Output "CJK-ARTIFACT $f count=$($cjk.Count)"; $bad++ }
}
$p = Join-Path $Dir 'SKILL.md'
if (-not (Test-Path $p)) { Write-Output 'BAD=1'; exit 1 }
$txt = [System.IO.File]::ReadAllText($p)
$lines = [System.IO.File]::ReadAllLines($p)
if (-not ($lines[0] -eq '---' -and $lines[1] -like 'name: demand-validation*' -and $lines[3] -eq '---')) { Write-Output 'FRONTMATTER BAD'; $bad++ }
foreach ($m in @('baseline','kill','Anti-patterns','Fitzpatrick','go /')) {
  if (-not $txt.Contains($m)) { Write-Output "missing mechanism: $m"; $bad++ }
}
Write-Output "BAD=$bad"
if ($bad -gt 0) { exit 1 }
exit 0
