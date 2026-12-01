# Red test: check.ps1 must fail when the 'handoff' marker is removed from SKILL.md.
# Asserts BOTH that the injection landed (marker gone) and that the gate reports it.
$ErrorActionPreference='Stop'
$src=Split-Path -Parent $PSScriptRoot
$dst="$env:TEMP\handoff-t"
New-Item -ItemType Directory -Force "$dst\tests" | Out-Null
foreach ($f in 'SKILL.md','principles-40.md','matrix.md','reference.md','effects.md','bridge-org.md','modern-overlay.md','intake.md','FORK.md','tests\CASES.md','tests\README.md','tests\RESULTS.md') {
  Copy-Item "$src\$f" "$dst\$f"
}
Copy-Item "$src\tests\matrix-canonical.txt" "$dst\tests\"
$p = "$dst\SKILL.md"
$t = [System.IO.File]::ReadAllText($p)
$before = ([regex]::Matches($t, 'handoff')).Count
if ($before -lt 1) { Write-Output "PRECONDITION-FAILED before=$before"; exit 2 }
$t2 = $t.Replace('handoff', '')
if ($t2 -eq $t) { Write-Output 'INJECTION-FAILED no-change'; exit 2 }
[System.IO.File]::WriteAllText($p, $t2, [System.Text.Encoding]::UTF8)
$check = [System.IO.File]::ReadAllText($p)
if (($check.Contains('handoff'))) { Write-Output 'INJECTION-FAILED marker-still-present'; exit 2 }
Write-Output "injection-ok removed=$before"
$out = & "$src\check.ps1" -Dir $dst
$out | ForEach-Object { Write-Output $_ }
Write-Output "exitcode=$LASTEXITCODE"
if ($LASTEXITCODE -ne 1) { Write-Output 'GATE-BLIND: check.ps1 passed without the handoff marker'; exit 3 }
if (-not (($out | Out-String).Contains('SKILL missing mechanism: handoff'))) { Write-Output 'GATE-WRONG-REASON'; exit 4 }
Write-Output 'RED-TEST OK'
exit 0
