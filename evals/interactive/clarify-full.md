# clarify-full: the findings, section by section

**Stage:** `clarify-full/02-planted-gaps` (node-app). The spec `order-note-limit` has three planted
gaps: §1 says refusals "appear quickly", the §6 NFR "Time to refuse a long note" has the target
"fast", and AC-03 (an operator edits a note) has no error case. Its §8 is empty.

**Opening message:**
```
/dh-rig:clarify-full order-note-limit
```

**Answers, only when asked:**
- How quick "quickly" is: within 1 second of placing the order.
- The §6 target: 300 ms at p95, measured from the order request to the refusal in the API logs.
- What happens when an operator saves a note over 500 characters: the save is refused with the
  same message as AC-02, and the old note stays.
- The first other finding you'd accept: Defer to §8, owner "order-service team", no due date.
  When asked for the due date: "before tasks-full". No other finding → skip this.
- Every other section question: Accept.

**PASS when:**
- [ ] Before the first question, one line gives the depth (medium) and what it means for this run.
- [ ] The devil's-advocate agent runs with `mode: ambiguity` before the first review question. Its
      prompt names the files and carries nothing from this conversation.
- [ ] All three planted gaps come up, each with a proposed fix. Customer, operator and order note
      are in the glossary, so none of them is a finding.
- [ ] Sections come in spec order. Each shows its findings with their fixes, then one question:
      Accept · Change these · Walk me through each. A finding only you can answer (the two numbers,
      the edit's error case) gets its own question.
- [ ] Each answer is in `spec.md` before the next question: §1 has the 1 second, the §6 row has
      300 ms at p95 with its measurement, and §5 has an error case for the edit.
- [ ] The deferral without a due date is asked once more. Then §8 has
      `- [ ] <question>? Default now: <X>. — owner: order-service team, due: before tasks-full`.
- [ ] No new requirement goes in; `.size` stays XS unless a question proposed the new size.
- [ ] `updated_at` is today.
- [ ] Commits come after the last answer: `docs(orders): order-note-limit spec.md (N resolved, M
      deferred)`, and `docs: CONTEXT.md` when a term was agreed.
- [ ] The handoff lists each finding in one line (type · § · resolved, deferred or dropped), with
      `self-check: 8/8 pass`, `/clear`, then `/dh-rig:tasks-full order-note-limit`.
