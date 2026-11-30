---
status: Accepted             # Proposed | Accepted | Superseded by NNNN. design-full writes Accepted.
owner: "<who is accountable for the decision>"
reviewers: []                # who has to sign off; adr-aid fills it while the status is Proposed
updated_at: "<MM/DD/YYYY>"   # for a superseded ADR: the date it was replaced
ticket: "<the ticket behind the feature, or delete the line>"
area: "<the modules or paths this decision governs; copied into docs/adr/README.md>"
---

# NNNN: <the decision, e.g. "Calculate rewards on the server">

<!-- instruction: one decision record, in MADR form. Written by design-full when a decision passes
the gate (references/blast-radius.md) and by adr-aid for a decision made elsewhere. The title names
what was decided, never the topic: "Keep one payout table as the record", not "Payout storage". -->

- **Status:** Accepted
- **Date:** <MM/DD/YYYY>
- **Deciders:** <who made it, usually the owner with design-full>

## Context

<!-- instruction: 2–4 sentences: what forces this decision now. From the design document's §3 and
the point that raised it; for adr-aid without a design document, from the conversation or the diff,
saying so. -->

<context>

## Decision drivers

<!-- instruction: what pushed the choice, each with its source: a spec §6 NFR, a §2 constraint of
the design document, a §1 goal. A driver with no source is left out. -->

- <driver> (<source>)

## Considered options

<!-- instruction: every option shown when the decision was made, the rejected ones included, one
sentence each. Never an option an existing constraint already rules out. -->

1. **<option>**: <one sentence>
2. **<option>**: <one sentence>

## Decision outcome

**Chosen:** <option>. <1–2 sentences on why it won, citing the drivers.>

## Consequences

<!-- instruction: what changes in the code, the operations and the work ahead. Negative and neutral
are filled too: a record with only positives is a sales pitch. -->

**Positive**
- <consequence>

**Negative**
- <consequence>

**Neutral**
- <consequence, e.g. what switching later would take>

## Links

<!-- instruction: up to the spec and the design point, across to a related ADR. Without them nobody
finds this record in six months. -->

- Spec: `docs/features/<slug>/spec.md`
- Design: `docs/features/<slug>/sad.md` §<N>
- Related: <ADR-NNNN, or delete the line>
