# Editor picker

## Purpose

Let the user open the focused Rex terminal's current directory in an available
editor.

## Requirements

### Scenario: Use the default key binding

- WHEN no key option is configured
- THEN the action is bound to `cmd+shift+o`

### Scenario: Override the key binding

- WHEN the plugin is configured with a `key` option
- THEN the action is bound to that key

### Scenario: Show available editors

- WHEN the user invokes the `Open current directory in editor` action from a
  focused terminal
- THEN the plugin reads that terminal's current working directory
- AND it checks editor availability for this invocation
- AND it shows only available editors in the picker

### Scenario: Open a GUI editor

- WHEN the user selects an available GUI editor
- THEN the plugin opens the terminal's current directory in that editor

### Scenario: Open a terminal editor

- WHEN the user selects an available terminal editor
- THEN the plugin opens the terminal's current directory in a new Rex window
- AND the new window becomes selected

### Scenario: Cancel the picker

- WHEN the user cancels the picker
- THEN the plugin does not launch an editor

### Scenario: No editor is available

- WHEN no supported editor is available
- THEN the plugin reports that no supported editors were found
