# Design

`rex-open-in` is an Amber-managed Lua plugin loaded by Rex. Its `setup` function
registers one action and binds it to `cmd+shift+o` by default. Amber's `key`
option can override the binding.

## Action flow

The action reads the current directory from the focused terminal's foreground
process. On every invocation, it probes editor commands with `--version` using
Rex's `PATH` and common macOS tool directories. If a GUI editor command is
unavailable, it checks `/Applications` and `~/Applications` for its app bundle.
The picker contains only editors found by these checks.

After selection, the plugin starts GUI editors as detached processes. It opens
terminal editors in a new Rex window and selects that window.

## Module loading

The `rex_open_in` Lua module returns a table with a `setup` function, as Amber
expects. The editor discovery, picker, and launch flow stay in one module
because they form a small, cohesive feature.
