# Red test: pairing gate must fail when a case verdict is removed from RESULTS.md.
$ErrorActionPreference='Stop'
$src=Split-Path -Parent $PSScriptRoot
$dst="$env:TEMP\pairing-t"
if (Test-Path $dst) { Remove-Item -Recurse -Force $dst }
New-Item -ItemType Directory -Force "$dst\tests" | Out-Null
foreach ($f in 'SKILL.md','principles-40.md','matrix.md','reference.md','effects.md','bridge-org.md','modern-overlay.md','intake.md','FORK.md','tests\CASES.md','tests\README.md','tests\RESULTS.md') {
  Copy-Item "$src\$f" "$dst\$f"
}
Copy-Item "$src\tests\matrix-canonical.txt" "$dst\tests\"
$p = "$dst\tests\RESULTS.md"
$t = [System.IO.File]::ReadAllText($p)
if (-not $t.Contains('CASE-11')) { Write-Output 'PRECONDITION-FAILED'; exit 2 }
$t2 = $t.Replace('CASE-11', 'CASE-X')
[System.IO.File]::WriteAllText($p, $t2, [System.Text.Encoding]::UTF8)
if (([System.IO.File]::ReadAllText($p)).Contains('CASE-11')) { Write-Output 'INJECTION-FAILED'; exit 2 }
Write-Output 'injection-ok CASE-11 verdict erased'
$out = & "$src\check.ps1" -Dir $dst
$out | ForEach-Object { Write-Output $_ }
Write-Output "exitcode=$LASTEXITCODE"
if ($LASTEXITCODE -ne 1) { Write-Output 'GATE-BLIND'; exit 3 }
if (-not (($out | Out-String).Contains('CASES verdict missing in RESULTS: CASE-11'))) { Write-Output 'GATE-WRONG-REASON'; exit 4 }
Write-Output 'RED-TEST OK'
exit 0
