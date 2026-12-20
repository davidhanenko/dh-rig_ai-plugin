# Finding the commands

Four commands: **unit tests**, **integration tests**, **lint**, **type check**. Each is found on
its own, in this order; the first hit wins. Found once per run and printed in the banner.

1. **The settings:** a non-empty `cmd_test_unit`, `cmd_test_integration`, `cmd_lint` or
   `cmd_vet` in `.claude/dh-rig.local.md`.
2. **The test plan:** `docs/features/<slug>/test-plan.md` "Test setup in this repo", the runner
   and command per kind of test, found by tests-full for this feature.
3. **The architecture map:** `test_cmd` and `lint_cmd` in `docs/architecture.md`'s frontmatter,
   and its `## Conventions` Tests line. `""` means unknown: go on. In a module, its own map's keys
   first, then each parent's.
4. **The repo's own scripts:** a `Makefile`, `package.json` scripts (run with the package manager
   its lockfile shows), a `justfile`, `Taskfile`, or the like. Names like `test`, `test:unit`,
   `test:integration`, `lint`, `typecheck`, `vet`, `check`. A script wins over a bare tool,
   because it carries the repo's flags and setup.
5. **The language's usual command,** from its manifest: `go.mod` → `go test ./...` and
   `go vet ./...`; `Cargo.toml` → `cargo test` and `cargo clippy`; `pyproject.toml` → `pytest`,
   plus `ruff` or `mypy` when configured; `pom.xml` / `build.gradle` → `mvn test` / `gradle test`;
   `*.csproj` → `dotnet test`; `Gemfile` → `bundle exec rspec`; `composer.json` →
   `vendor/bin/phpunit`. Lint and type check only when the repo configures a tool for them.
   `package.json` (Node, Deno, Bun) has no usual command: several runners exist and only a script
   or a configured runner says which one the repo uses, so without one it's nothing found.
6. **Nothing found:** ask for the command, and point to `/dh-rig:config-proj` to keep it as a
   `cmd_*` key. Headless → the run stops with the gap named.

Never make one up: not from the language alone, a runner the repo doesn't configure, or tests
deleted in the history. A guessed command picks the repo's test setup for it.

## Integration tests

Run with the repo's own integration command when there is one. "Available" means what that setup
needs is there: when it starts containers (Docker Compose, testcontainers, a `docker` step in the
script), check that a Docker daemon answers (`docker info`); otherwise it's available as found.

`require_integration` then decides:

- `auto`: run it when available; otherwise mark it **NON-red** (not run) with the reason, never
  passed;
- `always`: not available → stop before the first task;
- `never`: skip it.

## When one is missing

- **Unit tests:** stop, since test first needs a runner. When the test plan has an open point for
  the missing setup, name it; otherwise say what's missing.
- **Lint or type check:** skip that check with one line; it isn't a failure.
- **Integration:** per `require_integration` above.

Detection only reads: it never installs a tool.
