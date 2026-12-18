CREATE TABLE users (
  id         TEXT PRIMARY KEY,
  name       TEXT NOT NULL,
  role       TEXT NOT NULL DEFAULT 'customer' CHECK (role IN ('customer', 'operator'))
);

CREATE TABLE orders (
  id               INTEGER PRIMARY KEY,
  user_id          TEXT NOT NULL REFERENCES users(id),
  items            TEXT NOT NULL,           -- JSON array of {sku, price_cents, quantity}
  note             TEXT NOT NULL DEFAULT '',
  discount_percent INTEGER NOT NULL DEFAULT 0 CHECK (discount_percent BETWEEN 0 AND 100),
  status           TEXT NOT NULL DEFAULT 'placed',
  created_at       TEXT NOT NULL
);

CREATE INDEX orders_user_id_idx ON orders (user_id);
