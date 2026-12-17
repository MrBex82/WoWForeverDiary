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
            return d.name, nil, d.reaction, d.currentReactionThreshold, d.nextReactionThreshold, d.currentStanding, nil, nil,
                d.isHeader, nil, d.isHeaderWithRep
        end
    end
    if not C or WFD.paused or WFD.demo or not num then return end
    C.rep = C.rep or {}
    local now = time()
    for i = 1, num() do
        -- (lo, hi, val: where the standing begins, where the next begins, and the points now; measured 17.12.:
        -- Darnassus 3000, 9000, 3275 as Friendly)
        local name, _, standing, lo, hi, val, _, _, isHeader, _, hasRep = info(i)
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
            -- the points within the standing, for "1200 more to Revered" (not a step of its own: not touched)
            local f = C.rep[name]
            if type(val) == "number" and type(lo) == "number" and type(hi) == "number" then
                f.pts, f.lo, f.hi = val, lo, hi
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

-- how far to the next standing, as words: "5725 more to Honored"; nil at the top or where the points are not known
function WFD:RepToGo(e)
    if not (e and e.pts and e.hi and e.st) or e.st >= 8 or e.hi <= e.pts then return nil end
    return format(self.L["%s more to %s"], self:Int(e.hi - e.pts), self:StandingName(e.st + 1))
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
