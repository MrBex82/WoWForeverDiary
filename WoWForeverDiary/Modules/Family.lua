-- The family book: a short summary of every character on this account, kept in the account-wide settings,
-- so each diary can show its brothers and sisters - and who got where first.
local ADDON, WFD = ...
local L = WFD.L
local format = string.format

-- (first: by the first name alone, as it was before 0.5.1)
function WFD:FamilyKey(first)
    local C = self.C
    local name = C and (first and C.name or self:FullName(C)) or UnitName("player")
    return (C and C.realm or GetRealmName() or "?") .. "-" .. (name or "?")
end

-- What a page in memoriam needs once only the family book is left (the game loads nobody else's diary): where the
-- life began, the area stayed in longest, the companion met most often, the foe that won most often, the fall of a
-- hardcore character. Only what the diary C holds.
local function lifeOf(C)
    local life = { guid = C.guid, startLevel = C.startLevel, startZone = C.fresh and C.startZone or nil }
    local zones, bestT = {}, 0
    for _, d in pairs(C.days or {}) do
        for z, t in pairs(d.zones or {}) do zones[z] = (zones[z] or 0) + t end
    end
    for z, t in pairs(zones) do
        if t > bestT or (t == bestT and life.zone and z < life.zone) then life.zone, bestT = z, t end
    end
    for _, e in pairs(C.companions or {}) do
        local n = e.name and e.groups or 0
        local who = WFD:FullName(e)
        if n > (life.friendN or 0) or (n > 0 and n == life.friendN and who < life.friend) then life.friend, life.friendN = who, n end
    end
    for name, e in pairs(C.nemesis or {}) do
        local n = e.n or 0
        if n > (life.foeN or 0) or (n > 0 and n == life.foeN and name < life.foe) then life.foe, life.foeN = name, n end
    end
    local o = C.obituary
    if o then life.fell = { t = o.t, day = o.day, level = o.level, zone = o.zone, by = o.by } end
    return life
end

-- The book is kept by realm and name, and a new character may bear the name of a deleted one. The entry of the
-- earlier one then moves to a key of its own ("Realm-Name#GUID") instead of being written over, its notebook pages go
-- with it, and the family book asks whether it is gone (ask: only a question, it may have moved to another realm).
local function setApart(S, key, e, id, born)
    local own = key .. "#" .. tostring(id or e.born or "?")
    e.ask = true
    S.family[own] = e
    for _, p in pairs(type(S.notebook) == "table" and type(S.notebook.pages) == "table" and S.notebook.pages or {}) do
        if type(p) == "table" and p.byKey == key and born and (p.made or p.t or born) < born then p.byKey = own end
    end
end

-- the entry of a diary put aside (C.previous) whose character the book does not hold any more: from days before
-- entries were set apart, as far as that diary tells
local function fromPrevious(old)
    local e = lifeOf(old)
    e.surname = old.surname
    e.name, e.realm, e.class, e.classFile, e.race, e.born = old.name, old.realm, old.class, old.classFile, old.race, old.born
    e.kills, e.deaths, e.online, e.days = 0, 0, 0, 1
    local steps = 0
    for idx, d in pairs(old.days or {}) do
        e.kills = e.kills + (d.killTotal or 0)
        e.deaths = e.deaths + (d.deaths or 0)
        e.online = e.online + (d.online or 0)
        steps = steps + (d.steps or 0)
        if type(idx) == "number" and idx > e.days then e.days = idx end
    end
    e.km, e.quests, e.level = steps * 0.9144 / 1000, old.questTotal or 0, old.startLevel or 1
    for lvl in pairs(old.levelTimes or {}) do if lvl > e.level then e.level = lvl end end
    e.last = old.born + (e.days - 1) * 86400
    e.dead = old.obituary and true or nil
    e.epitaph = old.epitaph
    return e
end

WFD:OnInit(function()
    local C, S = WFD.C, WFD.S
    if not C or not S or WFD.demo then return end
    S.family = S.family or {}
    local key, prev = WFD:FamilyKey(), C.previous
    -- my entry from the days before surnames were noted moves to my whole name. Under the first name alone there may
    -- stand another living character of mine: that entry waits for its own login
    local short = WFD:FamilyKey(true)
    local mine = key ~= short and not S.family[key] and S.family[short]
    if mine and ((mine.guid and mine.guid == C.guid) or (not mine.guid and mine.born == C.born)) then
        S.family[key], S.family[short] = mine, nil
        for _, p in pairs(type(S.notebook) == "table" and type(S.notebook.pages) == "table" and S.notebook.pages or {}) do
            if type(p) == "table" and p.byKey == short then p.byKey = key end
        end
        if type(S.notebookFrom) == "table" then S.notebookFrom[key] = S.notebookFrom[key] or S.notebookFrom[short] end
    end
    -- the diary put aside belongs to somebody else (one replaced by a moving code or swapped has the same GUID)
    local other = type(prev) == "table" and prev.born
        and ((prev.guid and C.guid and prev.guid ~= C.guid) or (not prev.guid and prev.classFile and prev.classFile ~= C.classFile))
    local e = S.family[key]
    if e then
        -- (entries have a GUID since 0.5.1; before it the class and the diary put aside tell)
        local id = e.guid
        if not id and other and e.born == prev.born then id = prev.guid end
        local another
        if id then another = C.guid ~= nil and id ~= C.guid
        else another = (e.classFile and C.classFile and e.classFile ~= C.classFile) or (other and e.born == prev.born) end
        if another then
            S.family[key] = nil
            setApart(S, key, e, id, C.born)
            e.guid = id
        end
    end
    if other then
        local known
        for _, x in pairs(S.family) do
            if x.name == prev.name and x.realm == prev.realm and (x.born == prev.born or (x.guid and x.guid == prev.guid)) then known = true end
        end
        -- (one removed from the book for good does not come back out of its old diary)
        local out = type(S.familyOut) == "table" and S.familyOut or {}
        if (prev.guid and out[prev.guid]) or out[prev.born] then known = true end
        if not known then setApart(S, key, fromPrevious(prev), prev.guid, C.born) end
    end
end)

local function update()
    local C, S = WFD.C, WFD.S
    if not C or not S or WFD.demo or WFD.paused then return end
    S.family = S.family or {}
    local kills, deaths, steps, online = 0, 0, 0, 0
    for _, d in pairs(C.days) do
        kills = kills + (d.killTotal or 0)
        deaths = deaths + (d.deaths or 0)
        steps = steps + (d.steps or 0)
        online = online + (d.online or 0)
    end
    local honourList, sum = WFD:HonourState()
    local honours = {}
    for _, e in ipairs(honourList) do
        if e.tier > 0 then honours[e.def.key] = e.tier end
    end
    -- on which diary day each first time and every tenth level came
    local firsts, levels = {}, {}
    for k, f in pairs(C.firsts or {}) do firsts[k] = f.day end
    for lvl, t in pairs(C.levelTimes or {}) do
        if lvl % 10 == 0 then levels[lvl] = WFD:DayIndex(t) end
    end
    -- time in the world when every tenth level was reached; only for characters followed from level 1,
    -- otherwise the figure would only count from the day of the installation
    local pace = {}
    if C.fresh then
        for lvl, t in pairs(C.levelTimes or {}) do
            if lvl % 10 == 0 then
                local secs = (C.levelPlayed and C.levelPlayed[lvl]) or (WFD.PlayedAt and WFD:PlayedAt(t))
                if secs and secs > 0 then pace[lvl] = math.floor(secs) end
            end
        end
    end
    local key = WFD:FamilyKey()
    local before = S.family[key]
    local e = lifeOf(C)
    -- (a character once called gone and played again is back: the mark is not carried over, the words on its stone are)
    if C.obituary then e.epitaph = C.epitaph else e.epitaph = before and before.epitaph end
    for k, v in pairs({
        pace = pace,
        name = C.name, surname = C.surname, realm = C.realm, class = C.class, classFile = C.classFile, race = C.race,
        faction = UnitFactionGroup and UnitFactionGroup("player"), level = UnitLevel("player"),
        born = C.born, days = WFD:NumDays(), kills = kills, deaths = deaths, quests = C.questTotal or 0,
        km = steps * 0.9144 / 1000, online = online, points = sum and sum.points or 0,
        firsts = firsts, levels = levels, dead = C.obituary and true or nil, last = time(),
        titleKey = select(2, WFD:Title()), honours = honours,
    }) do e[k] = v end
    S.family[key] = e
end
WFD.UpdateFamily = function() pcall(update) end

WFD:OnInit(function()
    if C_Timer and C_Timer.After then
        C_Timer.After(15, function() pcall(update) end)
        C_Timer.NewTicker(300, WFD.Prof("family", function() pcall(update) end))
    end
end)
WFD:On("PLAYER_LOGOUT", function() pcall(update) end)
WFD:On("PLAYER_LEVEL_UP", function()
    if C_Timer and C_Timer.After then C_Timer.After(2, function() pcall(update) end) end
end)

-- every character, the current one first, then by level
function WFD:Family()
    local list = {}
    local me = self:FamilyKey()
    local family = self.demo and (self.C and self.C.demoFamily) or (self.S and self.S.family) or {}
    for key, e in pairs(family) do
        list[#list + 1] = { key = key, e = e, me = (key == me) }
    end
    table.sort(list, function(a, b)
        if a.me ~= b.me then return a.me end
        if (a.e.level or 0) ~= (b.e.level or 0) then return (a.e.level or 0) > (b.e.level or 0) end
        return (WFD:FullName(a.e) or "") < (WFD:FullName(b.e) or "")
    end)
    return list
end

------------------------------------------------------------------------
-- Characters that are gone: the game tells no addon of a deletion, so the player says it in the family book. The
-- character gets a page in memoriam there; it can be taken back at any time, and nothing is ever deleted.
------------------------------------------------------------------------
function WFD:FamilyEntry(key)
    for _, f in ipairs(self:Family()) do if f.key == key then return f.e, f.me end end
end

-- gone: true (it is), false (it is not: neither gone nor asked about any more)
function WFD:SetGone(key, gone)
    local e, me = self:FamilyEntry(key)
    if not e or me then return end
    e.ask = nil
    e.gone = gone and time() or nil
end

function WFD:SetFamilyEpitaph(key, text)
    local e, me = self:FamilyEntry(key)
    if not e or me then return end
    text = self:CutText(((text or ""):gsub("[\r\n]", " ")), self.MAX_EPITAPH)
    e.epitaph = text ~= "" and text or nil
end

-- Under which key the lists of the account count the kills and catches of an entry: its GUID. Entries from before
-- 0.5.1 have none, there the name tells, unless several characters bear it (second value true: not to be told)
local function countsKey(key, e)
    if e.guid then return e.guid end
    local A = WFD:AccountData()
    local taken, found = { [WFD:AccountKey()] = true }, nil
    for k, f in pairs(WFD.demo and WFD.C.demoFamily or WFD.S.family or {}) do if k ~= key and f.guid then taken[f.guid] = true end end
    for guid, name in pairs(A.charNames or {}) do
        if not taken[guid] and (name == e.name or name == WFD:FullName(e)) then
            if found then return nil, true end
            found = guid
        end
    end
    -- (another entry of that name without a GUID may be the owner)
    if found then
        for k, f in pairs(WFD.demo and WFD.C.demoFamily or WFD.S.family or {}) do
            if k ~= key and not f.guid and f.name == e.name then return nil, true end
        end
    end
    return found
end
function WFD:FamilyUnsure(key)
    local e = self:FamilyEntry(key)
    return e and select(2, countsKey(key, e)) or false
end

-- the notebook pages a character wrote
function WFD:FamilyPages(key)
    local nb, n = not self.demo and self.S and self.S.notebook, 0
    for _, p in pairs(type(nb) == "table" and type(nb.pages) == "table" and nb.pages or {}) do if p.byKey == key then n = n + 1 end end
    return n
end

-- Removes a character that is gone or fell from the account for good: its entry, its counts, on request its notebook
-- pages. Its own diary lies in a file the game does not load for anybody else.
function WFD:RemoveFamily(key, pages)
    local e, me = self:FamilyEntry(key)
    if not e or me or not (e.gone or e.dead) then return false end
    local id, unsure = countsKey(key, e)
    if unsure then return false end
    local A = self:AccountData()
    if id then
        for _, field in ipairs({ "creatures", "catches" }) do
            local list = A[field] or {}
            local drop = {}
            for k, x in pairs(list) do
                if type(x) == "table" and type(x.by) == "table" and x.by[id] then
                    x.by[id] = nil
                    local other = next(x.by)
                    -- (known to nobody else: the card goes; else it is known to one who is left)
                    if other == nil then drop[#drop + 1] = k
                    elseif x.who == e.name then x.who = A.charNames and A.charNames[other] or nil end
                end
            end
            for _, k in ipairs(drop) do list[k] = nil end
        end
        if A.charNames then A.charNames[id] = nil end
    end
    if self.demo then
        self.C.demoFamily[key] = nil
        return true
    end
    local S = self.S
    S.family[key] = nil
    S.familyOut = S.familyOut or {}
    if id then S.familyOut[id] = true end
    if e.born then S.familyOut[e.born] = true end
    local list = pages and type(S.notebook) == "table" and S.notebook.pages
    for i = type(list) == "table" and #list or 0, 1, -1 do if list[i].byKey == key then table.remove(list, i) end end
    self:Touch()
    return true
end

-- the kind the character has the highest count of in a list of the account ("creatures", "catches"): name, count
local function mostOf(list, guid)
    local name, n
    for _, x in pairs(guid and WFD:AccountData()[list] or {}) do
        local c = type(x) == "table" and x.n and type(x.by) == "table" and x.by[guid]
        if type(c) == "number" and c > 0 and (not n or c > n or (c == n and x.n < name)) then name, n = x.n, c end
    end
    return name, n
end

-- the life of a character of the family in a few sentences, from its entry and the lists of the account alone
function WFD:FamilyEulogy(e)
    local name = e.name or "?"
    local paras, p = {}, {}
    if e.startZone then
        p[#p + 1] = self:Count("%s came into the world in %s and lived %d days.", name, self:Place(e.startZone, "in"), e.days or 1)
    else
        p[#p + 1] = self:Count("%s began this diary at level %d and kept it for %d days.", name, e.startLevel or 1, e.days or 1)
    end
    if e.zone then p[#p + 1] = format(L["The longest stay was in %s."], self:Place(e.zone, "in")) end
    paras[#paras + 1] = table.concat(p, " ")
    p = {}
    if (e.friendN or 0) >= 2 then p[#p + 1] = self:Count("Most often in company with %s, %d times.", e.friend, e.friendN) end
    if (e.foeN or 0) >= 2 then p[#p + 1] = self:Count("No foe won more often than %s, %d {time|times}.", e.foe, e.foeN) end
    if (e.kills or 0) + (e.quests or 0) > 0 then p[#p + 1] = self:Count("%d creatures slain, %d quests completed.", e.kills or 0, e.quests or 0) end
    local prey, n = mostOf("creatures", e.guid)
    if prey then p[#p + 1] = self:Count("Slain most often: %s, %d {time|times}.", prey, n) end
    local fish, m = mostOf("catches", e.guid)
    if fish then p[#p + 1] = self:Count("Caught most often: %s, %d {time|times}.", fish, m) end
    if #p > 0 then paras[#paras + 1] = table.concat(p, " ") end
    local o = e.fell
    if o then
        local place = self:Place(o.zone or "?", "in")
        if o.by then paras[#paras + 1] = format(L["On day %d, %s fell%s in %s, slain by %s."], o.day or 0, name, "", place, o.by)
        else paras[#paras + 1] = format(L["On day %d, %s fell%s in %s."], o.day or 0, name, "", place) end
    elseif e.last then
        paras[#paras + 1] = format(L["The last entry is from %s, at level %d."], date(self.loc.date, e.last), e.level or 1)
    end
    return paras
end
