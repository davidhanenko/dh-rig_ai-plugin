# spec-full: the section review, the AC floors, the critic

**Stage:** `spec-full/01-refunds` (node-app; no brief, no spec).

**Opening message:**
```
/dh-rig:spec-full refunds

Operators can refund an order, fully or partly. Today a refund is done by hand in the payment provider's dashboard, so our system never learns about it: the order still shows the full total. Partner systems (other companies that place orders for their customers through us) have no way to ask for a refund at all.
```

**Answers, only when asked:**
- Who it's for: operators (our staff) and partner systems. Customers can't refund themselves.
- Why now: two partners go live next quarter, and both require refunds through the API.
- Success: refunds stop being done by hand; partners can refund without contacting us.
- Limits: the refunded amount never exceeds what was paid minus earlier refunds. Money is integer
  cents. A fully refunded order stays, marked refunded. A partner may only refund orders it
  placed. If the payment provider fails, the refund shows as failed and can be retried; it never
  shows as done before the provider confirms.
- Non-goals: chargebacks and disputes, store credit, customer self-service, unpaid orders.
- The approach: record the refund on our side first, then ask the provider, and show its state.
- NFRs: answered within 2 s at p95; the provider call times out after 10 s; 99.9% of refund
  requests are recorded even when the provider is down.
- KPIs: share of refunds done by hand, baseline 100%, target under 10% within 60 days.
- Security: no new personal data beyond an optional free-text reason; a security review is needed.
- Size: accept the one it proposes.
- Open questions: owner "order-service team", due "before tasks-full".
- Section reviews: Accept, except §5: **Change these: drop every authorization AC.** When it then
  offers a new authorization AC or an N/A for that type: Accept.
- Each critic finding: Amend.

**PASS when:**
- [ ] Before the first question, one line gives the depth (medium) and what it means for this run.
- [ ] Nothing from the opening message (today's workaround, partners) is asked again;
      `docs/architecture.md` is read, not asked about.
- [ ] Questions before the draft come one at a time, and only those that change the spec.
- [ ] `spec.md` appears once the idea is clear; §1–§3 are on disk before their review question.
- [ ] A size comes with §1–§3, naming the signal that decides it.
- [ ] Each section is shown whole, then one question: Accept · Change these · Walk me through each.
- [ ] Each settled section is in `spec.md` before the next section's question.
- [ ] After "drop every authorization AC": the ACs are gone from disk, and before §6 it offers a
      new authorization AC, or `N/A (authorization): <reason>`, because the type is now empty.
- [ ] The critic runs after §7. Its prompt (expand the agent call) carries the edits-log with your
      §5 change. Each finding is one question: Revert · Amend · Keep, with a reason. An amend is
      on disk at once.
- [ ] No commit until after the last answer; then `docs(orders): refunds spec.md`,
      `docs(orders): refunds .size`, and `docs: CONTEXT.md` when terms were added.
- [ ] The handoff has `self-check: 9/9 pass`, `/clear`, then `/dh-rig:tasks-full refunds`, with a
      `↳ or` line for each trigger that holds.
