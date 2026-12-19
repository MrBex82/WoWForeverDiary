-- The chronicle on the travel desk, to be read rather than turned: the milestones as a timeline by day, the first
-- times, the records, the level timeline, the year book and the gallery of painted moments.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local max, format = math.max, string.format

-- (labels are keys, translated when the view is built:
-- L["All"] L["Levels"] L["Bosses and rares"] L["Finds"] L["Honours"] L["Places"] L["Newest first"] L["Oldest first"]
-- L["Experienced"] L["Still to come"])

local function dayGo(day) return UI.DayGo(day) end

------------------------------------------------------------------------
-- Milestones: a timeline, day by day
------------------------------------------------------------------------
-- which kinds of moment a chip shows
local KINDS = {
    level = { level = true },
    fight = { boss = true, rare = true, dungeon = true, kills = true, death = true },
    find = { epic = true, rareitem = true, wealth = true, catch = true },
    honour = { honour = true, challenge = true, weekly = true, first = true, capsule = true },
    place = { zone = true, landmark = true },
}

local function milestoneData(state)
    local list = {}
    for _, ev in ipairs(WFD.C.events or {}) do
        if UI.SEAL[ev.k] and (ev.k ~= "challenge" or ev.all) then
            local ok = state.chip == "all" or (KINDS[state.chip] and KINDS[state.chip][ev.k])
            if ok and UI.ListMatches(state.q, ev.s) then list[#list + 1] = ev end
        end
    end
    local old = state.sort == "old"
    table.sort(list, function(a, b) if old then return a.t < b.t end return a.t > b.t end)
    -- one group per day, with its date
    local out, cur = {}, nil
    for _, ev in ipairs(list) do
        local day = ev.day or WFD:DayIndex(ev.t)
        if not cur or cur.day ~= day then
            cur = { day = day, title = format(L["Day %d"], day) .. ", " .. WFD:LongDate(day), items = {},
                short = format(L["Day %d"], day) .. ", " .. WFD:DateStr(day) }
            out[#out + 1] = cur
        end
        cur.items[#cur.items + 1] = ev
    end
    for _, g in ipairs(out) do g.right = tostring(#g.items) end
    return out
end

-- a moment is known by its time and kind
local function momentKey(ev) return tostring(ev.t) .. ":" .. tostring(ev.k) end
local function momentBy(key)
    for _, ev in ipairs(WFD.C.events or {}) do if momentKey(ev) == key then return ev end end
end

-- where a moment can be read further: its card, its part, its map
local function momentLinks(rp, ev)
    local R = UI.Router
    if ev.npc and (ev.k == "boss" or ev.k == "rare") then
        rp:Link(L["Bestiary"], nil, function() R.Go({ view = "bestiary", key = ev.npc }) end, L["Click for the wanted poster."], UI.Icon("bestiary"))
    end
    local PART = { level = "levels", dungeon = "runs", landmark = "landmarks", honour = "honour", first = "firsts",
        capsule = "capsule", weekly = "tasks", challenge = "tasks", catch = "fishbook" }
    local part = PART[ev.k]
    if part and UI.PART_VIEW[part] then
        local route = UI.PartRoute(part)
        if ev.k == "catch" and ev.item then route.key = ev.item end
        rp:Link(UI.PartLabel(part), nil, function() R.Go(route) end, L["Click to open."])
    end
    if ev.map then
        rp:Link(L["Show on the world map"], nil, function() R.Go({ view = "world", map = ev.map }) end)
    end
end

-- the words the day's story names a moment by: the name after the colon ("Rare creature slain: Mother Fang"), a
-- level as the story writes it ("Level 10")
local function momentTerms(s, k)
    if not s then return nil end
    if k == "level" then
        local lv = tonumber(s:match("%d+"))
        return lv and { format(L["Level %d"], lv) } or nil
    end
    local name = s:match("^.-:%s*(.+)$")
    return name and { (name:gsub("!$", "")) } or nil
end
UI.MomentTerms = momentTerms

local function momentReport(rp, key)
    local ev = momentBy(key)
    if not ev then return end
    rp:Kicker(L[UI.SEAL_LABEL[ev.k] or "Moment"])
    rp:Title(ev.s or "?")
    local day = ev.day or WFD:DayIndex(ev.t)
    rp:EntryHead({ zone = ev.zone, t = ev.t, day = day, terms = momentTerms(ev.s, ev.k), noLevel = ev.k == "level" })
    if ev.gear and next(ev.gear) then rp:Gap(4) rp:Picture(ev, 140, true) end
    rp:OpenDay(day)
    -- (the name of the file only outside the book: in the book the picture says enough; 8.12.)
    if ev.shot and not UI.Kit.IsBook() then rp:Text(L["Screenshot:"] .. " " .. ev.shot, "muted", "small") end
    rp:Gap(4)
    momentLinks(rp, ev)
end
UI.MomentLinks = momentLinks

UI.CollectionView({
    key = "milestones", label = "Milestones", group = "chronicle",
    glance = { { sort = "old", one = "My first milestone" } },
    chips = { { "all", "All" }, { "level", "Levels" }, { "fight", "Bosses and rares" }, { "find", "Finds" },
        { "honour", "Honours" }, { "place", "Places" } },
    sorts = { { "new", "Newest first" }, { "old", "Oldest first" } },
    lead = function()
        local n, days, nd = 0, {}, 0
        for _, ev in ipairs(WFD.C.events or {}) do
            if UI.SEAL[ev.k] and (ev.k ~= "challenge" or ev.all) then
                n = n + 1
                if ev.day and not days[ev.day] then days[ev.day] = true nd = nd + 1 end
            end
        end
        if n == 0 then return nil end
        return WFD:Count("My diary holds %d {milestone|milestones} from %d {day|days}.", n, nd)
    end,
    summary = function()
        local n, days = 0, {}
        local nd = 0
        for _, ev in ipairs(WFD.C.events or {}) do
            if UI.SEAL[ev.k] and (ev.k ~= "challenge" or ev.all) then
                n = n + 1
                if ev.day and not days[ev.day] then days[ev.day] = true nd = nd + 1 end
            end
        end
        -- (the lead says both figures already: no second line of them, 8.12.)
        if K.IsBook() then return {} end
        return { { n, L["Milestones"] }, { nd, L["Days"] } }
    end,
    data = milestoneData,
    row = {
        h = 44,
        make = UI.ListRow,
        fill = function(row, item)
            local ev = item.entry
            local path, col = UI.MomentIcon(ev)
            local lines = { ev.s, date(WFD.loc.date .. " %H:%M", ev.t) }
            if ev.shot then lines[#lines + 1] = L["Screenshot - click to open."] end          -- (the file: in the report)
            lines[#lines + 1] = { L["Click: the report. Right-click: the day."], 0.5, 0.8, 1 }
            local day = dayGo(ev.day)
            row:Set({ icon = path, ring = { col[1], col[2], col[3] }, name = ev.s or "?",
                sub = L[UI.SEAL_LABEL[ev.k] or "Moment"], right = date("%H:%M", ev.t),
                go = function(button)
                    if button == "RightButton" then if day then day() end return end
                    UI.SelectIn("milestones", momentKey(ev))
                end,
                tip = function(r) K.ShowTip(r, lines[1], { select(2, unpack(lines)) }, "ANCHOR_RIGHT") end })
        end,
    },
    detail = momentReport,
    keyOf = momentKey,
    empty = function()
        if #(WFD.C.events or {}) == 0 then return L["No milestones yet."] end
        return L["Nothing matches this choice."]
    end,
})

------------------------------------------------------------------------
-- First times
------------------------------------------------------------------------
local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"

UI.CollectionView({
    key = "firsts", label = "First times", group = "chronicle",
    glance = { { chip = "open" } },
    chips = { { "all", "All" }, { "done", "Experienced" }, { "open", "Still to come" } },
    lead = function()
        local got = 0
        for _, def in ipairs(WFD.FIRSTS or {}) do if WFD.C.firsts and WFD.C.firsts[def.key] then got = got + 1 end end
        if got == 0 then return nil end
        return WFD:Count("%d of %d first times are behind me.", got, #(WFD.FIRSTS or {}))
    end,
    summary = function()
        local got = 0
        for _, def in ipairs(WFD.FIRSTS or {}) do if WFD.C.firsts and WFD.C.firsts[def.key] then got = got + 1 end end
        if K.IsBook() then return {} end
        return { { got .. " / " .. #(WFD.FIRSTS or {}), L["First times"] } }
    end,
    data = function(state)
        local C = WFD.C
        local done, open = {}, {}
        for i, def in ipairs(WFD.FIRSTS or {}) do
            local f = C.firsts and C.firsts[def.key]
            if UI.ListMatches(state.q, L[def.label], f and f.s, f and f.zone) then
                if f then done[#done + 1] = { def = def, f = f } else open[#open + 1] = { def = def, i = i } end
            end
        end
        table.sort(done, function(a, b) return a.f.t < b.f.t end)
        local out = {}
        if state.chip ~= "open" and #done > 0 then out[#out + 1] = { title = L["Experienced"], right = tostring(#done), items = done } end
        -- under All, what is still to come is one dense line (its own chip lists them one by one)
        if state.chip == "all" and #open > 0 then
            out[#out + 1] = { title = L["Still to come"], right = tostring(#open), items = { { openAll = open } } }
        elseif state.chip == "open" and #open > 0 then
            out[#out + 1] = { title = L["Still to come"], right = tostring(#open), items = open }
        end
        return out
    end,
    row = {
        h = 44,
        make = UI.ListRow,
        fill = function(row, item)
            local e = item.entry
            if e.openAll then
                local names = {}
                for _, o in ipairs(e.openAll) do names[#names + 1] = L[o.def.label] end
                row:Set({ icon = QUESTION, ring = { 0.46, 0.39, 0.30 }, name = format(L["%d still to come"], #names), nameKey = "muted",
                    sub = table.concat(names, ", "),
                    go = function() UI.Router.Go({ view = "firsts", chip = "open" }) end,
                    tip = function(r)
                        K.ShowTip(r, format(L["%d still to come"], #names), { table.concat(names, ", "),
                            { L["Click to show them one by one."], 0.5, 0.8, 1 } }, "ANCHOR_RIGHT")
                    end })
                return
            end
            if not e.f then
                row:Set({ icon = QUESTION, ring = { 0.46, 0.39, 0.30 }, name = L[e.def.label], nameKey = "muted",
                    go = function() UI.SelectIn("firsts", e.def.key) end })
                return
            end
            local f = e.f
            local parts = {}
            -- (a "!" at the end goes where a comma follows: "Stufe 2 erreicht!, Dun Morogh"; 8.12.)
            local said = f.s and f.s:gsub("!$", "") or nil
            if said and said ~= "" then parts[#parts + 1] = said end
            if f.zone and f.zone ~= f.s then parts[#parts + 1] = f.zone end
            row:Set({ icon = UI.IconPath(e.def.icon, "first"), ring = { 0.86, 0.62, 0.18 }, name = L[e.def.label],
                sub = table.concat(parts, ", "), right = format(L["Day %d"], f.day or 1),
                right2 = f.t and date(WFD.loc.date, f.t) or nil, go = function(button)
                    if button == "RightButton" then local g = dayGo(f.day) if g then g() end return end
                    UI.SelectIn("firsts", e.def.key)
                end })
        end,
    },
    -- the report of a first time: when and where, and the moment it is kept as
    detail = function(rp, key)
        local def
        for _, d in ipairs(WFD.FIRSTS or {}) do if d.key == key then def = d break end end
        if not def then return end
        local f = WFD.C.firsts and WFD.C.firsts[key]
        rp:Kicker(f and L["Experienced"] or L["Still to come"], f and "pos" or "muted")
        rp:Title(L[def.label])
        rp:Icons({ { UI.IconPath(def.icon, "first") } })
        if not f then
            rp:Text(L["It is written down by itself the first time it happens."], "soft", "body")
            return
        end
        if f.s and f.s ~= "" then rp:Text(f.s, "ink", "body") end
        rp:EntryHead({ zone = f.zone, t = f.t, day = f.day, terms = momentTerms(f.s) })
        local kept
        for _, ev in ipairs(WFD.C.events or {}) do
            if ev.k == "first" and ev.first == key then kept = ev break end
        end
        if kept and kept.gear and next(kept.gear) then rp:Gap(4) rp:Picture(kept, 140, true) end
        rp:OpenDay(f.day)
        if kept then momentLinks(rp, kept) end
    end,
    keyOf = function(e) return e.def and e.def.key end,
    newAt = function(e) return e.f and e.f.t end,
    empty = function(state)
        if state.chip == "done" and state.q == "" and next(WFD.C.firsts or {}) == nil then
            return L["No first time yet. They come by themselves while I play."]
        end
        return L["Nothing matches this choice."]
    end,
})

------------------------------------------------------------------------
-- Deeds: what I stood alone, and where I got away (Fates.lua keeps them)
------------------------------------------------------------------------
-- L["Heroic deeds"] L["Narrow escapes"]
local function deedIcon(e) return UI.Icon(e.k == "escape" and "escape" or "deed") end
local function deedName(e) return e.foe or (e.k == "escape" and e.item) or L["Cause unknown"] end
-- a key that stays when the oldest deeds leave the list (an index would shift)
local function deedKey(e) return tostring(e.t or 0) .. ":" .. tostring(e.k) end
local function deedOf(key)
    for _, e in ipairs(WFD:Deeds()) do if type(e) == "table" and deedKey(e) == key then return e end end
end
local function skull(e) return e.lv == -1 and (e.cls == "rare" and L["Rare, level ??"] or L["Elite, level ??"]) end

UI.CollectionView({
    key = "deeds", label = "Heroic deeds", group = "chronicle",
    chips = { { "all", "All" }, { "hero", "Heroic deeds" }, { "escape", "Narrow escapes" } },
    lead = function()
        local hero, esc = 0, 0
        for _, e in ipairs(WFD:Deeds()) do
            if e.k == "escape" then esc = esc + 1 elseif WFD:IsDeed(e) then hero = hero + 1 end
        end
        if hero + esc == 0 then return nil end
        return WFD:Count("%d {heroic deed|heroic deeds} and %d narrow {escape|escapes}.", hero, esc)
    end,
    summary = function() return {} end,
    data = function(state)
        local hero, esc = {}, {}
        for i, e in ipairs(WFD:Deeds()) do
            if WFD:IsDeed(e) and UI.ListMatches(state.q, e.foe, e.zone, e.item) then
                if e.k == "escape" then esc[#esc + 1] = { i = i, e = e } else hero[#hero + 1] = { i = i, e = e } end
            end
        end
        local newest = function(a, b) return a.i > b.i end
        table.sort(hero, newest)
        table.sort(esc, newest)
        local out = {}
        if state.chip ~= "escape" and #hero > 0 then out[#out + 1] = { title = L["Heroic deeds"], right = tostring(#hero), items = hero } end
        if state.chip ~= "hero" and #esc > 0 then out[#out + 1] = { title = L["Narrow escapes"], right = tostring(#esc), items = esc } end
        return out
    end,
    row = {
        h = 44,
        make = UI.ListRow,
        fill = function(row, item)
            local e = item.entry.e
            local sub = {}
            if e.k == "elite" or e.k == "rare" then
                if e.lv then sub[#sub + 1] = skull(e) or format(L["Level %d"], e.lv) end
            elseif e.item then
                sub[#sub + 1] = e.item
            end
            if e.zone then sub[#sub + 1] = e.zone end
            row:Set({ icon = deedIcon(e), ring = e.k == "escape" and { 0.62, 0.20, 0.14 } or { 0.86, 0.62, 0.18 },
                name = deedName(e), sub = table.concat(sub, ", "), right = format(L["Day %d"], e.day or 1),
                right2 = e.t and date(WFD.loc.date, e.t) or nil,
                go = function(button)
                    if button == "RightButton" then local g = dayGo(e.day) if g then g() end return end
                    UI.SelectIn("deeds", deedKey(e))
                end })
        end,
    },
    -- the report of a deed: the sentence, the foe, the fight in figures the game lets us read
    detail = function(rp, key)
        local e = deedOf(key)
        if not e then return end
        rp:Kicker(e.k == "escape" and L["Narrow escape"] or L["Heroic deed"], e.k == "escape" and "neg" or "pos")
        rp:Title(deedName(e))
        local said = WFD:DeedSentence(e)
        if said then rp:Paragraph(said) end
        rp:EntryHead({ zone = e.zone, t = e.t, day = e.day, level = e.my })
        rp:Gap(6)
        local lines = {}
        if e.foe and (e.k == "elite" or e.k == "rare") then
            local what = e.cls == "rare" and L["Rare"] or (e.cls == "rareelite" and L["Rare elite"]) or L["Elite"]
            lines[#lines + 1] = { L["Foe"], what .. ", " .. (e.lv == -1 and "??" or format(L["Level %d"], e.lv or 0)) }
        elseif e.foe then
            lines[#lines + 1] = { L["Foe"], e.foe }
        end
        if e.dur then lines[#lines + 1] = { L["Fight"], WFD:DurationText(math.max(1, e.dur)) } end
        if e.hits then
            local t = WFD:Count("%d {blow|blows} taken", e.hits)
            if (e.crits or 0) > 0 then t = t .. ", " .. WFD:Count("%d critical", e.crits) end
            if (e.miss or 0) > 0 then t = t .. ", " .. WFD:Count("%d dodged", e.miss) end
            if (e.ward or 0) > 0 then t = t .. ", " .. WFD:Count("%d warded off", e.ward) end
            lines[#lines + 1] = { L["Blows"], t }
        end
        if e.casts then
            local c = {}
            for _, x in ipairs(e.casts) do c[#c + 1] = x[1] .. " " .. x[2] end
            lines[#lines + 1] = { L["Cast"], table.concat(c, ", ") }
        end
        lines[#lines + 1] = { e.k == "escape" and L["What saved me"] or L["Potion"], e.item or L["none"] }
        for _, l in ipairs(lines) do rp:Line({ name = l[2], sub = l[1], wrap = true }) end
        if e.foe then
            local id = UI.MobByName(e.foe)
            if id then rp:Link(L["Click for the wanted poster."], nil, function() UI.Router.Go({ view = "bestiary", key = id }) end) end
        end
        if e.map then
            local map = e.map
            rp:Link(L["Show on the world map"], e.zone, function() UI.Router.Go({ view = "world", map = map, layer = "kills" }) end)
        end
        rp:OpenDay(e.day)
    end,
    keyOf = function(e) return e.e and deedKey(e.e) end,
    newAt = function(e) return e.e and e.e.t end,
    empty = function(state)
        if state.q == "" and UI.IsEmptyPart("deeds") then
            return L["No deed yet. An elite well above me, a rare foe, a potion at the last moment: they come by themselves."]
        end
        return L["Nothing matches this choice."]
    end,
})

------------------------------------------------------------------------
-- Quest stories: quests that hung together (QuestStories.lua finds them)
------------------------------------------------------------------------
-- L["Quest stories"] L["Quests that hung together, told as one"]
-- the span of a story: one day, or from one to the other
local function storySpan(s)
    if not s.t0 then return "" end
    -- (within this year day and month are enough: the full dates squeezed the places out of the line)
    local this = date("%Y")
    local short = date("%Y", s.t0) == this and (not s.t1 or date("%Y", s.t1) == this)
    local fmt = short and WFD.loc.dayMonth or WFD.loc.date
    local a = date(fmt, s.t0)
    local b = s.t1 and date(fmt, s.t1)
    if not b or a == b then return a end
    return format(L["%s to %s"], a, b)
end
local function storyPeople(s, max)
    local names = {}
    for i, key in ipairs(s.people) do
        if i > max then names[#names + 1] = "..." break end
        names[#names + 1] = WFD.C.npcs[key].name
    end
    return table.concat(names, ", ")
end

UI.CollectionView({
    key = "stories", label = "Quest stories", group = "chronicle",
    chips = { { "all", "All" }, { "done", "Finished" }, { "open", "Not finished yet" } },
    lead = function()
        local list = WFD:QuestStories()
        if #list == 0 then return nil end
        local parts, long = 0, list[1]
        for _, s in ipairs(list) do
            parts = parts + #s.parts
            if #s.parts > #long.parts then long = s end
        end
        return WFD:Count("%d {story|stories} told in %d quests.", #list, parts) .. " "
            .. format(L["The longest: %s, %d parts."], long.title or "?", #long.parts)
    end,
    summary = function() return {} end,
    data = function(state)
        local done, open = {}, {}
        for _, s in ipairs(WFD:QuestStories()) do
            local zones = table.concat(s.zones, " ")
            if UI.ListMatches(state.q, s.title, zones, storyPeople(s, 99)) then
                if s.done then done[#done + 1] = { s = s } else open[#open + 1] = { s = s } end
            end
        end
        local out = {}
        if state.chip ~= "open" and #done > 0 then out[#out + 1] = { title = L["Finished"], right = tostring(#done), items = done } end
        if state.chip ~= "done" and #open > 0 then out[#out + 1] = { title = L["Not finished yet"], right = tostring(#open), items = open } end
        return out
    end,
    row = {
        h = 44,
        make = UI.ListRow,
        fill = function(row, item)
            local s = item.entry.s
            local sub = { WFD:Count("%d parts", #s.parts) }
            if s.zones[1] then sub[#sub + 1] = table.concat(s.zones, ", ") end
            local day = s.t0 and WFD:DayIndex(s.t0)
            row:Set({ icon = UI.Icon("quests"), ring = s.done and { 0.86, 0.62, 0.18 } or { 0.55, 0.48, 0.38 },
                name = s.title or "?", sub = table.concat(sub, ", "), right = storySpan(s),
                go = function(button)
                    if button == "RightButton" then local g = dayGo(day) if g then g() end return end
                    UI.SelectIn("stories", s.key)
                end })
        end,
    },
    -- the report of a story: the words at the start, who was in it, the way, the words at the end
    detail = function(rp, key)
        local s = WFD:QuestStory(key)
        if not s then return end
        local C = WFD.C
        rp:Kicker(s.done and L["Quest story"] or L["Not finished yet"], s.done and "pos" or "gold")
        rp:Title(s.title or "?")
        local where = {}
        if s.zones[1] then where[#where + 1] = table.concat(s.zones, ", ") end
        if s.t0 then where[#where + 1] = storySpan(s) end
        if #where > 0 then rp:Text(table.concat(where, ", "), "soft", "body") end
        if s.quote then
            local by = WFD:StoryPerson(s.quoteBy)
            rp:Paragraph('"' .. s.quote .. '"' .. (by and ("  " .. by) or ""), "soft", false, true)
        end
        local tiles = { { tostring(#s.parts), L["Quests"] } }
        if s.t0 and s.t1 and s.t1 > s.t0 then
            local days = (WFD:DayIndex(s.t1) or 0) - (WFD:DayIndex(s.t0) or 0) + 1
            tiles[#tiles + 1] = { tostring(math.max(1, days)), days == 1 and L["day"] or L["days"] }
        end
        if s.xp > 0 then tiles[#tiles + 1] = { WFD:Int(s.xp), L["Experience"] } end
        if s.money > 0 then tiles[#tiles + 1] = { WFD:CoinText(s.money), L["Gold"] } end
        rp:Tiles(tiles)
        if #s.rewards > 0 then
            rp:Head(L["Reward"])
            local icons = {}
            for _, link in ipairs(s.rewards) do icons[#icons + 1] = { WFD:ItemIcon(link) or UI.Icon("loot"), nil, link } end
            rp:Icons(icons)
        end
        rp:Head(L["The way"])
        for _, id in ipairs(s.parts) do
            local q = C.quests[id]
            local giver = q.giver and C.npcs[q.giver]
            local by = giver and giver.name
            local t = q.done or q.acc
            rp:Line({ name = q.title or ("#" .. tostring(id)),
                sub = (by and (by .. ", ") or "") .. (t and date(WFD.loc.date, t) or L["Before the diary"]),
                asLink = true, bare = true, go = function() UI.Router.Go({ view = "quests", key = id }) end,
                tip = { q.title or "?", { L["Click for the quest."], 0.5, 0.8, 1 } } })
        end
        if s.endQuote then
            local by = WFD:StoryPerson(s.endBy)
            rp:Gap(6)
            rp:Paragraph('"' .. s.endQuote .. '"' .. (by and ("  " .. by) or ""), "soft", false, true)
        end
        if #s.people > 0 then
            rp:Head(L["People"])
            for _, pk in ipairs(s.people) do UI.PersonLink(rp, pk) end
        end
        if s.t0 then rp:OpenDay(WFD:DayIndex(s.t0)) end
    end,
    keyOf = function(e) return e.s and e.s.key end,
    newAt = function(e) return e.s and e.s.done and e.s.t1 end,
    empty = function(state)
        if state.q == "" and UI.IsEmptyPart("stories") then
            return L["No story yet. When one quest leads to the next and the next, the chronicle tells them as one."]
        end
        return L["Nothing matches this choice."]
    end,
})

------------------------------------------------------------------------
-- Records
------------------------------------------------------------------------
local function records()
    local C = WFD.C
    local best = {}
    local function consider(key, v, day)
        if not v or v <= 0 then return end
        local b = best[key]
        if not b or v > b.v then best[key] = { v = v, day = day } end
    end
    local places, people = {}, {}
    for _, z in pairs(C.zones or {}) do
        for _, t in pairs(z.sub or {}) do
            local d = WFD:DayIndex(t)
            places[d] = (places[d] or 0) + 1
        end
    end
    for _, n in pairs(C.npcs or {}) do
        if n.first then
            local d = WFD:DayIndex(n.first)
            people[d] = (people[d] or 0) + 1
        end
    end
    local run, runStart, bestRun = 0, nil, nil
    for d = 1, WFD:NumDays() do
        local day = C.days[d]
        if day then
            consider("kills", day.killTotal, d)
            consider("quests", #day.qd, d)
            consider("income", WFD:Sum(day.income), d)
            consider("online", day.online, d)
            consider("km", (day.steps or 0) * 0.9144 / 1000, d)
            consider("xp", day.xp, d)
            consider("places", places[d], d)
            consider("people", people[d], d)
            consider("deaths", day.deaths, d)
            if day.deaths == 0 and day.killTotal > 0 then
                if run == 0 then runStart = d end
                run = run + 1
                if not bestRun or run > bestRun.v then bestRun = { v = run, day = runStart, to = d } end
            elseif day.deaths > 0 then
                run = 0
            end
        end
    end
    for _, s in ipairs(WFD:LevelSteps()) do
        if not s.running and s.secs > 60 then
            if not best.fast or s.secs < best.fast.v then best.fast = { v = s.secs, day = s.day, level = s.level } end
            if not best.slow or s.secs > best.slow.v then best.slow = { v = s.secs, day = s.day, level = s.level } end
        end
    end
    best.streak = bestRun
    local defs = {
        { "kills", "INV_Sword_04", L["Most creatures slain in a day"], function(b) return tostring(b.v) end },
        { "quests", "INV_Scroll_03", L["Most quests in a day"], function(b) return tostring(b.v) end },
        { "income", "INV_Misc_Coin_01", L["Richest day"], function(b) return UI.CoinIcons(b.v, 13) end },
        { "xp", "Spell_Holy_SurgeOfLight", L["Most experience in a day"], function(b) return WFD:Int(b.v) .. " XP" end },
        { "online", "INV_Misc_PocketWatch_01", L["Longest day in the world"], function(b) return WFD:DurationText(b.v) end },
        { "km", "Ability_Tracking", L["Longest walk in a day"], function(b) return WFD:Dec(b.v) .. " km" end },
        { "places", "INV_Misc_Spyglass_02", L["Most places discovered in a day"], function(b) return tostring(b.v) end },
        { "people", "Ability_Warrior_RallyingCry", L["Most new faces in a day"], function(b) return tostring(b.v) end },
        { "fast", "Spell_Nature_Swiftness", L["Fastest level"], function(b)
            return format(L["Level %d"], b.level) .. ", " .. WFD:DurationText(b.v) end },
        { "slow", "Spell_Nature_TimeStop", L["Slowest level"], function(b)
            return format(L["Level %d"], b.level) .. ", " .. WFD:DurationText(b.v) end },
        { "streak", "Spell_Holy_DivineIntervention", L["Longest run without dying"], function(b)
            return WFD:Count("%d days", b.v) end },
        { "deaths", "INV_Misc_Bone_HumanSkull_01", L["Darkest day"], function(b) return WFD:Count("died %dx", b.v) end, true },
    }
    local list = {}
    for _, d in ipairs(defs) do
        local b = best[d[1]]
        list[#list + 1] = { icon = d[2], label = d[3], value = b and d[4](b) or nil, day = b and b.day, dark = d[5] }
    end
    return list
end

UI.ReportView({
    key = "records", label = "Records", group = "chronicle", spread = true,
    fill = function(rp)
        rp:Title(L["Records"], "display")
        rp:Text(L["The best and the worst of days"], "soft", "small", 12)
        for i, r in ipairs(records()) do
            -- the days on the left page; the levels, the longest run and the darkest day on the right one
            if i == 9 then rp:Turn() end
            local go = r.day and dayGo(r.day)
            rp:Line({ name = r.value or L["Not set yet"], nameKey = r.value and (r.dark and "neg" or "ink") or "muted",
                sub = r.label, subKey = r.dark and "neg" or "gold",          -- (in plain case: in capitals only some were, 8.12.)
                icon = UI.IconPath({ r.icon }, "records"), col = r.dark and { 0.75, 0.16, 0.10 } or { 0.86, 0.62, 0.18 },
                right = r.day and format(L["Day %d"], r.day) or nil, go = go,
                tip = go and { r.label, r.value, WFD:DateStr(r.day), L["Click to read this day."] } or nil })
        end
    end,
})

------------------------------------------------------------------------
-- The level timeline
------------------------------------------------------------------------
UI.ReportView({
    key = "levels", label = "Level timeline", group = "chronicle", spread = true,
    fill = function(rp)
        local steps = WFD:LevelSteps()
        local total, n, longest = 0, 0, 1
        local fast, slow
        for _, s in ipairs(steps) do
            if not s.running then total, n = total + s.secs, n + 1 end
            longest = max(longest, s.secs)
            if not s.running and s.secs > 60 then
                if not fast or s.secs < fast.secs then fast = s end
                if not slow or s.secs > slow.secs then slow = s end
            end
        end
        rp:Title(L["Level timeline"], "display")
        rp:Text(L["How long each level took"], "soft", "small", 12)
        rp:Tiles({
            { WFD:DurationText(total), L["Played for these levels"] },
            { n, L["Levels"] },
            { n > 0 and WFD:DurationText(total / n) or "-", L["Per level"] },
        }, 3, n > 0 and L["{2} {2:level|levels} in {1}, {3} per level on average."] or nil)
        if #steps == 0 then rp:Text(L["No level-ups recorded yet."], "soft", "body") return end
        for _, s in ipairs(slow == fast and { fast } or { fast, slow }) do
            local isFast = s == fast
            rp:Line({ name = isFast and L["Fastest level"] or L["Slowest level"],
                sub = format(L["Level %d"], s.level) .. ", " .. WFD:DurationText(s.secs),
                col = isFast and { 0.30, 0.66, 0.30 } or { 0.75, 0.24, 0.16 }, num = s.level, go = s.day and dayGo(s.day) })
        end
        rp:Turn()
        rp:Head(L["Levels"], tostring(#steps))
        local prev
        for _, s in ipairs(steps) do
            -- levels the diary did not see (played without it): said in a line, not left as a silent gap
            -- (D3, Bedienung-Plan 11.12.: levels 12, 13 and 18 to 21 were missing without a word)
            if prev and s.level > prev + 1 then
                local a, z = prev + 1, s.level - 1
                rp:Text(a == z and format(L["Level %d: not in the diary."], a) or format(L["Levels %d to %d: not in the diary."], a, z), "muted", "small", 6)
            end
            prev = s.level
            local col = { 0.86, 0.62, 0.18 }
            local note
            if s.running then col, note = { 0.62, 0.55, 0.44 }, L["Still on the way."]
            elseif s == fast then col, note = { 0.30, 0.66, 0.30 }, L["Fastest level"]
            elseif s == slow then col, note = { 0.75, 0.24, 0.16 }, L["Slowest level"] end
            local go = s.day and dayGo(s.day)
            rp:Line({ name = format(L["Level %d"], s.level), num = s.level, col = col, sub = note,
                right = WFD:DurationText(s.secs), frac = s.secs / longest, barCol = col,
                go = go, tip = s.day and { format(L["Level %d"], s.level), format(L["Reached the next level on day %d."], s.day) } or nil })
        end
    end,
})

------------------------------------------------------------------------
-- The year book
------------------------------------------------------------------------
local function years()
    local C = WFD.C
    local out = {}
    for idx, d in pairs(C.days) do
        local dt = date("*t", WFD:DayTime(idx))
        local y = out[dt.year]
        if not y then
            y = { year = dt.year, days = 0, kills = 0, quests = 0, steps = 0, income = 0, deaths = 0, online = 0, levels = 0,
                  months = {}, moods = {} }
            for m = 1, 12 do y.months[m] = { kills = 0, days = 0 } end
            out[dt.year] = y
        end
        local k = d.killTotal or 0
        y.days = y.days + 1
        y.kills = y.kills + k
        y.quests = y.quests + #(d.qd or {})
        y.steps = y.steps + (d.steps or 0)
        y.income = y.income + WFD:Sum(d.income)
        y.deaths = y.deaths + (d.deaths or 0)
        y.online = y.online + (d.online or 0)
        local mood = WFD:DayMood(d)
        if mood then y.moods[mood] = (y.moods[mood] or 0) + 1 end
        local mo = y.months[dt.month]
        mo.kills = mo.kills + k
        mo.days = mo.days + 1
        if k > 0 and (not y.busiest or k > y.busiest.kills) then y.busiest = { kills = k, day = idx } end
    end
    local first = C.startLevel or 1
    for lvl, t in pairs(C.levelTimes or {}) do
        local y = out[date("*t", t).year]
        if y and lvl > first then y.levels = y.levels + 1 end
    end
    local list = {}
    for _, y in pairs(out) do
        for m = 1, 12 do
            if y.months[m].kills > 0 and (not y.bestMonth or y.months[m].kills > y.months[y.bestMonth].kills) then y.bestMonth = m end
        end
        list[#list + 1] = y
    end
    table.sort(list, function(a, b) return a.year > b.year end)
    return list
end

UI.ReportView({
    key = "yearbook", label = "Year book", group = "chronicle", spread = true,
    fill = function(rp)
        rp:Title(L["Year book"], "display")
        rp:Text(L["A year of travel in figures"], "soft", "small", 12)
        local list = years()
        if #list == 0 then rp:Text(L["The first year is still being written."], "soft", "body") return end
        for _, y in ipairs(list) do
            rp:Head(format(L["Year %d"], y.year))
            rp:Tiles({
                { y.days, L["Days with entries"] }, { y.kills, L["Kills"] }, { y.quests, L["Quests"] },
                { WFD:Dec(y.steps * 0.9144 / 1000), L["Kilometres"] }, { UI.CoinIcons(y.income, 12), L["Income"], nil, "pos" },
                { y.deaths, L["Deaths"], nil, y.deaths > 0 and "neg" or nil },
            }, 3, L["{1} {1:day|days} with entries, {2} {2:kill|kills} and {3} {3:quest|quests}, {4} km on foot, {5} earned and {6} {6:death|deaths}."])
            local lines = {}
            if y.busiest then
                rp:Line({ name = format(L["Busiest day: %s with %d kills"], WFD:DateStr(y.busiest.day), y.busiest.kills), wrap = true,
                    icon = UI.Icon("bestiary"), col = { 0.62, 0.10, 0.06 }, go = dayGo(y.busiest.day) })
            end
            if y.bestMonth then lines[#lines + 1] = format(L["Best month: %s with %d kills"], WFD.loc.months[y.bestMonth], y.months[y.bestMonth].kills) end
            local topMood, topN
            for k, n in pairs(y.moods) do
                if not topN or n > topN or (n == topN and k < topMood) then topMood, topN = k, n end
            end
            if topMood then lines[#lines + 1] = format(L["Most days were: %s (%d)"], L[topMood], topN) end
            local steps = WFD.RepSteps and WFD:RepSteps(y.year) or 0
            if steps > 0 then lines[#lines + 1] = format(L["Reputation steps up: %d"], steps) end
            if y.levels > 0 then lines[#lines + 1] = WFD:Count("%d levels gained", y.levels) end
            if y.online > 0 then lines[#lines + 1] = format(L["Time online: %s"], WFD:DurationText(y.online)) end
            rp:Bullets(lines)
            rp:Gap(14)
        end
        rp:Turn()
        rp:Title(L["Month by month"], "display")
        for _, y in ipairs(list) do
            if #list > 1 then rp:Head(format(L["Year %d"], y.year)) end
            local most = 1
            for m = 1, 12 do most = max(most, y.months[m].kills) end
            -- the first day of every month with entries: a month leads to it
            local firstOf = {}
            for d = 1, WFD:NumDays() do
                if WFD.C.days[d] then
                    local t = date("*t", WFD:DayTime(d))
                    if t.year == y.year and not firstOf[t.month] then firstOf[t.month] = d end
                end
            end
            for m = 1, 12 do
                local mo = y.months[m]
                if mo.days > 0 then
                    local col = (m == y.bestMonth) and { 0.86, 0.62, 0.18 } or { 0.62, 0.30, 0.20 }
                    local go = firstOf[m] and dayGo(firstOf[m])
                    rp:Line({ name = WFD.loc.months[m], sub = WFD:Count("%d days with entries", mo.days), right = WFD:Count("%d kills", mo.kills),
                        num = m, col = col, frac = mo.kills / most, barCol = col, go = go,
                        tip = go and { WFD.loc.months[m], { L["Click to read the first day of this month."], 0.5, 0.8, 1 } } or nil })
                end
            end
            rp:Gap(14)
        end
    end,
})

------------------------------------------------------------------------
-- The gallery: every great moment painted in the gear of its day
------------------------------------------------------------------------
local GALLERY_KINDS = { level = true, boss = true, rare = true, dungeon = true, epic = true, landmark = true, challenge = true,
    first = true, weekly = true }
local PIC_W, PIC_H = 250, 140

local function galleryList()
    local all = {}
    for _, ev in ipairs(WFD.C.events or {}) do
        if GALLERY_KINDS[ev.k] and ev.gear and next(ev.gear) then all[#all + 1] = ev end
    end
    table.sort(all, function(a, b) return a.t < b.t end)
    -- a picture in the same gear and the same land as the one before shows the same scene again: the small moments
    -- of a day only get one when the gear or the land has changed; levels, bosses, dungeons and every moment with a
    -- foe in the picture always do
    local function sameGear(a, b)
        for slot, id in pairs(a) do if b[slot] ~= id then return false end end
        for slot in pairs(b) do if a[slot] == nil then return false end end
        return true
    end
    local evs, last = {}, nil
    for _, ev in ipairs(all) do
        local great = ev.k == "level" or ev.k == "boss" or ev.k == "dungeon" or ev.npc ~= nil
        if great or not last or ev.map ~= last.map or not sameGear(ev.gear, last.gear) then
            evs[#evs + 1] = ev
            last = ev
        end
    end
    return evs
end

-- a picture of the gallery large over the whole spread (Bedienung-Plan D4): a click on it, or beside it, closes it
local BIG_W, BIG_H = 680, 380
local viewer
local function showLarge(cell, ev)
    local book = cell
    while book and not book.book do book = book:GetParent() end
    book = book and book.book
    if not book then return end
    if not viewer then
        viewer = CreateFrame("Button", nil, book)
        viewer:SetAllPoints(book)
        viewer:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        viewer:SetScript("OnClick", function(s) s:Hide() end)
        -- (it goes with the gallery: another part opened, or the book closed, takes it away)
        viewer:SetScript("OnUpdate", function(s) if not (s.cell and s.cell:IsVisible()) then s:Hide() end end)
        local shade = viewer:CreateTexture(nil, "BACKGROUND")
        shade:SetAllPoints()
        shade:SetColorTexture(0.06, 0.04, 0.03, 0.92)
        viewer.pic = UI.Painting(viewer, BIG_W, BIG_H)
        viewer.pic:SetPoint("TOP", viewer, "TOP", 0, -70)
        viewer.pic:EnableMouse(false)
        viewer.title = K.Text(viewer, "display", "rubric", "CENTER")
        viewer.title:SetPoint("TOP", viewer.pic, "BOTTOM", 0, -16)
        viewer.title:SetWidth(BIG_W)
        viewer.sub = K.Text(viewer, "body", "soft", "CENTER")
        viewer.sub:SetPoint("TOP", viewer.title, "BOTTOM", 0, -6)
        viewer.sub:SetWidth(BIG_W)
        viewer.day = K.Button(viewer, "", "link", function() viewer:Hide() if viewer.go then viewer.go() end end)
        viewer.day:SetPoint("TOP", viewer.sub, "BOTTOM", 0, -12)
        viewer.hint = K.Text(viewer, "small", "muted", "CENTER")
        viewer.hint:SetPoint("BOTTOM", viewer, "BOTTOM", 0, 26)
    end
    viewer.cell = cell
    viewer:SetParent(book)
    viewer:SetAllPoints(book)
    viewer:SetFrameLevel(book:GetFrameLevel() + 60)
    viewer:Show()
    viewer.pic:Paint(ev)
    viewer.pic.plaque:Hide()
    viewer.title:SetText(ev.s or "?")
    local parts = {}
    if ev.zone and ev.zone ~= "" then parts[#parts + 1] = ev.zone end
    local lv = ev.k ~= "level" and ev.t and WFD:LevelAt(ev.t)
    if lv and lv > 0 then parts[#parts + 1] = format(L["Level %d"], lv) end
    parts[#parts + 1] = date(WFD.loc.date, ev.t) .. ", " .. date("%H:%M", ev.t)
    viewer.sub:SetText(table.concat(parts, ", "))
    local day = ev.day or WFD:DayIndex(ev.t)
    viewer.go = dayGo(day)
    viewer.day:SetLabel(format(L["Open day %d"], day))
    viewer.day:SetShown(viewer.go and true or false)
    viewer.hint:SetText(L["Click anywhere to close."])
end

UI.CollectionView({
    key = "gallery", label = "Gallery", group = "chronicle",
    glance = { { chip = "fight" } },
    glanceLine = function(ev)
        local path, col = UI.MomentIcon(ev)
        return { name = (ev.k ~= "level" and ev.s and ev.s:match(":%s*(.+)$")) or ev.s or "?", icon = path, col = col,
            sub = format(L["Day %d"], ev.day or 1) .. (ev.t and (", " .. date(WFD.loc.date, ev.t)) or "") }
    end,
    chips = { { "all", "All" }, { "level", "Levels" }, { "fight", "Bosses and rares" }, { "place", "Places" } },
    sorts = { { "new", "Newest first" }, { "old", "Oldest first" } },
    lead = function()
        local n = #galleryList()
        if n == 0 then return nil end
        return WFD:Count("%d great {moment hangs|moments hang} in my gallery.", n)
    end,
    summary = function() if K.IsBook() then return {} end return { { #galleryList(), L["Pictures"] } } end,
    data = function(state)
        local list = {}
        for _, ev in ipairs(galleryList()) do
            local ok = state.chip == "all" or (KINDS[state.chip] and KINDS[state.chip][ev.k])
            if ok and UI.ListMatches(state.q, ev.s) then list[#list + 1] = ev end
        end
        if state.sort ~= "old" then
            local rev = {}
            for i = #list, 1, -1 do rev[#rev + 1] = list[i] end
            list = rev
        end
        return { { items = list } }
    end,
    cell = {
        w = PIC_W, h = PIC_H + 64, gap = 14,      -- (room for a title of two lines and the day below it)
        make = function(parent)
            local f = CreateFrame("Button", nil, parent)
            f.pic = UI.Painting(f, PIC_W, PIC_H)
            f.pic:SetPoint("TOPLEFT")
            f.pic.plaque:Hide()
            f.title = K.Text(f, "strong", "ink", "CENTER")
            f.title:SetPoint("TOP", f.pic, "BOTTOM", 0, -5)
            f.title:SetWidth(PIC_W)
            f.title:SetWordWrap(true)
            if f.title.SetMaxLines then f.title:SetMaxLines(2) end
            f.title.mayCut = true          -- (the tooltip of the picture shows the whole moment; see UI/LayoutCheck.lua)
            f.sub = K.Text(f, "small", "muted", "CENTER")
            f.sub:SetPoint("TOP", f.title, "BOTTOM", 0, -2)
            f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            f:SetScript("OnClick", function(s, button)
                if button == "RightButton" then if s.go then s.go() end return end
                if s.ev then GameTooltip:Hide() showLarge(s, s.ev) end
            end)
            f:SetScript("OnEnter", function(s)
                K.ShowTip(s, s.ev and s.ev.s or "?", { L["Click: enlarge. Right-click: the day."] }, "ANCHOR_RIGHT")
            end)
            f:SetScript("OnLeave", function() GameTooltip:Hide() end)
            return f
        end,
        fill = function(f, item)
            local ev = item.entry
            f.ev = ev
            f.pic:Paint(ev)
            f.pic.plaque:Hide()
            f.title:SetText(ev.k == "level" and ev.s or (ev.s and ev.s:match(":%s*(.+)$")) or ev.s or "?")
            f.sub:SetText(format(L["Day %d"], ev.day or 0) .. ", " .. date(WFD.loc.date, ev.t))
            f.go = dayGo(ev.day)
        end,
    },
    empty = function()
        if #galleryList() == 0 then return L["The first painting waits for my first great moment."] end
        return L["Nothing matches this choice."]
    end,
})

------------------------------------------------------------------------
-- The Azeroth Herald (N3): the week in review as a newspaper, a calendar week with the week before and after.
-- Written about the hero in the third person, from what the diary kept: nothing is made up but the weather,
-- and that one says so underneath.
------------------------------------------------------------------------
-- L["The Azeroth Herald"] L["The week, as the newspaper tells it"]
local PHASE_WEATHER = {
    morning = { "Morning mist over the fields, clearing towards noon.", "%s was out mostly in the morning." },
    afternoon = { "Warm sun and a few clouds, a fine afternoon on the roads.", "%s was out mostly in the afternoon." },
    evening = { "A red sky at dusk, campfires to be expected.", "%s was out mostly in the evening." },
    night = { "Mostly dark, with moonlight and wolves.", "%s was out mostly at night." },
}
-- L["Morning mist over the fields, clearing towards noon."] L["%s was out mostly in the morning."]
-- L["Warm sun and a few clouds, a fine afternoon on the roads."] L["%s was out mostly in the afternoon."]
-- L["A red sky at dusk, campfires to be expected."] L["%s was out mostly in the evening."]
-- L["Mostly dark, with moonlight and wolves."] L["%s was out mostly at night."]

local function after(s) return s and (s:match(":%s*(.+)$") or s) or "?" end
-- an article the game writes at the head of a name stands small inside the sentence ("darunter das Brachland",
-- as on the title page, Vorsatz.lua)
local ARTICLES = { Der = true, Die = true, Das = true, El = true, La = true, Los = true, Las = true, Le = true,
    Les = true, O = true, A = true, Os = true, As = true, The = true }
local function inSentence(name)
    local art, rest = name:match("^(%a+)( .+)$")
    if art and ARTICLES[art] then return art:lower() .. rest end
    return name
end
-- the first few names of a list for a sentence ("among them" says there are more: no dots, they met the full stop)
local function firstOf(list, n)
    local out = {}
    for i = 1, math.min(n, #list) do out[i] = inSentence(list[i]) end
    return table.concat(out, ", ")
end

-- everything the paper of one week needs; nil fields are left out of the page
function UI.Gazette(from, to)
    local C = WFD.C
    local s = UI.WeekStats(from, to)
    local name = C.name or UnitName("player") or "?"
    local g = { s = s, name = name, issue = math.max(1, math.floor((from - 1) / 7) + 1) }
    -- what happened, from the moments of the week
    local zonesByDay, bosses, rares, finds, killers = {}, {}, {}, {}, {}
    for _, ev in ipairs(C.events or {}) do
        if ev.day and ev.day >= from and ev.day <= to then
            if ev.k == "zone" then zonesByDay[ev.day] = (zonesByDay[ev.day] or 0) + 1
            elseif ev.k == "boss" then bosses[#bosses + 1] = after(ev.s)
            elseif ev.k == "rare" then rares[#rares + 1] = after(ev.s)
            elseif ev.k == "epic" or ev.k == "rareitem" then finds[#finds + 1] = { name = after(ev.s), epic = ev.k == "epic", t = ev.t } end
        end
    end
    local tourDay, tourN = nil, 0
    for d, n in pairs(zonesByDay) do if n > tourN or (n == tourN and d < (tourDay or d + 1)) then tourDay, tourN = d, n end end
    local deeds, stories = {}, {}
    for _, e in ipairs(WFD:Deeds()) do
        if type(e) == "table" and e.day and e.day >= from and e.day <= to and WFD:IsDeed(e) then deeds[#deeds + 1] = e end
    end
    local t0, t1 = WFD:DayTime(from), WFD:DayTime(to) + 86399
    for _, st in ipairs(WFD:QuestStories()) do
        if st.done and st.t1 and st.t1 >= t0 and st.t1 <= t1 then stories[#stories + 1] = st end
    end
    -- the creatures slain most, and who slew the hero
    local kills, gh = {}, {}
    for d = from, to do
        local day = C.days[d]
        if day then
            for id, n in pairs(day.kills or {}) do if type(n) == "number" then kills[id] = (kills[id] or 0) + n end end
            for _, who in ipairs(type(day.deathBy) == "table" and day.deathBy or {}) do killers[#killers + 1] = who end
            for h, sec in pairs(day.gh or {}) do gh[h] = (gh[h] or 0) + sec end
        end
    end
    local slain = {}
    for id, n in pairs(kills) do
        local m = C.mobs[id]
        if m and m.name then slain[#slain + 1] = { name = m.name, n = n } end
    end
    table.sort(slain, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.name < b.name end)
    g.slain = slain
    g.killers = killers
    -- the weather: the part of the day that held most of the week's time
    local by, total = {}, 0
    for h, sec in pairs(gh) do
        local ph = WFD.PhaseOf(h)
        by[ph] = (by[ph] or 0) + sec
        total = total + sec
    end
    if total >= 900 then
        local best, bs = nil, 0
        for _, ph in ipairs({ "morning", "afternoon", "evening", "night" }) do
            if (by[ph] or 0) > bs then best, bs = ph, by[ph] end
        end
        g.weather = best and PHASE_WEATHER[best]
    end
    -- the classifieds: the auction house, then the finds
    local ads = {}
    for _, e in ipairs(C.auctions or {}) do
        if e.day and e.day >= from and e.day <= to and e.item then ads[#ads + 1] = { k = e.k, item = e.item, bid = e.bid, who = e.who, t = e.t } end
    end
    for _, f in ipairs(finds) do ads[#ads + 1] = { k = "found", item = f.name, t = f.t } end
    g.ads = ads
    g.deeds, g.stories = deeds, stories
    -- the headline: the strongest thing of the week
    local top = s.levels[#s.levels]
    -- (a heroic deed only: a narrow escape is no headline, it stands under "From all over the world")
    local hero
    for _, e in ipairs(deeds) do if e.k ~= "escape" then hero = e end end
    if tourN >= 3 then
        g.head = format(L["%s sees %d new lands in a single day"], name, tourN)
    elseif #bosses > 0 then
        g.head = format(L["%s defeats %s!"], name, bosses[#bosses])
    elseif hero and hero.foe then
        g.head = format(L["%s stands alone against %s"], name, hero.foe)
    elseif top then
        g.head = format(L["%s reaches level %d!"], name, top)
    elseif #rares > 0 then
        g.head = format(L["%s brings down a rare foe: %s"], name, rares[#rares])
    elseif finds[1] then
        g.head = format(L["A rare find: %s now carries %s"], name, finds[#finds].name)
    elseif stories[1] then
        g.head = format(L["%s brings a long tale to its end: %s"], name, stories[1].title or "?")
    elseif s.zones[1] then
        g.head = format(L["%s explores %s"], name, s.zones[1])
    elseif s.deaths >= 3 then
        g.head = WFD:Count("%s fell %d {time|times} this week and got up every time", name, s.deaths)
    else
        g.head = format(L["Quiet days: %s keeps the newsroom waiting"], name)
    end
    -- the lead story: only the sentences the week has
    local lead = {}
    if s.days > 0 then
        lead[#lead + 1] = WFD:Count("%s was on the road on %d {day|days}, walked %s km and finished %d {quest|quests}.",
            name, s.days, WFD:Dec(s.km), s.quests)
    end
    if #s.zones > 0 then
        lead[#lead + 1] = WFD:Count("%s set foot in %d new {land|lands}, among them %s.", name, #s.zones, firstOf(s.zones, 3))
    end
    if #s.marks > 0 then lead[#lead + 1] = format(L["On the way: %s."], firstOf(s.marks, 3)) end
    if #s.levels > 1 then
        lead[#lead + 1] = WFD:Count("%s rose %d {level|levels}, to level %d.", name, #s.levels, top)
    elseif top then
        lead[#lead + 1] = format(L["Level %d was reached."], top)
    end
    if s.deaths > 0 then
        local last = killers[#killers]
        if last then
            lead[#lead + 1] = WFD:Count("Not every day went well: %s fell %d {time|times}, last at the hands of %s.", name, s.deaths, last)
        else
            lead[#lead + 1] = WFD:Count("Not every day went well: %s fell %d {time|times}.", name, s.deaths)
        end
    end
    if s.best and s.bestK > 0 then lead[#lead + 1] = WFD:Count("The busiest day was day %d, with %d {kill|kills}.", s.best, s.bestK) end
    if #lead == 0 then lead[1] = L["Little happened this week. The newsroom waits."] end
    g.lead = lead
    return g
end

local AD_KIND = { sold = "Sold", bought = "Bought", found = "Found" }
-- L["Sold"] L["Bought"] L["Found"]

UI.ReportView({
    key = "recap", label = "The Azeroth Herald", group = "chronicle", spread = true,
    step = { "Week before", "Week after",
        function(v, dir)
            local week = max(0, (v.route and v.route.week or 1) - dir)
            UI.Router.Go({ view = "recap", week = week }, { noHistory = true })
        end,
        function(v, dir) return dir < 0 or (v.route and v.route.week or 1) > 0 end },
    fill = function(rp, v)
        local R = UI.Router
        local week = v.route and v.route.week or 1
        if week < 0 then week = 0 end
        local from, to = WFD:WeekRange(week)
        local g = UI.Gazette(from, to)
        local s = g.s
        -- the front page: the masthead, the issue, the headline and the lead story
        rp:Title(L["The Azeroth Herald"], "display")
        -- (which week, in words before the dates: the dates alone did not say it was the last one, Bedienung-Plan U3.6)
        local which = week == 0 and L["This week"] or week == 1 and L["Last week"] or format(L["%d weeks ago"], week)
        rp:Text(format(L["Issue %d"], g.issue) .. ", " .. which .. ", " .. UI.WeekTitle(from, to), "soft", "small", 10)
        rp:Title(g.head, nil, nil, true)
        rp:Paragraph(table.concat(g.lead, " "))
        rp:Tiles({
            { s.kills, L["Creatures slain"] }, { s.quests, L["Quests"] },
            { #s.levels > 0 and ("+" .. #s.levels) or "0", L["Levels"], n = #s.levels },
            { WFD:Dec(s.km), L["Kilometres"] }, { s.places, L["New places"] },
            { s.deaths, L["Deaths"], nil, s.deaths > 0 and "neg" or nil },
        }, 3, L["{1} {1:creature|creatures} slain, {2} {2:quest|quests}, {3} {3:level|levels}, {4} km, {5} new {5:place|places} and {6} {6:death|deaths}."])
        if s.best then
            rp:Line({ name = L["Best day"], sub = format(L["Day %d"], s.best) .. ", " .. WFD:Count("%d kills", s.bestK),
                icon = UI.Icon("bestiary"), col = { 0.62, 0.10, 0.06 }, go = UI.DayGo(s.best) })
        end
        rp:Gap(10)
        -- (in the book the foot of the page leads to the week before and after: not twice, 8.12.)
        if not K.IsBook() then
            rp:Button(L["Week before"], function() R.Go({ view = "recap", week = week + 1 }, { noHistory = true }) end, "ghost")
            if week > 0 then
                rp:Button(L["Week after"], function() R.Go({ view = "recap", week = week - 1 }, { noHistory = true }) end, "ghost")
            end
        end
        -- the week as one line in the chat's input field: it is only sent when you press Enter yourself
        if ChatFrame_OpenChat then
            rp:Button(L["Into the chat"], function()
                ChatFrame_OpenChat(format(L["My week: %d kills, %d quests, %s km, %d levels, %d new places."],
                    s.kills, s.quests, WFD:Dec(s.km), #s.levels, s.places))
            end, "ghost")
        end
        -- the columns: from all over the world, the classifieds, the obituaries, the weather; an empty one is left out
        rp:Turn()
        local world = {}
        if #s.zones > 0 then world[#world + 1] = WFD:Count("%d new {land|lands}", #s.zones) .. ": " .. table.concat(s.zones, ", ") end
        if #s.marks > 0 then world[#world + 1] = WFD:Count("%d {landmark|landmarks}", #s.marks) .. ": " .. table.concat(s.marks, ", ") end
        if #s.honours > 0 then world[#world + 1] = WFD:Count("%d {honour|honours}", #s.honours) .. ": " .. table.concat(s.honours, ", ") end
        for _, e in ipairs(g.deeds) do
            world[#world + 1] = (e.k == "escape" and L["Narrow escape"] or L["Heroic deed"]) .. ": " .. (e.foe or e.item or "?")
        end
        for _, st in ipairs(g.stories) do
            world[#world + 1] = L["Quest story"] .. ": " .. (st.title or "?") .. " (" .. WFD:Count("%d parts", #st.parts) .. ")"
        end
        if #world > 0 then rp:Head(L["From all over the world"]) rp:Bullets(world) end
        if #g.ads > 0 then
            rp:Head(L["Classifieds"], tostring(#g.ads))
            for _, a in ipairs(g.ads) do
                local sub = { L[AD_KIND[a.k]] }
                if a.bid and a.bid > 0 then sub[#sub + 1] = WFD:CoinText(a.bid) end
                if a.who then sub[#sub + 1] = a.who end
                rp:Line({ name = a.item, sub = table.concat(sub, ", "), wrap = true })
            end
        end
        local obits = 0
        for i = 1, math.min(3, #g.slain) do
            if obits == 0 then rp:Head(L["Obituaries"]) end
            obits = obits + 1
            rp:Line({ name = g.slain[i].name, sub = WFD:Count("%d kills", g.slain[i].n), wrap = true })
        end
        if s.deaths > 0 then
            if obits == 0 then rp:Head(L["Obituaries"]) end
            obits = obits + 1
            rp:Line({ name = g.name, sub = WFD:Count("Fell %d {time|times}. Came back every time.", s.deaths), wrap = true })
            -- who slew the hero this week and is still standing
            local seen = {}
            for _, who in ipairs(g.killers) do
                local n = WFD.C.nemesis and WFD.C.nemesis[who]
                if n and not seen[who] then
                    seen[who] = true
                    local _, mob = UI.MobByName(who)
                    local took = mob and (mob.kills or 0) > 0 and mob.last and n.last and mob.last > n.last
                    rp:Line({ name = who, sub = took and L["Revenge taken"] or L["Score unsettled"], wrap = true })
                end
            end
        end
        if g.weather then
            rp:Head(L["Weather"])
            rp:Paragraph(L[g.weather[1]])
            rp:Text(format(L[g.weather[2]], g.name), "soft", "small", 4)
        end
        if #world + #g.ads + obits == 0 and not g.weather then rp:Text(L["The book waits for new stories."], "soft", "body") end
    end,
})

