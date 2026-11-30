---
status: Draft
owner: "<git user>"
reviewers: []
updated_at: "<MM/DD/YYYY>"
---

# Data model — <slug>

## Entities

<!-- instruction: one subsection per entity the feature adds or changes, grouped by owner. Types
use the database's own words. Every column, ID, timestamp and constraint follows the repo's
habits; the rows below only show the shape. A text column's length comes from a spec validation
limit. -->

### `<entity>`

| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | <the repo's ID type> | PK | |
| `<col>` | <type> | NOT NULL | length from AC-NN |
| `<other>_id` | <the repo's ID type> | NOT NULL, FK → `<other>(id)` | indexed below |

**Owner:** <the entity it's created and deleted with, or "root">.
**Change:** <new table / adds or changes these columns on a live table, split per the rules>.

## Indexes

<!-- instruction: one row per index. Each serves a design flow step that reads or writes stored
data (with the key it's found by) or an AC's query, or covers a foreign key. No index without a
query. -->

| Index | Columns | Query it serves |
|---|---|---|
| `<idx>` | `<cols>` | <F-NN step N, or AC-NN, or FK> |

## Test fixtures

<!-- instruction: the test data the tests will need, for build-full to write in the repo's form
(factories, fixtures, builders). Not in a migration. Personal data only as example.test. -->

- `<entity>`: <what it builds, e.g. "an order with two lines">.

## Notes for build

<!-- instruction: what build-full needs to put the migrations live. Write "None" in a line that
has nothing. -->

- **Migrations:** <each staged folder `migrations/<NN>_<verb>_<entity>/`, in order>.
- **How they go live:** <the tool, and either the generate command and the hand steps to add, or
  the naming and the likely next number (build-full assigns the real one)>.
- **Code against the database:** <mismatches found on the tables this feature touches, or None>.
- **Breaks from the repo's habits:** <what and why, or None>.
- **Open points:** <question, owner, due>.
