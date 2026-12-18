# order-service

A small order service on Node's standard library only: no dependencies.

## Commands

- `npm test`: run all tests (`node --test`)
- `npm start`: start the HTTP server on port 3000

## Commit scopes

`orders`, `users`, `api`

## Key invariants

- Money is integer cents. Never use floats for amounts.
- Orders are never deleted. A cancelled or refunded order keeps its row.

## Do NOT modify

- `migrations/0001_*`: applied in production. Add a new migration instead.
