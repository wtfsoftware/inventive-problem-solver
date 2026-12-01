# Red test: check.ps1 must fail when boundary markers are stripped from SKILL.md.
# Three injections in separate copies; each asserts the defect landed AND the gate
# reports the matching reason with exit 1.
$ErrorActionPreference='Stop'
$src=Split-Path -Parent $PSScriptRoot
$base="$env:TEMP\bound-t"

function New-Copy([string]$d) {
  if (Test-Path $d) { Remove-Item -Recurse -Force $d }
  New-Item -ItemType Directory -Force "$d\tests" | Out-Null
  foreach ($f in 'SKILL.md','principles-40.md','matrix.md','reference.md','effects.md','bridge-org.md','modern-overlay.md','intake.md','FORK.md','tests\CASES.md','tests\README.md','tests\RESULTS.md') {
    Copy-Item "$src\$f" "$d\$f"
  }
  Copy-Item "$src\tests\matrix-canonical.txt" "$d\tests\"
}

$cases = @(
  @('boundaries-section', [regex]::Unescape("\u0413\u0440\u0430\u043d\u0438\u0446\u044b \u043f\u0440\u0438\u043c\u0435\u043d\u0438\u043c\u043e\u0441\u0442\u0438"), 'X'),
  @('numbers-economy',    [regex]::Unescape("\u044D\u043A\u043E\u043D\u043E\u043C\u0438\u043A\u0430 \u0447\u0438\u0441\u0435\u043B"), 'X'),
  @('dv-handoff-target',  'demand-validation', 'X'),
  @('answer-form',        [regex]::Unescape("\u0424\u043e\u0440\u043c\u0430 \u0438\u0442\u043e\u0433\u043e\u0432\u043e\u0433\u043e \u043e\u0442\u0432\u0435\u0442\u0430"), 'X')
)
$fail = 0
foreach ($c in $cases) {
  $d = "$base-" + $c[0]
  New-Copy $d
  $p = "$d\SKILL.md"
  $t = [System.IO.File]::ReadAllText($p)
  if (-not $t.Contains($c[1])) { Write-Output "PRECONDITION-FAILED $($c[0])"; $fail = 1; continue }
  $t2 = $t.Replace($c[1], $c[2])
  [System.IO.File]::WriteAllText($p, $t2, [System.Text.Encoding]::UTF8)
  if (([System.IO.File]::ReadAllText($p)).Contains($c[1])) { Write-Output "INJECTION-FAILED $($c[0])"; $fail = 1; continue }
  $out = & "$src\check.ps1" -Dir $d
  $s = ($out | Out-String)
  if ($LASTEXITCODE -ne 1 -or -not $s.Contains("SKILL missing boundary mechanism: $($c[0])")) {
    Write-Output "GATE-BLIND $($c[0]) exit=$LASTEXITCODE"; $s -split "`n" | ForEach-Object { Write-Output "  $_" }; $fail = 1
  } else {
    Write-Output "RED-OK $($c[0])"
  }
}
if ($fail -eq 0) { Write-Output 'ALL RED-TESTS OK' } else { exit 3 }
exit 0
