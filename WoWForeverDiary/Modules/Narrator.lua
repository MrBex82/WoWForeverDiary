-- Turns the numbers of one day into a diary entry
local ADDON, WFD = ...
local L = WFD.L
local format, sort = string.format, table.sort

------------------------------------------------------------------------
-- Category names for money flows
------------------------------------------------------------------------
local CAT_NAMES = {
    loot = "Loot", quest = "Quest rewards", sell = "Vendor sales", mail = "Mail", trade = "Trading",
    ah = "Auction house", repair = "Repairs", vendor = "Purchases", training = "Training",
    flight = "Flights", bank = "Bank", other = "Other",
}
function WFD:CatName(cat) return L[CAT_NAMES[cat] or cat] end

local ROLE_NAMES = {
    talk = "Conversation", quest = "Quests", merchant = "Vendor", trainer = "Trainer",
    flight = "Flight master", bank = "Banker", stable = "Stable master", petition = "Petitions",
    auction = "Auctioneer",
}
function WFD:RoleName(role) return L[ROLE_NAMES[role] or role] end

------------------------------------------------------------------------
-- Templates (%s / %d are filled in by the code below).
-- Locales\*.lua may provide WFD.loc.narrator; missing entries fall back to English.
------------------------------------------------------------------------
local EN = {
    birth = {
        "Day 1. I'm a %s %s, and today I woke up in %s. What happens next? No idea.",
        "Day 1. %s, %s, freshly arrived in %s. Let's see where this goes.",
    },
    begin = {
        "Day 1. From now on I'm writing down what happens to me out there.",
    },
    open = {
        "Day %d, %s.",
        "Day %d. Today was all about %s.",
        "Day %d. Back on the road, mostly around %s.",
    },
    far = "parts unknown",
    walk = {
        "Walked about %s kilometres%s.",
        "My feet say roughly %s kilometres%s.",
        "Around %s kilometres on foot%s, and my legs know it.",
    },
    via = " (%s)",
    fly = " Flew the rest of the way.",
    kills = {
        "{One enemy|%d enemies} down.",
        "Took down %d {creature|creatures}.",
        "{One enemy|%d enemies} fewer in the world.",
    },
    top = {
        "Most of them: %s (%dx).",
        "%s crossed my path the most (%dx).",
    },
    special = "Worth remembering: %s.",
    deaths = {
        "Died {once|%d times}.%s",
        "Ate dirt {once|%d times} today.%s",
    },
    deathBy = " The last one was courtesy of %s.",
    noDeath = {
        "Didn't die once today.",
        "Not a single death today. Not bad.",
    },
    questDone = {
        "{Finished a quest|Finished %d quests}: %s.",
        "Crossed off my list: %s.",
    },
    questAcc = {
        "And {a new one came|%d new ones came} in.",
        "And right away {another task is|%d more tasks are} waiting.",
    },
    questAccOnly = {
        "{Took on a new task, but it's not done yet.|Took on %d new tasks, none of them done yet.}",
    },
    more = "and a few more",
    quote = {
        "%s said: %s",
        "In %s's words: %s",
    },
    quoteAnon = "One line stuck with me: %s",
    npcs = {
        "{The only one I talked to was %s.|Talked to %d people, %s among them.}",
        "{One conversation, with %s.|%d conversations, for example with %s.}",
    },
    gain = {
        "My purse is %s heavier.",
        "All in all, %s more in my pocket.",
    },
    loss = {
        "My purse is %s lighter.",
        "All in all the day cost me %s.",
    },
    src = " Most of the income: %s (%s).",
    spent = " Most of it went on %s (%s).",
    -- auction house: lots and money; with more than three lots their number, the money and the dearest three
    ahSold = "At the auction house I sold %s for %s.",
    ahSoldMany = "At the auction house I sold %d {lot|lots} for %s, among them %s.",
    ahBought = "At the auction house I bought %s for %s.",
    ahBoughtMany = "At the auction house I bought %d {lot|lots} for %s, among them %s.",
    -- the wardrobe: the finer pieces put on that day
    wear = "New in my kit: %s.",
    learn = "Learned: %s.",
    talent = "In my talents: %s.",
    -- the strongest deed of the day (Fates.lua): alone against an elite or a rare foe, a narrow escape, a tough fight
    heroElite = {
        "Alone I stood against %s, an elite %d {level|levels} above me, and came out on top.",
        "%s, an elite %d {level|levels} above me, fell to me alone.",
    },
    heroRare = {
        "Alone I brought down %s, a rare foe above my level.",
        "%s, rare and stronger than me, fell to me alone.",
    },
    escape = {
        "Against %s only %s helped in the end, but I got away.",
        "%s nearly had me, but %s saved my skin.",
    },
    escapeAnon = "Only %s helped in the end, but I got away.",
    tough = "%s hit me %d times, and still I stayed on my feet.",
    -- the time of day in the world: when most of the day was spent, the first night out, moments at dawn or dusk
    phase = {
        night = { "Most of it happened by night.", "The night was my companion today." },
        morning = { "I was out mostly in the morning.", "Most of it in the morning light." },
        afternoon = { "Most of it under the afternoon sun.", "I was out mostly in the afternoon." },
        evening = { "Most of it in the evening hours.", "I was out mostly in the evening." },
    },
    firstNight = "My first night out in the world.",
    at = { night = " by night", dawn = " at sunrise", dusk = " at dusk" },
    item = {
        "Best find: %s.",
        "Find of the day: %s.",
    },
    levels = {
        "Reached level %s.",
        "Made it to level %s.",
        "And then: level %s!",
    },
    quiet = {
        "Quiet day. Not much to tell.",
        "Not much happened today.",
    },
    -- today, while it is still going on: nothing yet / instead of a closing line
    begun = {
        "The day has only just begun.",
        "The day is still young.",
        "The new day is just getting started.",
    },
    ongoing = {
        "The day isn't over yet.",
        "To be continued ...",
        "Let's see what else the day brings.",
    },
    close = {
        "That's it for today.",
        "Enough for today. More tomorrow.",
        "Time for a break.",
        "Let's see what tomorrow brings.",
    },
    closeLong = {
        "%s on the road. That'll do.",
        "After %s I'm pretty worn out.",
        "All in all %s on my feet. More tomorrow.",
    },
    none = "There is no entry for this day.",
    -- a day from an earlier year (or 30, 100, 365 days ago), told on the Today page
    memory = {
        years = "{A year ago today|%d years ago today}",
        days = "%d days ago",
        intro = {
            "%s I was in %s.",
            "%s my road led through %s.",
        },
        first = "And a first time: %s.",
    },
    jubilee = {
        born = "It's been {a year|%d years} since I wrote the first page of this diary.",
        hours = "%d hours in the world so far. That's a lot of road.",
        level = "It's been {a year|%d years} since I reached level %d.",
    },
}

-- The language is applied at ADDON_LOADED (after this file loads), so templates are looked up per call.
local function templates()
    local n = WFD.loc.narrator
    if not n then return EN end
    if not getmetatable(n) then setmetatable(n, { __index = EN }) end
    return n
end

local function pick(list, seed)
    return list[(seed % #list) + 1]
end

-- A template that counts something: "{one|many}" picks the singular or plural wording for n.
-- Where the wordings hold the number ("{once|%d times}"), n goes into the chosen one only (the singular may
-- leave it out), so a later %d stays for the other values ("{a year|%d years} since level %d").
-- Otherwise the first %d is n ("Took down %d {creature|creatures}").
-- Languages with three forms (Russian: 1 год, 2 года, 5 лет) write "{one|few|many}" and give loc.plural(n) -> 1, 2 or 3.
local function counted(tpl, n, ...)
    local inForms = false
    -- the chosen wording stays in braces until the number is placed
    local function choose(chosen, ...)
        for i = 1, select("#", ...) do
            if select(i, ...):find("%%d") then inForms = true end
        end
        return "{" .. chosen .. "}"
    end
    local s = tpl:gsub("{([^|{}]*)|([^|{}]*)|([^|{}]*)}", function(one, few, many)
        local f = WFD.loc.plural and WFD.loc.plural(n) or (n == 1 and 1 or 3)
        return choose(f == 1 and one or f == 2 and few or many, one, few, many)
    end)
    s = s:gsub("{([^|{}]*)|([^|{}]*)}", function(one, many)
        return choose(n == 1 and one or many, one, many)
    end)
    if inForms then
        s = s:gsub("{([^{}]*)}", function(text) return (text:gsub("%%d", tostring(n), 1)) end)
    else
        s = s:gsub("{([^{}]*)}", "%1"):gsub("%%d", tostring(n), 1)
    end
    return format(s, ...)
end

local function sortedByValue(tbl, limit)
    local arr = {}
    for k, v in pairs(tbl) do arr[#arr + 1] = { k = k, v = v } end
    sort(arr, function(a, b) return a.v > b.v end)
    if limit and #arr > limit then
        for i = #arr, limit + 1, -1 do arr[i] = nil end
    end
    return arr
end

-- Locales may change list commas, sentence spacing and quote marks (e.g. "、", "" and 「」 in Chinese).
local function join(list, sep)
    return table.concat(list, sep or WFD.loc.listSep or ", ")
end

-- "A, B and C", the way people write lists (languages without a word for "and" just use the separator)
local function listing(list)
    local word = WFD.loc.listAnd
    if not word or #list < 2 then return join(list) end
    local head = {}
    for i = 1, #list - 1 do head[i] = list[i] end
    return join(head) .. word .. list[#list]
end

-- a logged moment like "Rare creature slain: Mother Fang" reads better in a sentence as "Mother Fang (rare creature slain)"
local function moment(s)
    local what, name = s:match("^(.-):%s*(.+)$")
    if not name or name:find("%(") then return s end
    name = name:gsub("!$", "")
    -- a language may keep a label short inside the sentence ("Nordhaintal (Sehenswürdigkeit)")
    local short = WFD.loc.momentShort and WFD.loc.momentShort[what]
    if short then return name .. " (" .. short .. ")" end
    -- lower case inside the sentence, except in languages that capitalise nouns
    local first, rest = what:match("^([%z\1-\127\194-\244][\128-\191]*)(.*)$")
    -- languages that capitalise nouns lower only the words listed as no nouns ("seltene Kreatur erlegt")
    local word = what:match("^(%S+)")
    if first and (not WFD.loc.nounCase or (WFD.loc.lowerFirst and WFD.loc.lowerFirst[word])) then what = first:lower() .. rest end
    return name .. " (" .. what .. ")"
end

------------------------------------------------------------------------
-- Day facts, shared by the narrator and the journal
------------------------------------------------------------------------
function WFD:DayFacts(idx)
    local C = self.C
    local d = C.days[idx]
    if not d then return nil end
    local f = { d = d, idx = idx }

    f.zones = sortedByValue(d.zones or {})
    f.mainZone = f.zones[1] and f.zones[1].k or nil
    f.km = ((d.steps or 0) * 0.9144) / 1000
    f.flown = (d.flown or 0) > 500

    f.mobs = {}
    for id, n in pairs(d.kills) do
        local m = C.mobs[id]
        f.mobs[#f.mobs + 1] = { id = id, n = n, name = m and m.name or ("#" .. id), boss = m and m.boss, rare = m and m.rare }
    end
    sort(f.mobs, function(a, b) return a.n > b.n end)

    f.npcList = {}
    local npcCount = 0
    for key, n in pairs(d.npcs) do
        local npc = C.npcs[key]
        npcCount = npcCount + 1
        f.npcList[#f.npcList + 1] = { key = key, n = n, name = npc and npc.name or "?" }
    end
    sort(f.npcList, function(a, b) return a.n > b.n end)
    f.npcCount = npcCount

    f.income = self:Sum(d.income)
    f.spend = self:Sum(d.spend)
    f.net = f.income - f.spend

    f.items = {}
    local itemCount = 0
    for id, e in pairs(d.loot) do
        f.items[#f.items + 1] = { id = id, link = e.link, n = e.n, q = e.q, src = e.src }
        itemCount = itemCount + e.n
    end
    sort(f.items, function(a, b)
        if a.q ~= b.q then return a.q > b.q end
        return a.n > b.n
    end)
    f.itemCount = itemCount

    f.events = {}
    for _, ev in ipairs(C.events) do
        if ev.day == idx then f.events[#f.events + 1] = ev end
    end
    return f
end

-- What kind of day it was, from its figures: the one that stands out most against what a busy day looks like
-- (80 kills, 5 kilometres, 6 quests, 5 gold). Nothing stands out: a quiet day. A day without time online: nil.
local MOOD = {
    { "A day of battle", function(d) return (d.killTotal or 0) / 80 end },
    { "A day on the road", function(d) return ((d.steps or 0) * 0.9144 / 1000) / 5 end },
    { "A day of quests", function(d) return #(d.qd or {}) / 6 end },
    { "A day of fortune", function(d) return WFD:Sum(d.income or {}) / 50000 end },
}
function WFD:DayMood(d)
    if not d or (d.online or 0) <= 0 then return nil end
    local best, score = "A quiet day", 1
    for _, m in ipairs(MOOD) do
        local v = m[2](d)
        if v > score then best, score = m[1], v end
    end
    return best
end

------------------------------------------------------------------------
-- The time of day in the world (the realm's clock, GetGameTime)
------------------------------------------------------------------------
local function phaseOf(h)
    if h >= 22 or h < 6 then return "night" end
    if h < 12 then return "morning" end
    if h < 18 then return "afternoon" end
    return "evening"
end
-- a moment's light: sunrise and dusk are the hours around them
local function lightOf(h)
    if not h then return nil end
    if h == 5 or h == 6 then return "dawn" end
    if h == 20 or h == 21 then return "dusk" end
    if h >= 22 or h < 5 then return "night" end
    return nil
end
WFD.PhaseOf, WFD.LightOf = phaseOf, lightOf
-- " by night", " at sunrise", " at dusk" for an hour, or ""
function WFD:AtLight(h)
    local l = lightOf(h)
    local T = templates()
    return l and T.at and T.at[l] or ""
end

-- the part of the day that holds most of the time (at least 60 % of 15 minutes or more), or nil
function WFD:DayPhase(d)
    if not (d and d.gh) then return nil end
    local by, total = {}, 0
    for h, s in pairs(d.gh) do
        local ph = phaseOf(h)
        by[ph] = (by[ph] or 0) + s
        total = total + s
    end
    -- (a day only partly kept, as on the day of the update, says nothing)
    if total < 900 or total < (d.online or 0) * 0.6 then return nil end
    for ph, s in pairs(by) do if s >= total * 0.6 then return ph end end
    return nil
end

local function nightTime(hours)
    local s = 0
    for h, v in pairs(hours or {}) do if phaseOf(h) == "night" then s = s + v end end
    return s
end
-- the first day with ten minutes or more under the night sky. Days from before the world's hour was kept (0.5.0)
-- have only the hours of the clock at home, close to the realm's for most; a day with neither is not known, and
-- then no first night is claimed
function WFD:IsFirstNight(idx)
    local C = self.C
    local d = C.days[idx]
    if not d or nightTime(d.gh) < 600 then return false end
    for i = 1, idx - 1 do
        local o = C.days[i]
        if o then
            local hours = o.gh or o.hours
            if not hours and (o.online or 0) > 0 then return false end
            if nightTime(hours) >= 600 then return false end
        end
    end
    return true
end

------------------------------------------------------------------------
-- The story
------------------------------------------------------------------------
-- a deed (Fates.lua) in one sentence, or nil when it lacks what the sentence needs
function WFD:DeedSentence(deed, seed)
    local T = templates()
    seed = seed or (deed.t or 0)
    if deed.k == "elite" and deed.foe then
        local above = deed.lv == -1 and 10 or ((deed.lv or 0) - (deed.my or 0))
        return counted(pick(T.heroElite, seed), above, deed.foe)
    elseif deed.k == "rare" and deed.foe then
        return format(pick(T.heroRare, seed), deed.foe)
    elseif deed.k == "escape" and deed.item then
        return deed.foe and format(pick(T.escape, seed), deed.foe, deed.item) or format(T.escapeAnon, deed.item)
    elseif deed.k == "tough" and deed.foe and deed.hits then
        return format(T.tough, deed.foe, deed.hits)
    end
end

function WFD:Narrate(idx)
    local C = self.C
    local T = templates()
    local SPACE = self.loc.sentenceSep or " "
    local quotes = self.loc.quotes
    local Q1, Q2 = quotes and quotes[1] or "\"", quotes and quotes[2] or "\""
    local f = self:DayFacts(idx)
    if not f then return T.none end
    local d = f.d
    local seed = idx * 7 + (C.born % 13)
    local paras = {}
    local sections = 0

    -- opening
    local p = {}
    local zoneName = f.mainZone or C.startZone or T.far
    if idx == 1 then
        if C.fresh then
            p[#p + 1] = format(pick(T.birth, seed), C.race or "?", C.class or "?", WFD:Place(C.startZone or zoneName, "in"))
        else
            p[#p + 1] = pick(T.begin, seed)
        end
    else
        -- "<in>" in a sentence: the place with the preposition its language needs ("im Wald von Elwynn")
        local tpl = pick(T.open, seed):gsub("<in>", (WFD:Place(zoneName, "in"):gsub("%%", "%%%%")))
        p[#p + 1] = format(tpl, idx, zoneName)
    end
    if self:IsFirstNight(idx) then
        p[#p + 1] = T.firstNight
    else
        local ph = self:DayPhase(d)
        if ph and T.phase and T.phase[ph] then p[#p + 1] = pick(T.phase[ph], seed + 12) end
    end
    if f.km >= 0.2 then
        local via = ""
        if #f.zones > 1 then
            local names = {}
            for i = 1, math.min(3, #f.zones) do names[#names + 1] = f.zones[i].k end
            via = format(T.via, listing(names))
        end
        p[#p + 1] = format(pick(T.walk, seed + 1), self:Dec(f.km), via) .. (f.flown and T.fly or "")
        sections = sections + 1
    end
    paras[#paras + 1] = join(p, SPACE)

    -- combat
    p = {}
    if d.killTotal > 0 then
        p[#p + 1] = counted(pick(T.kills, seed + 2), d.killTotal)
        if f.mobs[1] then p[#p + 1] = format(pick(T.top, seed + 3), f.mobs[1].name, f.mobs[1].n) end
        sections = sections + 1
    end
    local specials, had = {}, {}
    for _, ev in ipairs(f.events) do
        if (ev.k == "boss" or ev.k == "rare" or ev.k == "epic" or ev.k == "rareitem" or ev.k == "dungeon" or ev.k == "zone" or ev.k == "landmark")
            and ev.s and not had[ev.s] then
            had[ev.s] = true      -- the same moment twice is told once
            local light = lightOf(ev.gh)
            specials[#specials + 1] = moment(ev.s) .. (light and T.at and T.at[light] or "")
        end
    end
    if #specials > 0 then
        local shown = {}
        for i = 1, math.min(3, #specials) do shown[#shown + 1] = specials[i] end
        p[#p + 1] = format(T.special, listing(shown))
        sections = sections + 1
    end
    -- one deed a day, the strongest
    local deed = self.BestDeed and self:BestDeed(idx)
    if deed then
        local s = self:DeedSentence(deed, seed + 15)
        if s then
            p[#p + 1] = s
            sections = sections + 1
        end
    end
    if d.deaths > 0 then
        local by = d.deathBy[#d.deathBy]
        p[#p + 1] = counted(pick(T.deaths, seed + 4), d.deaths, by and format(T.deathBy, by) or "")
        sections = sections + 1
    elseif d.killTotal >= 10 then
        p[#p + 1] = pick(T.noDeath, seed + 5)
    end
    if #p > 0 then paras[#paras + 1] = join(p, SPACE) end

    -- quests and people
    p = {}
    local nDone, nAcc = #d.qd, #d.qa
    if nDone > 0 then
        -- quests of a chain often share one title: each title is named once
        local names, seen, distinct = {}, {}, 0
        for i = 1, nDone do
            local q = C.quests[d.qd[i]]
            local title = q and q.title or "?"
            if not seen[title] then
                seen[title] = true
                distinct = distinct + 1
                if #names < 4 then names[#names + 1] = Q1 .. title .. Q2 end
            end
        end
        local list = distinct > 4 and (join(names) .. SPACE .. T.more) or listing(names)
        p[#p + 1] = counted(pick(T.questDone, seed + 6), nDone, list)
        if nAcc > 0 then p[#p + 1] = counted(pick(T.questAcc, seed + 7), nAcc) end
        sections = sections + 1
    elseif nAcc > 0 then
        p[#p + 1] = counted(pick(T.questAccOnly, seed + 7), nAcc)
        sections = sections + 1
    end
    if f.npcCount > 0 then
        local names = {}
        for i = 1, math.min(3, #f.npcList) do names[#names + 1] = f.npcList[i].name end
        p[#p + 1] = counted(pick(T.npcs, seed + 8), f.npcCount, listing(names))
        sections = sections + 1
    end
    -- a line one of the quest givers said that day
    local said = {}
    for _, id in ipairs(d.qa) do
        local q = C.quests[id]
        if q and q.quote then said[#said + 1] = q end
    end
    if #said > 0 then
        local q = said[(seed % #said) + 1]
        local line = Q1 .. q.quote .. Q2
        if q.giverName then
            p[#p + 1] = format(pick(T.quote, seed + 14), q.giverName, line)
        else
            p[#p + 1] = format(T.quoteAnon, line)
        end
    end
    if #p > 0 then paras[#paras + 1] = join(p, SPACE) end

    -- money, loot, levels
    p = {}
    if f.income > 0 or f.spend > 0 then
        local txt
        if f.net >= 0 then
            txt = format(pick(T.gain, seed + 9), self:CoinWords(f.net))
        else
            txt = format(pick(T.loss, seed + 9), self:CoinWords(-f.net))
        end
        local bestIn = sortedByValue(d.income, 1)[1]
        if bestIn and bestIn.v > 0 then
            txt = txt .. format(T.src, self:CatName(bestIn.k), self:CoinWords(bestIn.v))
        end
        local bestOut = sortedByValue(d.spend, 1)[1]
        if bestOut and bestOut.v > 0 then
            txt = txt .. format(T.spent, self:CatName(bestOut.k), self:CoinWords(bestOut.v))
        end
        p[#p + 1] = txt
        sections = sections + 1
    end
    -- the auction house: what was sold and bought, the dearest lots by name
    local ah = self:AuctionSums(idx)
    for _, side in ipairs({ { "sold", ah.sold, T.ahSold, T.ahSoldMany }, { "bought", ah.bought, T.ahBought, T.ahBoughtMany } }) do
        local lots = {}
        for _, e in ipairs(ah.entries) do if e.k == side[1] then lots[#lots + 1] = e end end
        if #lots > 0 then
            sort(lots, function(a, b) return (a.bid or 0) > (b.bid or 0) end)
            local names = {}
            for i = 1, math.min(3, #lots) do
                local e = lots[i]
                names[i] = ((e.n or 1) > 1) and (e.n .. " " .. e.item) or e.item
            end
            if #lots <= 3 then
                p[#p + 1] = format(side[3], listing(names), self:CoinWords(side[2]))
            else
                p[#p + 1] = counted(side[4], #lots, self:CoinWords(side[2]), listing(names))
            end
            sections = sections + 1
        end
    end
    -- the wardrobe: the finer pieces put on that day
    local fine = {}
    for _, e in ipairs(self:WornOnDay(idx)) do
        if #fine < 3 and (self:ItemQuality(e.link, e.id) or 1) >= 2 then
            fine[#fine + 1] = (e.link and e.link:match("%[(.-)%]")) or self:ItemInfo(e.id) or "?"
        end
    end
    if #fine > 0 then
        p[#p + 1] = format(T.wear, listing(fine))
        sections = sections + 1
    end
    if f.items[1] and f.items[1].q >= 2 then
        p[#p + 1] = format(pick(T.item, seed + 10), self:ItemName(f.items[1].link))
        sections = sections + 1
    end
    if #d.levels > 0 then
        local lv = {}
        for i, v in ipairs(d.levels) do lv[i] = tostring(v) end
        p[#p + 1] = format(pick(T.levels, seed + 11), listing(lv))
        sections = sections + 1
    end
    -- spells learned and talent ranks set that day
    local sp, ta = {}, {}
    if self.SkillsOnDay then sp, ta = self:SkillsOnDay(idx) end
    if #sp > 0 then
        local names = {}
        for i = 1, math.min(#sp, 4) do names[i] = sp[i].rank and format("%s (%s)", sp[i].name, sp[i].rank) or sp[i].name end
        if #sp > 4 then names[#names + 1] = format("+%d", #sp - 4) end
        p[#p + 1] = format(T.learn, listing(names))
        sections = sections + 1
    end
    if #ta > 0 then
        local best, names = {}, {}
        for _, e in ipairs(ta) do best[e.node] = e end
        for _, e in ipairs(ta) do
            if best[e.node] == e and #names < 4 and e.name then names[#names + 1] = format("%s %d/%d", e.name, e.rank, e.max or e.rank) end
        end
        if #names > 0 then
            p[#p + 1] = format(T.talent, listing(names))
            sections = sections + 1
        end
    end
    if #p > 0 then paras[#paras + 1] = join(p, SPACE) end

    -- today is still being written: no "quiet day", no "time for a break" yet
    local today = (idx == self:DayIndex()) and not self.demo
    if sections == 0 then paras[#paras + 1] = pick(today and T.begun or T.quiet, seed + 12) end

    -- closing (the day a hardcore character fell closes the diary)
    local ob = C.obituary
    if ob and ob.day == idx then
        paras[#paras + 1] = L["Here my diary ends."]
    elseif today then
        if sections > 0 then paras[#paras + 1] = pick(T.ongoing, seed + 13) end
    elseif (d.online or 0) >= 3600 then
        paras[#paras + 1] = format(pick(T.closeLong, seed + 13), self:DurationText(d.online))
    else
        paras[#paras + 1] = pick(T.close, seed + 13)
    end
    return join(paras, "\n\n")
end

------------------------------------------------------------------------
-- Memories and anniversaries (Modules\Anniversary.lua finds them, this tells them)
------------------------------------------------------------------------
-- m: { idx, years or days, kind, zone, ev, first, d } -> adds when, title and text
function WFD:NarrateMemory(m)
    local C = self.C
    local T = templates()
    local M = T.memory
    local SPACE = self.loc.sentenceSep or " "
    local seed = m.idx * 7 + (C.born % 13)
    local d = m.d
    local zone = m.zone or T.far
    m.when = m.years and counted(M.years, m.years) or counted(M.days, m.days or 0)
    local tpl = pick(M.intro, seed):gsub("<in>", (WFD:Place(zone, "in"):gsub("%%", "%%%%")))
    local intro = format(tpl, m.when, zone)
    local detail
    if m.kind == "first" then
        local def
        for _, f in ipairs(self.FIRSTS or {}) do if f.key == m.first then def = f end end
        local e = C.firsts[m.first]
        m.title = def and L[def.label] or m.first
        local what = (e and e.s and e.s ~= "") and (m.title .. " (" .. e.s .. ")") or m.title
        detail = format(M.first, what)
    elseif m.ev and m.ev.k == "level" and #(d.levels or {}) > 0 then
        local lv = {}
        for i, v in ipairs(d.levels) do lv[i] = tostring(v) end
        m.title = m.ev.s
        detail = format(pick(T.levels, seed + 11), listing(lv))
    elseif m.ev then
        m.title = m.ev.s
        detail = format(T.special, moment(m.ev.s or ""))
    elseif m.kind == "kills" then
        m.title = WFD:Count("%d kills", d.killTotal)
        detail = counted(pick(T.kills, seed + 2), d.killTotal)
    elseif m.kind == "quests" then
        local quotes = self.loc.quotes
        local Q1, Q2 = quotes and quotes[1] or "\"", quotes and quotes[2] or "\""
        local names, seen = {}, {}
        for _, id in ipairs(d.qd) do
            local q = C.quests[id]
            local title = q and q.title
            if title and not seen[title] and #names < 3 then
                seen[title] = true
                names[#names + 1] = Q1 .. title .. Q2
            end
        end
        m.title = format(L["%d quests completed"], #d.qd)
        detail = counted(pick(T.questDone, seed + 6), #d.qd, #names > 0 and listing(names) or "?")
    else
        m.title = zone
        detail = format(pick(T.walk, seed + 1), self:Dec((d.steps or 0) * 0.9144 / 1000), "")
    end
    m.text = intro .. SPACE .. detail
    return m
end

-- j: { kind = "born" | "hours" | "level", n, level }
function WFD:NarrateJubilee(j)
    local J = templates().jubilee
    if j.kind == "hours" then return format(J.hours, j.n) end
    if j.kind == "level" then return counted(J.level, j.n, j.level) end
    if j.kind == "death" then
        local place = self:Place(j.zone or "?", "in")
        if j.by then return self:Count("%d years ago today, %s brought me down in %s.", j.n, j.by, place) end
        return self:Count("%d years ago today I fell in %s.", j.n, place)
    end
    return counted(J.born, j.n)
end
