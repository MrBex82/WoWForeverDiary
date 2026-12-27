-- Searching the diary: the field in the head bar of the travel desk finds days, people, creatures, quests,
-- places, honours and parts. A click opens the view (or the card).
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local max, min, format = math.max, math.min, string.format

-- lower case, including the common accented capitals (string.lower only knows A-Z)
local UPPER = {
    ["Ä"] = "ä", ["Ö"] = "ö", ["Ü"] = "ü", ["É"] = "é", ["È"] = "è", ["À"] = "à", ["Ç"] = "ç", ["Ñ"] = "ñ",
    ["Á"] = "á", ["Í"] = "í", ["Ó"] = "ó", ["Ú"] = "ú", ["Ê"] = "ê", ["Ô"] = "ô", ["Â"] = "â", ["Õ"] = "õ", ["Ã"] = "ã",
}
local function lower(s)
    s = (s or ""):lower()
    for k, v in pairs(UPPER) do s = s:gsub(k, v) end
    -- Cyrillic capitals: А-П (D0 90-9F) -> а-п (D0 B0-BF), Р-Я (D0 A0-AF) -> р-я (D1 80-8F), Ё -> ё
    s = s:gsub("\208([\144-\175])", function(ch)
        local b = ch:byte()
        if b < 160 then return "\208" .. string.char(b + 32) end
        return "\209" .. string.char(b - 32)
    end):gsub("\208\129", "\209\145")
    return s
end

------------------------------------------------------------------------
-- The index, built when the panel opens (and again after the book changed)
------------------------------------------------------------------------
local index, indexAt

local function buildIndex()
    local C = WFD.C
    local out = {}
    local function add(kind, text, icon, go, hay, rank)
        if not text or text == "" then return end
        out[#out + 1] = { kind = kind, text = text, icon = icon, go = go, hay = lower(hay or text), rank = rank or 5 }
    end
    -- the card beside its album or register on the travel desk
    local VIEW_OF = { creature = "bestiary", catch = "fishbook", person = "people", companion = "companions" }
    local function toCard(kind, key)
        return function() UI:OpenShell({ view = VIEW_OF[kind], key = key }) end
    end
    local function toView(view) return function() UI:OpenShell({ view = view }) end end
    -- the parts of the travel desk
    for _, g in ipairs(UI.NAV or {}) do
        for _, key in ipairs(UI.PartsOf(g)) do
            if UI.PART_VIEW and UI.PART_VIEW[key] then
                add("part", UI.PartLabel(key), UI.Icon(g.icon or "journal"), function() UI:OpenShell(UI.PartRoute(key)) end, nil, 1)
            end
        end
    end
    -- regions and the places within them: their map page, else the day you first came there
    local placed = {}
    local function dayOf(t) return t and WFD:DayIndex(t) end
    local function toDay(d) return d and UI.DayGo(d) end
    for name, z in pairs(C.zones or {}) do
        if not placed[name] then
            placed[name] = true
            -- the map of a region is kept beside the regions (C.zoneMaps), not in its record
            local map = C.zoneMaps and C.zoneMaps[name]
            add("place", name, UI.Icon("map"), type(map) == "number" and function() UI:OpenShell({ view = "world", map = map }) end
                or toDay(z.day or dayOf(z.first)), nil, 4)
        end
        for sub, t in pairs(z.sub or {}) do
            if not placed[sub] then
                placed[sub] = true
                add("place", sub, UI.Icon("sight"), toDay(dayOf(type(t) == "number" and t or nil)), sub .. " " .. name, 5)
            end
        end
    end
    for key, n in pairs(C.npcs or {}) do
        if n.name then add("person", n.name, UI.Icon("people"), toCard("person", key), nil, 2) end
    end
    -- (a companion is found by the note about them too)
    for key, e in pairs(C.companions or {}) do
        local name = WFD:FullName(e) or key
        add("companion", name, UI.Icon("party"), toCard("companion", key), name .. " " .. (WFD:CompanionNote(key) or ""), 2)
    end
    for id, m in pairs(C.mobs or {}) do
        if m.name then add("creature", m.name, UI.Icon("bestiary"), toCard("creature", id), nil, 3) end
    end
    for id, e in pairs(C.catch or {}) do
        if e.name then add("catch", e.name, UI.FishIcon and UI.FishIcon(e, id) or UI.Icon("loot"), toCard("catch", id), nil, 3) end
    end
    -- what my other characters slew or caught and this one never did: found too, with who it was, and opened in
    -- the album of all characters
    local S = WFD:AccountData()
    local function whoOf(by)
        local names = {}
        for key in pairs(type(by) == "table" and by or {}) do
            local n = S.charNames and S.charNames[key] or (type(key) == "string" and key:match("([^%-]+)$"))
            if n and n ~= C.name and n ~= WFD:FullName(C) then names[#names + 1] = n end
        end
        table.sort(names)
        return names
    end
    local function others(kind, list, own, view)
        for id, e in pairs(list or {}) do
            if type(e) == "table" and type(e.n) == "string" and not (own and own[id]) then
                local who = whoOf(e.by)
                if #who > 0 then
                    add(kind, e.n .. "  (" .. table.concat(who, ", ") .. ")", UI.Icon(kind == "catch" and "fish" or "bestiary"),
                        function() UI:OpenShell({ view = view, scope = "account", key = id }) end, e.n, 4)
                end
            end
        end
    end
    others("creature", S.creatures, C.mobs, "bestiary")
    others("catch", S.catches, C.catch, "fishbook")
    -- a quest leads to the day it was done (or taken)
    for _, q in pairs(C.quests or {}) do
        if q.title then
            local t = q.done or q.acc
            local d = t and WFD:DayIndex(t)
            add("quest", q.title, UI.Icon("quests"), toDay(d) or toView("quests"), q.title .. " " .. (q.quote or ""), 3)
        end
    end
    -- treasures: every notable find, leading to the day it was first found
    local firstDay = {}
    for idx, d in pairs(C.days) do
        for id, e in pairs(d.loot or {}) do
            if (e.q or 1) >= 2 and e.link and (not firstDay[id] or idx < firstDay[id].day) then
                firstDay[id] = { day = idx, link = e.link }
            end
        end
    end
    for _, f in pairs(firstDay) do
        add("treasure", WFD:ItemName(f.link), WFD:ItemIcon(f.link) or UI.Icon("loot"),
            toDay(f.day) or toView("treasures"), nil, 4)
    end
    for _, h in ipairs(WFD.HONOURS or {}) do
        local tiers = C.honourTiers and C.honourTiers[h.key] or 0
        if not h.secret or tiers > 0 then
            add("honour", L[h.name], UI.IconPath(h.icon, "honour"), toView("honour"), nil, 4)
        end
    end
    -- every day: the told story and your own notes
    for d = 1, WFD:NumDays() do
        local p = UI.DayGo(d)
        if p and C.days[d] then
            local story = UI.storyCache[d] or WFD:Narrate(d)
            local own = C.dayNotes and C.dayNotes[d] or ""
            local zone = WFD:MainZone(C.days[d])
            out[#out + 1] = { kind = "day", day = d, text = format(L["Day %d"], d), full = story .. " " .. own,
                hay = lower(story .. " " .. own), icon = UI.Icon("journal"), go = p, rank = 6,
                zone = zone, zoneLow = zone and lower(zone) or "", level = WFD:LevelAt(WFD:DayTime(d) + 43000) }
        end
    end
    index, indexAt = out, time()
end

-- the words of a search ("wolf elwynn"); a single letter between them does not count
local function wordsOf(q)
    local out = {}
    for w in q:gmatch("%S+") do if #w > 1 then out[#out + 1] = w end end
    return out
end

-- where a search stands in a text: the words as they were typed, else every one of them somewhere in it (true: as
-- typed)
local function matchAt(hay, q, words)
    local pos = hay:find(q, 1, true)
    if pos then return pos, true end
    if #words < 2 then return nil end
    local first
    for _, w in ipairs(words) do
        local at = hay:find(w, 1, true)
        if not at then return nil end
        first = min(first or at, at)
    end
    return first, false
end

-- a few words around the match, cut at word ends and never inside a letter
local function snippet(full, hay, q)
    local s, typed = matchAt(hay, q, wordsOf(q))
    if not s then return "" end
    if not typed then q = "" end
    local a = max(1, s - 28)
    local b = min(#full, s + #q + 40)
    while a > 1 and full:byte(a) and full:byte(a) >= 128 and full:byte(a) < 192 do a = a - 1 end
    while b < #full and full:byte(b + 1) and full:byte(b + 1) >= 128 and full:byte(b + 1) < 192 do b = b + 1 end
    local text = full:sub(a, b):gsub("\n", " ")
    if a > 1 then text = "... " .. text:gsub("^%S*%s", "") end
    if b < #full then text = text:gsub("%s%S*$", "") .. " ..." end
    return text
end

-- a colour of the open style as the game writes it into a text (a fixed light gold could not be read on parchment)
function UI.TokCode(key)
    local r, g, b = UI.Tok(key)
    return format("|cff%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end
-- the words searched for, marked in a warm colour (lower case keeps the length of every letter)
local function mark(text, q)
    local low = lower(text)
    local s, e = low:find(q, 1, true)
    if s then return text:sub(1, s - 1) .. UI.TokCode("rubric") .. text:sub(s, e) .. "|r" .. text:sub(e + 1) end
    -- (several words: each where it stands first; one inside another is marked once)
    local spans = {}
    for _, w in ipairs(wordsOf(q)) do
        local a, b = low:find(w, 1, true)
        if a then spans[#spans + 1] = { a, b } end
    end
    table.sort(spans, function(x, y) return x[1] < y[1] or (x[1] == y[1] and x[2] > y[2]) end)
    local out, at = "", 1
    for _, sp in ipairs(spans) do
        if sp[1] >= at then
            out = out .. text:sub(at, sp[1] - 1) .. UI.TokCode("rubric") .. text:sub(sp[1], sp[2]) .. "|r"
            at = sp[2] + 1
        end
    end
    return out .. text:sub(at)
end

-- Filters for days, typed into the field: z:Elwynn (the region), lv:20-30 or lv:25 (the level), d:30 (the last
-- 30 days); z:"Hillsbrad Foothills" for a name with spaces. Filters alone list the days that fit.
local function parseFilters(q)
    local f = {}
    q = q:gsub('z:"([^"]*)"', function(v) f.zone = v return "" end)
    q = q:gsub("z:(%S+)", function(v) f.zone = v return "" end)
    q = q:gsub("lv:(%d+)%-(%d+)", function(a, b) f.lo, f.hi = tonumber(a), tonumber(b) return "" end)
    q = q:gsub("lv:(%d+)", function(a) f.lo, f.hi = tonumber(a), tonumber(a) return "" end)
    q = q:gsub("d:(%d+)", function(a) f.last = tonumber(a) return "" end)
    if not (f.zone or f.lo or f.last) then return nil, q end
    return f, q:gsub("^%s+", ""):gsub("%s+$", "")
end

local function find(q, kind)
    q = lower(q):gsub("^%s+", ""):gsub("%s+$", "")
    local filters
    filters, q = parseFilters(q)
    -- (a number alone, or "day 12": that day comes first, 27.12.)
    local number = not filters and tonumber(q:match("^%d+$") or q:match("^" .. lower(L["Day %d"]):gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0"):gsub("%%d", "(%%d+)") .. "$"))
    if not filters and #q < 2 and not number then return {} end
    if filters then kind = "day" end
    -- built again when it is older than half a minute (the diary grows while you play)
    if not index or not indexAt or time() - indexAt > 30 then buildIndex() end
    local hits = {}
    local words = wordsOf(q)
    local today = WFD:NumDays()
    for _, e in ipairs(index) do
        -- (the companions belong to the people)
        if not kind or e.kind == kind or (kind == "person" and e.kind == "companion") then
            local ok, pos, typed = true, 1, true
            if filters then
                if filters.zone and not (e.zoneLow or ""):find(filters.zone, 1, true) then ok = false end
                if filters.lo and not (e.level and e.level >= filters.lo and e.level <= filters.hi) then ok = false end
                if filters.last and not (e.day and e.day > today - filters.last) then ok = false end
                if ok and #q > 0 then pos, typed = matchAt(e.hay, q, words) ok = pos ~= nil end
            else
                pos, typed = matchAt(e.hay, q, words)
                ok = pos ~= nil
            end
            local exact = number ~= nil and e.day == number
            -- (one figure alone finds its day only, not every text with that figure in it)
            if number and #q < 2 then ok = false end
            if ok or exact then hits[#hits + 1] = { e = e, starts = typed and pos == 1, typed = typed, exact = exact or nil } end
        end
    end
    -- by rank, and within a rank by kind (the results are shown in groups of one kind)
    local dayFirst = false
    for _, h in ipairs(hits) do if h.exact then dayFirst = true end end
    table.sort(hits, function(a, b)
        if dayFirst then
            if (a.exact or false) ~= (b.exact or false) then return a.exact == true end
            if (a.e.kind == "day") ~= (b.e.kind == "day") then return a.e.kind == "day" end
        end
        if a.e.rank ~= b.e.rank then return a.e.rank < b.e.rank end
        if a.e.kind ~= b.e.kind then return a.e.kind < b.e.kind end
        if a.typed ~= b.typed then return a.typed end
        if a.starts ~= b.starts then return a.starts end
        if a.e.day and b.e.day then return a.e.day > b.e.day end
        return a.e.text < b.e.text
    end)
    return hits, q, filters ~= nil
end

------------------------------------------------------------------------
-- What the results are called
------------------------------------------------------------------------
local KIND_LABEL = {
    part = "Parts", person = "Acquaintance", companion = "Companions", creature = "Bestiary", quest = "Quest", place = "Maps",
    honour = "Honour", day = "Diary", treasure = "Treasures", catch = "Angler's log",
}

------------------------------------------------------------------------
-- The names in a story as links (Weniger-Klicks-Plan, 27.12.)
------------------------------------------------------------------------
-- name -> the way to its page: regions and the places in them (their map), companions, people, creatures; false for
-- the title of a quest, in which no name is a link of its own
local names, namesAt, namesOf
local function nameList()
    local C = WFD.C
    if names and namesOf == C and time() - namesAt <= 30 then return names end
    local out = {}
    local function add(name, route)
        if type(name) == "string" and #name >= 3 and out[name] == nil then out[name] = route end
    end
    for _, q in pairs(C.quests or {}) do add(q.title, false) end
    for name, z in pairs(C.zones or {}) do
        local map = C.zoneMaps and C.zoneMaps[name]
        if type(map) == "number" then
            add(name, { view = "world", map = map })
            for sub in pairs(type(z) == "table" and z.sub or {}) do add(sub, { view = "world", map = map }) end
        end
    end
    for key, e in pairs(C.companions or {}) do add(WFD:FullName(e), { view = "companions", key = key }) end
    -- (several of one name: the one met or slain most, so that a name always leads to the same page)
    local function best(list, view, count)
        local top = {}
        for key, e in pairs(list or {}) do
            local n = type(e) == "table" and not e.obj and type(e.name) == "string" and e.name
            if n then
                local c, t = tonumber(e[count]) or 0, top[n]
                if not t or c > t.c or (c == t.c and tostring(key) < tostring(t.key)) then top[n] = { c = c, key = key } end
            end
        end
        for n, t in pairs(top) do add(n, { view = view, key = t.key }) end
    end
    best(C.npcs, "people", "talks")
    best(C.mobs, "bestiary", "kills")
    names, namesAt, namesOf = out, time(), C
    return out
end

-- is there a letter right before (dir -1) or after (1) this place of a text? The quotation marks and dashes are none.
local function letterAt(text, i, dir)
    local b = text:byte(i)
    if not b then return false end
    if b < 128 then return b == 45 or text:sub(i, i):find("%w") ~= nil end
    while dir < 0 and b and b >= 128 and b < 192 do i = i - 1 b = text:byte(i) end
    return b ~= 226 and b ~= 194
end

-- the links of one story: Find(text) gives { from, to, number } of the names in it, each name only where it stands
-- first (a page full of gold would be restless); Go(number) opens the page
local function nameLinks()
    local list = nameList()
    local me = { used = {}, routes = {}, labels = {} }
    function me:Find(text)
        -- (nothing inside colours, pictures and links of the game)
        local function blank(s) return ("\1"):rep(#s) end
        local t = text:gsub("|c%x%x%x%x%x%x%x%x.-|r", blank):gsub("|H.-|h.-|h", blank):gsub("|T.-|t", blank):gsub("|A.-|a", blank)
        local found = {}
        for name in pairs(list) do if t:find(name, 1, true) then found[#found + 1] = name end end
        table.sort(found, function(a, b) if #a ~= #b then return #a > #b end return a < b end)
        local spans = {}
        for _, name in ipairs(found) do
            local route, at = list[name], 1
            -- (languages written without spaces have no letter to stop at)
            local dense = name:byte(1) >= 227
            while true do
                local a, b = t:find(name, at, true)
                if not a then break end
                at = b + 1
                local after = b + 1
                if text:sub(after, after) == "s" then after = after + 1 end          -- (Westfalls)
                if dense or not (letterAt(t, a - 1, -1) or letterAt(t, after, 1)) then
                    if route and not self.used[name] then
                        self.used[name] = true
                        local n = #self.routes + 1
                        self.routes[n], self.labels[n] = route, name
                        spans[#spans + 1] = { a, b, n }
                    end
                    -- (a shorter name inside this one is none of its own)
                    t = t:sub(1, a - 1) .. ("\1"):rep(b - a + 1) .. t:sub(b + 1)
                end
            end
        end
        table.sort(spans, function(x, y) return x[1] < y[1] end)
        return spans
    end
    function me:Go(n)
        local r = self.routes[n]
        if not r then return end
        local route = {}
        for k, v in pairs(r) do route[k] = v end
        UI:OpenShell(route)
    end
    return me
end

-- for the search field in the head bar of the travel desk: the same index, the same ranking, the same marks
-- (Find gives the hits, the words searched for, and whether filters for days were typed)
UI.Search = {
    Find = function(q, kind) return find(q or "", kind) end,
    Snippet = snippet,
    Mark = mark,
    KindLabel = function(kind) return L[KIND_LABEL[kind] or "Diary"] end,
    Forget = function() index, names = nil, nil end,
    NameLinks = nameLinks,
}
