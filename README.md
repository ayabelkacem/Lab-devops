# TP Microservices avec eBPF

Chaine instrumentee: `k6 -> order-api -> pricing-engine`.

Aucune bibliotheque Prometheus ou OpenTelemetry n'est ajoutee aux applications.
Les metriques HTTP sont produites par Grafana Beyla/eBPF.

## Structure

- `services/order-api`: FastAPI, Python
- `services/pricing-engine`: Go, standard library
- `k8s/`: ressources Kubernetes
- `k6/`: scenarios de charge
- `grafana/`: tableau de bord Grafana
- `scripts/`: automatisation locale

## Demarrage rapide sur Windows

1. Installer Docker Desktop, Kubernetes/kind, Helm et k6.
2. Activer WSL2 et verifier le noyau Linux: `uname -r`.
3. Lancer le cluster et toute la stack:

```powershell
.\scripts\setup.ps1
```

4. Ouvrir Grafana:

```powershell
kubectl -n monitoring port-forward svc/kube-prometheus-stack-grafana 3000:80
```

Identifiants par defaut: `admin` / `admin`.

5. Porter la charge:

```powershell
k6 run k6/order.js
```

Ou lancer k6 directement dans Kubernetes:

```powershell
kubectl apply -f k8s/k6-configmap.yaml
kubectl apply -f k8s/k6-job.yaml
kubectl -n perf-lab wait --for=condition=complete job/k6-order-load --timeout=4m
kubectl -n perf-lab logs job/k6-order-load
```

Pour les tests Windows sans k6 en cluster, utiliser la commande ci-dessus apres avoir place `order-api` en port-forward.
