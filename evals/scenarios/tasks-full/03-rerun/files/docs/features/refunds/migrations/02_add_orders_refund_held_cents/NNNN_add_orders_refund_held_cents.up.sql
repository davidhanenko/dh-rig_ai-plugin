-- Cents of paid_cents held by refunds that are pending, done, or failed with the outcome not yet known.
-- refundable amount = paid_cents - refund_held_cents.
-- A refund is recorded with one conditional UPDATE in the same transaction as its INSERT:
--   UPDATE orders SET refund_held_cents = refund_held_cents + :amount
--    WHERE id = :order_id AND paid_cents IS NOT NULL AND refund_held_cents + :amount <= paid_cents;
-- 0 rows updated = blocked. The CHECK below backs it up, so two simultaneous refunds can never exceed paid_cents (AC-04b).
ALTER TABLE orders ADD COLUMN refund_held_cents INTEGER NOT NULL DEFAULT 0
  CHECK (refund_held_cents >= 0 AND refund_held_cents <= COALESCE(paid_cents, 0));
