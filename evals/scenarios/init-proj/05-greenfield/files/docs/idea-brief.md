---
outcome: ready-for-roadmap
owner: "the tools team"
updated_at: "11/20/2026"
---

# Idea brief: shelf

## 1. Raw idea

"A small command-line tool to keep my reading list: add a book, mark it read, list what's left."

## 2. Problem

Reading lists live in notes apps and get lost. The outcome that shows it's solved: one command adds
a book, one lists the unread ones, and the list survives a reboot.
Kind of product: a CLI, run on a laptop, single user. It stores its data in a local SQLite file.

## 3. Users

One person on their own laptop. No accounts, no sharing.

## 4. Why now

No trigger established.

## 5. Out of scope

- Sync between machines: one laptop only.
- A web or mobile UI.
- Constraint: Node.js 20 or later, since the team only runs Node.

## 6. Risks and evidence

The weakest assumption: that one SQLite file is enough. Single user, so no concurrent writers.

## 7. Recommendation

Build the CLI with add, done and list. Accepted by the owner.

## 8. Open questions

None identified.
