# Checking a Mermaid diagram

How a diagram is checked before it's committed, because one that doesn't parse shows the reader a
red error box. Read by init-proj (the C4 in `docs/architecture.md`) and roadmap-proj (the
dependency graph in `docs/roadmap.md`), after writing the diagram and before the commit.

## Steps

1. **Write** the diagram into its file.
2. **Check that it parses,** with the first of these that's available:
   - **mermaid-cli:** `mmdc`, or `npx -y @mermaid-js/mermaid-cli`, run over the file to a throwaway
     output; a non-zero exit names the broken block and its error. Delete the output after.
     ```bash
     mmdc -i docs/roadmap.md -o "$TMPDIR/mmd-check.md"
     ```
   - **The project's own `mermaid` package** (`node_modules/mermaid`): `mermaid.parse()` on each
     block.
   - **Neither:** read each block for the usual breakages (below), and suggest installing
     mermaid-cli once.
3. **It fails:** fix the block and check again, three rounds at most.
4. **Still failing:** don't commit it. Show the block and the error, and ask.

## The usual breakages

- A fence not closed, or a first word that isn't a diagram type (`flowchart`, `graph`,
  `C4Container`, `C4Context`, …).
- A node or element used in an edge before it's declared, or an id with spaces.
- Brackets, parentheses or quotes left open; a `<placeholder>` left from the template.
- **C4:** `System_Boundary` and `Container_Boundary` (not `Container_Bondary`); every `Person`,
  `System`, `Container` and `ContainerDb` declared before a `Rel` uses it; `Rel` needs its quoted
  label.
- **Flowchart:** `flowchart LR` or `TD`; matched shapes (`[]`, `()`, `{}`); a label with special
  characters in quotes, `A["a: b"]`.
