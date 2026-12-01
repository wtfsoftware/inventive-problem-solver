# Runs every deterministic gate of the product. ASCII-only. Exit = number of failed stages.
$ErrorActionPreference = 'Continue'
$root = $PSScriptRoot
$inv = Join-Path $root 'skills\inventive-problem-solving'
$dv = Join-Path $root 'skills\demand-validation'
$pl = Join-Path $root 'plugins\inventive-trigger'
$fail = 0
function Stage($name, $mark, $kind, $script) {
  if ($kind -eq 'node') {
    Push-Location $script; $o = (node --test 2>&1 | Out-String); $c = $LASTEXITCODE; Pop-Location
  } else {
    $o = (powershell -NoProfile -ExecutionPolicy Bypass -File $script | Out-String); $c = $LASTEXITCODE
  }
  if ($c -eq 0 -and $o -match $mark) { Write-Output ("PASS " + $name) }
  else { $fail++; Write-Output ("FAIL {0} exit={1}`n{2}" -f $name, $c, $o) }
}
Stage 'check'         'BAD=0'         'ps1' (Join-Path $inv 'check.ps1')
Stage 'check-matrix'  'MATRIXDIFF=0'  'ps1' (Join-Path $inv 'check-matrix.ps1')
foreach ($t in 'boundary','catalog-effects','catalog','cjk','handoff','intake','mc','pairing') {
  Stage ('negtest-' + $t) 'OK' 'ps1' (Join-Path $inv ('tests\' + $t + '-negtest.ps1'))
}
Stage 'dv-check'      'BAD=0'         'ps1' (Join-Path $dv 'check.ps1')
Stage 'dv-negtest'    'OK-DV-NEGTEST' 'ps1' (Join-Path $dv 'tests\negtest.ps1')
Stage 'trigger-units' 'fail 0'        'node' $pl
Write-Output ('STAGES-FAILED=' + $fail)
exit $fail
