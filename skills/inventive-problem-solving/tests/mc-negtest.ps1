# Red test: check-matrix.ps1 must go red on a mutated matrix cell (was pointing at the
# retired skills\triz path since the rename - dead until this move).
$ErrorActionPreference='Stop'
$src=Split-Path -Parent $PSScriptRoot
# green baseline first: a broken harness would "kill" any injected mutation
$null = & "$src\check-matrix.ps1"
if ($LASTEXITCODE -ne 0) { Write-Output 'BASELINE-RED'; exit 2 }
Write-Output 'baseline-green'
$work="$env:TEMP\mc"
if (Test-Path $work) { Remove-Item $work -Recurse -Force }
New-Item -ItemType Directory -Force "$work\tests" | Out-Null
Copy-Item "$src\tests\matrix-canonical.txt" "$work\tests\"
$t = [System.IO.File]::ReadAllText("$src\matrix.md")
$t2 = $t.Replace('15,8,29,34','15,8,29,33')
if ($t2 -eq $t) { Write-Output 'INJECTION-FAILED'; exit 2 }
[System.IO.File]::WriteAllText("$work\matrix.md", $t2, [System.Text.Encoding]::UTF8)
$out = & "$src\check-matrix.ps1" -Dir $work
$s = ($out | Out-String)
$s -split "`r?`n" | ForEach-Object { Write-Output $_ }
Write-Output "exitcode=$LASTEXITCODE"
if ($LASTEXITCODE -ne 1) { Write-Output 'GATE-BLIND: check-matrix passed on a mutated cell'; exit 3 }
if ($s -notmatch 'DIFF \d+ x \d+' -or $s -notmatch 'MATRIXDIFF=[1-9]\d* / 1521') { Write-Output 'GATE-WRONG-REASON'; exit 4 }
Write-Output 'MC-RED-TEST OK'
exit 0
