# Contributing

Contributions are welcome. Keep changes focused and describe the behavior they add or fix.

## Setup

Install Lua 5.1 and make sure `lua` and `luac` are available on your `PATH`. The project currently uses only the Lua standard library.

## Checks

Run these commands from the repository root before opening a pull request:

```sh
luac -p lua/rex_open_in.lua tests/test_rex_open_in.lua
lua tests/test_rex_open_in.lua
```

## Commits and branches

- Write commit subjects as one-line English sentences in the first person and past tense, such as `Added the editor picker` or `Fixed editor detection`. Do not add a `type(scope):` prefix or a period at the end.
- Leave the commit body empty.
- Name branches `type/short-description` in lowercase kebab-case. Use `feat`, `fix`, `docs`, `refactor`, `test`, or `chore` as the type, for example `feat/editor-picker` or `docs/setup`.
- Use the same style for pull request titles as for commit subjects.

## Pull requests

- Explain the user-visible change and how you checked it.
- Update the README and documentation when behavior or setup changes.
