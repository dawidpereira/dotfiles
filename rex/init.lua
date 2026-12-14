-- Add sequences without removing the client's defaults.
local function bind(key, action, args)
  rex.bind("ctrl+b>" .. key, action, args or {})
end

for key, action in pairs({
  v = "pane.split.right", s = "pane.split.down", ["shift+\\"] = "pane.split.down",
  h = "pane.focus.left", j = "pane.focus.down",
  k = "pane.focus.up", l = "pane.focus.right",
  z = "pane.zoom", c = "pane.close", m = "pane.copy_mode.enter",
  t = "pane.new_floating", ["shift+k"] = "com.superlogical.terminal.clear",
  ["ctrl+c"] = "client.tab.new", r = "client.tab.rename",
  ["shift+h"] = "client.tab.previous", ["shift+l"] = "client.tab.next",
  ["shift+,"] = "client.tab.move.backward", ["shift+."] = "client.tab.move.forward",
  ["ctrl+a"] = "client.navigate.back",
  w = "pane.go_to", ["ctrl+w"] = "pane.go_to", ["shift+'"] = "pane.go_to",
  n = "session.new", ["shift+r"] = "session.rename",
  o = "session.switch", ["shift+o"] = "session.switch", ["shift+s"] = "session.switch",
  ["shift+f"] = "client.palette.toggle", ["shift+;"] = "client.palette.toggle",
}) do
  bind(key, action)
end

for i = 1, 9 do
  bind(tostring(i), "client.tab.goto", { index = i })
end
bind("0", "client.tab.goto", { index = -1 })
for key, direction in pairs({ [","]="left", ["."]="right", ["-"]="down", ["="]="up" }) do
  bind(key, "pane.resize", { direction = direction, amount = 10 })
end

-- Local shortcut. The global shortcut is recorded in Quick Terminal settings.
rex.bind("ctrl+cmd+/", "client.quick_terminal.toggle")
bind("ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- Apply local Mac preferences from the keyboard, even with Remote Control off.
bind("a>d", "client.setting.interface.appearance.scheme", { value = "dark" })
bind("a>m", "client.theme.import", { path = os.getenv("HOME") .. "/.config/rex/Catppuccin Mocha" })
bind("a>f", "client.setting.terminal.typography.size", { value = 19 })
bind("a>o", "client.setting.terminal.keyboard.option", { value = "sends_alt" })
bind("a>h", "client.setting.interface.toolbar.auto_hide_toolbar", { value = "on_hover" })

-- Pass navigation through to Neovim (and nested tmux). Neovim handles
-- its own splits and calls rex focus only when it reaches an outer edge.
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+" .. key, function(ctx)
    if not ctx.block_id or not ctx.session_id then return false end
    local processes = rex.block.call("com.superlogical.terminal", "process", {
      block_id = ctx.block_id,
    })
    local fg = processes and processes.foreground
    if not fg or not fg.name or fg.name == "nvim" or fg.name == "tmux" then
      return false
    end
    local result = rex.call("session.focus_direction", {
      session_id = ctx.session_id, direction = direction, wrap = false,
    })
    return result ~= nil
  end)
end
