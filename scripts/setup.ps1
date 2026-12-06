$ErrorActionPreference = "Stop"

$clusters = kind get clusters
if ($clusters -notcontains "perf-lab") {
  kind create cluster --name perf-lab
} else {
  kubectl config use-context kind-perf-lab
}
kubectl apply -f k8s/namespace.yaml

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm upgrade --install kube-prometheus-stack prometheus-community/kube-prometheus-stack `
  --namespace monitoring --create-namespace `
  --set prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues=false `
  --set prometheus.prometheusSpec.podMonitorSelectorNilUsesHelmValues=false

docker build -t perf-lab/order-api:latest services/order-api
docker build -t perf-lab/pricing-engine:latest services/pricing-engine
kind load docker-image perf-lab/order-api:latest --name perf-lab
kind load docker-image perf-lab/pricing-engine:latest --name perf-lab

kubectl apply -f k8s/order-api.yaml
kubectl apply -f k8s/pricing-engine.yaml
kubectl apply -f k8s/beyla.yaml
kubectl apply -f k8s/servicemonitor.yaml
kubectl apply -f k8s/k6-configmap.yaml

kubectl -n perf-lab rollout status deployment/order-api
kubectl -n perf-lab rollout status deployment/pricing-engine
