# Agent instructions

This repository contains `rex-open-in`, a Lua plugin for Rex. Its action discovers available editors, shows them in a picker, and opens the focused terminal's working directory in the selected editor.

The Rex runtime uses Lua 5.1. Check the Rex documentation before adding integration code; do not invent Rex APIs. Keep editor command arguments as argv arrays and never build shell command strings from paths.

## Development

- Use Lua 5.1 and standard-library features unless the project adopts a dependency.
- Keep plugin code under `lua/` and smoke tests under `tests/`.
- Run `luac -p lua/rex_open_in.lua tests/test_rex_open_in.lua` and `lua tests/test_rex_open_in.lua` after Lua changes.
- Keep user-facing and repository documentation in English.
