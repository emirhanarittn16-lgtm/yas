#!/bin/sh
# Otomatik yayin: origin/main'de yeni commit varsa cek ve uygula.
# app sunucusunda yas-deploy.timer her 5 dakikada calistirir. Elle: ./prod/deploy.sh
# Son BASARILI yayin .git/yas-deployed dosyasinda; yarida kalan yayin sonraki turda tekrar denenir.
set -eu
cd "$(dirname "$0")/.."
git fetch -q origin main
git merge -q --ff-only origin/main
NEW=$(git rev-parse HEAD)
OLD=$(cat .git/yas-deployed 2>/dev/null || echo "$NEW")
[ -f .git/yas-deployed ] || echo "$NEW" > .git/yas-deployed
[ "$OLD" = "$NEW" ] && exit 0
echo "$(date -Is) yayin: $OLD -> $NEW"
# Uygulama adimlari ayri dosyada: boylece her zaman yeni cekilen surumu calisir
exec ./prod/apply.sh "$OLD" "$NEW"
