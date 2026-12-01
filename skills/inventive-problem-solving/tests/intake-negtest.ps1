# Red test: check.ps1 must go red when the intake anchors are stripped, for the RIGHT reason.
$ErrorActionPreference='Stop'
$src=Split-Path -Parent $PSScriptRoot
$dst="$env:TEMP\intake-negtest"
if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
New-Item -ItemType Directory -Force "$dst\tests" | Out-Null
foreach ($f in 'SKILL.md','principles-40.md','matrix.md','reference.md','effects.md','bridge-org.md','modern-overlay.md','intake.md','FORK.md','tests\CASES.md','tests\README.md','tests\RESULTS.md') {
  Copy-Item "$src\$f" "$dst\$f"
}
Copy-Item "$src\tests\matrix-canonical.txt" "$dst\tests\"
# defect 1: remove anchor from intake.md
$t = [System.IO.File]::ReadAllText("$dst\intake.md")
$t2 = $t.Replace('transfer gate','X-gate')
if ($t2 -eq $t) { Write-Output 'INJECTION1-FAILED'; exit 2 }
[System.IO.File]::WriteAllText("$dst\intake.md", $t2, [System.Text.Encoding]::UTF8)
$out = & "$src\check.ps1" -Dir $dst
$out | ForEach-Object { Write-Output $_ }
if (($out -join "`n") -notmatch 'intake\.md missing anchor') { Write-Output 'WRONG-REASON1'; exit 2 }
Write-Output "exit1=$LASTEXITCODE"
if ($LASTEXITCODE -ne 1) { Write-Output 'GATE-BLIND1'; exit 3 }
# defect 2: remove router mention from SKILL.md
$s = [System.IO.File]::ReadAllText("$dst\SKILL.md")
$s2 = $s -replace 'intake\.md','zzz.md'
if ($s2 -eq $s) { Write-Output 'INJECTION2-FAILED'; exit 2 }
[System.IO.File]::WriteAllText("$dst\SKILL.md", $s2, [System.Text.Encoding]::UTF8)
$out2 = & "$src\check.ps1" -Dir $dst
$out2 | ForEach-Object { Write-Output $_ }
if (($out2 -join "`n") -notmatch 'SKILL missing mechanism: intake\.md') { Write-Output 'WRONG-REASON2'; exit 2 }
Write-Output "exit2=$LASTEXITCODE"
if ($LASTEXITCODE -ne 1) { Write-Output 'GATE-BLIND2'; exit 3 }
Write-Output 'INTAKE-RED-TESTS OK'
exit 0
