# Red test: check.ps1 must go red with CATALOG-MISSING when a pack's line is removed from
# the SKILL.md "## Files" catalog while the pack is still named by the router (so the only
# possible reason is the catalog). Green baseline asserted before injection.
$ErrorActionPreference='Stop'
$src=Split-Path -Parent $PSScriptRoot
$dst="$env:TEMP\catalog-t"
if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
New-Item -ItemType Directory -Force "$dst\tests" | Out-Null
foreach ($f in 'SKILL.md','principles-40.md','matrix.md','reference.md','effects.md','bridge-org.md','modern-overlay.md','intake.md','FORK.md','tests\CASES.md','tests\README.md','tests\RESULTS.md') {
  Copy-Item "$src\$f" "$dst\$f"
}
Copy-Item "$src\tests\matrix-canonical.txt" "$dst\tests\"
$base = & "$src\check.ps1" -Dir $dst
if ($LASTEXITCODE -ne 0) { Write-Output 'BASELINE-RED'; $base | ForEach-Object { Write-Output $_ }; exit 2 }
Write-Output 'baseline-green'
$p = "$dst\SKILL.md"
$t = [System.IO.File]::ReadAllText($p)
# cut only the catalog line (backticked name right after "- " at line start); router mention must survive
$t2 = [regex]::Replace($t, '(?m)^-\s*`intake\.md`[^\r\n]*\r?\n', '')
if ($t2 -eq $t) { Write-Output 'INJECTION-FAILED catalog-line-not-found'; exit 2 }
[System.IO.File]::WriteAllText($p, $t2, (New-Object System.Text.UTF8Encoding $false))
$check = [System.IO.File]::ReadAllText($p)
if ($check.Substring($check.IndexOf('## Files')).Contains('intake.md')) { Write-Output 'INJECTION-FAILED still-in-catalog'; exit 2 }
if (-not $check.Contains('intake.md')) { Write-Output 'INJECTION-TOO-WIDE router-mention-erased'; exit 2 }
Write-Output 'injection-ok catalog-line-removed router-mention-alive'
$out = & "$src\check.ps1" -Dir $dst
$s = ($out | Out-String)
Write-Output "exitcode=$LASTEXITCODE"
if ($LASTEXITCODE -ne 1 -or -not $s.Contains('CATALOG-MISSING intake.md')) {
  Write-Output 'GATE-BLIND'; $s -split "`n" | ForEach-Object { Write-Output "  $_" }; exit 3
}
if ($s.Contains('SKILL missing mechanism: intake.md')) { Write-Output 'CONTAMINATED-REASON router-anchor-hit'; exit 4 }
Write-Output 'CATALOG-RED-TEST OK'
exit 0
