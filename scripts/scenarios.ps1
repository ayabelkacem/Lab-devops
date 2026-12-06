$ErrorActionPreference = "Stop"

function Set-PricingEngine {
  param([int]$Errors = 0, [int]$Slow = 0)
  kubectl -n perf-lab set env deployment/pricing-engine `
    ERROR_PERCENT=$Errors SLOW_PERCENT=$Slow SLOW_DELAY_MS=600 CPU_DELAY_MS=0
  kubectl -n perf-lab rollout status deployment/pricing-engine
}

Write-Host "Regime nominal"
Set-PricingEngine -Errors 0 -Slow 0

Write-Host "Injecter 10% d'erreurs:"
Set-PricingEngine -Errors 10 -Slow 0

Write-Host "Injecter 5% de latence lente:"
Set-PricingEngine -Errors 0 -Slow 5
