# CMF'in ArgoCD ile kurulumu (operator PaaS'ta)

Bu klasör, THY'de Bitbucket'ta duracak dosyaların lab karşılığı. Repodaki diğer klasörlerden bağımsız.

| Kim | Ne | Nerede |
|---|---|---|
| PaaS (elle, Git dışı) | cert-manager, Flink operator (webhook açık), namespace'ler, ArgoCD'nin ek Role'ü | — |
| Biz (elle, Git dışı) | CMF Secret'ları | — |
| ArgoCD | CMF | bu klasör |

```
argocd/appproject-eda-dev-cmf.yaml   ArgoCD sınırları (bir kez uygulanır)
argocd/app-eda-dev-cmf.yaml          CMF Application (bir kez uygulanır)
cmf/values-common.yaml               CMF ortak ayarları (ArgoCD okur)
cmf/values-eda-dev-cmf.yaml          Ortama özel ayarlar (ArgoCD okur)
```
