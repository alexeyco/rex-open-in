# rex-open-in

A [Rex](https://www.superlogical.com/rex) plugin that opens the focused terminal's current directory in an editor selected from Rex's picker.

## Editors

The picker is rebuilt each time it opens and lists editors that are available on the machine:

- [Android Studio](https://developer.android.com/studio)
- [Cursor](https://cursor.com)
- [Helix](https://helix-editor.com)
- [IntelliJ IDEA](https://www.jetbrains.com/idea/)
- [Neovim](https://neovim.io)
- [PyCharm](https://www.jetbrains.com/pycharm/)
- [Vim](https://www.vim.org)
- [Visual Studio Code](https://code.visualstudio.com)
- [WebStorm](https://www.jetbrains.com/webstorm/)
- [Windsurf](https://windsurf.com/editor)
- [Zed](https://zed.dev)

## Setup

Rex's plugin ecosystem is still young, so the recommended installation method
may change.

Install [Amber](https://github.com/rawnly/amber) using its installation
instructions. Then load Amber and declare this plugin in your Rex configuration
file (`~/.config/rex/init.lua` by default). The path below is the default
location used by Amber's installer; use the path printed by Amber if you chose
a different installation method.

```lua
local amber = dofile(os.getenv("HOME") .. "/.local/share/rex/amber/amber.lua")

amber.setup({
  plugins = {
    {
      "alexeyco/rex-open-in",
      main = "rex_open_in",
      opts = { key = "cmd+shift+p" }, -- Default: "cmd+shift+o"
    },
  },
})
```

Reload the configuration with `rex config reload`, then run `amber install` to
install the plugin. Amber records the installed revision in its lockfile. Run
`amber update alexeyco/rex-open-in` to update the plugin.
This example binds the picker to `cmd+shift+p`; omit `opts.key` to use the
default. To invoke the shortcut again after launching a GUI editor, focus Rex
first. The plugin requires a Rex client that supports `rex.ui.pick`.

## Documentation

See the [behavior specifications](docs/spec/README.md), [design](docs/design.md),
[constraints](docs/constraints.md), and [glossary](docs/glossary.md).

## License

See [LICENSE](LICENSE).
