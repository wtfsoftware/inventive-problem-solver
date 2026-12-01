# Red test: (1) gate fails when antipattern catalog is stripped from SKILL.md;
# (2) gate fails when an effects row points to a fabricated principle number.
$ErrorActionPreference='Stop'
$src=Split-Path -Parent $PSScriptRoot
$base="$env:TEMP\cat-t"

function New-Copy([string]$d) {
  if (Test-Path $d) { Remove-Item -Recurse -Force $d }
  New-Item -ItemType Directory -Force "$d\tests" | Out-Null
  foreach ($f in 'SKILL.md','principles-40.md','matrix.md','reference.md','effects.md','bridge-org.md','modern-overlay.md','intake.md','FORK.md','tests\CASES.md','tests\README.md','tests\RESULTS.md') {
    Copy-Item "$src\$f" "$d\$f"
  }
  Copy-Item "$src\tests\matrix-canonical.txt" "$d\tests\"
}

$fail = 0

# 1) strip catalog heading
$d = "$base-anti"
New-Copy $d
$p = "$d\SKILL.md"
$t = [System.IO.File]::ReadAllText($p)
$needle = [regex]::Unescape("\u041a\u0430\u0442\u0430\u043b\u043e\u0433 \u0430\u043d\u0442\u0438\u043f\u0430\u0442\u0442\u0435\u0440\u043d\u043e\u0432")
if (-not $t.Contains($needle)) { Write-Output 'PRECONDITION-FAILED anti'; $fail=1 }
else {
  [System.IO.File]::WriteAllText($p, $t.Replace($needle,'X'), [System.Text.Encoding]::UTF8)
  if (([System.IO.File]::ReadAllText($p)).Contains($needle)) { Write-Output 'INJECTION-FAILED anti'; $fail=1 }
  $out = & "$src\check.ps1" -Dir $d
  $s = ($out | Out-String)
  if ($LASTEXITCODE -ne 1 -or -not $s.Contains('SKILL missing boundary mechanism: antipattern-catalog')) {
    Write-Output "GATE-BLIND anti exit=$LASTEXITCODE"; $fail=1
  } else { Write-Output 'RED-OK antipattern-catalog' }
}

# 2) fabricated principle 99 in effects.md
$d = "$base-eff"
New-Copy $d
$p = "$d\effects.md"
$t = [System.IO.File]::ReadAllText($p)
$row = '| 23 |'
$rowNew = '| 23, 99 |'
if (-not $t.Contains($row)) { Write-Output 'PRECONDITION-FAILED eff'; $fail=1 }
else {
  [System.IO.File]::WriteAllText($p, $t.Replace($row, $rowNew), [System.Text.Encoding]::UTF8)
  if (-not ([System.IO.File]::ReadAllText($p)).Contains($rowNew)) { Write-Output 'INJECTION-FAILED eff'; $fail=1 }
  $out = & "$src\check.ps1" -Dir $d
  $s = ($out | Out-String)
  if ($LASTEXITCODE -ne 1 -or -not $s.Contains('EFFECTS BAD PRINCIPLES')) {
    Write-Output "GATE-BLIND eff exit=$LASTEXITCODE"; $s -split "`n" | ForEach-Object { Write-Output "  $_" }; $fail=1
  } else { Write-Output 'RED-OK effects-principles' }
}

if ($fail -eq 0) { Write-Output 'ALL RED-TESTS OK' } else { exit 3 }
exit 0
