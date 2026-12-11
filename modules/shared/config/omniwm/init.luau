--!strict
-- Hyprland-style workspace grid, mirroring tpx1 (Omarchy hey-omarchy-bindings.lua).
--
-- Karabiner turns Right Command into Hyper = Control+Option+Command (no Shift),
-- like keyd's `rightalt = layer(hyper)` on tpx1. Adding Shift moves the focused
-- window there and follows it.
--
--   Q W E R T   ->  1  2  3  4  5
--   A S D F G   ->  6  7  8  9 10
--   Z X C V B   -> 11 12 13 14 15
--   Y U I O P   -> 16 17 18 19 20,  ; -> 25
--   1 2 ... 0   -> parking 99 98 ... 90 on the non-main display,
--                  or 11 ... 20 on the main display when only one is connected
-- H/J/K/L stay free.
local wm = omniwm

local HYPER = "Control+Option+Command+"
local HYPER_SHIFT = "Control+Option+Shift+Command+"

local function moveAndFollow(workspace: number)
    return function(ctx: ConfigContext)
        local id = ctx.windowId
        if not id then return end
        wm.dispatch("window", "move-to-workspace", id, workspace)
        wm.dispatch("window", "focus", id)
    end
end

local function bindWorkspace(key: string, workspace: number)
    wm.keymap.set(HYPER .. key, wm.cmd.switchWorkspace(workspace))
    wm.keymap.set(HYPER_SHIFT .. key, moveAndFollow(workspace))
end

local gridKeys = {
    "Q", "W", "E", "R", "T",
    "A", "S", "D", "F", "G",
    "Z", "X", "C", "V", "B",
    "Y", "U", "I", "O", "P",
}
for workspace, key in gridKeys do
    bindWorkspace(key, workspace)
end
bindWorkspace("Semicolon", 25)

-- Parking: workspaces 90-99 live on the Secondary display (settings.luau).
local function parkingTarget(ctx: ConfigContext, parked: number, fallback: number): number?
    local monitors = ctx.monitors
    if not monitors then return nil end
    return if #monitors >= 2 then parked else fallback
end

local numberKeys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" }
for index, key in numberKeys do
    local parked, fallback = 100 - index, 10 + index
    wm.keymap.set(HYPER .. key, function(ctx: ConfigContext)
        local target = parkingTarget(ctx, parked, fallback)
        if target then wm.dispatch(wm.cmd.switchWorkspace(target)) end
    end, { reads = { "monitors" } })
    wm.keymap.set(HYPER_SHIFT .. key, function(ctx: ConfigContext)
        local id, target = ctx.windowId, parkingTarget(ctx, parked, fallback)
        if not id or not target then return end
        wm.dispatch("window", "move-to-workspace", id, target)
        wm.dispatch("window", "focus", id)
    end, { reads = { "monitors" } })
end

-- Hyper + M: workspace bar (reveals the macOS menu bar).
wm.keymap.set(HYPER .. "M", wm.cmd.toggleWorkspaceBar())

-- Left Option + H/J/K/L moves focus, like Super + H/J/K/L on tpx1. The Mistel
-- swap puts Option on the physical Win key, where Super sits on tpx1.
wm.keymap.set("Left Option+H", wm.cmd.focus("left"))
wm.keymap.set("Left Option+J", wm.cmd.focus("down"))
wm.keymap.set("Left Option+K", wm.cmd.focus("up"))
wm.keymap.set("Left Option+L", wm.cmd.focus("right"))

-- Floating desktop: windows on workspace 25 (Hyper + ;) float like a plain
-- macOS desktop. A window that leaves it is tiled again if this script floated
-- it; windows that float for other reasons (dialogs, app rules) stay floating.
local FLOAT_WORKSPACE = "25"
local FLOATED_KEY = "floatws.ids" -- window IDs floated here; valid while OmniWM runs

local function floatedIds(): { string }
    return wm.store.get(FLOATED_KEY) or {}
end

local function findWindow(rows: { ConfigWindowRow }?, id: string): ConfigWindowRow?
    for _, row in rows or {} do
        if row.id == id then return row end
    end
    return nil
end

local function floatWindow(row: ConfigWindowRow)
    if row.floating or row.minimized or row.fullscreen then return end
    wm.dispatch("window", "toggle-floating", row.id)
    local ids = floatedIds()
    if not table.find(ids, row.id) then
        table.insert(ids, row.id)
        while #ids > 64 do table.remove(ids, 1) end
        wm.store.set(FLOATED_KEY, ids)
    end
end

local function forgetWindow(id: string): boolean
    local ids = floatedIds()
    local index = table.find(ids, id)
    if not index then return false end
    table.remove(ids, index)
    wm.store.set(FLOATED_KEY, ids)
    return true
end

wm.on("window.open", function(e: ConfigWindowEdge)
    local row = findWindow(e.windows, e.id)
    if row then floatWindow(row) end
end, { filter = { workspace = FLOAT_WORKSPACE }, reads = { "windows" } })

-- The workspace filter matches the destination only, so leaving is checked here.
wm.on("window.move_to_workspace", function(e: ConfigWindowEdge)
    local row = findWindow(e.windows, e.id)
    if not row then return end
    if e.workspaceName == FLOAT_WORKSPACE then
        floatWindow(row)
    elseif e.previousWorkspaceName == FLOAT_WORKSPACE and forgetWindow(e.id) and row.floating then
        wm.dispatch("window", "toggle-floating", e.id)
    end
end, { reads = { "windows" } })

wm.on("window.close", function(e: ConfigWindowEdge)
    forgetWindow(e.id)
end)

-- Windows already on the workspace (opened before this script loaded) float
-- when it is shown.
wm.on("workspace.active", function(e: ConfigWorkspaceEvent)
    for _, row in e.windows or {} do
        if row.workspace == FLOAT_WORKSPACE then floatWindow(row) end
    end
end, { filter = { workspace = FLOAT_WORKSPACE }, reads = { "windows" } })
