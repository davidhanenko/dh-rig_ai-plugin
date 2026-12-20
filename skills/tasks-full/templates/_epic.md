# Epic — <slug>

> **Spec:** [spec.md](../spec.md) · **Design:** [sad.md](../sad.md) · **Data model:**
> [data-model.md](../data-model.md) · **API:** [contracts/](../contracts/) · **ADRs:**
> [docs/adr/](../../../adr/README.md) · **Status:** [tracker.md](./tracker.md) · **For build-full:**
> [tasks.json](../tasks.json)

## Goal

<!-- instruction: 2–3 sentences: what shipping this delivers, from spec §2. -->

## Scope

- **In:** <the parts of the repo this touches>.
- **Out:** <what's left out, from spec §3>.

## Design notes

<!-- instruction: only when there's no sad.md, else delete this section. One screen at most: the
files and parts the change touches (from architecture.md and the code), their boundaries, the
steps at runtime with their failures, the rules it must not break. Tasks quote from here. -->

## Waves

<!-- instruction: from the deps. A task sits in a later wave than everything it depends on; the
tasks in one wave can run at the same time. -->

- **Wave 1:** T1 <title>, T2 <title> (at the same time).
- **Wave 2:** T3 <title> (after T1, T2).

## Verification

Verifier: needed — <reason> / not needed

<!-- instruction: per ../../_shared/agent-roster.md "When the verifier is needed". Not a task:
build-full runs it after the last task. -->

## Needs from other levels

<!-- instruction: only in a module with its own level (../../_shared/wrappers.md), else delete this
section. One row per piece of work this feature needs outside the module's writable paths, such as
the hub registering it. None of it is a task here. -->

| Needs | From | For | Plan it with |
|---|---|---|---|
| <what> (<paths>) | <level> | <AC-NN or task id> | `/dh-rig:plan-feature <slug> --in <level>` |

## Rules no task may break

<!-- instruction: from spec §6 and sad §2/§8 (or the design notes), each with its source. -->
