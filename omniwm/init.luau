local wm = omniwm
local bind, cmd = wm.keymap.set, wm.cmd
local base = "Control+Option+Shift+"
local hyper = base .. "Command+"

-- Numeric IDs match settings.luau. K (31) is reserved for calendar rules.
local keys = "123456789ABCDEGIMNOPQRSTUVWXYZ"
for i = 1, #keys do
    local key = string.sub(keys, i, i)
    bind(base .. key, cmd.switchWorkspace("anywhere", i))
    bind(hyper .. key, cmd.moveToWorkspace(i))
end

for key, direction in pairs({ H = "left", J = "down", K = "up", L = "right" }) do
    bind(base .. key, cmd.focus(direction))
    bind(hyper .. key, cmd.move(direction))
end

bind(base .. "Tab", cmd.switchWorkspace("back-and-forth"))
bind(hyper .. "F", cmd.toggleFullscreen())
bind(hyper .. "Space", cmd.toggleOverview())
bind(hyper .. "-", cmd.resizeFocused("shrink"))
bind(hyper .. "=", cmd.resizeFocused("grow"))
bind(base .. "/", cmd.toggleSplit())
bind(base .. ",", cmd.toggleWorkspaceLayout())

local service = wm.keymap.mode("service", { oneShot = true })
bind(hyper .. ";", service)
bind("F", cmd.toggleFocusedWindowFloating(), { mode = "service" })
bind("R", cmd.balanceSizes(), { mode = "service" })

-- OmniWM accepts a direction, so derive it from the next display's center.
bind(hyper .. "Tab", function(ctx)
    local screens = ctx.monitors or {}
    if #screens < 2 or not ctx.workspace then return end
    -- The current display can differ from the workspace's source display.
    local source
    for _, workspace in ipairs(ctx.workspaces or {}) do
        if workspace.name == ctx.workspace then
            source = workspace
            break
        end
    end
    if not source or not source.monitor then return end
    for i, screen in ipairs(screens) do
        if screen.id == source.monitor then
            local a, b = screen.frame, screens[i % #screens + 1].frame
            if not a or not b then return end
            local dx = b.x - a.x + (b.width - a.width) / 2
            local dy = b.y - a.y + (b.height - a.height) / 2
            local direction = dy > 0 and "up" or "down"
            if math.abs(dx) >= math.abs(dy) then
                direction = dx > 0 and "right" or "left"
            end
            wm.dispatch("workspace", "move-to-monitor", { id = source.id }, direction, { force = true })
            return
        end
    end
end, { reads = { "workspaces", "monitors", "frames" }, label = "Move workspace to next display" })
