# Red-test for demand-validation check.ps1. Contract (tests of inventive-problem-solving):
# green baseline BEFORE injection; verdict by the REQUIRED reason string, not bare exit code;
# exit codes asserted both ways. ASCII-only (PS5.1 ANSI), Cyrillic/fullwidth via Unescape/char.
$ErrorActionPreference = 'Continue'
$src = Split-Path -Parent $PSScriptRoot
$work = "$env:TEMP\dv-negtest"
function Run-Gate($dir) {
  $o = powershell -NoProfile -ExecutionPolicy Bypass -File "$dir\check.ps1" | Out-String
  return @{ code = $LASTEXITCODE; out = $o }
}
# 1. green baseline
Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path "$work\tests" -Force | Out-Null
Copy-Item "$src\check.ps1" $work
Copy-Item "$src\SKILL.md" $work
Copy-Item "$src\tests\CASES.md" "$work\tests"
Copy-Item "$src\tests\RESULTS.md" "$work\tests"
$b = Run-Gate $work
if ($b.out -notmatch 'BAD=0' -or $b.code -ne 0) { Write-Output "BASELINE-RED`n$($b.out)"; exit 2 }
Write-Output 'BASELINE-GREEN'
# 2. fullwidth CJK must be caught (regression: the pre-fix regex missed \uFF01-\uFFEF)
$t = [System.IO.File]::ReadAllText("$work\SKILL.md")
$t2 = $t.Replace([regex]::Unescape('\u0431\u0438\u043d\u0430\u0440\u043d\u044b\u0439'), ([string][char]0xFF0C) + [regex]::Unescape('\u0431\u0438\u043d\u0430\u0440\u043d\u044b\u0439'))
if ($t2 -eq $t) { Write-Output 'INJECTION-FAILED cjk'; exit 2 }
[System.IO.File]::WriteAllText("$work\SKILL.md", $t2, (New-Object System.Text.UTF8Encoding $false))
$r = Run-Gate $work
if ($r.out -notmatch 'CJK-ARTIFACT SKILL\.md' -or $r.code -ne 1) { Write-Output "CJK-CASE-WEAK code=$($r.code)`n$($r.out)"; exit 2 }
Write-Output 'OK-CJK'
# 3. marker removal must be caught by its own reason (gate not accidentally green on edits)
[System.IO.File]::Copy("$src\SKILL.md", "$work\SKILL.md", $true)
$t = [System.IO.File]::ReadAllText("$work\SKILL.md")
$t2 = $t.Replace('go / kill', 'verdict-text-mutated')
if ($t2 -eq $t) { Write-Output 'INJECTION-FAILED marker'; exit 2 }
[System.IO.File]::WriteAllText("$work\SKILL.md", $t2, (New-Object System.Text.UTF8Encoding $false))
$r = Run-Gate $work
if ($r.out -notmatch 'missing mechanism: go /' -or $r.out -match 'CJK-ARTIFACT' -or $r.code -ne 1) { Write-Output "MARKER-CASE-WEAK code=$($r.code)`n$($r.out)"; exit 2 }
Write-Output 'OK-MARKER'
Write-Output 'OK-DV-NEGTEST'
exit 0
