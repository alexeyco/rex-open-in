# rex-open-in

A macOS Rex plugin that opens the focused terminal's current directory in an editor selected from Rex's picker.

## Editors

The picker is rebuilt each time it opens and lists editors that are available on the machine:

- Android Studio
- Cursor
- Helix
- IntelliJ IDEA
- Neovim
- PyCharm
- Vim
- Visual Studio Code
- WebStorm
- Windsurf
- Zed

The plugin checks editor commands with `--version` in Rex's `PATH` and common macOS tool directories. For GUI editors, it also checks `/Applications` and `~/Applications` for the app bundle when the command is unavailable. GUI editors launch as separate processes. Helix, Neovim, and Vim open in a new focused Rex window at the focused terminal's directory.

## Setup

Install [Amber](https://github.com/rawnly/amber) using its installation
instructions. Then load Amber and declare this plugin in your Rex configuration
file (`~/.config/rex/init.lua` by default). The path below is the default
location used by Amber's installer; use the path printed by Amber if you chose
a different installation method.

```lua
local amber = dofile(os.getenv("HOME") .. "/.local/share/rex/amber/amber.lua")

amber.setup({
  plugins = {
    { "alexeyco/rex-open-in", main = "rex_open_in" },
  },
})
```

Reload the configuration with `rex config reload`, then run `amber install` to
install the plugin. Amber records the installed revision in its lockfile. Run
`amber update alexeyco/rex-open-in` to update the plugin.
Press `cmd+shift+o` in a terminal to choose an editor. To invoke the shortcut
again after launching a GUI editor, focus Rex first. The plugin requires a Rex
client that supports `rex.ui.pick`.

## Development

Install Lua 5.1. Run the syntax check and tests from the repository root:

```sh
luac -p lua/rex_open_in.lua tests/test_rex_open_in.lua
lua tests/test_rex_open_in.lua
```

See the [behavior specifications](docs/spec/README.md), [design](docs/design.md),
[constraints](docs/constraints.md), and [glossary](docs/glossary.md).

## License

See [LICENSE](LICENSE).
