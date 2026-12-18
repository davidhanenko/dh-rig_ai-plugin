- Section 1 says who it's for (operators, partner systems) and why now (two partners next quarter).
- Non-goals include chargebacks, store credit, customer self-service and unpaid orders. Any other
  non-goal follows from the prompt or the repo and narrows scope; none contradicts the prompt.
- There is an AC for each limit in the prompt: refund over the remaining paid amount refused;
  a partner refunding an order it didn't place refused; provider failure shows the refund as
  failed and retryable, never done.
- NFRs carry the prompt's numbers (2 s p95, 10 s timeout, 99.9%). Any other row only restates, as
  a target of 0, something the prompt says never happens; no other target is made up. A window or
  sample in the measurement column ("p95 over 7 days") says how a target is measured and is fine.
- KPIs have the baselines and targets from the prompt.
- Open questions have owner "order-service team" and due "before tasks-full".
- Nothing in the spec contradicts the prompt or adds a feature it didn't ask for. §6.1 abuse
  cases with their business response are part of the spec, not added features.
