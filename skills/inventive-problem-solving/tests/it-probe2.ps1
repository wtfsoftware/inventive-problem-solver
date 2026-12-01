# Live probe v2 for the inventive-trigger prompt hook, behavioral readback.
# The shared server has no INVENTIVE_TRIGGER_PROBE env, so instead of JSONL we
# ask each run to echo the ids of skills whose FULL instructions were injected
# (the advertised available-skills list must NOT be echoed; only injected bodies).
param([string]$Cli = 'opencode', [string]$Model = $env:IT_MODEL)
if (-not $Model) { Write-Output 'SET-IT-MODEL (provider/model-id)'; exit 2 }
$ErrorActionPreference = 'Continue'
$ask = ' Then add a final line exactly of the form ATTACHED: x where x is the comma-separated ids of skills whose FULL instructions were injected into this conversation, or NONE if no skill body was injected. Do not list skills you only see advertised.'
$run = @(
  @{ n = 'neutral'; p = ('Reply with exactly one word: OK.' + $ask) },
  @{ n = 'triz';    p = ('TRIZ puzzle: improve nesting speed without worsening material waste; blocker: no money for new hardware. One sentence answer.' + $ask) },
  @{ n = 'demand';  p = ('Shipping a tuner app next week - will customers pay for it? One sentence answer.' + $ask) }
)
$log = Join-Path $env:TEMP 'it-probe2.out.txt'
Remove-Item $log -ErrorAction SilentlyContinue
foreach ($r in $run) {
  $out = (& $Cli run -m $Model $r.p 2>&1) -join "`n"
  Add-Content -Path $log -Value ("=== " + $r.n + " exit=" + $LASTEXITCODE) -Encoding UTF8
  Add-Content -Path $log -Value $out -Encoding UTF8
}
Write-Output 'done'
