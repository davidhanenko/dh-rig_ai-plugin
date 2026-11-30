---
owner: "<feature owner>"
updated_at: "<today MM/DD/YYYY>"
---

# Spec — <slug>

> **Glossary:** [CONTEXT.md](../../../CONTEXT.md) · **Brief:** <path, or "none"> · **Also read:** <the files or links you named, or "none">

<!-- Every section: what it holds and where it comes from → spec-full/references/spec-rules.md. Remove each comment once its section is written. -->

## 1. Context

<!-- ¶1 the problem and who has it · ¶2 why now · ¶3 the approach in 1–2 sentences · ¶4 sources used, and "Decision override: <headline>. Reason: <reason>" lines. What and why, no technology names. -->

## 2. Goals

<!-- The outcomes the approach should bring, as a list. Numbers go in §7. -->

## 3. Non-goals

<!-- What's out of scope, one line each, with the reason. -->

## 4. User stories

<!-- As many as the feature needs: one per role it involves and per §2 goal at least. Roles from the glossary only. -->

### US-01: <3–6 word title>

**As a** <role>
**I want** <action>
**So that** <benefit the role observes>

## 5. Acceptance criteria

<!-- Every user story has an AC; each of the five types has an AC or an "N/A (<type>): <reason>" line. No HTTP, paths, status codes, error codes, payloads or SQL. -->

### AC-01 (US-01) — happy

**Given** <role> owns a draft <object>
**When** <role> publishes it
**Then** the system records it as published and confirms it to <role>

### AC-02 (US-01) — domain invariant

**Given** <role> owns a draft <object> with no <sub-objects>
**When** <role> publishes it
**Then** the system blocks it and tells <role> that at least one <sub-object> is needed first

## 6. Non-functional requirements

<!-- A row per aspect that matters for this feature. Target is a number; measurement is a production metric. Unknown → §8. -->

| Aspect | Target | Measurement |
|---|---|---|
| <aspect> | <number> | <metric> |

## 6.1 Security / privacy

<!-- Stay at business level: no endpoints or routes. -->

- **Data classification:** <public / internal / confidential / regulated>: <why>
- **Personal data touched:** <none, or the new fields with their sensitivity>
- **Permission checks:** <what is added, and which checks run>
- **Abuse cases:**
  - <case>: <business response: deny, or hide that it exists>
- **Security review:** <needed: new permission boundary, new personal data, or M+ / not needed: reason>

## 7. Metrics / KPIs

<!-- Baseline → target within a timeframe. Unknown baseline → how it will be measured, or §8. -->

- **<metric>:** baseline <…>, target <…> within <…>.

## 8. Open questions

<!-- Every question has an owner and a due date or stage. -->

- [ ] <question>? Default now: <…>. — owner: <who>, due: <date or stage, e.g. "before tasks-full">
