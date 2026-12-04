local EDITORS = {
  { id = "android-studio", title = "Android Studio", command = "studio", bundle = "Android Studio.app" },
  { id = "cursor", title = "Cursor", command = "cursor", args = { "-n" }, bundle = "Cursor.app" },
  { id = "helix", title = "Helix", command = "hx", kind = "terminal" },
  { id = "intellij-idea", title = "IntelliJ IDEA", command = "idea", bundle = "IntelliJ IDEA.app" },
  { id = "neovim", title = "Neovim", command = "nvim", kind = "terminal" },
  { id = "pycharm", title = "PyCharm", command = "pycharm", bundle = "PyCharm.app" },
  { id = "vim", title = "Vim", command = "vim", kind = "terminal" },
  { id = "vscode", title = "Visual Studio Code", command = "code", args = { "-n" }, bundle = "Visual Studio Code.app" },
  { id = "webstorm", title = "WebStorm", command = "webstorm", bundle = "WebStorm.app" },
  { id = "windsurf", title = "Windsurf", command = "windsurf", args = { "-n" }, bundle = "Windsurf.app" },
  { id = "zed", title = "Zed", command = "zed", args = { "-n" }, bundle = "Zed.app" },
}

local function app_bundle_path(bundle)
  local candidates = { "/Applications/" .. bundle }
  local home = os.getenv("HOME")
  if home then
    candidates[#candidates + 1] = home .. "/Applications/" .. bundle
  end

  for _, path in ipairs(candidates) do
    local info = io.open(path .. "/Contents/Info.plist", "r")
    if info then
      info:close()
      return path
    end
  end

  return nil
end

local function command_candidates(command)
  local candidates = { command }
  local prefixes = {
    "/opt/homebrew/bin/",
    "/usr/local/bin/",
    "/opt/local/bin/",
  }
  local home = os.getenv("HOME")
  if home then
    prefixes[#prefixes + 1] = home .. "/.cargo/bin/"
    prefixes[#prefixes + 1] = home .. "/.local/bin/"
  end

  for _, prefix in ipairs(prefixes) do
    candidates[#candidates + 1] = prefix .. command
  end
  return candidates
end

local function executable_path(editor)
  for _, command in ipairs(command_candidates(editor.command)) do
    local result = rex.exec({ command, "--version" }, {
      timeout = 2,
      stdout = false,
      stderr = false,
    })

    if result and result.ok then
      return command
    end
  end
  return nil
end

local function detect_editor(editor)
  local command = executable_path(editor)
  if command then
    return { editor = editor, source = "CLI", command = command }
  end

  if editor.bundle then
    local path = app_bundle_path(editor.bundle)
    if path then
      return { editor = editor, source = "Application", app_path = path }
    end
  end

  return nil
end

local function available_editors()
  local available = {}
  for _, editor in ipairs(EDITORS) do
    local found = detect_editor(editor)
    if found then
      available[#available + 1] = found
    end
  end
  return available
end

local function current_directory(ctx)
  if not ctx or not ctx.session_id or not ctx.block_id then
    error("Open In requires a focused Rex terminal", 0)
  end

  local process, err = rex.call("block.method", {
    session_id = ctx.session_id,
    block_id = ctx.block_id,
    method = "process",
    args = {},
  })
  if not process then
    error("Could not read the focused terminal: " .. tostring(err), 0)
  end

  local cwd = process.foreground and process.foreground.cwd
  if not cwd or cwd == "" then
    error("Could not read the focused terminal's working directory", 0)
  end
  return cwd
end

local function open_terminal_editor(found, cwd, ctx)
  local editor = found.editor
  local window, err = rex.session.new_window({
    window_label = editor.title,
    layout = rex.layout.block({
      flavor = "com.superlogical.terminal.shell",
      options = {
        command = { found.command, "." },
        cwd = cwd,
        exit = { on_completion = true },
      },
    }),
  })

  if not window then
    error("Could not open " .. editor.title .. " in Rex: " .. tostring(err), 0)
  end

  rex.client.queue("session.select", {
    session_id = ctx.session_id,
    window_id = window.window_id,
  })
end

local function open_gui_editor(found, cwd)
  local argv
  if found.source == "Application" then
    argv = { "open", "-n", "-a", found.app_path, cwd }
  else
    argv = { found.command }
    for _, arg in ipairs(found.editor.args or {}) do
      argv[#argv + 1] = arg
    end
    argv[#argv + 1] = cwd
  end

  local handle, err = rex.exec.start(argv, {
    cwd = cwd,
    detach = true,
    stdout = false,
    stderr = false,
  })
  if not handle then
    error("Could not start " .. found.editor.title .. ": " .. tostring(err), 0)
  end
end

local function run(ctx)
  local cwd = current_directory(ctx)
  local available = available_editors()
  if #available == 0 then
    error("No supported editors were found", 0)
  end

  local items = {}
  local by_id = {}
  for _, found in ipairs(available) do
    local editor = found.editor
    items[#items + 1] = {
      id = editor.id,
      title = editor.title,
    }
    by_id[editor.id] = found
  end

  local selected, reason, detail = rex.ui.pick({
    title = "Open current directory in",
    placeholder = "Filter editors",
    items = items,
  })
  if selected == nil then
    if reason == "cancelled" then
      return
    end
    if reason then
      error("Editor picker " .. reason .. ": " .. tostring(detail or "no details"), 0)
    end
    return
  end

  local found = by_id[selected]
  if not found then
    error("The picker returned an unknown editor", 0)
  end

  if found.editor.kind == "terminal" then
    open_terminal_editor(found, cwd, ctx)
  else
    open_gui_editor(found, cwd)
  end
end

local M = {}

function M.setup(opts)
  local key = (opts and opts.key) or "cmd+shift+o"

  rex.action({
    name = "rex_open_in",
    title = "Open current directory in editor",
    description = "Choose an installed editor for the focused terminal's directory",
    run = run,
  })
  rex.bind(key, "rex_open_in")
end

return M
