#!/bin/sh
# deploy.sh tarafindan cagrilir: OLD..NEW arasindaki degisiklikleri uygular.
# Elle: ./prod/apply.sh <eski-commit> <yeni-commit>
set -eu
cd "$(dirname "$0")/.."
OLD=$1; NEW=$2
CHANGED=$(git diff --name-only "$OLD" "$NEW")
# Kendi derledigimiz imaj: storefront kodu degistiyse yeniden derle
if echo "$CHANGED" | grep -q '^storefront/'; then
  ./prod/dc.sh build storefront-nextjs
  docker builder prune -af >/dev/null
fi
# Kendi derledigimiz Java servisleri: kodu veya ortak kutuphane degistiyse
JAVA=""
for m in order; do
  if echo "$CHANGED" | grep -qE "^($m|common-library)/|^pom.xml"; then JAVA="$JAVA $m"; fi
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
echo "$NEW" > .git/yas-deployed
echo "$(date -Is) yayin tamam: $NEW"
