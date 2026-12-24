-- 0016 yalniz checkout.customer_id'yi metne cevirmisti; order.customer_id bigint kalmisti.
-- Kod buraya Keycloak kullanici kimligini (UUID, metin) yazdigi icin siparis olusturma 500 veriyordu.
ALTER TABLE IF EXISTS "order" ALTER COLUMN customer_id DROP DEFAULT;
ALTER TABLE IF EXISTS "order" ALTER COLUMN customer_id TYPE VARCHAR(255);
DROP SEQUENCE IF EXISTS order_customer_id_seq;
