-- Pause guide for RestedXP (local build, 1.0.0).
-- A guide with a single step and no coordinates: while it is the current guide, RestedXP shows
-- no waypoint arrow, no map pins and no route lines. RestedXP remembers it across /reload and
-- logout like any other guide. Your progress in the other guides is kept.
--
-- Pick it in the guide list: Pause > No guide (pause). Or type /rxpause: it switches to the pause
-- guide, and from the pause guide back to the last guide you followed.
--
-- A separate addon folder, so RestedXP updates don't touch it. When you change the guide text
-- below, raise #version too (RestedXP caches guides by version).

local ADDON = ...
local GROUP, NAME = "Pause", "No guide (pause)"

if type(RXPGuides) ~= "table" or type(RXPGuides.RegisterGuide) ~= "function" then return end

-- The step is a "+" line on purpose: RestedXP counts a step that only has ">>" text as done at
-- once and would move past it. A "+" line stays open until you tick it.
RXPGuides.RegisterGuide(GROUP, [[
#forever
#version 1
#name No guide (pause)

step
    +No guide active: no arrow, no map pins, no route lines. Right-click this window to pick a guide, or type /rxpause to go back to the last one.
]])

local function Say(msg)
    print("|cffcc3333RXP Pause:|r " .. msg)
end

local function IsPause(guide)
    return guide.group == GROUP and guide.name == NAME
end

-- The guide RestedXP shows right now, nil for its empty "pick a guide" state.
local function CurrentGuide()
    local guide = _G.RXP and _G.RXP.currentGuide
    if type(guide) == "table" and not guide.empty and guide.group and guide.name then
        return guide
    end
end

local function LoadGuide(group, name)
    local guide = _G.RXP.GetGuideTable(group, name)
    if not guide then return false end
    _G.RXP:LoadGuide(guide)
    local current = CurrentGuide()
    return current ~= nil and current.group == group and current.name == name
end

-- Remember the last real guide, however it was picked (guide list, /rxpause, next guide), so
-- /rxpause can go back to it.
local function RememberGuide()
    local db = _G.PauseGuide_RXPDB
    local current = CurrentGuide()
    if type(db) == "table" and current and not IsPause(current) then
        db.last = { group = current.group, name = current.name }
    end
end

local function TogglePause()
    local RXP = _G.RXP
    if type(RXP) ~= "table" or type(RXP.LoadGuide) ~= "function"
        or type(RXP.GetGuideTable) ~= "function" then
        Say("RestedXP is not loaded.")
        return
    end
    if InCombatLockdown() then
        Say("not in combat, try again afterwards.")
        return
    end

    local current = CurrentGuide()
    if current and IsPause(current) then
        local last = _G.PauseGuide_RXPDB and _G.PauseGuide_RXPDB.last
        if last and LoadGuide(last.group, last.name) then
            Say("back to " .. last.name .. ".")
        else
            Say("no last guide saved. Right-click the RestedXP window to pick one.")
        end
    else
        RememberGuide()
        if LoadGuide(GROUP, NAME) then
            Say("paused. Type /rxpause again to go back.")
        else
            Say("could not load the pause guide.")
        end
    end
end

SLASH_RXPAUSE1 = "/rxpause"
SlashCmdList.RXPAUSE = function()
    local ok, err = pcall(TogglePause)
    if not ok then Say("error: " .. tostring(err)) end
end

if type(_G.RXP) == "table" and type(_G.RXP.LoadGuide) == "function" then
    hooksecurefunc(_G.RXP, "LoadGuide", function()
        pcall(RememberGuide)
    end)
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, _, name)
    if name ~= ADDON then return end
    self:UnregisterAllEvents()
    if type(_G.PauseGuide_RXPDB) ~= "table" then
        _G.PauseGuide_RXPDB = {}
    end
end)
