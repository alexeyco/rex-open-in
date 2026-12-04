# Contributing

Contributions are welcome. Keep changes focused and describe the behavior they add or fix.

## Setup

Install Docker. The project currently uses only the Lua standard library.

## Checks

Run both checks from the repository root before opening a pull request:

```sh
make check
make test
```

In the pull request's Verification section, mark each check only if it passed.
If a check fails, leave it unchecked and report the result.

## Commits and branches

- Write commit subjects as one-line English sentences in the first person and past tense, such as `Added the editor picker` or `Fixed editor detection`. Do not add a `type(scope):` prefix or a period at the end.
- Leave the commit body empty.
- Name branches `type/short-description` in lowercase kebab-case. Use `feat`, `fix`, `docs`, `refactor`, `test`, or `chore` as the type, for example `feat/editor-picker` or `docs/setup`.
- Use the same style for pull request titles as for commit subjects.

## Pull requests

- Explain the user-visible change and how you checked it.
- Update the README and documentation when behavior or setup changes.
