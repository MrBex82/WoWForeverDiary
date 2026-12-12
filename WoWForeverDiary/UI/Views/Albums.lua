-- The two albums on the travel desk: the bestiary and the angler's log. The trading cards are the ones of the book
-- (Parts.lua, sections PagesAppendix and PagesFishing); what is new is how they are found: one scrolling collection in groups,
-- chips to narrow it down, a field for a name, an order, and the card of a creature or a catch beside the list.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local R = UI.Router
local format = string.format

-- (the labels of chips, orders and buttons are keys, translated when the view is built:
-- L["Rare and bosses"] L["Connoisseurs"] L["Nemeses"] L["Still to find"] L["By area"] L["By kind"]
-- L["Most slain"] L["Closest to the next card"] L["Last slain"] L["Hunting grounds"] L["Fish"] L["Treasure"] L["Junk"]
-- L["Odds and ends"] L["By water"] L["Most caught"] L["Newest first"] L["Waters and tackle"] L["All"] L["All characters"])

local matches = UI.Matches

-- entries grouped by a key, the groups in the order their first entry came
local groupBy = UI.GroupBy

local function sortedSection(title, list, cmp)
    table.sort(list, cmp)
    return { { title = title, items = list } }
end

-- the group of the area I am standing in goes first, so the album opens where I am
local function hereFirst(out)
    -- (the catches name their water by the map they were caught on, the zone's or a cave's within it)
    local here, map = WFD.zoneName, C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    local onMap = map and WFD:MapName(map)
    if not here and not onMap then return out end
    for i, g in ipairs(out) do
        if g.title == here or g.title == onMap then
            if i > 1 then table.remove(out, i) table.insert(out, 1, g) end
            break
        end
    end
    return out
end

------------------------------------------------------------------------
-- The whole account: under the tab "All characters" both albums show every kind any of my characters knows, with
-- the kills or catches of all of them added up (WFDiaryDB.creatures / .catches, field by = { [character] = count };
-- each character writes its own counts at login, see Modules/Creatures.lua and Modules/Fishing.lua)
------------------------------------------------------------------------
local function accountMode(view)
    local v = UI.ViewInstance and UI.ViewInstance(view)
    return v and v.state and v.state.chip == "account" or false
end

-- the name of a character from its key: the name kept for it (its GUID as key), else the end of "Realm-Name"
local function nameOfKey(key)
    local names = WFD.S and WFD.S.charNames
    if names and names[key] then return names[key] end
    return key and key:match("([^%-]+)$") or key or "?"
end

local function addUp(by)
    local total = 0
    for _, n in pairs(by or {}) do total = total + (tonumber(n) or 0) end
    return total
end

-- the counts per character of one kind: the account's, with this character's own count as it is now
local function countsOf(shared, ownCount)
    local by = {}
    for k, n in pairs(shared and shared.by or {}) do by[k] = n end
    if ownCount then by[WFD:AccountKey()] = ownCount end
    return by
end

-- one line per character, the most first, this character in the colour of headings
local function countLines(rp, head, by)
    local me = WFD:AccountKey()
    local rows = {}
    for k, n in pairs(by) do rows[#rows + 1] = { k = k, n = tonumber(n) or 0 } end
    table.sort(rows, function(a, b) return a.n > b.n end)
    rp:Head(head, WFD:Int(addUp(by)))
    for _, r in ipairs(rows) do
        rp:Line({ name = nameOfKey(r.k), nameKey = (r.k == me) and "title" or "ink", right = WFD:Int(r.n) })
    end
    rp:Gap(4)
    rp:Text(L["My other characters count once they have been logged in with this version."], "muted", "small")
end

------------------------------------------------------------------------
-- The bestiary
------------------------------------------------------------------------
UI.PART_VIEW.bestiary = "bestiary"

local function nemesisOf(m)
    local n = WFD.C.nemesis and WFD.C.nemesis[m.name or ""]
    return n and (n.n or 0) > 0
end

local function accountCreatures(state)
    local C, S = WFD.C, WFD.S
    local list, seen = {}, {}
    local function add(id, own, e)
        local by = countsOf(e, own and own.kills)
        -- a kind no character has counted yet (they last logged in before this version): a covered card with
        -- the hint who knows it, not a sketch that says "slain 0 times"
        if not own and next(by) == nil then
            seen[id] = true
            local zone = e.z or (e.m and WFD:MapName(e.m)) or "?"
            if matches(state.q, e.n, zone) then list[#list + 1] = { id = id, hint = true, h = e, zone = zone } end
            return
        end
        local m = {
            name = (own and own.name) or (e and e.n), level = (own and own.level) or (e and e.lv),
            cls = (own and own.cls) or (e and e.cls), boss = (own and own.boss) or (e and e.boss),
            rare = (own and own.rare) or (e and e.rare), ctype = own and own.ctype,
            zone = (own and own.zone) or (e and e.z), first = own and own.first, last = own and own.last,
            kills = addUp(by),
        }
        seen[id] = true
        if matches(state.q, m.name, m.zone, m.ctype) then
            list[#list + 1] = { id = id, m = m, account = true, zone = m.zone or "?" }
        end
    end
    if not WFD.demo then
        for id, e in pairs(S and S.creatures or {}) do
            if type(id) == "number" then add(id, C.mobs[id], e) end
        end
    end
    for id, own in pairs(C.mobs or {}) do
        if not seen[id] then add(id, own, nil) end
    end
    -- (covered cards have no name to sort by and come after the others of their area)
    local function nameOf(a) return a.m and a.m.name or "" end
    table.sort(list, function(a, b)
        if (a.hint and 1 or 0) ~= (b.hint and 1 or 0) then return not a.hint end
        return nameOf(a) < nameOf(b)
    end)
    for i, e in ipairs(list) do e.num = i end
    if state.sort == "kills" then
        return sortedSection(nil, list, function(a, b) return (a.m and a.m.kills or -1) > (b.m and b.m.kills or -1) end)
    end
    local out = groupBy(list, function(e) return e.zone end)
    table.sort(out, function(a, b) return a.title < b.title end)
    for _, g in ipairs(out) do g.right = UI.KindsText(#g.items) end
    return hereFirst(out)
end

-- the card of a kind for the whole account: who of my characters slew it how often
local function creatureAccountReport(rp, id)
    local S, C = WFD.S, WFD.C
    local e = not WFD.demo and S and S.creatures and S.creatures[id] or nil
    local own = C.mobs[id]
    if not e and not own then return end
    local name = (own and own.name) or (e and e.n) or "?"
    rp:Kicker(L["All characters"])
    rp:Title(name)
    local zone = (own and own.zone) or (e and e.z)
    if zone then rp:Text(zone, "soft", "body") end
    local mid = UI.ModelIdFor(id, name)
    rp:Model(mid, 170, not mid and L["In this place the game keeps secret what the creatures look like."] or nil)
    countLines(rp, L["Slain by my characters"], countsOf(e, own and own.kills))
    if own then
        rp:Gap(6)
        rp:Link(L["My own card"], nil, function() R.Go({ view = "bestiary", key = id }) end)
    end
end

local function bestiaryData(state)
    if state.chip == "account" then return accountCreatures(state) end
    local arr = UI.BestiaryCollection()
    local hintsByZone = WFD.CreatureHints and WFD:CreatureHints() or {}
    local chip, q = state.chip, state.q
    local own = {}
    if chip ~= "find" then
        for _, e in ipairs(arr) do
            local m = e.m
            local rk, st = UI.RarityOf(m), WFD:MobStage(m)
            local ok = chip == "all" or (chip == "rare" and (rk == "rare" or rk == "boss"))
                or (chip == "master" and st == 3) or (chip == "nemesis" and nemesisOf(m))
            if ok and matches(q, m.name, m.zone, m.ctype) then
                e.zone = m.zone or "?"
                own[#own + 1] = e
            end
        end
    end
    -- covered cards: what you saw yourself under "all", every hint (other characters too) under "still to find"
    local hints, hiddenIn = {}, {}
    for z, list in pairs(hintsByZone) do
        hiddenIn[z] = #list
        if chip == "all" or chip == "find" then
            for _, h in ipairs(list) do
                if (chip == "find" or h.sighted) and matches(q, h.sighted and h.h.n, z) then hints[#hints + 1] = h end
            end
        end
    end
    table.sort(hints, function(a, b)
        if (a.sighted and 1 or 0) ~= (b.sighted and 1 or 0) then return a.sighted and true or false end
        return (a.h.lv or 0) < (b.h.lv or 0)
    end)

    local sort = state.sort
    if sort == "kills" then
        return sortedSection(nil, own, function(a, b) return (a.m.kills or 0) > (b.m.kills or 0) end)
    elseif sort == "last" then
        return sortedSection(nil, own, function(a, b) return (a.m.last or 0) > (b.m.last or 0) end)
    elseif sort == "next" then
        local list = {}
        for _, e in ipairs(own) do if WFD:MobStage(e.m) < 3 then list[#list + 1] = e end end
        local function left(m)
            return WFD.STAGE_MASTER - (m.kills or 0)
        end
        return sortedSection(L["Almost there"], list, function(a, b) return left(a.m) < left(b.m) end)
    elseif sort == "kind" then
        local out = groupBy(own, function(e) return e.m.ctype or L["Other"] end)
        table.sort(out, function(a, b) return #a.items > #b.items end)
        for _, g in ipairs(out) do g.right = UI.KindsText(#g.items) end
        if #hints > 0 then out[#out + 1] = { title = L["Not yet discovered"], items = hints } end
        return out
    end
    -- by area, the areas in the order of their first kill; covered cards after the own ones of their area
    local all = {}
    for _, e in ipairs(own) do all[#all + 1] = e end
    for _, h in ipairs(hints) do all[#all + 1] = h end
    local out = groupBy(all, function(e) return e.zone end)
    for _, g in ipairs(out) do
        local mine = 0
        for _, e in ipairs(g.items) do if not e.hint then mine = mine + 1 end end
        local hidden = hiddenIn[g.title] or 0
        g.right = UI.KindsText(mine) .. (hidden > 0 and (", " .. format(L["%d to discover"], hidden)) or "")
        g.frac = (mine + hidden > 0) and mine / (mine + hidden) or nil
    end
    return hereFirst(out)
end

UI.CollectionView({
    key = "bestiary", label = "Bestiary", group = "hunt",
    glance = { { sort = "kills" }, { sort = "last" } },
    glanceLine = function(e)
        local m = e.m or {}
        return { name = m.name or "?", sub = m.zone, right = WFD:Count("%d kills", m.kills or 0) }
    end,
    chips = { { "all", "All" }, { "rare", "Rare and bosses" }, { "master", "Connoisseurs" },
{ "nemesis", "Nemeses" }, { "find", "Still to find" }, { "account", "All characters" } },
    sorts = { { "zone", "By area" }, { "kind", "By kind" }, { "kills", "Most slain" },
        { "next", "Closest to the next card" }, { "last", "Last slain" } },
    lead = function()
        local kinds, kills, best = 0, 0, nil
        for _, m in pairs(WFD.C.mobs or {}) do
            kinds = kinds + 1
            kills = kills + (m.kills or 0)
            if m.name and (not best or (m.kills or 0) > (best.kills or 0)) then best = m end
        end
        if kinds == 0 or not best then return nil end
        -- (the one met most often stands first on the right page, "most slain": not twice; D2/D5, 11.12.)
        return WFD:Count("So far I have slain %d {creature|creatures} of %d {kind|kinds}.", kills, kinds)
    end,
    summary = function()
        local C = WFD.C
        local kinds, kills, masters, rare = 0, 0, 0, 0
        for _, m in pairs(C.mobs) do
            kinds = kinds + 1
            kills = kills + (m.kills or 0)
            if WFD:MobStage(m) == 3 then masters = masters + 1 end
            local rk = UI.RarityOf(m)
            if rk == "rare" or rk == "boss" then rare = rare + 1 end
        end
        local _, hidden = WFD:CreatureHints()
        local out = { { kinds, L["Kinds"] }, { WFD:Int(kills), L["Slain"], n = kills }, { masters, L["Connoisseur"] },
            { rare, L["Rare and bosses"] }, { hidden or 0, L["To discover"] } }
        -- (the lead already tells the kills and kinds; a sentence, not captions in capitals, 8.12.)
        out.say = L["I know {3} {3:kind|kinds} well, {4} rare ones and bosses, and {5} still to discover."]
        -- (no "0 kinds I know well, 0 rare ones": D10, 11.12.)
        if masters == 0 and rare == 0 then
            out.say = (hidden or 0) > 0 and L["{5} {5:kind still waits|kinds still wait} for me."] or nil
            if not out.say then return {} end
        end
        return out
    end,
    data = bestiaryData,
    cell = {
        w = UI.CREATURE_CARD_W, h = UI.CREATURE_CARD_H, gap = 12, grow = true,
        make = function(parent) return UI.NewCreatureCard(parent) end,
        fill = function(f, item)
            local e = item.entry
            f:SetEntry(e, nil, e.zone)
        end,
    },
    detail = function(rp, id)
        if accountMode("bestiary") then creatureAccountReport(rp, id) else UI.CreatureReport(rp, id) end   -- (Parts.lua, Cards)
    end,
    keyOf = function(e) if not e.hint then return e.id end end,
    newAt = function(e) return e.m and e.m.first end,
    empty = function(state)
        if next(WFD.C.mobs) == nil then return { icon = UI.Icon("bestiary"), title = L["Nothing here yet."], hint = L["Every creature I slay gets its card here: where it lives, how often it fell, what it left behind."], button = { L["Hunting grounds"], UI.PartRoute("huntgrounds") } } end
        return L["Nothing matches this choice."]
    end,
    extra = { { "Hunting grounds", function() R.Go(UI.PartRoute("huntgrounds")) end } },
})

------------------------------------------------------------------------
-- The angler's log
------------------------------------------------------------------------
UI.PART_VIEW.fishbook = "fishbook"

local function accountCatches(state)
    local C, S = WFD.C, WFD.S
    local list, seen = {}, {}
    local function add(id, own, a)
        local by = countsOf(a, own and own.n)
        -- a catch no character has counted yet: a covered card with the hint who knows it (see above)
        if not own and next(by) == nil then
            seen[id] = true
            if matches(state.q, a.n, a.z) then list[#list + 1] = { id = id, hint = true, h = a, zone = a.z or "?" } end
            return
        end
        local e = {
            name = (own and own.name) or (a and a.n), q = (own and own.q) or (a and a.q) or 1,
            kind = (own and own.kind) or (a and a.kind), icon = own and own.icon, link = own and own.link,
            first = own and own.first, n = addUp(by),
        }
        local zone = a and a.z
        if not zone and own then
            local best, bn = nil, -1
            for map, n in pairs(own.zones or {}) do if n > bn then best, bn = map, n end end
            zone = best and WFD:MapName(best) or nil
        end
        seen[id] = true
        if matches(state.q, e.name, zone) then
            list[#list + 1] = { id = id, e = e, account = true, zone = zone or "?" }
        end
    end
    if not WFD.demo then
        for id, a in pairs(S and S.catches or {}) do
            if type(id) == "number" and id > 0 then add(id, C.catch and C.catch[id], a) end
        end
    end
    for id, own in pairs(C.catch or {}) do
        if not seen[id] then add(id, own, nil) end
    end
    local function nameOf(a) return a.e and a.e.name or "" end
    table.sort(list, function(a, b)
        if (a.hint and 1 or 0) ~= (b.hint and 1 or 0) then return not a.hint end
        return nameOf(a) < nameOf(b)
    end)
    for i, a in ipairs(list) do a.num = i end
    if state.sort == "most" then
        return sortedSection(nil, list, function(a, b) return (a.e and a.e.n or -1) > (b.e and b.e.n or -1) end)
    end
    local out = groupBy(list, function(a) return a.zone end)
    table.sort(out, function(a, b) return a.title < b.title end)
    for _, g in ipairs(out) do g.right = UI.KindsText(#g.items) end
    return hereFirst(out)
end

-- the card of a catch for the whole account: who of my characters caught it how often
local function catchAccountReport(rp, id)
    local S, C = WFD.S, WFD.C
    local a = not WFD.demo and S and S.catches and S.catches[id] or nil
    local own = C.catch and C.catch[id]
    if not a and not own then return end
    local e = { name = (own and own.name) or (a and a.n), q = (own and own.q) or (a and a.q) or 1,
        kind = (own and own.kind) or (a and a.kind), icon = own and own.icon, link = own and own.link }
    local k = UI.FISH_KINDS[e.kind or "other"] or UI.FISH_KINDS.other
    local qc = UI.FISH_QCOL[math.min(5, e.q or 1)] or UI.FISH_QCOL[1]
    rp:Kicker(L["All characters"])
    rp:Title(e.name or "?")
    rp:Chips({ { L[k.label], "gold" } })
    rp:Icons({ { UI.FishIcon(e, id), { qc[1], qc[2], qc[3] }, e.link } })
    countLines(rp, L["Caught by my characters"], countsOf(a, own and own.n))
    if own then
        rp:Gap(6)
        rp:Link(L["My own card"], nil, function() R.Go({ view = "fishbook", key = id }) end)
    end
end

local function fishData(state)
    if state.chip == "account" then return accountCatches(state) end
    local arr = UI.CatchCollection()
    local hintsByZone = WFD.CatchHints and WFD:CatchHints() or {}
    local chip, q = state.chip, state.q
    local own = {}
    if chip ~= "find" then
        for _, a in ipairs(arr) do
            local kind = a.e.kind or "other"
            if (chip == "all" or chip == kind) and matches(q, a.e.name, a.zone) then own[#own + 1] = a end
        end
    end
    local hints, hiddenIn = {}, {}
    for z, list in pairs(hintsByZone) do
        hiddenIn[z] = #list
        if chip == "find" then
            for _, h in ipairs(list) do
                if matches(q, z) then hints[#hints + 1] = h end
            end
        end
    end
    local sort = state.sort
    if sort == "most" then
        return sortedSection(nil, own, function(a, b) return (a.e.n or 0) > (b.e.n or 0) end)
    elseif sort == "new" then
        return sortedSection(nil, own, function(a, b) return (a.e.first or 0) > (b.e.first or 0) end)
    elseif sort == "kind" then
        local out = groupBy(own, function(a) return L[(UI.FISH_KINDS[a.e.kind or "other"] or UI.FISH_KINDS.other).label] end)
        for _, g in ipairs(out) do g.right = UI.KindsText(#g.items) end
        return out
    end
    local all = {}
    for _, a in ipairs(own) do all[#all + 1] = a end
    for _, h in ipairs(hints) do all[#all + 1] = h end
    local out = groupBy(all, function(a) return a.zone end)
    for _, g in ipairs(out) do
        local mine = 0
        for _, a in ipairs(g.items) do if not a.hint then mine = mine + 1 end end
        local hidden = hiddenIn[g.title] or 0
        g.right = UI.KindsText(mine) .. (hidden > 0 and (", " .. format(L["%d to discover"], hidden)) or "")
        g.frac = (mine + hidden > 0) and mine / (mine + hidden) or nil
    end
    return hereFirst(out)
end

UI.CollectionView({
    key = "fishbook", label = "Angler's log", group = "hunt",
    glance = { { sort = "most" }, { sort = "new" } },
    glanceLine = function(a)
        local e = a.e or {}
        return { name = e.name or "?", right = UI.ShortCount(e.n or 0) }
    end,
    chips = { { "all", "All" }, { "fish", "Fish" }, { "treasure", "Treasure" }, { "junk", "Junk" },
        { "other", "Odds and ends" }, { "find", "Still to find" }, { "account", "All characters" } },
    sorts = { { "zone", "By water" }, { "kind", "By kind" }, { "most", "Most caught" }, { "new", "Newest first" } },
    lead = function()
        local s = WFD:CatchSummary()
        if (s.total or 0) == 0 then return nil end
        return WFD:Count("%d {fish|fish} of %d {kind|kinds} have gone onto my hook so far.", s.total, s.species)
    end,
    summary = function()
        local s = WFD:CatchSummary()
        local _, hidden = WFD:CatchHints()
        local out = { { s.species, L["Kinds"] }, { WFD:Int(s.total), L["Caught"], n = s.total }, { WFD:Int(s.casts), L["Casts"], n = s.casts },
            { hidden or 0, L["To discover"] } }
        out.say = L["{3} {3:cast|casts}, and {4} still to discover."]
        return out
    end,
    data = fishData,
    cell = {
        w = UI.CATCH_CARD_W, h = UI.CATCH_CARD_H, gap = 12, grow = true,
        make = function(parent)
            local f = CreateFrame("Frame", nil, parent)
            f.pool = UI.NewPool(f)
            return f
        end,
        fill = function(f, item)
            f.pool:Begin()
            UI.DrawCatchCard(f.pool, f, 0, 0, item.entry)
            f.pool:End()
        end,
    },
    detail = function(rp, id)
        if accountMode("fishbook") then catchAccountReport(rp, id) else UI.CatchReport(rp, id) end   -- (Parts.lua, Cards)
    end,
    keyOf = function(a) if not a.hint then return a.id end end,
    newAt = function(a) return a.e and a.e.first end,
    empty = function()
        if next(WFD.C.catch or {}) == nil then return { icon = UI.Icon("fish"), title = L["Nothing here yet."], hint = L["Fish with a rod anywhere: every new catch gets its card here."], button = { L["Waters and tackle"], UI.PartRoute("fishwaters") } } end
        return L["Nothing matches this choice."]
    end,
    extra = { { "Waters and tackle", function() R.Go(UI.PartRoute("fishwaters")) end } },
})
