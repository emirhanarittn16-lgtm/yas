#!/bin/sh
# Debezium kaynak baglayicilarini kaydeder/gunceller. Sifre repodaki json'dan
# degil, sunucudaki .env.prod'daki POSTGRES_PASSWORD'dan gelir.
# Kullanim (app sunucusunda): ./prod/connectors.sh
cd "$(dirname "$0")/.." || exit 1
set -a; . ./.env.prod; set +a
for name in product order; do
  python3 - "$name" <<'PY' | curl -s -o /dev/null -w "$name-connector: %{http_code}\n" \
    -X PUT -H "Content-Type: application/json" --data-binary @- \
    "http://127.0.0.1:8083/connectors/$name-connector/config"
import json, os, sys
c = json.load(open(f"kafka/connects/debezium-{sys.argv[1]}.json"))
c["database.password"] = os.environ["POSTGRES_PASSWORD"]
print(json.dumps(c))
PY
done
