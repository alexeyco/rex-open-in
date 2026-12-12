# rex-open-in

A Lua plugin for [Rex](https://www.superlogical.com/rex) that opens the focused
terminal's current directory in an editor picked from the Rex picker. Install
and usage live in [README.md](README.md), the contributor workflow in
[CONTRIBUTING.md](CONTRIBUTING.md), and the behavior contract in
[docs/spec/](docs/spec/index.md).

## Working in this repository

- Target Lua 5.1 and keep the plugin module under `lua/`.
- Consult the Rex documentation before adding integration code; do not invent
  Rex APIs.
- Keep editor command arguments as argv arrays and never build shell command
  strings from paths.
- Keep smoke tests under `tests/`.
- Write user-facing and repository documentation in English.
- `docs/spec/` is the behavior contract: record a behavior change in the spec in
  the same change as the code, and keep each requirement backed by a test.
- The `rex_open_in` module returns a table with a `setup` function, as Amber
  expects. Editor discovery, the picker, and the launch flow stay in one module
  on purpose: they form one small, cohesive feature.
- GUI editors are started as detached processes so they outlive the action;
  terminal editors open in a new Rex window, which the action selects.

## Checks

- Run `make check` before reporting a change as verified; CI runs the same
  target. It runs `make lint` (Lua 5.1 syntax), `make test` (editor picker
  scenarios), `make format-check` (Markdown formatting), and `make spec-check`
  (specification format). The Lua checks need Docker; they run through the
  `akorn/lua:5.1-alpine` image.

## Git boundaries

- Never stage, commit, or push unless the user explicitly asks for that action.
