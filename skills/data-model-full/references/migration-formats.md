# Migration formats: what data-model-full stages, and how build-full puts it live

Migration tools work in one of two ways, and the two stage differently. The repo's tool is the
one the `### Migrations` heading in `docs/architecture.md` names, confirmed by the files below.

## Recognise the tool

| Tool | Signs in the repo | Kind | Undo |
|---|---|---|---|
| Prisma | `prisma/schema.prisma`, `prisma/migrations/<timestamp>_<name>/migration.sql` | from the model | none: stage `down.sql` |
| Drizzle | `drizzle.config.*`, a schema in TS, SQL files plus a `meta/` snapshot | from the model | none: stage `down.sql` |
| Django | `manage.py`, `<app>/models.py`, `<app>/migrations/NNNN_<name>.py` | from the model | built in (a `RunPython` needs its reverse) |
| EF Core | a `DbContext`, `Migrations/` with `Up`/`Down` and a model snapshot | from the model | built in |
| TypeORM (generate) | entity classes, `migration:generate` in the scripts | from the model | built in (`down`) |
| Rails | `db/migrate/<timestamp>_<name>.rb`, `db/schema.rb` | you write it | `change` or `up`/`down` |
| Alembic | `alembic.ini`, `versions/<rev>_<name>.py` | you write it (autogenerate is only a draft) | `downgrade` |
| Knex, Sequelize | `knexfile.*` or `.sequelizerc`, `migrations/<timestamp>_<name>.js` | you write it | `down` |
| golang-migrate | `NNNNNN_<name>.up.sql` + `.down.sql` | you write it | the `.down.sql` |
| goose | one `.sql` with `-- +goose Up` / `-- +goose Down` | you write it | the Down part |
| Flyway | `V<version>__<name>.sql` | you write it | stage `down.sql` (undo files are a paid feature) |
| Liquibase | a changelog with changesets | you write it | the changeset's `rollback` |
| none yet | no tool, plain SQL or nothing | you write it | `.down.sql` |

Two tools match → the one the map names; no map → ask. A tool not listed → find its kind from its
docs: does it generate the migration from a model file, or do you write the file?

## What a staged folder holds

Each change gets `docs/features/<slug>/migrations/<NN>_<verb>_<entity>/`, `NN` in order within the
feature (`01_create_payout`, `02_add_payout_status`).

**From the model** (Prisma, Drizzle, Django, EF Core, TypeORM generate):

- `model.patch`: the exact edit to the model file, as a unified diff against its current version.
- `expected.<ext>`: the migration the tool should produce, in its own format, with each hand step
  marked `-- hand step:` (or the language's comment) and why.
- `down.sql`, when the tool makes no undo: the SQL that takes the database back. Prisma can produce
  it with `prisma migrate diff` from the new schema to the old one (`--script`), and `prisma db
  execute` runs it; check the flags for the Prisma version the repo uses.

**You write it** (Rails, Alembic, Knex, golang-migrate, Flyway, plain SQL, …):

- The migration in the tool's format, with `<NN>` where the real number or timestamp goes (Alembic:
  `down_revision` is left for build-full to set).
- Its undo, inside it (`down`, `downgrade`, a Down part) or as `down.sql` next to it.
- Statements that can run again safely where the tool allows (`IF NOT EXISTS`), so a migration
  that stopped halfway can be finished.

## Hand steps

A tool that generates from the model can't write these; they go in `expected` as hand steps:

- **Filling a new column on existing rows**, before it becomes NOT NULL.
- **A rename.** Many tools read a renamed field as a drop and an add, which loses the data: the
  hand step renames it in place.
- **Building an index without locking the table** (on Postgres, `CREATE INDEX CONCURRENTLY`). It
  can't run inside a transaction, so it's the only statement in its migration when the tool runs
  each migration in one.
- **Moving data between tables or columns.**

Where each tool takes them: Prisma, by editing `migration.sql` after `--create-only` and before it's
applied; Drizzle, a `--custom` migration; Django, a `RunSQL` or `RunPython` operation; EF Core,
`migrationBuilder.Sql`.

## How build-full puts it live

For each staged folder, in `NN` order, when it runs the `layer: migration` task:

- **From the model.** Apply `model.patch` to the model file; a patch that no longer applies
  stops the task (the model changed since: re-run data-model-full). Run the tool's generate
  command from the map (e.g. `prisma migrate dev --create-only --name <name>`). Compare what it
  generated with `expected`: the same tables, columns, types, constraints and indexes; the tool's
  own names and layout may differ. A real difference stops the task and is reported. Add the hand
  steps, and put `down.sql` where the repo keeps undo scripts, else next to the migration.
- **You write it.** Copy it into the real migrations folder as it is, with the next free number or
  a fresh timestamp (Alembic: `down_revision` = the current head).

Then apply it and undo it on a throwaway database; the feature's tests run against the result.
The staged folder stays as the design record and isn't edited after that.
