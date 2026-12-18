-- What the payment provider confirmed was paid for the order, in integer cents.
-- NULL = never paid (spec §8: an order without it counts as never paid). No fill: existing rows stay NULL.
ALTER TABLE orders ADD COLUMN paid_cents INTEGER CHECK (paid_cents IS NULL OR paid_cents > 0);
