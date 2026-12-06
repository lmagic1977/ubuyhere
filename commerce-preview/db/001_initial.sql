BEGIN;
CREATE TABLE merchants(id uuid PRIMARY KEY DEFAULT gen_random_uuid(), name text NOT NULL, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE stores(id uuid PRIMARY KEY DEFAULT gen_random_uuid(), merchant_id uuid NOT NULL REFERENCES merchants(id), name text NOT NULL, slug text UNIQUE NOT NULL CHECK(slug ~ '^[a-z0-9-]+$'), domain text UNIQUE CHECK(domain=lower(domain)), theme jsonb NOT NULL DEFAULT '{}', status text NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','active','disabled')), UNIQUE(id,merchant_id));
CREATE TABLE products(id uuid PRIMARY KEY DEFAULT gen_random_uuid(), merchant_id uuid NOT NULL REFERENCES merchants(id), title text NOT NULL, brand text NOT NULL, description text NOT NULL DEFAULT '', source_shop text, source_id text, UNIQUE(merchant_id,source_shop,source_id), UNIQUE(id,merchant_id));
CREATE TABLE variants(id uuid PRIMARY KEY DEFAULT gen_random_uuid(), merchant_id uuid NOT NULL, product_id uuid NOT NULL, sku text NOT NULL, price_cents bigint NOT NULL CHECK(price_cents>=0), stock integer NOT NULL DEFAULT 0 CHECK(stock>=0), currency text NOT NULL DEFAULT 'USD', FOREIGN KEY(product_id,merchant_id) REFERENCES products(id,merchant_id), UNIQUE(merchant_id,sku), UNIQUE(id,merchant_id));
CREATE TABLE store_products(store_id uuid NOT NULL, merchant_id uuid NOT NULL, product_id uuid NOT NULL, headline text, published boolean NOT NULL DEFAULT false, PRIMARY KEY(store_id,product_id), FOREIGN KEY(store_id,merchant_id) REFERENCES stores(id,merchant_id), FOREIGN KEY(product_id,merchant_id) REFERENCES products(id,merchant_id));
CREATE TABLE orders(id uuid PRIMARY KEY DEFAULT gen_random_uuid(), merchant_id uuid NOT NULL, store_id uuid NOT NULL, status text NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','paid','cancelled','fulfilled','refunded')), currency text NOT NULL DEFAULT 'USD', payment_reference text UNIQUE, created_at timestamptz NOT NULL DEFAULT now(), FOREIGN KEY(store_id,merchant_id) REFERENCES stores(id,merchant_id), UNIQUE(id,merchant_id));
CREATE TABLE order_items(order_id uuid NOT NULL, merchant_id uuid NOT NULL, variant_id uuid NOT NULL, quantity integer NOT NULL CHECK(quantity>0), unit_price_cents bigint NOT NULL CHECK(unit_price_cents>=0), PRIMARY KEY(order_id,variant_id), FOREIGN KEY(order_id,merchant_id) REFERENCES orders(id,merchant_id), FOREIGN KEY(variant_id,merchant_id) REFERENCES variants(id,merchant_id));
-- No public access until authenticated server-side authorization and tenant policies are implemented.
ALTER TABLE merchants ENABLE ROW LEVEL SECURITY;
ALTER TABLE stores ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE variants ENABLE ROW LEVEL SECURITY;
ALTER TABLE store_products ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
COMMIT;