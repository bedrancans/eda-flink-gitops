# eda-flink-gitops

Confluent Platform for Apache Flink (Flink Kubernetes Operator + CMF) için GitOps örneği: OpenShift + Argo CD.

Model:

- Flink CRD'leri cluster yöneticisi tarafından ayrı kurulur; Argo CD'de `skipCrds: true`.
- Operator webhook'u kapalı (`webhook.create: false`); cert-manager gerekmez.
- Operator ve CMF yalnızca belirli namespace'leri izler (`watchNamespaces`); ClusterRole yok.
- Pod'lar OpenShift `restricted-v2` SCC ile çalışır (UID'leri OpenShift atar).
- Parolalar ve anahtarlar bu repoda yok; Kubernetes Secret olarak ayrıca oluşturulur.

```
operator/   values-common.yaml + values-<ortam>.yaml      (Argo CD okur)
cmf/        values-common.yaml + values-<ortam>.yaml      (Argo CD okur)
argocd/     AppProject ve Application tanımları
apps/       FlinkApplication örnekleri (CMF'e CLI ile gönderilir)
platform/   cluster yöneticisinin uyguladığı YAML'lar (GitOps operator, namespace, ArgoCD instance, RBAC)
scripts/    Secret oluşturma, veritabanı hazırlığı
```

Uygulamalar (FlinkApplication) Argo CD ile değil, CMF üzerinden gönderilir.
