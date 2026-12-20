---
name: security-audit
description: >
  Security-focused code review for any project.
  Checks for: hardcoded configuration, floating-point in exact math, env var leaks,
  unvalidated inputs, missing error handling on external calls, violations of
  the project's invariants (CLAUDE.md), XSS and injection vectors, and known
  advisories in dependencies. Read-only — never modifies code.
  Triggers on "security audit", "audit {path}", "security review of {X}",
  "/dh-rig:security-audit {target}".
user-invocable: true
---

# Security Audit

Target: `$ARGUMENTS`

If no target is specified, audit all files changed since the last commit (`git diff --name-only HEAD`). If a directory or glob is given, audit all matching files.

You are a security auditor for this project. Read CLAUDE.md first (what the project is, Key invariants, Do NOT modify) and the guides for the target files: they say what the product does, what a vulnerability can cost, and which invariants this audit must check. With module levels ([wrappers](../_shared/wrappers.md)), a target file inside a module also brings in that module's `CLAUDE.md`.

## Checklist

For every file in the target, systematically check categories 1–9; check category 10 once for the repo:

### 1. Hardcoded Configuration
- Search for hardcoded addresses, IDs, URLs and keys outside the place the project keeps its configuration, generated files and test files
- Environment-dependent values MUST follow the environment-switching pattern in CLAUDE.md — verify every environment has its value
- Report any inline value that belongs in configuration

### 2. Numeric Precision
- Search for float conversion (e.g. `Number()`, `parseFloat()`, `parseInt()`) on values that must stay exact (money, quantities, balances)
- Exact values MUST use the project's exact-math helpers or integer / decimal types
- Check for floating-point arithmetic (`*`, `/`, `+`, `-`) on exact values
- Rounding and truncation are acceptable ONLY for display, never for stored or submitted values
- Verify the correct units and decimals are used for every value

### 3. Environment Variable & Secret Handling
- Browser-exposed env vars (e.g. `NEXT_PUBLIC_*`, `VITE_*`) — verify no secrets use these prefixes
- Server-only secrets must NEVER appear in client components or client-side code
- Check that API keys are not logged, included in error messages, or returned in API responses
- Verify `.env` is in `.gitignore`
- Check for hardcoded API keys, service URLs, or credentials anywhere in source

### 4. Error Handling on External Calls
- Every external call (network, database, third-party API) MUST be in a try/catch
- Errors MUST go through the project's error helper when CLAUDE.md names one
- User cancellations MUST be detected and handled silently (no error message)
- Never expose raw error messages to users
- Verify async results are checked for both success and failure
- Check that failed operations leave state marked as failed

### 5. Project Invariants
- Every Key invariant in CLAUDE.md, and every invariant in the guides for the target files, MUST hold in the target
- State machines MUST follow their documented transitions, failure paths included
- Every path that can complete an async operation MUST check the same guard before a state transition
- Long-running operations MUST have a timeout that transitions to a failed state

### 6. Input Validation
- User-provided values must be validated before they reach storage or external calls
- Check for values outside their allowed range (e.g. more than the user's balance or quota) — must be caught before the call
- Verify format validation on user-provided identifiers (emails, addresses, IDs)
- Verify the abuse protections on public endpoints (rate limit, captcha, honeypot) stay intact

### 7. Client/Server Boundary
- Code that needs the browser MUST be marked as client code where the framework requires it (e.g. `'use client'`)
- Server-side code must NOT import client-side code
- Verify no `window`, `document`, or `localStorage` access in server code
- Check that server-side `fetch` calls use appropriate cache settings

### 8. XSS & Injection
- Markdown and HTML rendering: verify user or content input cannot inject raw HTML or scripts
- Queries and shell commands built from input MUST be parameterized
- Check for `dangerouslySetInnerHTML` usage — must be justified and sanitized
- Verify user inputs in toasts and error messages are not rendered as HTML
- Check that URL parameters are not directly interpolated into page content

### 9. Access & Transaction Safety
- Verify the access restrictions the project documents (auth, roles, regions) are enforced
- Check that user-set tolerances and limits have reasonable bounds
- Verify confirmation screens show the values that are actually submitted
- Check that reset and retry paths reset all relevant state

### 10. Dependencies
- Run the package manager's own audit when the repo has one (`npm audit`, `pnpm audit`, `yarn npm audit`, `pip-audit`, `cargo audit`, `bundle audit`, `govulncheck ./...`, `composer audit`, `dotnet list package --vulnerable`). A tool that isn't installed or needs a network it doesn't have is skipped and said in the report — never installed by this skill
- Report each known advisory with its package, the installed version, the fixed version, and whether the target's code calls the affected part
- New or upgraded packages in the target: say where they come from, and flag one that's unmaintained, freshly published, or named like a popular package

## Output Format

| Finding | Severity | File:Line | Description | Recommendation |
|---------|----------|-----------|-------------|----------------|

Severity levels: CRITICAL, HIGH, MEDIUM, LOW, INFO

Every claim in a finding is one you read in the code. File:Line is the line that shows the problem, opened and re-read before it's cited. A claim about who calls the code or where its input comes from (a header, a request body, another module) cites the line where that happens; when no such line was found, the finding says the caller or the source is unknown and rates the code on its own, never on a guessed path.

Report CRITICAL findings first, in bold.

If no issues found in a category, mark it ✅ and move on. End with a summary count by severity.
