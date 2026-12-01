# Deterministic integrity gate for the inventive-problem-solving skill. No network, no model.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File check.ps1 [-Dir <path>]
# Exit code 1 when BAD > 0. Prints BAD=n.
param([string]$Dir = $PSScriptRoot)
Write-Output 'TOOLVER=1.0.0'
$ErrorActionPreference = 'Stop'
$bad = 0
$files = 'SKILL.md','principles-40.md','matrix.md','reference.md','effects.md','bridge-org.md','modern-overlay.md','intake.md','FORK.md','tests\CASES.md','tests\README.md','tests\RESULTS.md','tests\matrix-canonical.txt'
foreach ($f in $files) {
  $p = Join-Path $Dir $f
  if (-not (Test-Path $p)) { Write-Output "MISSING $f"; $bad++; continue }
  try { [System.Text.Encoding]::GetEncoding('utf-8',[System.Text.EncoderFallback]::ExceptionFallback,[System.Text.DecoderFallback]::ExceptionFallback).GetString([System.IO.File]::ReadAllBytes($p)) | Out-Null }
  catch { Write-Output "INVALID-UTF8 $f"; $bad++ }
}
# generation-artifact gate: CJK chars must not appear in RU/EN skill text
foreach ($f in $files) {
  $t = [System.IO.File]::ReadAllText((Join-Path $Dir $f))
  $cjk = [regex]::Matches($t, '[\u3000-\u9FFF\uAC00-\uD7AF\uF900-\uFAFF\uFF01-\uFFEF]')
  if ($cjk.Count -gt 0) { Write-Output "CJK-ARTIFACT $f count=$($cjk.Count)"; $bad++ }
}
$sk = [System.IO.File]::ReadAllLines((Join-Path $Dir 'SKILL.md'))
$skillTxt = [System.Text.Encoding]::UTF8.GetString([System.IO.File]::ReadAllBytes((Join-Path $Dir 'SKILL.md')))
if (-not ($sk[0] -eq '---' -and $sk[1] -like 'name: inventive-problem-solving*' -and $sk[3] -eq '---')) { Write-Output 'FRONTMATTER BAD'; $bad++ }
foreach ($n in 1..8) {
  $hit = @($sk | Where-Object { $_ -match ('^### ' + $n + '\.') })
  if ($hit.Count -ne 1) { Write-Output "STEP $n count=$($hit.Count)"; $bad++ }
}
foreach ($m in @('Function-transfer gate','mandatory in the final report','attack your own answer','sweep ALL 40','Impossibility ledger','decorative','Router','effects.md','bridge-org.md','modern-overlay.md','intake.md','FORK.md','handoff')) {
  if (-not $skillTxt.Contains($m)) { Write-Output "SKILL missing mechanism: $m"; $bad++ }
}
# boundary mechanisms proved by CASE-9b/13 (Cyrillic via escapes: PS5.1 reads BOM-less ps1 as ANSI)
$skCy = $skillTxt -replace '\s+',' '
$skMarkers = @(
  @('boundaries-section',   "\u0413\u0440\u0430\u043d\u0438\u0446\u044b \u043f\u0440\u0438\u043c\u0435\u043d\u0438\u043c\u043e\u0441\u0442\u0438"),
  @('numbers-economy',      "\u044D\u043A\u043E\u043D\u043E\u043C\u0438\u043A\u0430 \u0447\u0438\u0441\u0435\u043B"),
  @('dv-handoff-target',    'demand-validation'),
  @('antipattern-catalog',  "\u041a\u0430\u0442\u0430\u043b\u043e\u0433 \u0430\u043d\u0442\u0438\u043f\u0430\u0442\u0442\u0435\u0440\u043d\u043e\u0432"),
  @('answer-form',          "\u0424\u043e\u0440\u043c\u0430 \u0438\u0442\u043e\u0433\u043e\u0432\u043e\u0433\u043e \u043e\u0442\u0432\u0435\u0442\u0430")
)
foreach ($e in $skMarkers) {
  $pat = [regex]::Unescape($e[1])
  if (-not $skCy.Contains($pat)) { Write-Output "SKILL missing boundary mechanism: $($e[0])"; $bad++ }
}
# catalog gate: every pack on disk must be listed in the SKILL.md "## Files" catalog
$catStart = $skillTxt.IndexOf('## Files')
if ($catStart -lt 0) { Write-Output 'SKILL catalog section missing'; $bad++ }
else {
  $cat = $skillTxt.Substring($catStart)
  foreach ($f in ($files | Where-Object { $_ -notlike 'tests\*' })) {
    if (-not $cat.Contains($f)) { Write-Output "CATALOG-MISSING $f"; $bad++ }
  }
}
$intakeTxt = [System.IO.File]::ReadAllText((Join-Path $Dir 'intake.md'))
foreach ($m in @('transfer gate','CASE-4')) {
  if (-not $intakeTxt.Contains($m)) { Write-Output "intake.md missing anchor: $m"; $bad++ }
}
$forkTxt = [System.IO.File]::ReadAllText((Join-Path $Dir 'FORK.md'))
foreach ($m in @('ICG','Matrix 2010','SHA256')) {
  if (-not $forkTxt.Contains($m)) { Write-Output "FORK.md missing source record: $m"; $bad++ }
}
$pr = [System.IO.File]::ReadAllLines((Join-Path $Dir 'principles-40.md'))
$nums = @($pr | Where-Object { $_ -match '^\s*(\d+)\.\s+\*\*' } | ForEach-Object { [int]$_.Split('.')[0] })
$missing = @(1..40 | Where-Object { $nums -notcontains $_ })
if ($nums.Count -ne 40 -or $missing.Count -gt 0) { Write-Output "PRINCIPLES missing=[$($missing -join ',')]"; $bad++ }
$rows = @([System.IO.File]::ReadAllLines((Join-Path $Dir 'matrix.md')) | Where-Object { $_ -match '^\s*\d{1,2}\s{2,}' })
if ($rows.Count -ne 39) { Write-Output "MATRIX rows=$($rows.Count)"; $bad++ }
foreach ($ln in $rows) {
  $tok = ($ln.Trim() -split '\s+'); $A = [int]$tok[0]
  if ($tok.Count -ne 40) { Write-Output "MATRIX WIDTH A=$A"; $bad++; continue }
  for ($k=0; $k -lt 39; $k++) {
    $v = $tok[$k+1]
    if ($A -eq $k+1) { if ($v -ne '-') { Write-Output "MATRIX DIAG $A"; $bad++ }; continue }
    if ($v -eq '-') { continue }
    $ps = @($v -split ',' | ForEach-Object { [int]$_ })
    if (@($ps | Where-Object { $_ -lt 1 -or $_ -gt 40 }).Count -gt 0 -or $ps.Count -gt 4 -or $ps.Count -ne ($ps | Select-Object -Unique).Count) { Write-Output "MATRIX CELL $A x $($k+1) : $v"; $bad++ }
  }
}
# effects.md [Н]: every row's last cell must be U+2014 or principle numbers 1..40 (no fabricated pointers)
$emdash = [string][char]0x2014
$effLines = @([System.IO.File]::ReadAllLines((Join-Path $Dir 'effects.md')) | Where-Object { $_ -match '^\|' })
foreach ($ln in $effLines) {
  $cells = @($ln -split '\|')
  $cell = $cells[$cells.Count-2].Trim()
  if ($cell -match '^[-: ]+$' -or $cell -eq $emdash) { continue }   # separator / empty
  if ($cell -notmatch '\d') { continue }                            # header row / text cell: no pointers at all
  $ps = @($cell -split ',' | ForEach-Object { $v = 0; if (-not [int]::TryParse($_.Trim(), [ref]$v)) { $v = -1 }; $v })
  if ($ps.Count -eq 0 -or @($ps | Where-Object { $_ -lt 1 -or $_ -gt 40 }).Count -gt 0) { Write-Output "EFFECTS BAD PRINCIPLES: $cell"; $bad++ }
}
$cases = [System.IO.File]::ReadAllText((Join-Path $Dir 'tests\CASES.md'))
$caseCount = @([regex]::Matches($cases, '(?m)^## CASE-')).Count
if ($caseCount -lt 4) { Write-Output "CASES count=$caseCount"; $bad++ }
foreach ($req in @('MUST','MUST NOT')) {
  if (-not $cases.Contains($req)) { Write-Output "CASES missing rubric header: $req"; $bad++ }
}
# every rubric case must have a verdict recorded in RESULTS.md
$results = [System.IO.File]::ReadAllText((Join-Path $Dir 'tests\RESULTS.md'))
foreach ($m in [regex]::Matches($cases, '(?m)^## (CASE-\d+)')) {
  if (-not $results.Contains($m.Groups[1].Value)) { Write-Output "CASES verdict missing in RESULTS: $($m.Groups[1].Value)"; $bad++ }
}
Write-Output "BAD=$bad"
if ($bad -gt 0) { exit 1 }
exit 0
