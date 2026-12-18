# Research: commander

Date: {{TODAY}}
Source: https://github.com/tj/commander.js
Installed version: 12.1.0

## Summary
commander parses a Node program's command line into options and arguments, and writes the help
and usage text.

## API Reference
- `program.argument(name, description?)`: a positional argument; `<name>` required, `[name]` optional.
- `program.option(flags, description?, default?)`: an option such as `-c, --column <index>`.
- `program.parse(argv?)`: parses `process.argv` by default.
- `program.opts()`: the parsed options; positional arguments are passed to `.action()`.

## Project Usage
Not used yet: csvsum.js reads `process.argv` itself (csvsum.js:4).

## Notes
- 12.x needs Node 18 or later.
