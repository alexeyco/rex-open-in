# Editor picker

## Purpose

Let the user open the focused Rex terminal's current directory in an available
editor.

## Global Constraints

Terms are in the [glossary](../glossary.md).

- The plugin targets Rex on macOS.
- Supported editors: Android Studio, Cursor, Helix, IntelliJ IDEA, Neovim,
  PyCharm, Vim, Visual Studio Code, WebStorm, Windsurf, Zed. Helix, Neovim, and
  Vim are terminal editors; the others are GUI editors.
- Editor availability is checked each time the picker opens.
- The plugin does not install editors.

- The action key binding defaults to `cmd+shift+o` and can be overridden with
  the plugin's `key` option.
- The action requires a focused Rex terminal whose foreground process exposes a
  working directory.
- GUI editors launch as detached processes.
- Terminal editors open in a new Rex window.

- The plugin is Amber-managed: its `setup` function registers the action.
- On every invocation, each editor command is probed with `--version` on Rex's
  `PATH` and in the common macOS tool directories; a GUI editor without a
  command is checked for its app bundle in `/Applications` and `~/Applications`.
  The picker contains only editors found by these checks.
- GUI editors start as detached processes; terminal editors open in a new Rex
  window, which the action then selects.

## Requirements

### Bind the action to one key

The plugin SHALL bind the action to `cmd+shift+o`, or to its `key` option when
one is configured.

#### No key option is configured

- **WHEN** no key option is configured
- **THEN** the action is bound to `cmd+shift+o`

#### A key option is configured

- **WHEN** the plugin is configured with a `key` option
- **THEN** the action is bound to that key

### Show the available editors

The plugin SHALL check which supported editors are available on every invocation
and show only those in the picker.

#### Show available editors

- **WHEN** the user invokes the `Open current directory in editor` action from a
  focused terminal
- **THEN** the plugin reads that terminal's current working directory
- **AND** it checks editor availability for this invocation
- **AND** it shows only available editors in the picker

#### No editor is available

- **WHEN** no supported editor is available
- **THEN** the plugin reports that no supported editors were found

#### Cancel the picker

- **WHEN** the user cancels the picker
- **THEN** the plugin does not launch an editor

### Open the directory in the chosen editor

The plugin SHALL open the focused terminal's current directory in the chosen
editor: a GUI editor opens as a separate application, a terminal editor in a new
Rex window.

#### Open a GUI editor

- **WHEN** the user selects an available GUI editor
- **THEN** the plugin opens the terminal's current directory in that editor

#### Open a terminal editor

- **WHEN** the user selects an available terminal editor
- **THEN** the plugin opens the terminal's current directory in a new Rex window
- **AND** the new window becomes selected
