-- Fates: every death with its moment, place, foe and level, for the page of fate; and the deeds: heroic kills, narrow
-- escapes and the last seconds before a death.
-- This client hands health, power and every damage number to addons as secret values, and the combat log is closed
-- to them (registering it is blocked; both checked in the game on 2026-12-17). What can be read: the kind of each
-- blow against you (UNIT_COMBAT), your own casts with their spell, and level and class of creatures. So the deeds are
-- told from what happened, never from numbers.
local ADDON, WFD = ...
local floor, format = math.floor, string.format
local MAX_FATES = 500

-- Diaries begun before the fates were kept: the deaths of each day become entries once, with the place of the
-- grave and its killer where the day knows them (no exact time; the level is the one at the end of that day).
local function fromDays(C)
    local list, days = {}, {}
    for idx in pairs(C.days or {}) do days[#days + 1] = idx end
    table.sort(days)
    for _, idx in ipairs(days) do
        local d = C.days[idx]
        local n = d.deaths or 0
        local pos = d.dpos or {}
        -- older diaries kept the killers apart from the graves: they belong together only when both are complete
        local byList = (#(d.deathBy or {}) == n) and d.deathBy or nil
        for i = 1, n do
            local p = pos[i]
            local by = p and p[4] or (byList and byList[i]) or nil
            list[#list + 1] = {
                day = idx, map = p and p[1], x = p and p[2], y = p and p[3], by = by,
                zone = (p and p[1] and WFD:MapName(p[1])) or WFD:MainZone(d),
                level = WFD:LevelAt(WFD:DayTime(idx) + 43000), old = true,
            }
        end
    end
    while #list > MAX_FATES do table.remove(list, 1) end
    return list
end

-- all deaths, oldest first
function WFD:Fates()
    local C = self.C
    if not C then return {} end
    if not C.fates then
        local list = fromDays(C)
        if self.demo or self.paused then return list end    -- a demo builds its list each time, nothing is kept
        C.fates = list
    end
    return C.fates
end

-- a death as it happens (Tracker_Kills): the killer, if known, and the place of the grave
function WFD:NoteFate(by, map, x, y)
    local C = self.C
    if not C or self.paused or self.demo then return end
    -- not yet taken over from the days (normally done at login): the days already hold this death
    if not C.fates then self:Fates() return end
    local list = C.fates
    local group = GetNumGroupMembers and GetNumGroupMembers() or 0
    list[#list + 1] = {
        t = time(), day = self:DayIndex(), map = map, x = x, y = y, by = by,
        zone = self.zoneName, level = UnitLevel("player"), group = group > 0 and group or nil,
    }
    if #list > MAX_FATES then
        table.remove(list, 1)
        C.fatesDropped = (C.fatesDropped or 0) + 1
    end
    self:Touch()
end

-- take the older deaths over at login, before a new one can be noted
WFD:OnInit(function() WFD:Fates() end)

------------------------------------------------------------------------
-- Deeds
------------------------------------------------------------------------
-- Heroic: alone, an elite two levels or more above me, or a rare creature above my level (a skull counts as ten
-- levels above). Escape: a potion, bandage or like consumable used in a fight that I survived (also beside a heroic
-- kill). Tough: alone, ten blows or more taken and survived without one; only the hardest of a day is kept, in
-- C.tough, for the diary: it is no deed of the chronicle and no honour.
local MAX_DEEDS = 300
local SCENE_SECS, SCENE_MAX = 10, 6
local TOUGH_HITS = 10
local KILL_LATE = 0.8   -- a kill told this long after the fight still belongs to it (the escape is judged after 1 s)
-- attack, auto shot, shoot (wand), shoot bow, gun and crossbow, throw: no choice made, nothing to tell
local AUTO = { [6603] = true, [75] = true, [5019] = true, [3018] = true, [7918] = true, [7919] = true, [2764] = true }
local DODGED = { MISS = true, DODGE = true, EVADE = true }
local WARDED = { PARRY = true, BLOCK = true, RESIST = true, IMMUNE = true, ABSORB = true }
-- consumables that are no rescue: elixir, flask, scroll, food and drink, weapon oils and stones
local NO_RESCUE = { [2] = true, [3] = true, [4] = true, [5] = true, [6] = true }
local RANK = { elite = 3, rare = 2, escape = 1, tough = 0 }
WFD.DEED_RANK = RANK

local recent = {}       -- the last blows and casts: { t = GetTime(), k, name }
local fight             -- the fight going on, or the one just over (fight.over)
local itemSpell = {}    -- spell of a consumable in the bags -> its name (kept after the last one is used)
local scanned

local function secret(v) return issecretvalue and issecretvalue(v) or false end

local function remember(k, name)
    recent[#recent + 1] = { t = GetTime(), k = k, name = name }
    if #recent > 40 then table.remove(recent, 1) end
end

-- the consumables in the bags and the spell each one casts; out of a fight only (a hunter's ammunition or a
-- warlock's shards change the bags all through one)
local function scanBags()
    scanned = true
    local slots, itemAt = C_Container and C_Container.GetContainerNumSlots, C_Container and C_Container.GetContainerItemID
    local spellOf = (C_Item and C_Item.GetItemSpell) or GetItemSpell
    local instant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not (slots and itemAt and spellOf and instant) then return end
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, slots(bag) or 0 do
            local id = itemAt(bag, slot)
            if id and not secret(id) then
                local _, _, _, _, _, classID, subID = instant(id)
                if not secret(classID) and classID == 0 and not (subID and not secret(subID) and NO_RESCUE[subID]) then
                    local _, spell = spellOf(id)
                    if spell and not secret(spell) and not itemSpell[spell] then
                        itemSpell[spell] = WFD:ItemInfo(id) or (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id))
                    end
                end
            end
        end
    end
end
local function inFight() return InCombatLockdown and InCombatLockdown() or (fight and not fight.over) end
WFD:On("BAG_UPDATE_DELAYED", function()
    scanned = false
    if WFD.C and not inFight() then scanBags() end
end)

-- the creature I fight (players are left out: their names are not kept as foes)
local function targetFoe()
    if not UnitExists("target") then return nil end
    local can, name, player = UnitCanAttack("player", "target"), UnitName("target"), UnitIsPlayer("target")
    if secret(can) or secret(name) or secret(player) or not can or player then return nil end
    return name
end

local function solo()
    local n = GetNumGroupMembers and GetNumGroupMembers() or 0
    return not secret(n) and n == 0
end

local function myLevel()
    local my = UnitLevel("player")
    if secret(my) then return nil end
    return my
end

WFD:On("PLAYER_REGEN_DISABLED", function()
    if WFD.paused or not WFD.C then return end
    if not scanned then scanBags() end
    fight = { t0 = GetTime(), hits = 0, crits = 0, miss = 0, ward = 0, casts = {}, solo = solo(), foe = targetFoe(), my = myLevel() }
    recent = {}         -- the last seconds belong to the fight that ends them
end)

WFD:On("PLAYER_TARGET_CHANGED", function()
    if fight and not fight.over then
        local foe = targetFoe()
        if foe then fight.foe = foe end
        if not solo() then fight.solo = false end
    end
end)

WFD:On("UNIT_COMBAT", function(_, unit, action, flag)
    if secret(unit) or secret(action) or unit ~= "player" or not fight or fight.over then return end
    if action == "WOUND" then
        local crit = not secret(flag) and flag == "CRITICAL"
        fight.hits = fight.hits + 1
        if crit then fight.crits = fight.crits + 1 end
        remember(crit and "crit" or "hit")
    elseif DODGED[action] then
        fight.miss = fight.miss + 1
        remember("miss")
    elseif WARDED[action] then
        fight.ward = fight.ward + 1
        remember("ward")
    elseif action == "HEAL" then
        remember("heal")
    end
end)

WFD:On("UNIT_SPELLCAST_SUCCEEDED", function(_, unit, _, spell)
    if secret(unit) or secret(spell) or unit ~= "player" or not fight or fight.over or not spell or AUTO[spell] then return end
    local item = itemSpell[spell]
    if item then
        fight.item = item
        remember("item", item)
        return
    end
    local name = WFD:SpellName(spell)
    if not name then return end
    fight.casts[name] = (fight.casts[name] or 0) + 1
    remember("cast", name)
end)

-- what is noted of a fight (also for the hardest fight of a day)
local function fightFacts(f, e)
    e.dur = floor(((f.over or GetTime()) - f.t0) + 0.5)
    e.hits, e.crits, e.miss, e.ward, e.item = f.hits, f.crits, f.miss, f.ward, f.item
    local casts = {}
    for name, n in pairs(f.casts) do casts[#casts + 1] = { name, n } end
    table.sort(casts, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
    for i = #casts, 4, -1 do casts[i] = nil end
    e.casts = #casts > 0 and casts or nil
    return e
end

local function newDeed(k, foe, f)
    local map, x, y = WFD:PlayerPos()
    local e = { t = time(), day = WFD:DayIndex(), k = k, foe = foe, my = (f and f.my) or myLevel(), zone = WFD.zoneName,
        map = map, x = x, y = y, gh = GetGameTime and GetGameTime() or nil }
    if f then fightFacts(f, e) end
    return e
end

local function addDeed(k, foe, f, extra)
    local C = WFD.C
    if not C or WFD.paused or WFD.demo then return end
    C.deeds = C.deeds or {}
    local e = newDeed(k, foe, f)
    for key, v in pairs(extra or {}) do e[key] = v end
    C.deeds[#C.deeds + 1] = e
    if #C.deeds > MAX_DEEDS then table.remove(C.deeds, 1) end
    -- the honours count on past the list (it keeps the last 300)
    local tot = C.deedTotals or {}
    C.deedTotals = tot
    tot[k] = (tot[k] or 0) + 1
    if k == "elite" and (e.lv == -1 or (e.lv or 0) - (e.my or 0) >= 3) then tot.goliath = (tot.goliath or 0) + 1 end
    WFD:Touch()
    return e
end

-- a creature fell: heroic if I stood alone against it and it was well above me
WFD:OnSignal("kill", function(_, name, m)
    local f = fight
    if not f or not m or (f.over and GetTime() - f.over > KILL_LATE) then return end
    if not (f.solo and solo()) then return end
    local my, lv, cls = f.my or myLevel(), m.level, m.cls
    if not my or not lv or not cls then return end
    if lv == -1 then lv = my + 10 end
    local k
    if (cls == "elite" or cls == "rareelite" or cls == "worldboss") and lv >= my + 2 then
        k = "elite"
    elseif (cls == "rare" or cls == "rareelite") and lv > my then
        k = "rare"
    end
    if k then
        f.deed = true
        addDeed(k, name, f, { lv = m.level, cls = cls })
    end
end)

-- the fight is over: a potion makes it a narrow escape; alone and many blows without one, a tough fight
WFD:On("PLAYER_REGEN_ENABLED", function()
    local f = fight
    if not f or f.over then return end
    f.over = GetTime()
    if not scanned then scanBags() end
    C_Timer.After(1, function()
        local dead = UnitIsDeadOrGhost("player")
        if not f.died and not secret(dead) and not dead then
            if f.item then
                addDeed("escape", f.foe, f)
            elseif not f.deed and f.solo and f.hits >= TOUGH_HITS and f.foe then
                local C = WFD.C
                if C and not WFD.paused and not WFD.demo then
                    local idx = WFD:DayIndex()
                    C.tough = C.tough or {}
                    local old = C.tough[idx]
                    if not old or (old.hits or 0) < f.hits then C.tough[idx] = newDeed("tough", f.foe, f) end
                end
            end
        end
        C_Timer.After(5, function() if fight == f then fight = nil end end)
    end)
end)

-- the last seconds before a death: the same things in a row become one ("hit twice"), at most six, oldest first
local function lastSeconds()
    local now, out = GetTime(), {}
    for _, e in ipairs(recent) do
        if now - e.t <= SCENE_SECS then
            local prev = out[#out]
            local dt = floor(now - e.t + 0.5)
            if prev and prev.k == e.k and prev.name == e.name and e.k ~= "crit" then
                prev.n = prev.n + 1
            else
                out[#out + 1] = { k = e.k, name = e.name, n = 1, dt = dt }
            end
        end
    end
    while #out > SCENE_MAX do table.remove(out, 1) end
    return out
end

WFD:OnSignal("death", function()
    local C = WFD.C
    if not C or WFD.paused or WFD.demo then return end
    local scene = lastSeconds()
    recent = {}
    WFD.lastScene = nil
    if fight then fight.died = true end      -- no escape for a fight that ended in a grave
    if #scene == 0 then return end
    WFD.lastScene = scene
    local f = C.fates and C.fates[#C.fates]
    if type(f) == "table" and f.t and time() - f.t <= 2 then f.last = scene end
end)

function WFD:Deeds()
    return self.C and self.C.deeds or {}
end

-- the strongest deed of a day that can be told (heroic before escape before the hardest fight), for the diary
function WFD:BestDeed(idx)
    local best, rank = nil, -1
    local function try(e)
        local r = type(e) == "table" and e.day == idx and RANK[e.k]
        if r and r > rank and (not self.DeedSentence or self:DeedSentence(e)) then best, rank = e, r end
    end
    for _, e in ipairs(self:Deeds()) do try(e) end
    try(self.C and type(self.C.tough) == "table" and self.C.tough[idx])
    return best
end

-- the deeds of the chronicle and the honours: heroic kills and escapes, not the tough fights
function WFD:IsDeed(e) return type(e) == "table" and (e.k == "elite" or e.k == "rare" or e.k == "escape") or false end

-- the last seconds as sentences: { dt, s } oldest first, "everything went dark" last
function WFD:SceneLines(scene, foe)
    local L = self.L
    local out = {}
    for _, e in ipairs(scene or {}) do
        local s
        if e.k == "hit" then
            s = foe and self:Count("%s hit me %d {time|times}.", foe, e.n) or self:Count("I was hit %d {time|times}.", e.n)
        elseif e.k == "crit" then
            s = L["Then a critical blow."]
        elseif e.k == "miss" then
            s = self:Count("I dodged %d {blow|blows}.", e.n)
        elseif e.k == "ward" then
            s = self:Count("I warded off %d {blow|blows}.", e.n)
        elseif e.k == "heal" then
            s = L["I was healed."]
        elseif e.k == "cast" then
            s = e.n > 1 and self:Count("I cast %s %d times.", e.name or "?", e.n) or format(L["I cast %s."], e.name or "?")
        elseif e.k == "item" then
            s = format(L["I used %s."], e.name or "?")
        end
        if s then out[#out + 1] = { dt = e.dt, s = s } end
    end
    out[#out + 1] = { s = L["Then everything went dark."], last = true }
    return out
end
