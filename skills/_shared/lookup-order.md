# Lookup order

Where to look before sending an agent to search. Read by every skill at the step where it looks
something up.

Check what's already known first; an agent sent to rediscover it wastes time and tokens. In order:

1. **This conversation:** it may already hold the answer.
2. **`docs/research/`:** notes saved by earlier sessions.
3. **The docs for the touched files:** the guides CLAUDE.md's Guides table names for them, and the
   architecture map ([knowledge-layout.md](./knowledge-layout.md)).
4. **`CLAUDE.md`:** the project's conventions, structure and patterns.
5. **`qmd query` / `qmd search`:** when qmd is installed; otherwise skip this step without a word.
6. **Grep, Glob, Read:** the files you can already name.

Only then, for what's still missing:

7. **One agent with one narrow question,** not several with "explore everything"
   ([agent-roster.md](./agent-roster.md)). Separate questions for separate agents (code and web)
   may go in one message.

Afterwards:

8. **Save what's worth keeping** to `docs/research/<topic>.md`, so nobody looks it up again.

A file already read in this session isn't read again.
