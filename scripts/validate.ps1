$ErrorActionPreference = "Stop"

$required = @(
  "k8s/namespace.yaml",
  "k8s/order-api.yaml",
  "k8s/pricing-engine.yaml",
  "k8s/beyla.yaml",
  "k6/order.js",
  "k6/ramp.js",
  "grafana/dashboard-red.json"
)

foreach ($file in $required) {
  if (-not (Test-Path $file)) { throw "Missing $file" }
}

kubectl apply --dry-run=client --validate=false -f k8s

docker build -q services/order-api
docker build -q services/pricing-engine

Write-Host "Validation OK"
