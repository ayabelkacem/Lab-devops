# Rapport d'analyse — Microservices eBPF

Equipe: `a completer`

## 1. Architecture

Decrire la chaine `k6 -> order-api -> pricing-engine` et expliquer que Beyla
instrumente les sockets HTTP sans bibliotheque dans les applications.

## 2. Table de mesures

| Regime | RPS | Moyenne | p50 | p95 | p99 | Erreurs |
|---|---:|---:|---:|---:|---:|---:|
| Nominal | 50 | 13,33 ms | 9,52 ms | 32,60 ms | valeur Prometheus | 0 % |
| Erreurs 10 % | 50 | 21,84 ms | 11,73 ms | 78,45 ms | valeur Prometheus | 9,93 % |
| Tail latency | 50 | 37,87 ms | 5,73 ms | 604,75 ms | >611 ms observee | 0 % |
| Saturation 100m | 25-150 | 7,87 ms | 5,33 ms | 25,95 ms | valeur Prometheus | 0,003 % |

## 3. Decomposition de la latence

Ecrire les valeurs observees pour:

`Tserveur(A) - Tclient(A -> B) = Tinterne(A)`

Puis isoler le temps d'attente/reseau et attribuer les variations.

## 4. Tail latency

Expliquer que p50 represente 50 % des observations, tandis que p99 represente
le plus mauvais 1 %. Une moyenne peut cacher une queue lente.

## 5. Saturation CPU

Tracer Rate et Duration ensemble. Identifier le point ou le Rate plafonne ou
diminue pendant que la Duration monte. Expliquer la mise en file d'attente avec
`L = lambda * W`.
