#!/bin/sh
# Upstream imaji yerine kendi derledigimiz Java servisleri (or. ./prod/build-java.sh order).
# Maven sunucuya kurulmaz: gecici maven konteynerinde jar uretilir, sonra imaj derlenir.
set -eu
cd "$(dirname "$0")/.."
[ $# -gt 0 ] || { echo "kullanim: $0 servis..."; exit 1; }
MODS=$(echo "$@" | tr ' ' ',')
docker run --rm -v "$PWD":/src -v yas-m2:/root/.m2 -w /src \
  maven:3.9-eclipse-temurin-25 mvn -q -B -pl "$MODS" -am -DskipTests package
./prod/dc.sh build "$@"
