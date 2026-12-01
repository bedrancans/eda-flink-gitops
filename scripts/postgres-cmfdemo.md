# cmfdemo veritabanı (cp-node1'deki mevcut PostgreSQL)

Mevcut `cmf-postgres` container'ı kullanılır; lab CMF'inin `cmf` veritabanına dokunulmaz. Komutlar cp-node1'de.

**1. Kullanıcı ve veritabanı.** `\password` parolayı iki kez sorar, geçmişe yazmaz:

```bash
sudo docker exec -it -u postgres cmf-postgres psql
```

```sql
CREATE ROLE cmfdemo LOGIN;
\password cmfdemo
CREATE DATABASE cmfdemo OWNER cmfdemo;
\q
```

**2. Erişim kuralı.** OpenShift node'larından TLS ile. Dosya container'a tek dosya olarak bağlı; `tee -a` dosyanın kendisini değiştirir (inode aynı kalır). `sed -i` gibi dosyayı yeniden yazan araçlar kullanma, container eski dosyayı görmeye devam eder.

```bash
sudo tee -a /opt/postgres/pg_hba.conf > /dev/null <<'EOF'
hostssl  cmfdemo  cmfdemo  10.0.2.108/32  scram-sha-256
hostssl  cmfdemo  cmfdemo  10.0.2.46/32   scram-sha-256
hostssl  cmfdemo  cmfdemo  10.0.2.22/32   scram-sha-256
EOF
sudo docker exec -u postgres cmf-postgres psql -Atc "SELECT pg_reload_conf();"
sudo docker exec -u postgres cmf-postgres psql -Atc \
  "SELECT database, user_name, address FROM pg_hba_file_rules WHERE database::text LIKE '%cmfdemo%';"
```

Beklenen: `t` ve üç satır.

**3. OpenShift'ten test** (bastion'da; parolayı sorar). Beklenen: `t | TLSv1.3`:

```bash
oc run pgtest -n eda-dev-demo --rm -it --restart=Never --image=docker.io/library/postgres:16.15 -- \
  psql "host=10.0.0.140 port=5432 dbname=cmfdemo user=cmfdemo sslmode=require" \
  -c "SELECT ssl, version FROM pg_stat_ssl WHERE pid = pg_backend_pid();"
```

**Temizlik (demo bitince):**

```sql
DROP DATABASE cmfdemo;
DROP ROLE cmfdemo;
```

ve `pg_hba.conf`'tan üç satırı sil, `pg_reload_conf()`.
