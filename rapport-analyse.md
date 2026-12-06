# Rapport d'analyse - Microservices eBPF

**Equipe:** Mohamed Ali Guerfali, Alaeddine Zaouali, Rami Gharbi, Adem Saidi

Le rapport complet et sa source LaTeX sont disponibles dans
[`rapport-latex.tex`](rapport-latex.tex).

## Architecture

La chaine testee est `k6 -> order-api -> pricing-engine`. `order-api` est une
API FastAPI et `pricing-engine` est un service Go. Beyla observe les echanges
HTTP par eBPF et expose ses metriques pour Prometheus; les applications
n'embarquent pas de SDK Prometheus/OpenTelemetry.

## Mesures k6

| Scenario | Cible | Moyenne | Mediane | p95 | Maximum | Erreurs |
|---|---:|---:|---:|---:|---:|---:|
| Nominal, 3 min | 50 req./s | 13,33 ms | 9,52 ms | 32,60 ms | 173,01 ms | 0 % |
| Erreurs injectees, 1 min | 50 req./s | 21,84 ms | 11,73 ms | 78,45 ms | 294,50 ms | 9,93 % |
| Latence de traine, 3 min | 50 req./s | 37,87 ms | 5,73 ms | 604,75 ms | 611,91 ms | 0 % |
| Rampe, 7 min | 25-150 req./s | 7,87 ms | 5,33 ms | 25,95 ms | 174,63 ms | 0,003 % |

Le debit moyen global rapporte pour la rampe est de 88,29 requetes/s. Comme
cette valeur regroupe tous les paliers, elle ne represente pas le debit du
palier final ni une capacite maximale mesuree.

## Interpretation et limites

Avec 10 % d'erreurs configurees dans `pricing-engine`, k6 rapporte 9,93 %
d'erreurs. L'implementation du service Go retourne HTTP 500 pour l'injection;
`order-api` traduit l'erreur amont en HTTP 502. Les resultats agreges sont
coherents avec cette propagation, mais les codes HTTP par service doivent
etre verifies directement dans Prometheus.

Dans le scenario de latence de traine, 5 % des appels sont retardes d'environ
600 ms. La mediane reste a 5,73 ms alors que le p95 monte a 604,75 ms : une
moyenne seule ne decrit pas cette degradation de la queue de distribution.

La rampe teste des paliers jusqu'a 150 req./s avec une limite CPU configuree
a 100m pour `pricing-engine`. Les mesures enregistrees ne prouvent pas une
saturation CPU : il manque notamment le debit par palier, l'utilisation CPU
et les compteurs de throttling. Le resultat doit etre presente comme une
rampe de charge, sans attribuer une limite au CPU.

Les valeurs conservees sont des resumes k6; les series Prometheus brutes ne
sont pas archivees dans `results/mesures-lab.json`. Les percentiles client et
serveur peuvent aider a localiser un ralentissement, mais la soustraction de
deux p95 ne fournit pas le percentile du traitement interne.
