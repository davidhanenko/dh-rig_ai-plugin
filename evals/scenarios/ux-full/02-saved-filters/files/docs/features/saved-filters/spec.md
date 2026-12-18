---
owner: "web team"
updated_at: "12/02/2026"
---

# Spec — saved-filters

> **Glossary:** [CONTEXT.md](../../../CONTEXT.md) · **Brief:** none · **Also read:** none

## 1. Context

Operators look at the list of all orders many times a day and narrow it the same way each time: by status, and often by customer. They set the same filter again on every visit.

This is needed now because the operators' team lead asked for it; operators spend minutes a day re-entering the same filters.

An operator can save the current filter of the orders list under a name, pick it again later, and delete it. Saved filters belong to the operator who saved them.

Sources: the owner's request; `src/components/List.jsx` (the list component); `docs/design-system.md`.

## 2. Goals

- An operator gets back to a filter they use often in one step.
- The team lead can tell whether saved filters are used.

## 3. Non-goals

- Sharing a saved filter with other operators: each operator's filters are their own.
- New kinds of filter: only the existing status and customer filters can be saved.

## 4. User stories

### US-01: Operator saves a filter

**As an** operator
**I want** to save the orders list's current filter under a name
**So that** I don't set it again next time

### US-02: Operator applies a saved filter

**As an** operator
**I want** to pick one of my saved filters
**So that** the orders list shows what it selects at once

### US-03: Operator deletes a saved filter

**As an** operator
**I want** to delete a saved filter I no longer use
**So that** my list of saved filters stays short

### US-04: Team lead hears about saved-filter use

**As a** team lead
**I want** a weekly email saying how many operators used a saved filter that week
**So that** I know whether the feature helps without asking around

## 5. Acceptance criteria

### AC-01 (US-01) — happy

**Given** an operator with the orders list filtered by status, customer or both
**When** the operator saves the filter under a name of 1 to 40 characters
**Then** the filter is saved and shows in the operator's saved filters under that name

### AC-02 (US-01) — error

**Given** an operator with a saved filter named "Open orders"
**When** the operator saves another filter under the name "Open orders", or under an empty name or one longer than 40 characters
**Then** nothing is saved and the operator is told why: the name is taken, missing or too long

### AC-03 (US-02) — happy

**Given** an operator with at least one saved filter
**When** the operator picks one
**Then** the orders list shows the orders that filter selects

### AC-04 (US-02) — cross-context

**Given** a saved filter that selects no orders today
**When** the operator picks it
**Then** the orders list says that no orders match the filter, and offers to clear it

### AC-05 (US-03) — happy

**Given** an operator with a saved filter
**When** the operator deletes it and confirms
**Then** it no longer shows in the operator's saved filters

### AC-06 (US-04) — happy

**Given** a week has ended
**When** the weekly report is sent
**Then** the team lead gets an email with the number of operators who used a saved filter that week

### AC-08 (US-01) — domain invariant

**Given** an operator with 20 saved filters
**When** the operator saves another
**Then** nothing is saved and the operator is told that at most 20 filters can be saved

### AC-07 (US-01) — authorization

**Given** two operators, one with saved filters
**When** the other operator looks at their own saved filters
**Then** they see only their own, never the first operator's

## 6. Non-functional requirements

| Aspect | Target | Measurement |
|---|---|---|
| Time to show the saved filters | 500 ms or less at p95 | p95 from opening the saved filters to their names showing, in production |
| Saved filters per operator | up to 20 | Count of saved filters per operator; the 21st is refused |

## 6.1 Security / privacy

- **Data classification:** internal: filter names and filter settings.
- **Personal data touched:** none new; a filter may name a customer, who is already visible to operators.
- **Permission checks:** only operators; each operator sees and changes only their own saved filters.
- **Abuse cases:**
  - An operator tries to read or delete another operator's saved filter: hide that it exists.
- **Security review:** not needed: no new personal data and no new permission boundary beyond ownership.

## 7. Metrics / KPIs

- **Operators who use a saved filter at least once a week:** baseline 0, target 60% within 30 days of launch.

## 8. Open questions

None.
