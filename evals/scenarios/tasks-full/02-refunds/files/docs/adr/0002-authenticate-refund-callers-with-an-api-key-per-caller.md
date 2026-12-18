---
status: Accepted
owner: "order-service team"
reviewers: []
updated_at: "12/06/2026"
area: "`src/server.js`, `src/users.js`, refund actions"
---

# 0002: Authenticate refund callers with an API key per caller

- **Status:** Accepted
- **Date:** 12/06/2026
- **Deciders:** order-service team, with design-full

## Context

Today a caller is accepted on the identifier it states in a header (`src/server.js:27`), so anyone
can pose as an operator. Refunds move money and open a new permission boundary for partner systems
(spec §6.1), so refund actions need a caller that is proven, not stated. How callers are
authenticated is seen by the server, the users module and every later outside-API action.

## Decision drivers

- Deny any caller that is not authenticated, so nobody can pose as an operator or another partner
  system (spec §6.1 abuse cases, AC-15).
- A partner system sees only the orders it placed (AC-14), which needs a stable identity per
  partner system.
- Standard library only, no dependencies (CLAUDE.md).

## Considered options

1. **An API key per caller, checked by the server**: each partner system gets its own key; each
   operator gets one too, on the same mechanism.
2. **A signature on every request**: each caller signs the request with its own secret and the server
   verifies it; proves more than a key but every partner system must implement signing.
3. **Bearer tokens from an identity provider**: callers fetch a short-lived token; needs an
   identity provider the project does not have.
4. **Mutual TLS**: the caller's certificate is its identity; needs certificate issuing and
   rotation for every partner system.

## Decision outcome

**Chosen:** an API key per caller, checked by the server. The owner chose it for partner systems;
operators take the same mechanism so refund actions have one way in. It needs nothing beyond the
standard library and nothing from the partner systems except sending a header.

## Consequences

**Positive**
- One identity per partner system, so "an order it placed" and "hide that the order exists" are
  decided against a proven id.
- One way to authenticate on every refund action, for operators and partner systems alike.

**Negative**
- A leaked key is a full identity until it is replaced; there is no rotation or revocation flow in
  this feature (sad.md §11).
- The existing order routes keep the stated-identifier check, so the service has two ways to
  identify a caller until they are moved.

**Neutral**
- Moving to signed requests later changes how the server checks a caller, not who owns which
  order.

## Links

- Spec: `docs/features/refunds/spec.md`
- Design: `docs/features/refunds/sad.md` §4
- Related: none
