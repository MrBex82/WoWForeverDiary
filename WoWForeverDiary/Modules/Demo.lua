-- /wfd demo : fills the diary with invented data so the interface can be explored.
-- Demo data lives in memory only and never touches your real diary.
local ADDON, WFD = ...
local time, floor, format = time, math.floor, string.format
local L = WFD.L

local seed = 12345
local function rnd(a, b)
    seed = (seed * 1103515245 + 12345) % 2147483648
    local r = seed / 2147483648
    if not a then return r end
    return a + floor(r * (b - a + 1))
end

local MAPS = { 1429, 1436, 1431 }   -- Elwynn Forest, Westfall, Duskwood
local MOBS = {
    { 299, "Young Wolf", 2, "normal", "Beast" }, { 69, "Timber Wolf", 5, "normal", "Beast" },
    { 113, "Stonetusk Boar", 3, "normal", "Beast" }, { 6, "Kobold Vermin", 1, "normal", "Humanoid" },
    { 46, "Murloc Forager", 6, "normal", "Humanoid" }, { 471, "Mother Fang", 8, "rare", "Beast" },
    { 448, "Hogger", 11, "elite", "Humanoid", true }, { 94, "Defias Bandit", 9, "normal", "Humanoid" },
}
local NPCS = {
    { 823, "Deputy Willem" }, { 197, "Marshal McBride" }, { 54, "Gryan Stoutmantle" },
    { 951, "Brother Neals" }, { 233, "Innkeeper Farley" }, { 1241, "Morgg Rotnose" },
}
-- quests with their number: the game names them in its own language where it knows them
local QUESTS = {
    { 783, "A Threat Within" }, { 7, "Kobold Camp Cleanup" }, { 33, "Wolves Across the Border" }, { 88, "Princess Must Die!" },
    { 62, "The Fargodeep Mine" }, { 6, "Bounty on Garrick Padfoot" }, { 18, "Brotherhood of Thieves" }, { 85, "Lost Necklace" },
    { 54, "Report to Goldshire" }, { 47, "Gold Dust Exchange" }, { 61, "Shipment to Stormwind" },
}
-- places within the regions, by their area number (named by the game), for the region chronicle and the search
local PLACES = {
    { 9, "Northshire Valley" }, { 87, "Goldshire" }, { 108, "Sentinel Hill" }, { 20, "Moonbrook" },
    { 42, "Darkshire" }, { 94, "Raven Hill" },
}
local PLACE_MAP = { [9] = 1, [87] = 1, [108] = 2, [20] = 2, [42] = 3, [94] = 3 }

local function questTitle(q)
    local fn = C_QuestLog and C_QuestLog.GetTitleForQuestID
    local ok, title = false, nil
    if fn then ok, title = pcall(fn, q[1]) end
    return (ok and title and title ~= "") and title or q[2]
end
local function areaName(a)
    local fn = C_Map and C_Map.GetAreaInfo
    local ok, name = false, nil
    if fn then ok, name = pcall(fn, a[1]) end
    return (ok and type(name) == "string" and name ~= "") and name or a[2]
end
local function className(file, fallback)
    local names = _G.LOCALIZED_CLASS_NAMES_MALE
    return names and names[file] or fallback
end
local function itemName(it)
    local ok, name = pcall(GetItemInfo, it[1])
    if not (ok and name) and C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, it[1]) end
    return (ok and name) or it[2]
end
local ITEMS = {
    { 2092, "Worn Dagger", 1 }, { 1181, "Scroll of Strength", 2 }, { 1179, "Ice Cold Milk", 1 },
    { 1195, "Kobold Excavation Pick", 2 }, { 2071, "Medium Quiver", 3 },
}

local function build()
    seed = 12345
    local now = time()
    -- the character began two years ago today, played a little, rested and came back nine days ago:
    -- so the Today page has a memory and an anniversary to show
    local t = date("*t", now)
    local born = time({ year = t.year - 2, month = t.month, day = (t.month == 2 and t.day == 29) and 28 or t.day, hour = 10 })
    -- an invented character, so that nothing of the real one (name, realm) is on show in the demo
    local classNames = _G.LOCALIZED_CLASS_NAMES_MALE
    local okRace, raceInfo = pcall(function() return C_CreatureInfo.GetRaceInfo(1) end)
    local C = {
        born = born, name = "Aldric", realm = "Sunnyvale",
        class = classNames and classNames.PALADIN or "Paladin", race = okRace and raceInfo and raceInfo.raceName or "Human",
        classFile = "PALADIN", raceFile = "Human", startLevel = 1, fresh = true,
        days = {}, mobs = {}, npcs = {}, quests = {}, events = {}, zones = {}, skills = {}, nemesis = {},
        wealth = 0, levelTimes = {}, killTotal = 0, questTotal = 0, npcCount = 0, itemTotal = 0,
        startZone = nil, xpTotal = 0,
    }
    local real = WFD.C
    WFD.C = C
    local OFF = WFD:DayIndex(now) - 9       -- the nine recent days are OFF + 1 ... OFF + 9
    for i, mid in ipairs(MAPS) do
        local name = WFD:MapName(mid)
        if i == 1 then C.startZone = name end
        local first = i == 1 and 1 or OFF + 1 + (i - 1) * 3
        C.zones[name] = { first = WFD:DayTime(first), day = first, sub = {}, visits = 2 }
    end
    -- the places discovered in each region, a few hours after the region itself
    for i, a in ipairs(PLACES) do
        local z = C.zones[WFD:MapName(MAPS[PLACE_MAP[a[1]]])]
        if z then z.sub[areaName(a)] = z.first + 3600 * i end
    end

    -- the first day and the same date a year ago
    local function oldDay(idx, mob, n, lvl)
        local d = WFD:Day(idx)
        local base = WFD:DayTime(idx)
        local zone = WFD:MapName(MAPS[1])
        d.zones[zone] = 3600 + n * 90
        d.online = d.zones[zone]
        d.t0 = base - 43200 + 18 * 3600
        d.t1 = d.t0 + d.online
        d.hours = { [18] = d.online }
        d.steps = 2500 + n * 60
        d.kills[mob[1]] = n
        d.killTotal = n
        local m = C.mobs[mob[1]] or { name = mob[2], kills = 0, first = base, level = mob[3], cls = mob[4], ctype = mob[5], zone = zone }
        C.mobs[mob[1]] = m
        m.kills = m.kills + n
        m.last = base
        C.killTotal = C.killTotal + n
        d.levels[1] = lvl
        C.levelTimes[lvl] = base + 3600
        C.events[#C.events + 1] = { t = base + 3600, day = idx, k = "level", s = format(L["Level %d reached!"], lvl), gear = WFD:CaptureGear() }
    end
    oldDay(1, MOBS[4], 6, 2)
    oldDay(WFD:DayIndex(time({ year = t.year - 1, month = t.month, day = (t.month == 2 and t.day == 29) and 28 or t.day, hour = 12 })), MOBS[1], 23, 3)

    local level, money, qid = 3, 0, 1000
    for r = 1, 9 do
        local day = OFF + r
        local d = WFD:Day(day)
        local base = WFD:DayTime(day)
        local mapID = MAPS[1 + floor((r - 1) / 3)]
        local zone = WFD:MapName(mapID)
        d.zones[zone] = rnd(5000, 12000)
        d.online = d.zones[zone]
        d.t0 = base - 43200 + rnd(8, 19) * 3600
        d.t1 = d.t0 + d.online
        d.hours = { [tonumber(date("%H", d.t0))] = d.online }
        d.steps = rnd(4000, 12000)
        d.jumps = rnd(40, 400)
        d.g0 = money

        -- footsteps: a wandering path
        local x, y, vx, vy = 0.35 + rnd() * 0.3, 0.35 + rnd() * 0.3, 0, 0
        local p, kc = {}, {}
        d.path[mapID] = p
        d.kcells[mapID] = kc
        for _ = 1, 700 do
            vx = vx * 0.85 + (rnd() - 0.5) * 0.012
            vy = vy * 0.85 + (rnd() - 0.5) * 0.012
            x = math.min(0.92, math.max(0.08, x + vx))
            y = math.min(0.92, math.max(0.08, y + vy))
            local key = WFD:CellKey(x, y)
            p[key] = (p[key] or 0) + 1
            if rnd() < 0.05 then kc[key] = (kc[key] or 0) + 1 end
        end

        -- kills
        for _ = 1, rnd(4, 9) do
            local m = MOBS[rnd(1, #MOBS)]
            local id, name, lv, cls, ctype, boss = m[1], m[2], m[3], m[4], m[5], m[6]
            if not (boss and r < 4) and not (cls == "rare" and r < 2) then
                local n = rnd(2, 14)
                if boss or cls == "rare" then n = 1 end
                d.kills[id] = (d.kills[id] or 0) + n
                d.killTotal = d.killTotal + n
                local mob = C.mobs[id]
                if not mob then
                    mob = { name = name, kills = 0, first = base, level = lv, cls = cls, ctype = ctype, zone = zone, boss = boss }
                    C.mobs[id] = mob
                    if boss then
                        C.events[#C.events + 1] = { t = base + 40000, day = day, k = "boss", s = format(L["First victory over the boss %s!"], name), npc = id, gear = WFD:CaptureGear() }
                    elseif cls == "rare" then
                        C.events[#C.events + 1] = { t = base + 30000, day = day, k = "rare", s = format(L["Rare creature slain: %s"], name), npc = id, gear = WFD:CaptureGear() }
                    end
                end
                mob.kills = mob.kills + n
                mob.last = base + 50000
                C.killTotal = C.killTotal + n
            end
        end

        -- quests
        for _ = 1, rnd(2, 4) do
            qid = qid + 1
            local title = questTitle(QUESTS[((qid - 1001) % #QUESTS) + 1])
            local npc = NPCS[rnd(1, #NPCS)]
            local acc = base + rnd(30000, 40000)
            C.quests[qid] = {
                title = title, level = level, zone = zone, giver = npc[1], turnin = NPCS[rnd(1, #NPCS)][1],
                acc = acc, done = acc + rnd(600, 5000), xp = rnd(100, 900), money = rnd(30, 600),
                map = mapID, x = 0.3 + rnd() * 0.4, y = 0.3 + rnd() * 0.4,
                dmap = mapID, dx = 0.3 + rnd() * 0.4, dy = 0.3 + rnd() * 0.4,
            }
            d.qa[#d.qa + 1] = qid
            d.qd[#d.qd + 1] = qid
            C.questTotal = C.questTotal + 1
        end

        -- npcs
        for i = 1, #NPCS do
            if rnd() < 0.7 then
                local n = NPCS[i]
                local npc = C.npcs[n[1]]
                if not npc then
                    npc = { name = n[2], talks = 0, first = base, roles = { quest = true, talk = (i % 2 == 0) or nil, merchant = (i == 5) or nil },
                            zone = zone, map = mapID, x = 0.3 + rnd() * 0.4, y = 0.3 + rnd() * 0.4 }
                    C.npcs[n[1]] = npc
                end
                local t = rnd(1, 5)
                npc.talks = npc.talks + t
                npc.last = base + 60000
                d.npcs[n[1]] = t
            end
        end

        -- money
        local inc, spend = rnd(2000, 30000), rnd(200, 15000)
        d.income.loot = floor(inc * 0.5)
        d.income.quest = floor(inc * 0.3)
        d.income.sell = floor(inc * 0.2)
        d.spend.repair = floor(spend * 0.4)
        d.spend.vendor = floor(spend * 0.4)
        d.spend.training = floor(spend * 0.2)
        money = money + inc - spend
        d.g1 = money
        if money > C.wealth then C.wealth = money end

        -- loot
        for _, it in ipairs(ITEMS) do
            if rnd() < 0.6 then
                d.loot[it[1]] = { link = "|cffffffff|Hitem:" .. it[1] .. "::::::::1:::::::|h[" .. itemName(it) .. "]|h|r", n = rnd(1, 4), q = it[3] }
            end
        end

        -- level ups and deaths
        d.xp = rnd(800, 3000)
        C.xpTotal = C.xpTotal + d.xp
        for _ = 1, rnd(0, 2) do
            level = level + 1
            d.levels[#d.levels + 1] = level
            C.levelTimes[level] = base + rnd(20000, 60000)
            C.events[#C.events + 1] = { t = C.levelTimes[level], day = day, k = "level", s = format(L["Level %d reached!"], level), gear = WFD:CaptureGear() }
        end
        d.deaths = rnd(0, 2)
        for _ = 1, d.deaths do
            local by = MOBS[rnd(1, #MOBS)][2]
            d.deathBy[#d.deathBy + 1] = by
            d.dpos[#d.dpos + 1] = { mapID, 0.3 + rnd() * 0.4, 0.3 + rnd() * 0.4 }
            local n = C.nemesis[by] or { n = 0 }
            n.n = n.n + 1
            n.zone = zone
            n.last = base + 70000
            C.nemesis[by] = n
            C.events[#C.events + 1] = { t = base + 70000 + _ * 60, day = day, k = "death", s = WFD:DeathText(by, zone), zone = zone, by = by }
        end
        if r % 3 == 1 and r > 1 then
            C.events[#C.events + 1] = { t = base + 20000, day = day, k = "zone", s = format(L["Discovered a new land: %s"], zone) }
        end
    end
    -- a few honours earned on the recent days, so that the diary shows its seals
    local function honourEvent(key, tier, day, hour)
        local h = WFD:HonourDef(key)
        if not h then return end
        C.events[#C.events + 1] = { t = WFD:DayTime(day) - 43200 + hour * 3600, day = day, k = "honour", honour = key, tier = tier,
            s = format(L["Honour earned: %s (%s)"], L[h.name], L[WFD:MetalOf(tier, #h.tiers).name]) }
    end
    honourEvent("slayer", 1, OFF + 7, 15)
    honourEvent("sociable", 1, OFF + 7, 17)
    honourEvent("explorer", 1, OFF + 7, 19)
    honourEvent("naturalist", 1, OFF + 8, 16)
    -- companions, trading partners and resting places
    C.companions = {
        Brannok = { name = "Brannok", class = className("PALADIN", "Paladin"), classFile = "PALADIN", level = 7, first = WFD:DayTime(OFF + 2), last = now,
            days = { [OFF + 2] = true, [OFF + 3] = true, [OFF + 5] = true }, kills = 64, groups = 3, zone = WFD:MapName(MAPS[1]) },
        Lyssa = { name = "Lyssa", class = className("MAGE", "Mage"), classFile = "MAGE", level = 9, first = WFD:DayTime(OFF + 4), last = now,
            days = { [OFF + 4] = true }, kills = 21, groups = 1, zone = WFD:MapName(MAPS[2]) },
    }
    C.traders = { Brannok = { first = WFD:DayTime(OFF + 2) + 3600, count = 2, got = 1500, gave = 0, zone = WFD:MapName(MAPS[1]) } }
    C.mounts = {
        [458] = { name = "Brown Horse", icon = "Interface\\Icons\\Ability_Mount_RidingHorse", first = WFD:DayTime(OFF + 6), day = OFF + 6,
            zone = WFD:MapName(MAPS[1]), rides = 23, last = now },
        [6653] = { name = "Dire Wolf", icon = "Interface\\Icons\\Ability_Mount_WhiteTiger", first = WFD:DayTime(OFF + 8), day = OFF + 8,
            zone = WFD:MapName(MAPS[2]), rides = 4, last = now },
    }
    -- the auction house: a buyer who comes back (the regular customers among the companions) and one who came once
    local function sale(d, h, item, n, bid, who)
        local t = WFD:DayTime(OFF + d) - 43200 + h * 3600
        return { t = t, day = OFF + d, k = "sold", item = item, who = who, n = n, bid = bid, dep = 0, fee = floor(bid * 0.05), exp = t }
    end
    C.auctions = {
        sale(3, 18, itemName({ 2589, "Linen Cloth" }), 20, 1200, "Tamsin"), sale(5, 17, itemName({ 2318, "Light Leather" }), 10, 900, "Tamsin"),
        sale(7, 19, itemName({ 2589, "Linen Cloth" }), 20, 1300, "Tamsin"), sale(8, 16, itemName({ 2770, "Copper Ore" }), 5, 600, "Orvik"),
    }
    -- deeds: alone against Hogger well above my level, Mother Fang above it, a potion at the last moment
    local function deed(d, h, k, foe, lv, cls, my, extra)
        local e = { t = WFD:DayTime(OFF + d) - 43200 + h * 3600, day = OFF + d, k = k, foe = foe, lv = lv, cls = cls, my = my,
            zone = WFD:MapName(MAPS[1]), map = MAPS[1], x = 0.27, y = 0.86 }
        for key, v in pairs(extra) do e[key] = v end
        return e
    end
    C.deeds = {
        deed(3, 16, "rare", "Mother Fang", 8, "rare", 6, { dur = 28, hits = 7, crits = 1, miss = 2 }),
        deed(5, 19, "escape", "Defias Bandit", nil, nil, 8, { dur = 35, hits = 9, crits = 2, miss = 1,
            item = itemName({ 118, "Minor Healing Potion" }) }),
        deed(6, 20, "elite", "Hogger", 11, "elite", 8, { dur = 41, hits = 11, crits = 3, miss = 4 }),
    }
    -- (with the points within the standing, for "1200 more to Revered")
    C.rep = {
        Stormwind = { first = WFD:DayTime(OFF + 1), day = OFF + 1, st0 = 4, st = 6, pts = 10800, lo = 9000, hi = 21000,
            reached = { [5] = WFD:DayTime(OFF + 3), [6] = WFD:DayTime(OFF + 7) } },
        Darnassus = { first = WFD:DayTime(OFF + 4), day = OFF + 4, st0 = 4, st = 5, pts = 7800, lo = 3000, hi = 9000,
            reached = { [5] = WFD:DayTime(OFF + 8) } },
        Ironforge = { first = WFD:DayTime(OFF + 5), day = OFF + 5, st0 = 4, st = 4, reached = {} },
    }
    C.rests = {
        { t = WFD:DayTime(OFF + 1) + 20000, map = MAPS[1], x = 0.42, y = 0.65, zone = WFD:MapName(MAPS[1]), sub = areaName(PLACES[2]), dur = 30000 },
        { t = WFD:DayTime(OFF + 5) + 20000, map = MAPS[2], x = 0.56, y = 0.47, zone = WFD:MapName(MAPS[2]), sub = areaName(PLACES[3]), dur = 50000 },
    }
    -- a dungeon run and tasks of the day, so the newer pages have something to show
    local loot = {}
    for _, it in ipairs(ITEMS) do
        if it[3] >= 2 then loot[#loot + 1] = "|cff1eff00|Hitem:" .. it[1] .. "::::::::1:::::::|h[" .. itemName(it) .. "]|h|r" end
    end
    local deadmines = areaName({ 1581, "The Deadmines" })
    local runStart = WFD:DayTime(OFF + 6) - 43200 + 19 * 3600
    local bosses = { "Rhahk'Zor", "Sneed", "Gilnid", "Mr. Smite", "Captain Greenskin", "Edwin VanCleef" }
    C.runs = { {
        name = deadmines, t0 = runStart, t1 = runStart + 5400, day = OFF + 6, level = level, kills = 142,
        party = {
            Brannok = { classFile = "PALADIN", class = className("PALADIN", "Paladin"), level = 17 },
            Lyssa = { classFile = "MAGE", class = className("MAGE", "Mage"), level = 18 },
            Thorgar = { classFile = "WARRIOR", class = className("WARRIOR", "Warrior"), level = 18 },
            Elandra = { classFile = "PRIEST", class = className("PRIEST", "Priest"), level = 17 },
        },
        bosses = bosses,
        deaths = { { who = "Lyssa" }, { who = C.name, me = true, by = "Mr. Smite" } },
        loot = loot,
        last = { name = "Edwin VanCleef", gear = WFD:CaptureGear(), npc = 639, t = runStart + 5300 },
    } }
    C.instances = { [deadmines] = runStart }
    C.encounters = {}
    for _, b in ipairs(bosses) do C.encounters[b] = 1 end
    C.challenges = {}
    for day = OFF + 6, OFF + 9 do
        local list = { { k = "kills", goal = 30 }, { k = "quests", goal = 2 }, { k = "places", goal = 1 } }
        local done = { [1] = WFD:DayTime(day), [2] = WFD:DayTime(day) }
        if day < OFF + 9 then done[3] = WFD:DayTime(day) end
        C.challenges[day] = { list = list, done = done, all = day < OFF + 9 and WFD:DayTime(day) or nil }
    end
    -- first times, a task of the week, letters in the time capsule, gathering spots, quest givers' words
    -- at(r, h): hour h of recent day r; first(h): hour h of the very first day
    local function at(r, h) return WFD:DayTime(OFF + r) - 43200 + h * 3600 end
    local function first(h) return WFD:DayTime(1) - 43200 + h * 3600 end
    C.firsts = {
        kill = { t = first(10), day = 1, zone = WFD:MapName(MAPS[1]), s = "Kobold Vermin" },
        quest = { t = first(11), day = 1, zone = WFD:MapName(MAPS[1]), s = questTitle(QUESTS[1]) },
        level = { t = first(12), day = 1, zone = WFD:MapName(MAPS[1]), s = format(L["Level %d reached!"], 2) },
        green = { t = at(2, 14), day = OFF + 2, zone = WFD:MapName(MAPS[1]), s = "Medium Quiver" },
        death = { t = at(2, 16), day = OFF + 2, zone = WFD:MapName(MAPS[1]), s = "Kobold Vermin" },
        group = { t = at(2, 18), day = OFF + 2, zone = WFD:MapName(MAPS[1]), s = "Brannok" },
        trade = { t = at(2, 19), day = OFF + 2, zone = WFD:MapName(MAPS[1]), s = "Brannok" },
        flight = { t = at(5, 20), day = OFF + 5, zone = WFD:MapName(MAPS[2]), s = areaName({ 1519, "Stormwind" }) },
        dungeon = { t = runStart, day = OFF + 6, zone = WFD:MapName(MAPS[2]), s = "The Deadmines" },
        boss = { t = runStart + 600, day = OFF + 6, zone = WFD:MapName(MAPS[2]), s = "Rhahk'Zor" },
    }
    local week, month = WFD:WeekIndex(OFF + 9), WFD:MonthIndex(OFF + 9)
    C.weekly = { [week] = { task = { k = "wkills", goal = 150 } }, [week - 1] = { task = { k = "wquests", goal = 12 }, done = at(6, 21) } }
    C.monthly = { [month] = { task = { k = "mkills", goal = 500 } } }
    C.capsules = {
        { t = at(1, 22), day = OFF + 1, level = 1, openDay = OFF + 7, opened = at(7, 9),
          text = L["Dear me, if you are reading this, you made it through the first week. Did you ever find out who was stealing the candles in the mine?"] },
        { t = at(5, 22), day = OFF + 5, level = 8, openLevel = 20, text = "sealed" },
    }
    C.gather = {}
    local HERBS = { "Peacebloom", "Silverleaf", "Earthroot" }
    for i = 1, 40 do
        local map = MAPS[1 + (i % 2)]
        C.gather[map] = C.gather[map] or {}
        local kind = (i % 3 == 0) and "ore" or "herb"
        C.gather[map][#C.gather[map] + 1] = { x = 0.2 + rnd() * 0.6, y = 0.2 + rnd() * 0.6, k = kind, t = at(1 + i % 8, 12), day = OFF + 1 + i % 8,
            item = kind == "ore" and "Copper Ore" or HERBS[1 + i % 3] }
    end
    local n = 0
    for _, q in pairs(C.quests) do
        n = n + 1
        if n % 2 == 1 then
            q.quote = "The Defias grow bolder every day. Yesterday they robbed a supply wagon right outside our gates!"
            q.giverName = "Gryan Stoutmantle"
        end
    end
    -- a quest story (N2): Gryan Stoutmantle hands on the People's Militia, each part taken where the last was handed in
    local westfall = WFD:MapName(MAPS[2])
    local chain = { { 109, "Report to Gryan Stoutmantle", 823 }, { 12, "The People's Militia", 54 },
        { 13, "The People's Militia", 54 }, { 14, "The People's Militia", 54 } }
    local t = at(7, 10)
    for i, c in ipairs(chain) do
        local q = { title = questTitle(c), level = 10 + i, zone = westfall, giver = c[3], turnin = 54, acc = t,
            done = t + 1800 + i * 600, xp = 600 + i * 150, money = 150 * i, map = MAPS[2], x = 0.56, y = 0.47 }
        if i == 2 then
            q.quote = "The people of Westfall cannot wait for Stormwind. We will defend our homes ourselves."
            q.giverName = "Gryan Stoutmantle"
        end
        if i == #chain then
            q.endQuote = "You have done more for Westfall than Stormwind ever did."
        end
        C.quests[c[1]] = q
        t = q.done + 40
    end
    -- seen, not slain: covered cards in the bestiary
    local elwynn = WFD:MapName(1429)
    C.sighted = {
        [30] = { n = "Forest Spider", z = elwynn, lv = 5, cls = "normal", m = 1429, x = 0.78, y = 0.42 },
        [100] = { n = "Gruff Swiftbite", z = elwynn, lv = 12, cls = "rare", m = 1429, x = 0.22, y = 0.80 },
    }
    C.fishCaught = 12
    -- an angler's log: a few catches on two waters, a rod
    local lake, shore = MAPS[1], MAPS[2]
    C.catch = {
        [6291] = { name = "Raw Brilliant Smallfish", n = 14, q = 1, kind = "fish", first = at(2, 11), last = at(8, 14), day = OFF + 2,
            zones = { [lake] = 14 } },
        [6289] = { name = "Raw Longjaw Mud Snapper", n = 9, q = 1, kind = "fish", first = at(3, 10), last = at(7, 15), day = OFF + 3,
            zones = { [lake] = 9 } },
        [6308] = { name = "Raw Bristle Whisker Catfish", n = 4, q = 1, kind = "fish", first = at(5, 12), last = at(8, 9), day = OFF + 5,
            zones = { [shore] = 4 } },
        [6309] = { name = "17 Pound Catfish", n = 1, q = 1, kind = "other", first = at(6, 13), last = at(6, 13), day = OFF + 6,
            zones = { [shore] = 1 } },
        [6362] = { name = "Raw Rockscale Cod", n = 3, q = 1, kind = "fish", first = at(7, 16), last = at(8, 17), day = OFF + 7,
            zones = { [shore] = 3 } },
        [6352] = { name = "Waterlogged Crate", n = 1, q = 1, kind = "other", first = at(2, 12), last = at(2, 12), day = OFF + 2,
            zones = { [lake] = 1 } },
        [6458] = { name = "Oil Covered Fish", n = 2, q = 0, kind = "junk", first = at(4, 13), last = at(5, 13), day = OFF + 4,
            zones = { [lake] = 2 } },
        [21228] = { name = "Mithril Bound Trunk", n = 1, q = 3, kind = "treasure", first = at(8, 18), last = at(8, 18), day = OFF + 8,
            zones = { [shore] = 1 } },
    }
    C.catchTotal, C.catchCasts, C.catchLured = 34, 52, 11
    C.catchZone = { [lake] = { casts = 30, loot = 26 }, [shore] = { casts = 22, loot = 8 } }
    C.tackle = {
        [6256] = { n = 52, kind = "rod", name = "Fishing Pole", first = at(2, 12) },
        [6529] = { n = 11, kind = "lure", name = "Shiny Bauble", first = at(5, 12) },
        [19972] = { n = 20, kind = "gear", name = "Lucky Fishing Hat", first = at(6, 13) },
    }
    -- a few invented texts for the library (the shelf of the account is not touched)
    local Z1, Z2 = WFD:MapName(MAPS[1]), WFD:MapName(MAPS[2])
    local function text(title, kind, zone, days, later, pages)
        return { title = title, kind = kind, zone = zone, who = C.name, t = at(days, 15), later = later, pages = pages, last = at(days, 15) }
    end
    C.demoLibrary = {
        ["Tales of the Mine#1"] = text("Tales of the Mine", "book", Z1, 2, true, {
            "The miners say the deep tunnels sing at night. I have heard it myself, a low humming under the stone, "
                .. "and I cannot say whether it is the wind or something that has been waiting there for a very long time.",
            "On the third day the foreman closed the lower gallery. He would not say why, but he kept a candle burning "
                .. "at the entrance, and nobody was allowed to blow it out." }),
        ["A Warning to Travellers#2"] = text("A Warning to Travellers", "note", Z1, 3, false, {
            "Keep to the road after dusk. The wolves have grown bold this season, and the guards cannot be everywhere. "
                .. "If you must travel by night, carry a torch and do not sing." }),
        ["The Fallen of the Pass#3"] = text("The Fallen of the Pass", "plaque", Z2, 5, false, {
            "Here they stood, and here they held the road, so that others might reach the city. Remember their names." }),
        ["On Fishing and Patience#4"] = text("On Fishing and Patience", "book", Z2, 6, false, {
            "A good angler learns three things: where the water is quiet, when the line is still, and why a cold "
                .. "evening is worth more than a full basket.",
            "Bait matters less than people think. What matters is that you are there, and that you wait." }),
        ["Letter from an Old Friend#5"] = text("Letter from an Old Friend", "note", Z2, 7, true, {
            "I hope this finds you well. The harbour is as busy as ever and the ships come and go without a care. "
                .. "Come and visit when your road leads this way. There is always a place at the table." }),
    }
    C.title, C.showcase = "slayer", { "slayer", "bookworm", "scholar" }
    C.goldGoal = 500 * 10000
    C.myGoals = { { text = "Visit the Deadmines", done = true }, { text = "Learn cooking up to 150" }, { text = "Find a rare mount" } }
    C.booksRead = {}
    for id in pairs(C.demoLibrary) do C.booksRead[id] = true end
    -- an invented family for the family book
    local function sibling(name, race, class, classFile, level, days, kills, quests)
        return { name = name, realm = C.realm, race = race, class = class, classFile = classFile, level = level,
            days = days, kills = kills, deaths = 2, quests = quests, km = days * 4.2, online = days * 7000,
            points = level * 9, firsts = {}, levels = { [10] = 3 }, last = now - 86400 * 2 }
    end
    C.demoFamily = {
        [(C.realm or "?") .. "-" .. (C.name or "?")] = sibling(C.name, C.race, C.class, C.classFile, 12, 9, 408, 18),
        ["Mirelle"] = sibling("Mirelle", "Night Elf", "Hunter", "HUNTER", 23, 21, 1240, 64),
        ["Tobin"] = sibling("Tobin", "Dwarf", "Priest", "PRIEST", 11, 6, 233, 15),
    }
    C.demoFamily[(C.realm or "?") .. "-" .. (C.name or "?")].honours = { slayer = 2, bookworm = 2, scholar = 2 }
    -- and what they slew and caught, for the bestiary and the angler's log of all characters
    local westfall = WFD:MapName(MAPS[2])
    local function kin(n, ct, lv, z, by, cls) return { n = n, ct = ct, lv = lv, z = z, cls = cls or "normal", by = by, last = at(4, 12) } end
    C.demoAccount = {
        charNames = { ["demo-Mirelle"] = "Mirelle", ["demo-Tobin"] = "Tobin" },
        creatures = {
            [299] = kin("Young Wolf", "Beast", 2, elwynn, { ["demo-Mirelle"] = 41, ["demo-Tobin"] = 26 }),
            [6] = kin("Kobold Vermin", "Humanoid", 1, elwynn, { ["demo-Mirelle"] = 33 }),
            [94] = kin("Defias Bandit", "Humanoid", 9, elwynn, { ["demo-Tobin"] = 58 }),
            [30] = kin("Forest Spider", "Beast", 5, elwynn, { ["demo-Mirelle"] = 22 }),
            [157] = kin("Goretusk", "Beast", 14, westfall, { ["demo-Mirelle"] = 64, ["demo-Tobin"] = 12 }),
            [154] = kin("Greater Fleshripper", "Beast", 17, westfall, { ["demo-Mirelle"] = 37 }),
            [36] = kin("Harvest Golem", "Mechanical", 12, westfall, { ["demo-Tobin"] = 19 }),
        },
        catches = {
            [6291] = { n = "Raw Brilliant Smallfish", z = elwynn, kind = "fish", q = 1, first = at(1, 12), by = { ["demo-Mirelle"] = 38 } },
            [6289] = { n = "Raw Longjaw Mud Snapper", z = elwynn, kind = "fish", q = 1, first = at(1, 13), by = { ["demo-Tobin"] = 17 } },
            [6303] = { n = "Raw Slitherskin Mackerel", z = westfall, kind = "fish", q = 1, first = at(3, 15), by = { ["demo-Mirelle"] = 24, ["demo-Tobin"] = 6 } },
            [6358] = { n = "Oily Blackmouth", z = westfall, kind = "other", q = 1, first = at(5, 15), by = { ["demo-Mirelle"] = 9 } },
        },
    }
    C.demoFamily["Mirelle"].honours = { naturalist = 3, wanderer = 3, angler = 2 }
    C.demoFamily["Tobin"].honours = { sociable = 2, thrifty = 1 }
    -- one whose character was deleted: its page in memoriam (Family.lua)
    local old = sibling("Ansgar", "Human", "Paladin", "PALADIN", 17, 12, 655, 37)
    old.born, old.last, old.gone, old.guid = now - 86400 * 120, now - 86400 * 96, now - 86400 * 9, "demo-Ansgar"
    old.startLevel, old.startZone, old.zone = 1, elwynn, westfall
    old.friend, old.friendN, old.foe, old.foeN = "Mirelle", 6, "Defias Bandit", 3
    C.demoFamily["Ansgar"] = old
    local function skill(id, en) return WFD:SpellName(id) or en end
    C.skills[skill(7620, "Fishing")], C.skills[skill(3273, "First Aid")], C.skills[skill(2550, "Cooking")] = 82, 40, 115
    WFD.C = real
    return C
end

function WFD:ToggleDemo()
    if self.demo then
        self.C = self.realC
        self.paused = false
        self.demo = nil
        print("|cffffd100WoW Forever Diary:|r " .. WFD.L["Demo mode is off."])
    else
        local ok, C = pcall(build)
        if not ok then
            WFD.C = WFD.realC
            WFD:Error("demo", C)
            return
        end
        self.C = C
        self.paused = true
        self.demo = true
        print("|cffffd100WoW Forever Diary:|r " .. WFD.L["Demo mode is on. Nothing you do now is written into your diary. Type /wfd demo again to leave."])
    end
    if self.UI then
        self.UI:DataSwitched()
        self.UI:Show()
    end
end
