---
owner: "order-service team"
updated_at: "12/02/2026"
---

# Spec — order-note-limit

> **Glossary:** [CONTEXT.md](../../../CONTEXT.md) · **Brief:** none · **Also read:** none

## 1. Context

Customers can attach a note to an order, and today the note has no length limit. Operators have seen notes of several thousand characters pasted by mistake, which make the order hard to read.

This is needed now because operators asked for it after two such orders last week.

A note longer than 500 characters is refused when the order is placed, with a message saying the limit, and refusals appear quickly. Operators can also edit a note on a placed order.

Sources: the owner's request; `src/orders.js` (the note is free text today).

## 2. Goals

- No order carries a note longer than 500 characters.
- A customer who writes too long a note learns the limit at once.

## 3. Non-goals

- Shortening notes already stored: existing orders are left as they are.
- Filtering the note's content: only its length is limited.

## 4. User stories

### US-01: Customer keeps notes short

**As a** customer
**I want** to be told when my order note is too long
**So that** I can shorten it and place the order

### US-02: Operator edits a note

**As an** operator
**I want** to edit the note on a placed order
**So that** I can fix a note a customer asked me to change

## 5. Acceptance criteria

### AC-01 (US-01) — happy

**Given** a customer placing an order with a note of 500 characters or fewer
**When** the customer places the order
**Then** the order is placed with the note exactly as written

### AC-02 (US-01) — error

**Given** a customer placing an order with a note of 501 characters or more
**When** the customer places the order
**Then** no order is placed and the customer is told that a note can be at most 500 characters

### AC-03 (US-02) — happy

**Given** an operator viewing a placed order
**When** the operator changes its note and saves
**Then** the order shows the new note

N/A (authorization): who may place an order does not change.
N/A (domain invariant): the limit is the only rule, covered by AC-02.
N/A (cross-context): no other part of the system reads the note.

## 6. Non-functional requirements

| Aspect | Target | Measurement |
|---|---|---|
| Orders refused for a long note | under 1% of orders | Share of order attempts refused for the note length, per week |
| Time to refuse a long note | fast | Time from placing the order to the refusal |

## 6.1 Security / privacy

- **Data classification:** internal: order notes.
- **Personal data touched:** none new.
- **Permission checks:** none added.
- **Abuse cases:**
  - A caller sends a very long note to fill storage: deny it, per AC-02.
- **Security review:** not needed: no new data and no new permission boundary.

## 7. Metrics / KPIs

- **Orders with a note over 500 characters:** baseline 2 last week, target 0 within 7 days of launch.

## 8. Open questions

None.
