#!/bin/sh
# Otomatik yayin: origin/main'de yeni commit varsa cek ve uygula.
# app sunucusunda yas-deploy.timer her 5 dakikada calistirir. Elle: ./prod/deploy.sh
set -eu
cd "$(dirname "$0")/.."
git fetch -q origin main
OLD=$(git rev-parse HEAD); NEW=$(git rev-parse origin/main)
[ "$OLD" = "$NEW" ] && exit 0
echo "$(date -Is) yayin: $OLD -> $NEW"
git merge -q --ff-only origin/main
CHANGED=$(git diff --name-only "$OLD" "$NEW")
# Kendi derledigimiz imaj: storefront kodu degistiyse yeniden derle
if echo "$CHANGED" | grep -q '^storefront/'; then
  ./prod/dc.sh build storefront-nextjs
  docker builder prune -af >/dev/null
fi
# Kendi derledigimiz Java servisleri: kodu veya ortak kutuphane degistiyse
JAVA=""
for m in order; do
  echo "$CHANGED" | grep -qE "^($m|common-library)/|^pom.xml" && JAVA="$JAVA $m"
done
if [ -n "$JAVA" ]; then
  ./prod/build-java.sh $JAVA
  docker builder prune -af >/dev/null
fi
# Compose/ortam degisikliklerini uygula (degisen konteynerler yeniden olusur)
./prod/dc.sh up -d --remove-orphans
# nginx sablonu baglanmis dosya; degisirse nginx'i yeniden baslat
if echo "$CHANGED" | grep -q '^prod/nginx/'; then
  ./prod/dc.sh up -d --force-recreate nginx
fi
# Debezium baglayici ayarlari degistiyse yeniden kaydet
if echo "$CHANGED" | grep -q '^kafka/connects/'; then
  ./prod/connectors.sh
fi
docker image prune -f >/dev/null
echo "$(date -Is) yayin tamam: $NEW"
