# Constraints

## Platform and scope

- The plugin targets Rex on macOS.
- The plugin supports the editor list declared in `lua/rex_open_in.lua`.
- Editor availability is checked each time the picker opens.
- The plugin does not install editors.

## Interaction

- The action key binding defaults to `cmd+shift+o` and can be overridden with
  the plugin's `key` option.
- The action requires a focused Rex terminal whose foreground process exposes
  a working directory.
- GUI editors launch as detached processes.
- Terminal editors open in a new Rex window.
