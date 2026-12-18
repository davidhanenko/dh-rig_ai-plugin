---
owner: "web team"
updated_at: "12/02/2026"
---

# Spec — checkout-copy

> **Glossary:** [CONTEXT.md](../../../CONTEXT.md) · **Brief:** none · **Also read:** none

## 1. Context

The button that places an order reads "Submit". In last month's support tickets, customers asked whether "Submit" charges them or only saves the order.

This is needed now because the support team counts these tickets every week and asked for the change.

The button's text becomes "Place order and pay". Nothing else on the page or behind it changes.

Sources: the owner's request.

## 2. Goals

- Customers know that the button places and pays for the order.

## 3. Non-goals

- Changing what the button does: placing an order works as today.
- Changing any other text on the page.

## 4. User stories

### US-01: Customer understands the button

**As a** customer
**I want** the button that places my order to say that it places and pays for it
**So that** I know what happens when I press it

## 5. Acceptance criteria

### AC-01 (US-01) — happy

**Given** a customer on the page where an order is placed
**When** the page shows the button that places the order
**Then** the button reads "Place order and pay"

N/A (error): the text has no failure of its own.
N/A (authorization): who sees the page does not change.
N/A (domain invariant): no rule changes.
N/A (cross-context): no other part reads the button text.

## 6. Non-functional requirements

| Aspect | Target | Measurement |
|---|---|---|
| Tickets asking what the button does | under 2 per week | Support tickets tagged "checkout button", per week |

## 6.1 Security / privacy

- **Data classification:** public: button text.
- **Personal data touched:** none.
- **Permission checks:** none added.
- **Abuse cases:**
  - None: the change is text only.
- **Security review:** not needed: text only.

## 7. Metrics / KPIs

- **Tickets asking what the button does:** baseline 9 per week, target under 2 per week within 30 days of launch.

## 8. Open questions

None.
