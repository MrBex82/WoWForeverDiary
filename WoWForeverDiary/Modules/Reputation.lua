-- Reputation: when each faction reached the next standing. The list is read from the game's reputation pane
-- (folded-up headings hide their factions), so a rise is noted when it is seen, not backdated.
-- The standing a faction had when it was first seen is kept apart, as where it began.
local ADDON, WFD = ...
local time, date, format = time, date, string.format

local pending
local function scan()
    pending = false
    local C = WFD.C
    -- (this client has only C_Reputation: GetNumFactions and GetFactionInfo are gone, the standing is "reaction";
    -- measured with /wfd repcheck, 8.12. Before, no character ever had a faction saved.)
    local CR = C_Reputation
    local num, info
    if GetNumFactions and GetFactionInfo then
        num, info = GetNumFactions, GetFactionInfo
    elseif CR and CR.GetNumFactions and CR.GetFactionDataByIndex then
        num = CR.GetNumFactions
        info = function(i)
            local d = CR.GetFactionDataByIndex(i)
            if not d then return end
            return d.name, nil, d.reaction, nil, nil, nil, nil, nil, d.isHeader, nil, d.isHeaderWithRep
        end
    end
    if not C or WFD.paused or WFD.demo or not num then return end
    C.rep = C.rep or {}
    local now = time()
    for i = 1, num() do
        local name, _, standing, _, _, _, _, _, isHeader, _, hasRep = info(i)
        if name and type(standing) == "number" and standing > 0 and (not isHeader or hasRep) then
            local e = C.rep[name]
            if not e then
                C.rep[name] = { first = now, day = WFD:DayIndex(now), st0 = standing, st = standing, reached = {} }
                WFD:Touch()
            else
                e.reached = e.reached or {}
                if standing > (e.st or 0) then
                    e.reached[standing] = e.reached[standing] or now
                    WFD:Touch()
                end
                e.st = standing
            end
        end
    end
end

local function later(seconds)
    C_Timer.After(seconds, function()
        local ok, err = pcall(scan)
        if not ok then WFD:Error("reputation", err) end
    end)
end

WFD:On("UPDATE_FACTION", function()
    if pending or not (C_Timer and C_Timer.After) then return end
    pending = true
    later(1)
end)

WFD:OnInit(function()
    if C_Timer and C_Timer.After then later(5) end
end)

-- the game's own word for a standing (Hated ... Exalted)
function WFD:StandingName(id)
    return _G["FACTION_STANDING_LABEL" .. tostring(id)] or tostring(id)
end

-- the factions: highest standing first
function WFD:Factions()
    local list = {}
    for name, e in pairs(self.C and self.C.rep or {}) do list[#list + 1] = { name = name, e = e } end
    table.sort(list, function(a, b)
        if (a.e.st or 0) ~= (b.e.st or 0) then return (a.e.st or 0) > (b.e.st or 0) end
        return a.name < b.name
    end)
    return list
end

-- steps up seen in a calendar year
function WFD:RepSteps(year)
    local n = 0
    for _, e in pairs(self.C and self.C.rep or {}) do
        for _, t in pairs(e.reached or {}) do
            if date("*t", t).year == year then n = n + 1 end
        end
    end
    return n
end

-- /wfd repcheck: which reputation functions this client has and what the first lines of the list say (play test
-- 8.12.: no character had a single faction saved; measured here instead of guessed)
function WFD:RepReport()
    local CR = C_Reputation
    print(format("|cffffd100WoW Forever Diary:|r GetNumFactions=%s GetFactionInfo=%s C_Reputation=%s GetFactionDataByIndex=%s C_Reputation.GetNumFactions=%s saved=%d",
        tostring(GetNumFactions ~= nil), tostring(GetFactionInfo ~= nil), tostring(CR ~= nil),
        tostring(CR and CR.GetFactionDataByIndex ~= nil), tostring(CR and CR.GetNumFactions ~= nil),
        #self:Factions()))
    local n = GetNumFactions and GetNumFactions() or (CR and CR.GetNumFactions and CR.GetNumFactions()) or 0
    print("  n=" .. tostring(n))
    for i = 1, math.min(n, 8) do
        if GetFactionInfo then
            local name, _, standing, _, _, _, _, _, isHeader, _, hasRep = GetFactionInfo(i)
            print(format("  %d %s st=%s (%s) header=%s hasRep=%s", i, tostring(name), tostring(standing), type(standing),
                tostring(isHeader), tostring(hasRep)))
        elseif CR and CR.GetFactionDataByIndex then
            local d = CR.GetFactionDataByIndex(i)
            print(format("  %d %s reaction=%s header=%s hasRep=%s", i, tostring(d and d.name), tostring(d and d.reaction),
                tostring(d and d.isHeader), tostring(d and d.isHeaderWithRep)))
        end
    end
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
