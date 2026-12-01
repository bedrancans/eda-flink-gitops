#!/usr/bin/env bash
# eda-dev-demo için CMF Secret'larını oluşturur (bastion'da, oc login'li).
#
# - Truststore, MDS public.pem ve cp-flink parolası mevcut lab CMF'inden (namespace: cmf) kopyalanır.
# - Encryption key demo için YENİ üretilir ve ~/flink/cmfdemo.key olarak saklanır (kaybolursa CMF'teki şifreli veri okunamaz).
# - cmfdemo veritabanı parolası sorulur (ekrana yazılmaz).
#
# Hiçbir parola ekrana basılmaz; geçici dosyalar çıkışta silinir.
set -euo pipefail

SRC_NS=${SRC_NS:-cmf}
DST_NS=${DST_NS:-eda-dev-demo}
KEY_FILE=${KEY_FILE:-$HOME/flink/cmfdemo.key}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
chmod 700 "$tmp"

echo "== Kaynak Secret'lar okunuyor ($SRC_NS)"
oc extract secret/cmf-mds-truststore -n "$SRC_NS" --to="$tmp" --confirm >/dev/null
oc extract secret/cmf-mds-public-key -n "$SRC_NS" --to="$tmp" --confirm >/dev/null
oc extract secret/cmf-secrets        -n "$SRC_NS" --to="$tmp" --confirm >/dev/null
ls "$tmp"   # beklenen: cp-flink-password public.pem truststore-password truststore.p12

echo "== Encryption key"
if [[ -f "$KEY_FILE" ]]; then
  echo "Mevcut anahtar kullanılıyor: $KEY_FILE"
else
  mkdir -p "$(dirname "$KEY_FILE")"
  ( umask 077; openssl rand -out "$KEY_FILE" 32 )
  echo "Yeni anahtar üretildi: $KEY_FILE"
fi

read -rsp "cmfdemo veritabanı parolası: " DB_PW; echo
[[ -n "$DB_PW" ]] || { echo "Parola boş olamaz"; exit 1; }
( umask 077; printf %s "$DB_PW" > "$tmp/db-password" )
unset DB_PW

echo "== Secret'lar oluşturuluyor ($DST_NS)"
oc create secret generic cmf-mds-truststore -n "$DST_NS" \
  --from-file=truststore.p12="$tmp/truststore.p12"
oc create secret generic cmf-mds-public-key -n "$DST_NS" \
  --from-file=public.pem="$tmp/public.pem"
oc create secret generic cmf-secrets -n "$DST_NS" \
  --from-file=cp-flink-password="$tmp/cp-flink-password" \
  --from-file=truststore-password="$tmp/truststore-password"
oc create secret generic cmf-encryption-key -n "$DST_NS" \
  --from-file=encryption-key="$KEY_FILE"
oc create secret generic cmf-postgresql-password -n "$DST_NS" \
  --from-file=password="$tmp/db-password"

echo "== Kontrol (yalnızca anahtar adları)"
oc get secret -n "$DST_NS" cmf-postgresql-password cmf-encryption-key cmf-mds-truststore cmf-mds-public-key cmf-secrets \
  -o go-template='{{range .items}}{{.metadata.name}}: {{range $k,$v := .data}}{{$k}} {{end}}{{"\n"}}{{end}}'
