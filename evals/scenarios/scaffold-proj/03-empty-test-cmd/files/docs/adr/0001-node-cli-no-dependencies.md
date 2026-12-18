# ADR-0001: Node.js CLI with no dependencies

Status: Accepted
Date: 11/28/2026

## Context

tally is a small command-line tool for one user. The team only runs Node.

## Options

1. Node.js 20+, standard library only.
2. Node.js with a CLI framework (commander, yargs).

## Decision

Option 1: Node.js 20+, standard library only (`node:fs`, `node:test`).

## Consequences

- Nothing to install or audit; `npm test` runs on a bare Node.
- Argument parsing is written by hand; flags beyond `--help` cost more.
