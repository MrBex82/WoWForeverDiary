-- Companions (group members), trading partners, resting places and the hardcore obituary
local ADDON, WFD = ...
local L = WFD.L
local time, format = time, string.format

------------------------------------------------------------------------
-- Companions
------------------------------------------------------------------------
local current = {}      -- key -> true while grouped right now

-- battlegrounds and arenas throw strangers together by the dozen: they are no companions
local function inPvP()
    local _, kind = IsInInstance()
    if kind == "pvp" or kind == "arena" then return true end
    -- other ways the game tells a battleground apart, also while the map is still loading
    if UnitInBattleground and UnitInBattleground("player") then return true end
    if C_PvP and C_PvP.IsPVPMap and C_PvP.IsPVPMap() then return true end
    if IsActiveBattlefieldArena and IsActiveBattlefieldArena() then return true end
    return false
end

local function roster()
    if WFD.paused or not WFD.C then return end
    if inPvP() then
        current = {}
        return
    end
    local C = WFD.C
    C.companions = C.companions or {}
    local now, day = time(), WFD:DayIndex()
    local seen = {}
    local n = GetNumGroupMembers and GetNumGroupMembers() or 0
    local raid = IsInRaid and IsInRaid()
    local count = raid and n or math.max(0, n - 1)
    for i = 1, count do
        local unit = (raid and "raid" or "party") .. i
        local isSecret = issecretvalue
        if UnitExists(unit) and UnitIsPlayer(unit) and not UnitIsUnit(unit, "player") then
            local name, realm = UnitName(unit)
            if name and not (isSecret and (isSecret(name) or isSecret(realm))) and name ~= "" and name ~= UNKNOWNOBJECT then
                local key = (realm and realm ~= "") and (name .. "-" .. realm) or name
                seen[key] = true
                local e = C.companions[key]
                if not e then
                    e = { first = now, days = {}, kills = 0, groups = 0 }
                    C.companions[key] = e
                end
                if not current[key] then e.groups = e.groups + 1 end
                e.name, e.surname = name, select(2, WFD:PlayerNames(unit))
                local class, classFile = UnitClass(unit)
                e.class, e.classFile = WFD.Known(class) or e.class, WFD.Known(classFile) or e.classFile
                local lvl = UnitLevel(unit)
                if lvl and not (isSecret and isSecret(lvl)) and lvl > 0 then e.level = lvl end
                e.last = now
                e.days[day] = true
                e.zone = WFD.zoneName or e.zone
            end
        end
    end
    current = seen
    WFD:Touch()
end

-- Companions gathered in battlegrounds before they were left out: they are found by the place they were last met
local PVP_PLACES = {
    "Warsong Gulch", "Arathi Basin", "Alterac Valley", "Eye of the Storm", "Strand of the Ancients", "Isle of Conquest",
    "Twin Peaks", "The Battle for Gilneas", "Blade's Edge Arena", "Nagrand Arena", "Ruins of Lordaeron",
    "Kriegshymnenschlucht", "Arathibecken", "Alteractal", "Auge des Sturms", "Strand der Uralten", "Insel der Eroberung",
    "Zwillingsgipfel", "Schlacht um Gilneas", "Arena des Schergrats", "Arena von Nagrand", "Ruinen von Lordaeron",
}

local function pvpPlaces()
    local set = {}
    for _, n in ipairs(PVP_PLACES) do set[n] = true end
    -- the game's own names for the client's language
    if GetNumBattlegroundTypes and GetBattlegroundInfo then
        for i = 1, GetNumBattlegroundTypes() do
            local name = GetBattlegroundInfo(i)
            if type(name) == "string" and name ~= "" then set[name] = true end
        end
    end
    return set
end

-- What I wrote about a companion myself: one line, kept with the companion (e.note)
WFD.MAX_COMPANION_NOTE = 200
function WFD:CompanionNote(key)
    local e = self.C and self.C.companions and self.C.companions[key]
    local note = type(e) == "table" and e.note
    return type(note) == "string" and note:find("%S") and note or nil
end
function WFD:SetCompanionNote(key, text)
    local e = self.C and self.C.companions and self.C.companions[key]
    if type(e) ~= "table" then return end
    text = self:CutText(self:PlainLine(text), self.MAX_COMPANION_NOTE)
    e.note = text ~= "" and text or nil
    self:Touch()
end

-- the companion a unit is, found the way the group is noted: key and entry, or nothing (also while the name is secret)
function WFD:CompanionOf(unit)
    local list = self.C and self.C.companions
    if not list then return end
    local name, second = UnitName(unit)
    if issecretvalue and (issecretvalue(name) or issecretvalue(second)) then return end
    if not name or name == "" then return end
    local key = (second and second ~= "") and (name .. "-" .. second) or name
    local e = list[key]
    if type(e) == "table" then return key, e end
end

-- one line about a companion: how often we grouped, when and where last (not while we walk together right now)
function WFD:CompanionLine(key)
    local e = self.C.companions[key]
    local text = self:Count("%d times grouped", e.groups or 0)
    if current[key] or not e.last then return text end
    local day = date(self.loc.date, e.last)
    return text .. ", " .. (e.zone and format(L["last on %s in %s"], day, e.zone) or format(L["last on %s"], day))
end

-- "/wfd cleanup": first only counts, "/wfd cleanup yes" removes. Friends met often elsewhere stay, and everyone I
-- wrote a note about.
function WFD:CleanCompanions(doIt)
    local C = self.C
    if not C or not C.companions then return 0 end
    local places, drop = pvpPlaces(), {}
    for key, e in pairs(C.companions) do
        local days = 0
        for _ in pairs(e.days or {}) do days = days + 1 end
        local groups = e.groups or 0
        -- met in a battleground, or a stranger of a single group who never stood beside you for one kill
        -- (the place is that of the last meeting, which may be the city after the battleground)
        if not self:CompanionNote(key)
            and ((places[e.zone or ""] and groups <= 2) or ((e.kills or 0) == 0 and groups <= 1 and days <= 1)) then
            drop[#drop + 1] = key
        end
    end
    table.sort(drop)
    if doIt then
        for _, key in ipairs(drop) do C.companions[key] = nil end
        if #drop > 0 then
            self:Touch()
            if self.UI and self.UI.ClearCaches then self.UI.ClearCaches() end
        end
    end
    return #drop, drop
end

WFD:On("GROUP_ROSTER_UPDATE", roster)
WFD:On("PLAYER_ENTERING_WORLD", roster)

-- called by the kill tracker: every kill also counts for the people at your side
function WFD:CreditCompanions()
    local C = self.C
    if not C or not C.companions then return end
    for key in pairs(current) do
        local e = C.companions[key]
        if e then e.kills = e.kills + 1 end
    end
end

------------------------------------------------------------------------
-- Trading partners
------------------------------------------------------------------------
WFD:On("TRADE_SHOW", function()
    if WFD.paused or not WFD.C then return end
    local name = select(3, WFD:PlayerNames("npc"))
    if not name then return end
    local C = WFD.C
    C.traders = C.traders or {}
    local t = C.traders[name]
    if not t then
        t = { first = time(), count = 0, got = 0, gave = 0 }
        C.traders[name] = t
    end
    t.count = t.count + 1
    t.last = time()
    t.zone = WFD.zoneName
    WFD.tradePartner = name
end)
WFD:On("TRADE_CLOSED", function()
    C_Timer.After(2, function() WFD.tradePartner = nil end)
end)

-- the money tracker reports trade money here
function WFD:TradeMoney(delta)
    local C = self.C
    local name = self.tradePartner
    if not (C and C.traders and name and C.traders[name]) then return end
    local t = C.traders[name]
    if delta > 0 then t.got = t.got + delta else t.gave = t.gave - delta end
end

------------------------------------------------------------------------
-- Resting places: where you logged out at an inn or in a city
------------------------------------------------------------------------
WFD:On("PLAYER_LOGOUT", function()
    local C = WFD.C
    if not C or WFD.paused or WFD.demo then return end
    C.lastLogout = time()
    if IsResting and IsResting() then
        C.rests = C.rests or {}
        local map, x, y = WFD:PlayerPos()
        C.rests[#C.rests + 1] = { t = time(), map = map, x = x, y = y, zone = WFD.zoneName, sub = GetSubZoneText() }
    end
end)

WFD:OnInit(function()
    local C = WFD.C
    local last = C.rests and C.rests[#C.rests]
    if last and not last.dur and C.lastLogout and last.t == C.lastLogout then
        last.dur = time() - C.lastLogout
    end
end)

------------------------------------------------------------------------
-- Hardcore: a death is final, the diary writes an obituary
------------------------------------------------------------------------
function WFD:IsHardcore()
    return C_GameRules and C_GameRules.IsHardcoreActive and C_GameRules.IsHardcoreActive() or false
end

function WFD:WriteObituary(by)
    local C = self.C
    if not C or C.obituary or self.paused then return end
    local map, x, y = self:PlayerPos()
    C.obituary = {
        t = time(), day = self:DayIndex(), level = UnitLevel("player"), zone = self.zoneName,
        sub = GetSubZoneText(), by = by, map = map, x = x, y = y, gear = self:CaptureGear(),
        gh = GetGameTime and GetGameTime() or nil, last = self.lastScene,
    }
    self:Touch()
end

------------------------------------------------------------------------
-- The page in memoriam: an inscription in one's own words, a life told from the diary, the last hour, the companions
------------------------------------------------------------------------
local MAX_EPITAPH = 120
function WFD:Epitaph() return self.C.epitaph or "" end
function WFD:SetEpitaph(text)
    text = self:CutText(((text or ""):gsub("[\r\n]", " ")), MAX_EPITAPH)
    self.C.epitaph = text ~= "" and text or nil
    self:Touch()
end
WFD.MAX_EPITAPH = MAX_EPITAPH

-- the companions met most often (by groups formed together): { name, n }
function WFD:Mourners(max)
    local out = {}
    for _, e in pairs(self.C.companions or {}) do
        if e.name and (e.groups or 0) > 0 then out[#out + 1] = { name = WFD:FullName(e), n = e.groups } end
    end
    table.sort(out, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.name < b.name end)
    for i = #out, (max or 5) + 1, -1 do out[i] = nil end
    return out
end

-- what happened in the last hour before the fall, from the moments, quests, spells and pieces the diary noted
-- with their time: { t, s }, oldest first, at most n (the fall itself last)
function WFD:LastHour(n)
    local C, o = self.C, self.C.obituary
    if not o then return {} end
    local from, to = o.t - 3600, o.t
    local out = {}
    local function add(t, s) if t and t >= from and t < to and s and s ~= "" then out[#out + 1] = { t = t, s = s } end end
    for _, ev in ipairs(C.events or {}) do if ev.k ~= "death" then add(ev.t, ev.s) end end
    for _, q in pairs(C.quests or {}) do
        if q.title then
            add(q.acc, format(L["Quest taken: %s"], q.title))
            add(q.done, format(L["Quest done: %s"], q.title))
        end
    end
    for _, e in pairs(C.spells or {}) do if not e.seen then add(e.t, format(L["Learned: %s"], e.name or "?")) end end
    for _, list in pairs(C.wardrobe or {}) do
        for i, e in ipairs(list) do
            if i > 1 and not e.seen then add(e.t, format(L["Put on: %s"], self:ItemName(e.link) or "?")) end
        end
    end
    table.sort(out, function(a, b) return a.t < b.t end)
    n = n or 6
    while #out > n - 1 do table.remove(out, 1) end
    out[#out + 1] = { t = o.t, s = o.by and format(L["Fell, slain by %s"], o.by) or L["Fell"], last = true }
    return out
end

-- a life told in a few sentences, from what the diary holds; nothing it does not know
function WFD:Eulogy()
    local C, o = self.C, self.C.obituary
    if not o then return {} end
    local name = C.name or "?"
    local paras, p = {}, {}
    -- the beginning and the days
    local days = o.day or self:NumDays()
    if C.fresh and C.startZone then
        p[#p + 1] = self:Count("%s came into the world in %s and lived %d days.", name, self:Place(C.startZone, "in"), days)
    else
        p[#p + 1] = self:Count("%s began this diary at level %d and kept it for %d days.", name, C.startLevel or 1, days)
    end
    -- the areas, and the one stayed in longest
    local zt = {}
    for _, d in pairs(C.days or {}) do
        for z, t in pairs(d.zones or {}) do zt[z] = (zt[z] or 0) + t end
    end
    local nz, best, bestT = 0, nil, 0
    for z, t in pairs(zt) do
        nz = nz + 1
        if t > bestT then best, bestT = z, t end
    end
    if nz > 1 and best then
        p[#p + 1] = self:Count("The road led through %d areas, the longest stay was in %s.", nz, self:Place(best, "in"))
    end
    -- the last level reached, the last thing learned
    local lvl, lt = nil, nil
    for l, t in pairs(C.levelTimes or {}) do if not lvl or l > lvl then lvl, lt = l, t end end
    if lvl and lt and lvl > (C.startLevel or 1) then
        p[#p + 1] = format(L["Level %d came on day %d."], lvl, self:DayIndex(lt))
    end
    local last
    for _, e in pairs(C.spells or {}) do
        if not e.seen and e.name and e.t <= o.t and (not last or e.t > last.t) then last = e end
    end
    if last then p[#p + 1] = format(L["The last thing learned was %s."], last.name) end
    paras[#paras + 1] = table.concat(p, " ")
    -- company, the piece worn longest, what was done
    p = {}
    local m = self:Mourners(1)[1]
    if m and m.n >= 2 then p[#p + 1] = self:Count("Most often in company with %s, %d times.", m.name, m.n) end
    local oldest
    for _, e in pairs(self:WornAt(o.t)) do
        if e.day and not e.seen and (not oldest or e.t < oldest.t) then oldest = e end
    end
    if oldest then
        local item = self:ItemName(oldest.link) or (self.ItemInfo and self:ItemInfo(oldest.id))
        if item then p[#p + 1] = format(L["%s was worn from day %d to the end."], item, oldest.day) end
    end
    local tt = self:Totals()
    if tt.kills + tt.quests > 0 then p[#p + 1] = self:Count("%d creatures slain, %d quests completed.", tt.kills, tt.quests) end
    paras[#paras + 1] = table.concat(p, " ")
    -- the end
    local place = self:Place(o.zone or "?", "in")
    local at = self.AtLight and self:AtLight(o.gh) or ""
    if o.by then
        paras[#paras + 1] = format(L["On day %d, %s fell%s in %s, slain by %s."], o.day or 0, name, at, place, o.by)
    else
        paras[#paras + 1] = format(L["On day %d, %s fell%s in %s."], o.day or 0, name, at, place)
    end
    return paras
end
