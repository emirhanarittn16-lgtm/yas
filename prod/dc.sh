#!/bin/sh
# docker compose'u canli ortam dosyalariyla calistirir. Ornek: ./prod/dc.sh ps
cd "$(dirname "$0")/.." || exit 1
exec docker compose --env-file .env --env-file .env.prod \
  -f docker-compose.yml -f docker-compose.search.yml \
  -f docker-compose.o11y.yml -f docker-compose.prod.yml "$@"
