- data-model.md adds a refunds table (or equivalent) with an integer-cents amount, a refund state,
  the order it belongs to and an optional reason of at most 500 characters.
- Every index in data-model.md names the query or AC it serves; the foreign key to orders has an
  index.
- The staged migration follows the repo's plain SQL format (an up file and a down file) and the
  down file undoes the up file.
- Nothing deletes orders, and no amount uses a float or decimal type.
