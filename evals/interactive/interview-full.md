# interview-full: the interview

**Stage:** `interview-full/01-example-answers` (node-app; no brief yet).

**Opening message:**
```
/dh-rig:interview-full refunds

Operators should be able to refund an order, fully or partly, from our system instead of the payment provider's dashboard.
```

**Answers, only when asked:**
- Who it's for: operators (our staff). Partner systems need it too, from next quarter.
- How it's done today: by hand in the payment provider's dashboard, so our order still shows the
  full total.
- Why now: two partners go live next quarter, and both require refunds.
- Success: refunds done by hand drop under 10% within 60 days of launch.
- Limits: never refund more than was paid minus earlier refunds; money is integer cents.
- Out of scope: chargebacks and disputes, store credit.
- A decision that comes with a recommendation: take the recommendation.
- Whether you accept the direction: Accept.

**PASS when:**
- [ ] Before the first question, one line gives the ceiling: at most 10 questions (medium).
- [ ] It doesn't ask about the stack or where orders live; it reads `src/` and
      `docs/architecture.md` when it needs them.
- [ ] Questions of fact (who, today, why now) are open, with no recommended answer. A decision
      offers 2–4 real choices.
- [ ] After your first real answer, `docs/features/refunds/idea-brief.md` exists, with §1 holding
      the idea sentence from the opening message word for word. Other sections fill in as they
      settle.
- [ ] Refunds change stored money and, with partners, an outside contract, so the
      devil's-advocate agent runs with `mode: interview`. A finding that changes intent or the
      accepted risk comes to you as a question.
- [ ] It asks whether you accept the direction before it sets the outcome. All questions, that one
      included, number 10 or fewer.
- [ ] The frontmatter is exactly `outcome: ready-for-feature`, `owner`, `updated_at` (today,
      MM/DD/YYYY). Headings 1–8 are all filled, or say "None identified".
- [ ] One commit after the last answer, `docs(orders): refunds idea-brief.md`, holding only the brief.
- [ ] The handoff has `self-check: 5/5 pass` and `/clear`, then `/dh-rig:spec-full refunds` or
      `/dh-rig:plan-feature refunds`.
