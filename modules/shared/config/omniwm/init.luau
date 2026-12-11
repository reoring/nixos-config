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

-- Per-workspace layout cycle, like Omarchy's Super+Alt+L on tpx1/tp
-- (omarchy-hyprland-workspace-layout-toggle back): Dwindle -> Floating -> Niri
-- -> Dwindle. Left Option + Command sits where Super + Alt does.
--
-- Floating is this script's mode: windows on a floating workspace float like a
-- plain macOS desktop, including ones that open or move there later. Leaving
-- the mode, or the workspace, tiles again the windows this script floated;
-- windows that float for other reasons (dialogs, app rules) stay floating.
local FLOATING_WORKSPACES_KEY = "floatws.workspaces" -- workspace names, kept across restarts
local FLOATED_KEY = "floatws.ids" -- window IDs floated here; valid while OmniWM runs

local function floatingWorkspaces(): { string }
    return wm.store.get(FLOATING_WORKSPACES_KEY) or {}
end

local function isFloatingWorkspace(name: string?): boolean
    return name ~= nil and table.find(floatingWorkspaces(), name) ~= nil
end

local function setFloatingWorkspace(name: string, floating: boolean)
    local names = floatingWorkspaces()
    local index = table.find(names, name)
    if floating and not index then
        table.insert(names, name)
    elseif not floating and index then
        table.remove(names, index)
    end
    wm.store.set(FLOATING_WORKSPACES_KEY, names)
end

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

local function tileWindow(row: ConfigWindowRow)
    if forgetWindow(row.id) and row.floating then
        wm.dispatch("window", "toggle-floating", row.id)
    end
end

wm.keymap.set("Left Option+Command+L", function(ctx: ConfigContext)
    local name = ctx.workspace
    if not name then return end
    local next: string
    if isFloatingWorkspace(name) then
        setFloatingWorkspace(name, false)
        for _, row in ctx.workspaceWindows or {} do tileWindow(row) end
        if ctx.layout ~= "niri" then wm.dispatch(wm.cmd.setWorkspaceLayout("niri")) end
        next = "Niri"
    elseif ctx.layout == "dwindle" then
        setFloatingWorkspace(name, true)
        for _, row in ctx.workspaceWindows or {} do floatWindow(row) end
        next = "Floating"
    else
        wm.dispatch(wm.cmd.setWorkspaceLayout("dwindle"))
        next = "Dwindle"
    end
    wm.notify("Workspace " .. name .. ": " .. next)
end, { reads = { "workspaceWindows" } })

wm.on("window.open", function(e: ConfigWindowEdge)
    if not isFloatingWorkspace(e.workspaceName) then return end
    local row = findWindow(e.windows, e.id)
    if row then floatWindow(row) end
end, { reads = { "windows" } })

wm.on("window.move_to_workspace", function(e: ConfigWindowEdge)
    local row = findWindow(e.windows, e.id)
    if not row then return end
    if isFloatingWorkspace(e.workspaceName) then
        floatWindow(row)
    elseif isFloatingWorkspace(e.previousWorkspaceName) then
        tileWindow(row)
    end
end, { reads = { "windows" } })

wm.on("window.close", function(e: ConfigWindowEdge)
    forgetWindow(e.id)
end)

-- Windows that are tiled on a floating workspace when it is shown, such as
-- ones restored after OmniWM restarts, float again.
wm.on("workspace.active", function(e: ConfigWorkspaceEvent)
    if not isFloatingWorkspace(e.name) then return end
    for _, row in e.windows or {} do
        if row.workspace == e.name then floatWindow(row) end
    end
end, { reads = { "windows" } })
