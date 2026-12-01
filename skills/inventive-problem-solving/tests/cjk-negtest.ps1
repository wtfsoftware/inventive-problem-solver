# Red test: the CJK gate must go red for the CJK-ARTIFACT reason (not MISSING side effects).
$ErrorActionPreference='Stop'
$src=Split-Path -Parent $PSScriptRoot
$work="$env:TEMP\cjk-t"
if (Test-Path $work) { Remove-Item $work -Recurse -Force }
New-Item -ItemType Directory -Force "$work\tests" | Out-Null
foreach ($f in 'SKILL.md','principles-40.md','matrix.md','reference.md','effects.md','bridge-org.md','modern-overlay.md','intake.md','FORK.md','tests\CASES.md','tests\README.md','tests\RESULTS.md') {
  Copy-Item "$src\$f" "$work\$f"
}
Copy-Item "$src\tests\matrix-canonical.txt" "$work\tests\"
$t = [System.IO.File]::ReadAllText("$work\effects.md")
$t = $t + (" injected{0}" -f [string][char]0x6587)
[System.IO.File]::WriteAllText("$work\effects.md", $t, [System.Text.Encoding]::UTF8)
$tCheck = [System.IO.File]::ReadAllText("$work\effects.md")
if (-not $tCheck.Contains([string][char]0x6587)) { Write-Output 'INJECTION-FAILED'; exit 2 }
$out = & "$src\check.ps1" -Dir $work
$out | ForEach-Object { Write-Output $_ }
if (($out -join "`n") -notmatch 'CJK-ARTIFACT effects\.md') { Write-Output 'WRONG-REASON'; exit 2 }
Write-Output "exitcode=$LASTEXITCODE"
Write-Output 'CJK-RED-TEST OK'
exit 0
