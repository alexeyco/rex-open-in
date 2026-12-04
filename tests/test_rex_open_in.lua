local function equal(actual, expected, message)
  assert(actual == expected, (message or "values differ") .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
end

local function setup(options, plugin_options)
  local calls = {
    probes = {},
    starts = {},
    windows = {},
    picks = {},
    queued = {},
  }

  local rex = {
    action = function(action)
      calls.action = action
    end,
    bind = function(key, action)
      calls.binding = { key = key, action = action }
    end,
    call = function(method, args)
      equal(method, "block.method", "cwd lookup method")
      calls.cwd_args = args
      return { foreground = { cwd = "/work/project" } }
    end,
    exec = setmetatable({
      start = function(argv, opts)
        calls.starts[#calls.starts + 1] = { argv = argv, opts = opts }
        return { pid = 42 }
      end,
    }, {
      __call = function(_, argv, opts)
        calls.probes[#calls.probes + 1] = { argv = argv, opts = opts }
        if options.available[argv[1]] then
          return { ok = true }
        end
        return nil, "not found"
      end,
    }),
    ui = {
      pick = function(spec)
        calls.picks[#calls.picks + 1] = spec
        return options.selection, options.reason, options.detail
      end,
    },
    session = {
      new_window = function(spec)
        calls.windows[#calls.windows + 1] = spec
        return { window_id = "window:1" }
      end,
    },
    layout = {
      block = function(spec)
        return spec
      end,
    },
    client = {
      queue = function(action, args)
        calls.queued[#calls.queued + 1] = { action = action, args = args }
      end,
    },
  }

  _G.rex = rex
  dofile("lua/rex_open_in.lua").setup(plugin_options)

  local function run()
    local original_open = io.open
    io.open = function(path)
      if options.bundles and options.bundles[path] then
        return { close = function() end }
      end
      return nil, "not found"
    end

    local result = { pcall(calls.action.run, { session_id = "session:1", block_id = "block:1" }, {}) }
    io.open = original_open
    return unpack(result)
  end

  return calls, run
end

local function test_overrides_key_binding()
  local calls = setup({ available = {} }, { key = "cmd+shift+p" })
  equal(calls.binding.key, "cmd+shift+p", "configured key binding")
  equal(calls.binding.action, "rex_open_in", "configured bound action")
end

local function item_ids(items)
  local ids = {}
  for _, item in ipairs(items) do
    ids[#ids + 1] = item.id
  end
  return ids
end

local function test_filters_available_editors_and_opens_terminal_editor()
  local calls, run = setup({
    available = { code = true, nvim = true },
    selection = "neovim",
  })

  local ok, err = run()
  assert(ok, err)
  equal(calls.binding.key, "cmd+shift+o", "default key binding")
  equal(calls.binding.action, "rex_open_in", "bound action")
  equal(calls.action.name, "rex_open_in", "registered action")
  equal(calls.picks[1].title, "Open current directory in", "picker title")
  equal(table.concat(item_ids(calls.picks[1].items), ","), "neovim,vscode", "available picker entries")
  equal(calls.cwd_args.session_id, "session:1", "cwd lookup session")
  equal(calls.cwd_args.block_id, "block:1", "cwd lookup block")
  equal(#calls.starts, 0, "GUI launch count")
  equal(#calls.windows, 1, "terminal editor window count")

  local block = calls.windows[1].layout
  equal(block.options.cwd, "/work/project", "terminal editor cwd")
  equal(block.options.command[1], "nvim", "terminal editor command")
  equal(block.options.command[2], ".", "terminal editor path")
  equal(calls.queued[1].action, "session.select", "focus action")
  equal(calls.queued[1].args.session_id, "session:1", "focus session")
  equal(calls.queued[1].args.window_id, "window:1", "focus window")
end

local function test_finds_helix_outside_the_rex_server_path()
  local calls, run = setup({
    available = { ["/usr/local/bin/hx"] = true },
    selection = "helix",
  })

  local ok, err = run()
  assert(ok, err)
  equal(table.concat(item_ids(calls.picks[1].items), ","), "helix", "Helix picker entry")
  equal(calls.windows[1].layout.options.command[1], "/usr/local/bin/hx", "Helix executable path")
end

local function test_opens_gui_editor_as_a_detached_process()
  local calls, run = setup({
    available = { code = true },
    selection = "vscode",
  })

  local ok, err = run()
  assert(ok, err)
  equal(#calls.starts, 1, "GUI process count")
  equal(table.concat(calls.starts[1].argv, " "), "code -n /work/project", "GUI argv")
  equal(calls.starts[1].opts.cwd, "/work/project", "GUI cwd")
  equal(calls.starts[1].opts.detach, true, "GUI process detach")
end

local function test_detects_and_opens_a_gui_app_bundle_without_its_cli()
  local calls, run = setup({
    available = {},
    bundles = {
      ["/Applications/Visual Studio Code.app/Contents/Info.plist"] = true,
    },
    selection = "vscode",
  })

  local ok, err = run()
  assert(ok, err)
  equal(table.concat(item_ids(calls.picks[1].items), ","), "vscode", "app bundle picker entry")
  equal(
    table.concat(calls.starts[1].argv, " "),
    "open -n -a /Applications/Visual Studio Code.app /work/project",
    "app bundle argv"
  )
end

local function test_cancel_does_not_launch_an_editor()
  local calls, run = setup({
    available = { code = true },
    reason = "cancelled",
  })

  local ok, err = run()
  assert(ok, err)
  equal(#calls.starts, 0, "GUI launch after cancel")
  equal(#calls.windows, 0, "terminal launch after cancel")
end

local function test_reports_when_no_editor_is_available()
  local _, run = setup({ available = {} })
  local ok, err = run()
  equal(ok, false, "empty catalog result")
  assert(string.find(err, "No supported editors were found", 1, true), err)
end

test_filters_available_editors_and_opens_terminal_editor()
test_overrides_key_binding()
test_finds_helix_outside_the_rex_server_path()
test_opens_gui_editor_as_a_detached_process()
test_detects_and_opens_a_gui_app_bundle_without_its_cli()
test_cancel_does_not_launch_an_editor()
test_reports_when_no_editor_is_available()

print("Lua editor picker tests passed")
