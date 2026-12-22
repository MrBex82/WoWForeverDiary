-- Footsteps, distance, time online and time per zone
local ADDON, WFD = ...
local sqrt, format = math.sqrt, string.format
local L = WFD.L

local lastPos
local acc = 0
local inAir              -- on a flight path right now (nil until the first tick: a flight under way at login or
                         -- after /reload was counted when it began)

local function worldPos(map, x, y)
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return end
    local cont, pos = C_Map.GetWorldPosFromMapPos(map, CreateVector2D(x, y))
    if not pos then return end
    local px, py = pos:GetXY()
    return cont, px, py
end

local function Tick(el)
    if WFD.paused or not WFD.C then return end
    local d = WFD:Day()
    d.online = d.online + el
    -- when in the day the adventure happened (for the mood of the entry)
    local now = time()
    d.t0 = d.t0 or now
    d.t1 = now
    d.hours = d.hours or {}
    local h = tonumber(date("%H", now))
    d.hours[h] = (d.hours[h] or 0) + el
    -- and the hour in the world (the realm's clock, which brings day and night): "by night in Duskwood"
    if GetGameTime then
        local gh = GetGameTime()
        if gh then
            d.gh = d.gh or {}
            d.gh[gh] = (d.gh[gh] or 0) + el
        end
    end
    -- time in a land counts only on the ground: the lands below a flight path are not visited
    local onTaxi = UnitOnTaxi and UnitOnTaxi("player") or false
    if inAir == nil then inAir = onTaxi end
    local zone = WFD.zoneName
    if zone and zone ~= "" and not onTaxi then
        d.zones[zone] = (d.zones[zone] or 0) + el
    end

    -- landed: the land you are in now is checked at once (it may be new)
    if inAir and not onTaxi then
        if WFD.RefreshZone then
            local ok, err = pcall(WFD.RefreshZone)
            if not ok then WFD:Error("zone", err) end
        end
        WFD:Signal("landed")
    end

    -- a flight is counted when it begins, not when a destination was clicked
    if onTaxi and not inAir then
        d.flights = (d.flights or 0) + 1
        local dest = WFD.flightDest and WFD.flightDest:gsub(",.*$", "") or "?"
        WFD:Log("flight", format(L["Took a flight to %s"], dest))
        WFD.flightDest = nil
    end
    inAir = onTaxi

    local map, x, y = WFD:PlayerPos()
    if not map then
        lastPos = nil
        return
    end
    -- which map belongs to which zone name: lets the diary rename places when the game language changes
    if zone and zone ~= "" then
        local C = WFD.C
        C.zoneMaps = C.zoneMaps or {}
        C.zoneMaps[zone] = C.zoneMaps[zone] or map
    end

    -- footsteps on the ground and the line of a flight are kept apart: a flight draws on the map,
    -- but the lands below it get no time and no visit
    local cells
    if onTaxi then
        d.fpath = d.fpath or {}
        cells = d.fpath
    else
        cells = d.path
    end
    local p = cells[map]
    if type(p) == "string" then         -- a packed day walked again: back to a table
        local t = {}
        for k, v in pairs(WFD:PathCells(p)) do t[k] = v end
        p = t
        cells[map] = p
    elseif not p then
        p = {}
        cells[map] = p
    end
    local key = WFD:CellKey(x, y)
    p[key] = (p[key] or 0) + 1

    local ok, cont, wx, wy = pcall(worldPos, map, x, y)
    if ok and cont and lastPos and lastPos.cont == cont then
        local dx, dy = wx - lastPos.wx, wy - lastPos.wy
        local dist = sqrt(dx * dx + dy * dy)
        if dist < 600 then
            if onTaxi then
                d.flown = (d.flown or 0) + dist
            else
                d.steps = d.steps + dist
            end
        end
    end
    if ok and cont then
        lastPos = { cont = cont, wx = wx, wy = wy }
    else
        lastPos = nil
    end
end

local timedTick = WFD.Prof("path", Tick)

WFD:OnInit(function()
    local ok, err = pcall(WFD.PackOldDays, WFD)
    if not ok then WFD:Error("pack", err) end
    local f = CreateFrame("Frame")
    f:SetScript("OnUpdate", function(_, dt)
        acc = acc + dt
        if acc < 2 then return end
        local el = acc
        acc = 0
        if el > 10 then el = 10 end
        WFD:PerfPlace(el)
        local ok, err = pcall(timedTick, el)
        if not ok then WFD:Error("path", err) end
    end)
end)

-- Fun statistic: how often did you jump?
if hooksecurefunc then
    pcall(hooksecurefunc, "JumpOrAscendStart", function()
        if WFD.ready and not WFD.paused then
            local d = WFD:Day()
            d.jumps = d.jumps + 1
        end
    end)
end

-- /wfd mapcheck: whether this client tells what of a map was explored, and how (play test 8.12.: the world map is
-- to be drawn from the explored parts; measured here, not guessed)
function WFD:MapReport()
    local ME = C_MapExplorationInfo
    local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    print(format("|cffffd100WoW Forever Diary:|r C_MapExplorationInfo=%s GetExploredMapTextures=%s map=%s",
        tostring(ME ~= nil), tostring(ME and ME.GetExploredMapTextures ~= nil), tostring(map)))
    if not (map and ME and ME.GetExploredMapTextures) then return end
    local layers = C_Map.GetMapArtLayers and C_Map.GetMapArtLayers(map)
    local l = layers and layers[1]
    if l then print(format("  layer %sx%s tile %sx%s", tostring(l.layerWidth), tostring(l.layerHeight), tostring(l.tileWidth), tostring(l.tileHeight))) end
    local ok, list = pcall(ME.GetExploredMapTextures, map)
    if not ok then print("  error: " .. tostring(list)) return end
    print("  explored pieces: " .. tostring(list and #list))
    for i = 1, math.min(3, list and #list or 0) do
        local e = list[i]
        print(format("  %d off %s,%s size %sx%s files %s mouse=%s", i, tostring(e.offsetX), tostring(e.offsetY),
            tostring(e.textureWidth), tostring(e.textureHeight), tostring(e.fileDataIDs and #e.fileDataIDs), tostring(e.isShownByMouseOver)))
    end
end
