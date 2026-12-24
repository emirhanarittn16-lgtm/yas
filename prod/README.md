# YAS canlı ortam (emirhanari.com)

- **lb** (31.186.24.237, wg 10.10.0.1): HAProxy + Let's Encrypt → app'e WireGuard üzerinden.
- **app** (31.186.13.249, wg 10.10.0.2): tüm konteynerler, `/opt/yas`.
- Adresler: shop / admin / api / auth `.emirhanari.com`.

## Günlük işler (app'te, /opt/yas)
- Compose kısaltması: `./prod/dc.sh ps`, `./prod/dc.sh logs -f product`
- Otomatik yayın: `main`'e push → 5 dk içinde `yas-deploy.timer` çeker ve uygular.
  Kayıt: `journalctl -u yas-deploy -n 50`. Elle: `./prod/deploy.sh`.
  Yarıda kalan yayın 5 dk sonra kendiliğinden tekrar denenir (son başarılı: `.git/yas-deployed`).
- Kendi derlediğimiz Java servisi: `order` → `./prod/build-java.sh order`
- Storefront kendi imajımız (`yas-storefront:prod`); diğerleri upstream GHCR imajları.
- Debezium bağlayıcıları: `./prod/connectors.sh`
- Sırlar yalnız sunucuda: `/opt/yas/.env.prod` (repoda yok).

## Yedek
- Her gece 03:30 `/usr/local/sbin/yas-db-backup`: pg_dumpall → `/var/backups/yas` (7 gün)
  ve lb'ye kopya `/var/backups/yas-app`.
- Geri yükleme: `zcat yedek.sql.gz | docker exec -i yas-postgres-1 psql -U admin -d postgres`

## İzleme
- Grafana yalnız sunucu içinden: `ssh -L 3000:127.0.0.1:3000 emirhan@31.186.13.249`
  sonra http://localhost:3000 (kullanıcı admin, şifre .env.prod GRAFANA_ADMIN_PASSWORD).
