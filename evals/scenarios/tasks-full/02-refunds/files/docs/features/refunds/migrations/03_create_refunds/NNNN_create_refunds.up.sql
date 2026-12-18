CREATE TABLE IF NOT EXISTS refunds (
  id              INTEGER PRIMARY KEY,
  order_id        INTEGER NOT NULL REFERENCES orders(id),
  amount_cents    INTEGER NOT NULL CHECK (amount_cents > 0),
  state           TEXT NOT NULL DEFAULT 'pending' CHECK (state IN ('pending', 'done', 'failed')),
  holds_amount    INTEGER NOT NULL DEFAULT 1 CHECK (holds_amount IN (0, 1)),
  reason          TEXT NOT NULL DEFAULT '' CHECK (length(reason) <= 500),
  requested_by    TEXT NOT NULL,           -- caller id: an operator or a partner system
  idempotency_key TEXT,                    -- optional, set by the caller; a repeat of the same request is recorded once
  provider_ref    TEXT,                    -- the payment provider's reference, to check the outcome before a retry
  created_at      TEXT NOT NULL,
  CHECK (state = 'failed' OR holds_amount = 1)
);

CREATE INDEX IF NOT EXISTS refunds_order_id_idx ON refunds (order_id);
CREATE UNIQUE INDEX IF NOT EXISTS refunds_requested_by_idempotency_key_uq ON refunds (requested_by, idempotency_key);
