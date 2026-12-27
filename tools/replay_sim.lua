-- Replays a run of game events through the real modules (outside the game) and checks what the diary kept.
-- Usage:  lua tools/replay_sim.lua [addon folder]      (default: WoWForeverDiary)   exit code 1 on a failed check
--
-- Why: a module that exists twice (it happened with the quests in 0.5.0: every turn-in was noted twice) loads
-- without an error and passes every look at the screen, but the numbers are wrong. Here each event runs once and
-- the numbers are compared with what must come out.

local dir = arg and arg[1] or "WoWForeverDiary"

------------------------------------------------------------------------ fake game (plain values, nothing secret)
local scripts, now = {}, 1700000000
local anyFn
local function stubObject()
    local o
    o = setmetatable({}, { __index = function() return anyFn end, __call = function() return o end })
    return o
end
anyFn = function() return stubObject() end
local env = {}
setmetatable(env, { __index = function(_, k)
    local v = _G[k]
    if v ~= nil then return v end
    if type(k) == "string" and k:find("^[A-Z][A-Za-z]+$") and not k:find("^[A-Z_]+$") then return anyFn end
end })
env._G = env
env.time = function(t) return t and os.time(t) or now end
env.date, env.difftime = os.date, os.difftime
env.bit = { band = function(a, b) return a & b end, bor = function(a, b) return a | b end,
    bxor = function(a, b) return a ~ b end, lshift = function(a, b) return a << b end, rshift = function(a, b) return a >> b end }
env.Enum = { TooltipDataType = { Item = 0, Unit = 2 } }
env.WFDiaryDB, env.WFDiaryChar = {}, {}
env.issecretvalue = function() return false end
env.GetBuildInfo = function() return "1.15.8", "1", "Jan 1 2026", 11508 end
env.GetLocale = function() return "enUS" end
env.GetTime = function() return os.clock() end
env.GetRealmName = function() return "Realm" end
env.strsplit = function(sep, s)
    local out, pos = {}, 1
    while true do
        local a, b = s:find(sep, pos, true)
        if not a then out[#out + 1] = s:sub(pos) break end
        out[#out + 1] = s:sub(pos, a - 1)
        pos = b + 1
    end
    return table.unpack(out)
end
env.format, env.floor, env.min, env.max = string.format, math.floor, math.min, math.max
env.wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
env.tinsert, env.tremove = table.insert, table.remove
env.CreateFrame = function()
    local f = stubObject()
    local mt = getmetatable(f)
    local rawf = {}
    function rawf.SetScript(_, name, fn) scripts[f] = scripts[f] or {}; scripts[f][name] = fn end
    function rawf.HookScript(_, name, fn) scripts[f] = scripts[f] or {}; scripts[f][name] = scripts[f][name] or fn end
    function rawf.RegisterEvent() return true end
    mt.__index = function(_, k) return rawf[k] or anyFn end
    return f
end
env.C_Timer = { After = function() end, NewTicker = function() return stubObject() end }
env.hooksecurefunc = function() end
env.SlashCmdList = {}
env.strlower = env.strlower or string.lower
env.strtrim = env.strtrim or function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
env.IsInInstance = function() return false, "none" end
env.GetNumBattlegroundTypes = function() return 0 end
env.GetNumGroupMembers = function() return 0 end
env.IsInRaid = function() return false end
env.UnitExists = function() return false end
env.UnitGUID = function(u) if u == "player" then return "Player-1-00000001" end end
env.UnitName = function(u) if u == "player" then return "Tester" end end
env.UnitLevel = function() return 10 end
env.UnitClass = function() return "Warrior", "WARRIOR", 1 end
env.UnitRace = function() return "Human", "Human", 1 end
env.UnitXP, env.UnitXPMax = function() return 0 end, function() return 100 end
env.GetMoney = function() return 0 end
env.GetXPExhaustion = function() return 0 end
env.GetNumSkillLines = function() return 0 end
env.GetNumQuestLogEntries = function() return 0 end
env.GetTitleText = function() return env.__title end
env.GetRewardText = function() return "Well done. You have saved us." end
env.GetQuestText = function() return "Please bring me ten wolf pelts. The village needs them." end
env.GetZoneText, env.GetRealZoneText = function() return "Elwynn Forest" end, function() return "Elwynn Forest" end
__clock = 0          -- the clock of /wfd perf, moved by hand
env.debugprofilestop = function() return __clock end
env.GetAddOnMemoryUsage = function() return 1000 end
__tips = {}        -- what the diary hangs on the tooltips of the game: kind -> function
env.TooltipDataProcessor = { AddTooltipPostCall = function(kind, fn) __tips[kind] = __tips[kind] or fn end }

------------------------------------------------------------------------ load the addon (without the UI)
local WFD = {}
local f = assert(io.open(dir .. "/WoWForeverDiary.toc", "r"))
local toc = f:read("a")
f:close()
local loadErrors, files = {}, {}
for line in toc:gmatch("[^\r\n]+") do
    if not line:find("^#") and line:find("%.lua%s*$") and not line:find("^UI[\\/]") then
        local rel = line:gsub("\\", "/"):gsub("%s+$", "")
        files[#files + 1] = rel
        local path = dir .. "/" .. rel
        local chunk, err = loadfile(path, "t", env)
        if not chunk then loadErrors[#loadErrors + 1] = line .. ": " .. tostring(err)
        else
            local ok, e = pcall(chunk, "WoWForeverDiary", WFD)
            if not ok then loadErrors[#loadErrors + 1] = line .. ": " .. tostring(e) end
        end
    end
end
local errors = {}
WFD.Error = function(_, where, err) errors[#errors + 1] = tostring(where) .. ": " .. tostring(err) end
env.print = function() end

local function fire(event, ...)
    local fn = scripts[WFD.evf] and scripts[WFD.evf].OnEvent
    if fn then fn(WFD.evf, event, ...) end
end
fire("ADDON_LOADED", "WoWForeverDiary")
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")

------------------------------------------------------------------------ checks
local failed, passed = {}, 0
local function check(name, got, want)
    if got == want then passed = passed + 1
    else failed[#failed + 1] = string.format("%s: got %s, want %s", name, tostring(got), tostring(want)) end
end
local function count(t, v) local n = 0 for _, x in ipairs(t or {}) do if x == v then n = n + 1 end end return n end

-- 1. a quest: taken, then handed in. Everything is noted exactly once.
do
    local C = WFD.C
    assert(C, "no character data after login")
    env.__title = "Wolf Pelts"
    fire("QUEST_DETAIL")
    now = now + 5
    fire("QUEST_ACCEPTED", 1, 100)
    fire("QUEST_LOG_UPDATE")
    local d = WFD:Day()
    check("quest taken: one entry in the day", count(d.qa, 100), 1)
    check("quest taken: stored once", C.quests[100] and C.quests[100].title, "Wolf Pelts")

    now = now + 600
    fire("QUEST_COMPLETE")
    fire("QUEST_TURNED_IN", 100, 250, 500)
    d = WFD:Day()
    check("quest done: one entry in the day", count(d.qd, 100), 1)
    check("quest done: total counts once", C.questTotal, 1)
    check("quest done: xp kept", C.quests[100].xp, 250)
    check("quest done: money kept", C.quests[100].money, 500)
    check("quest done: closing words kept", type(C.quests[100].endQuote), "string")
    check("quest done: no longer open", C.quests[100].open, nil)

    -- the same event again (a log update, a second hand-in message) adds nothing
    fire("QUEST_LOG_UPDATE")
    check("quest done: log update adds no second entry", count(WFD:Day().qd, 100), 1)
end

-- the report of errors holds the version and the noted errors, and no name of a character
do
    env.WFDiaryDB.errors = { { t = now, where = "signal kill", text = "boom", v = "0.5.0" } }
    local report = WFD:ErrorReport()
    check("error report: has the version", report:find("WoW Forever Diary " .. WFD.version, 1, true) ~= nil, true)
    check("error report: has the error", report:find("signal kill: boom", 1, true) ~= nil, true)
    check("error report: no character name", report:find("Tester", 1, true), nil)
    env.WFDiaryDB.errors = nil
end

-- the day of a moment: the quick way (midnights kept) says the same as the calendar, on every day of two years,
-- a second before and after midnight, at noon, and when the clocks change; also after a change of the diary
do
    local realBorn = WFD.C.born
    local function noon(t)
        local d = os.date("*t", t)
        return os.time({ year = d.year, month = d.month, day = d.day, hour = 12 })
    end
    local wrong, tried = 0, 0
    for _, born in ipairs({ os.time({ year = 2026, month = 10, day = 24, hour = 23, min = 59 }), os.time({ year = 2026, month = 3, day = 1, hour = 0 }) }) do
        WFD.C.born = born
        for i = -3, 730 do
            local mid = os.time({ year = 2026, month = 10, day = 24 + i, hour = 0 })
            for _, off in ipairs({ -1, 0, 1, 3600, 7200, 10800, 43200, 82800 }) do
                local t = mid + off
                tried = tried + 1
                if WFD:DayIndex(t) ~= math.floor((noon(t) - noon(born)) / 86400 + 0.5) + 1 then wrong = wrong + 1 end
            end
        end
    end
    check("the day of a moment: wrong of " .. tried, wrong, 0)
    WFD.C.born = realBorn
end

-- /wfd perf: counts an event, keeps the places apart, keeps a slow call, and survives a reload
do
    local inside = false
    local realInst = env.IsInInstance
    env.IsInInstance, env.IsResting = function() return inside, "party" end, function() return false end
    WFD:PerfStart()
    WFD:PerfPlace(2)
    WFD.Prof("quick", function() __clock = __clock + 1 end)()
    inside = true
    WFD:PerfPlace(4)
    WFD.Prof("slow", function() __clock = __clock + 20 end)()
    WFD.Prof("piece", function() __clock = __clock + 3 end, "part")()
    WFD:PerfKeep()
    WFD:PerfResume()
    WFD:PerfKeep()
    local k = WFD.S.perf
    check("perf: field", k.places.field and k.places.field.ms, 1)
    check("perf: instance, a piece does not count twice", k.places.instance and k.places.instance.ms, 20)
    check("perf: time in the instance", k.places.instance.secs, 4)
    check("perf: one slow call", #k.slow, 1)
    check("perf: slow call named", k.slow[1].key, "ticker slow")
    WFD:PerfReport()
    WFD.S.perf = { on = true, data = {}, secs = 99 }      -- from before the places were kept
    WFD:PerfResume()
    WFD:PerfKeep()
    check("perf: an old measuring starts anew", WFD.S.perf.secs < 90, true)
    WFD:PerfStop()
    env.IsInInstance = realInst
end

-- 2. no function of the addon is defined twice (a module copied into a second file does exactly that)
do
    local seen, dup = {}, {}
    for _, rel in ipairs(files) do
        local path = dir .. "/" .. rel
        local fh = io.open(path)
        local text = fh:read("a")
        fh:close()
        for name in text:gmatch("\nfunction (WFD[:.][%w_]+)%s*%(") do
            if seen[name] and seen[name] ~= path then dup[#dup + 1] = name .. " (" .. seen[name] .. " and " .. path .. ")" end
            seen[name] = seen[name] or path
        end
    end
    check("functions defined in two files: " .. table.concat(dup, ", "), #dup, 0)
end

-- 3. saved data of the wrong kind: the diary starts all the same, only what is broken goes, and it is put aside
do
    local function start(db, char)
        env.WFDiaryDB, env.WFDiaryChar = db, char
        errors = {}
        fire("ADDON_LOADED", "WoWForeverDiary")
        fire("PLAYER_LOGIN")
        fire("PLAYER_ENTERING_WORLD")
        local told, other = 0, {}
        for _, e in ipairs(errors) do
            if e:find("^saved data") then told = told + 1 else other[#other + 1] = e end
        end
        errors = {}
        return env.WFDiaryDB, env.WFDiaryChar, told, table.concat(other, "; ")
    end
    local first = now - 10 * 86400
    -- a day as WFD:Day makes it
    local function day()
        return { kills = {}, killTotal = 0, qa = {}, qd = {}, npcs = {}, income = {}, spend = {}, loot = {}, zones = {},
            deaths = 0, xp = 0, online = 0, steps = 0, jumps = 0, path = {}, kcells = {}, dpos = {}, levels = {},
            instances = {}, flights = 0, deathBy = {} }
    end
    local function sound()
        return { born = first, name = "Tester", realm = "Realm", startLevel = 1, killTotal = 7, wealth = 12,
            days = { day() }, mobs = { [299] = { name = "Young Wolf", kills = 7 } },
            events = { { t = first, day = 1, k = "level", s = "a" }, { t = first + 60, day = 1, k = "level", s = "b" } } }
    end
    local S, C, told, other = start({}, {})
    check("guard: a new character is told nothing", told .. other, "0")
    check("guard: nothing put aside for a new character", S.damaged or C.damaged, nil)
    S, C, told, other = start({ scale = 0.9, theme = "modern" }, sound())
    check("guard: a sound diary is told nothing", told .. other, "0")
    check("guard: a sound diary stays", C.killTotal == 7 and #C.events == 2 and C.mobs[299].kills == 7 and S.scale == 0.9 and not C.damaged, true)

    S, C, told, other = start("broken", 5)
    check("guard: nothing readable: told", told, 2)
    check("guard: nothing readable: no other error", other, "")
    check("guard: nothing readable: put aside", S.damaged.values.everything == "broken" and C.damaged.values.everything == 5, true)

    S, C, told, other = start({ scale = "x", theme = 3, blocked = "x", errors = "x", creatures = { [6] = 1 } }, {})
    check("guard: settings: no other error", other, "")
    check("guard: settings: back to the usual", S.scale == 1 and S.theme == nil and S.creatures[6] == nil, true)
    check("guard: settings: put aside", S.damaged.values.scale, "x")

    local bad = sound()
    bad.quests, bad.killTotal, bad.born = "x", {}, "x"
    bad.mobs[6], bad.days.x = 4, {}
    table.insert(bad.events, 2, "x")
    S, C, told, other = start({}, bad)
    check("guard: diary: no other error", other, "")
    check("guard: diary: the first day comes from the events", C.born, first)
    check("guard: diary: the sound entries stay", C.mobs[299].kills == 7 and #C.events == 2 and C.events[2].s == "b" and C.days[1] ~= nil, true)
    check("guard: diary: the broken ones are gone", C.mobs[6] == nil and C.days.x == nil and type(C.quests) == "table", true)
    check("guard: diary: put aside", C.damaged.values.quests == "x" and C.damaged.values["mobs (entries)"][6], 4)
    local _, again, t2 = start(S, C)
    check("guard: diary: told once", t2, 0)
    check("guard: diary: what was put aside stays", again.damaged and again.damaged.values.quests, "x")
    again.damaged.t = now - 40 * 86400
    _, again = start(S, again)
    check("guard: diary: dropped after 30 days", again.damaged, nil)
end

-- 4. the family book: a new character with the name of a deleted one does not write over its entry
do
    local function login(db, char, guid, class)
        env.WFDiaryDB, env.WFDiaryChar = db, char
        env.UnitGUID = function(u) if u == "player" then return guid end end
        env.UnitClass = function() return class, class:upper(), 1 end
        fire("ADDON_LOADED", "WoWForeverDiary")
        fire("PLAYER_LOGIN")
        WFD.UpdateFamily()
        return env.WFDiaryDB, env.WFDiaryChar
    end
    local function entries(S) local n = 0 for _ in pairs(S.family) do n = n + 1 end return n end
    local KEY = "Realm-Tester"
    local S, C = login({}, {}, "Player-1-A", "Mage")
    check("family: the entry knows its GUID", S.family[KEY] and S.family[KEY].guid, "Player-1-A")
    C.companions = { x = { name = "Mira", groups = 4 } }
    C.nemesis = { Hogger = { n = 3 } }
    WFD:Day().zones = { ["Elwynn Forest"] = 500, Westfall = 20 }
    WFD.UpdateFamily()
    S.notebook = { pages = { { id = 1, title = "a", text = "a", t = now, made = now, byKey = KEY } }, next = 2 }
    now = now + 86400
    S, C = login(S, C, "Player-1-A", "Mage")
    check("family: the same character stays one entry", entries(S), 1)

    now = now + 86400
    S, C = login(S, C, "Player-1-B", "Mage")          -- same name, same class, another character
    local old = S.family[KEY .. "#Player-1-A"]
    check("family: the earlier one is kept apart", old and old.guid, "Player-1-A")
    check("family: two entries", entries(S), 2)
    check("family: asked about", old and old.ask, true)
    check("family: the new one has its own", S.family[KEY].guid, "Player-1-B")
    check("family: what the page tells", old and old.zone .. old.friend .. old.friendN .. old.foe .. old.foeN, "Elwynn ForestMira4Hogger3")
    check("family: its notebook page goes along", S.notebook.pages[1].byKey, KEY .. "#Player-1-A")
    S, C = login(S, C, "Player-1-B", "Mage")
    check("family: still two at the next login", entries(S), 2)

    WFD:SetGone(KEY .. "#Player-1-A", true)
    check("family: gone, no longer asked", old.gone ~= nil and old.ask == nil, true)
    WFD:SetFamilyEpitaph(KEY .. "#Player-1-A", "Rest\nwell")
    check("family: the inscription", old.epitaph, "Rest well")
    check("family: the life is told", #WFD:FamilyEulogy(old), 3)
    WFD:SetGone(KEY .. "#Player-1-A", false)
    check("family: taken back", old.gone, nil)
    WFD:SetGone(KEY, true)
    check("family: one's own character is not gone", S.family[KEY].gone, nil)
    S.family[KEY].gone = now
    WFD.UpdateFamily()
    check("family: played again, back again", S.family[KEY].gone, nil)

    -- from before the entries had a GUID: written over long ago, but the diary put aside still tells
    local prev = { born = now - 50 * 86400, name = "Tester", realm = "Realm", classFile = "ROGUE", class = "Rogue", guid = "Player-1-C",
        startLevel = 1, levelTimes = { [7] = now }, days = { [3] = { killTotal = 9, steps = 10, zones = {} } } }
    S = login({ family = { [KEY] = { name = "Tester", realm = "Realm", classFile = "MAGE", born = 5 } } },
        { born = now - 86400, name = "Tester", realm = "Realm", classFile = "MAGE", guid = "Player-1-D", previous = prev }, "Player-1-D", "Mage")
    local back = S.family[KEY .. "#Player-1-C"]
    check("family: the one written over comes back", back and back.level .. "/" .. back.kills .. "/" .. back.days, "7/9/3")
    check("family: and only that one", entries(S), 2)
    -- a diary replaced by a moving code is the same character
    prev.guid = "Player-1-D"
    S = login({}, { born = now - 86400, name = "Tester", realm = "Realm", classFile = "MAGE", guid = "Player-1-D", previous = prev }, "Player-1-D", "Mage")
    check("family: a replaced diary is nobody else", entries(S), 1)

    -- surnames (WoW Forever): the second value of UnitName. Two living characters of one first name are two entries,
    -- nobody is asked about, and the entry and pages from before surnames were noted go along
    local build, unit = env.GetBuildInfo, env.UnitName
    env.GetBuildInfo = function() return "1.60.1", "1", "Jan 1 2026", 16001 end
    local surname = "Marakon"
    env.UnitName = function(u) if u == "player" then return "Tester", surname elseif u == "party1" then return "Mira", "Mondklaue" end end
    local born = now - 86400 * 3
    local db = { family = { [KEY] = { name = "Tester", realm = "Realm", classFile = "MAGE", born = born, level = 13 } },
        notebook = { pages = { { id = 1, title = "a", text = "a", t = now, made = now, byKey = KEY } }, next = 2 } }
    -- the other Tester logs in first: the entry of the one without a surname is left alone
    surname = "Steinhammer"
    S = login(db, { born = now - 86400, name = "Tester", realm = "Realm", classFile = "MAGE" }, "Player-1-S", "Mage")
    check("surname: two entries", entries(S), 2)
    check("surname: nobody is asked about", S.family[KEY] and S.family[KEY].ask, nil)
    check("surname: the whole name", WFD:FullName(S.family[KEY .. " Steinhammer"]), "Tester Steinhammer")
    surname = "Marakon"
    S, C = login(S, { born = born, name = "Tester", realm = "Realm", classFile = "MAGE",
        companions = { ["Boris-Fordering"] = { name = "Boris", groups = 1 } } }, "Player-1-M", "Mage")
    check("surname: the old entry moved", (S.family[KEY] == nil) and entries(S), 2)
    check("surname: its page moved", S.notebook.pages[1].byKey, KEY .. " Marakon")
    check("surname: a companion from before", WFD:FullName(C.companions["Boris-Fordering"]), "Boris Fordering")
    check("surname: a player nearby", select(3, WFD:PlayerNames("party1")), "Mira Mondklaue")
    env.GetBuildInfo = function() return "1.15.8", "1", "Jan 1 2026", 11508 end
    check("surname: elsewhere the second value is a realm", select(3, WFD:PlayerNames("party1")), "Mira")
    env.GetBuildInfo, env.UnitName = build, unit

    -- removed for good: the entry, its counts, the pages only on request; nobody else's
    local M, H = KEY .. " Marakon", KEY .. " Steinhammer"
    S.creatures = { [1] = { n = "Wolf", who = "Tester", by = { ["Player-1-S"] = 3, ["Player-1-M"] = 2 } }, [2] = { n = "Bear", by = { ["Player-1-S"] = 1 } } }
    S.catches = { [5] = { n = "Fish", by = { ["Player-1-S"] = 4 } } }
    S.notebook.pages[2] = { id = 2, title = "b", text = "b", t = now, made = now, byKey = H }
    check("remove: a living one stays", WFD:RemoveFamily(H), false)
    check("remove: never oneself", WFD:RemoveFamily(M), false)
    WFD:SetGone(H, true)
    check("remove: its pages are counted", WFD:FamilyPages(H), 1)
    check("remove: done", WFD:RemoveFamily(H, false), true)
    check("remove: the entry is gone, mine is there", (S.family[H] == nil) and (S.family[M] ~= nil), true)
    check("remove: its counts are gone, mine stay", tostring(S.creatures[1].by["Player-1-S"]) .. "/" .. S.creatures[1].by["Player-1-M"], "nil/2")
    check("remove: a kind only it knew goes", S.creatures[2] == nil and S.catches[5] == nil, true)
    check("remove: the pages stay unless asked", #S.notebook.pages, 2)
    -- an entry without a GUID: told by the name, and not at all when two may be meant
    S.family.old = { name = "Vraccas", gone = now, born = 5 }
    S.family.twin = { name = "Vraccas", born = 6 }
    S.charNames["G1"], S.charNames["G2"] = "Vraccas", "Vraccas"
    S.creatures[3] = { n = "Boar", by = { G1 = 7, G2 = 8 } }
    check("remove: two of one name are not told apart", tostring(WFD:FamilyUnsure("old")) .. tostring(WFD:RemoveFamily("old")), "truefalse")
    S.family.twin.guid, S.charNames["G2"] = "G2", "Vraccas Steinhammer"
    S.notebook.pages[3] = { id = 3, title = "c", text = "c", t = now, made = now, byKey = "old" }
    check("remove: once the twin is known it goes", WFD:RemoveFamily("old", true), true)
    check("remove: only its counts and pages", tostring(S.creatures[3].by.G1) .. "/" .. S.creatures[3].by.G2 .. "/" .. #S.notebook.pages, "nil/8/2")
    -- it does not come back out of a diary put aside, and that diary can be deleted
    C.previous = { born = 5, name = "Vraccas", realm = "Realm", classFile = "PALADIN", guid = "G1", days = {} }
    local n = entries(S)
    S, C = login(S, C, "Player-1-M", "Mage")
    check("remove: it stays removed", entries(S), n)
    WFD:DropPrevious()
    check("put aside: deleted", C.previous, nil)
end

-- 5. pictures: a screenshot leaves place and hour in the day; several in a row are one entry; not the diary's own
do
    local clock = 1000
    env.GetTime = function() return clock end
    local d = WFD:Day()
    WFD.zoneName = "Westfall"
    env.GetSubZoneText = function() return "" end
    fire("SCREENSHOT_SUCCEEDED")
    now = now + 30
    fire("SCREENSHOT_SUCCEEDED")
    check("pictures: two in a row, one entry", d.shots and #d.shots .. "/" .. d.shots[1].n .. "/" .. d.shots[1].zone, "1/2/Westfall")
    now = now + 600
    fire("SCREENSHOT_SUCCEEDED")
    check("pictures: later on another entry", #d.shots, 2)
    now = now + 600
    WFD.ownShot = clock
    fire("SCREENSHOT_SUCCEEDED")
    check("pictures: not the diary's own", #d.shots, 2)
    env.WFDiaryDB, env.WFDiaryChar = {}, {}
    fire("ADDON_LOADED", "WoWForeverDiary")
    check("news: a new reader has seen them", env.WFDiaryDB.newsSeen, "all")
    env.WFDiaryDB = { scale = 1 }
    fire("ADDON_LOADED", "WoWForeverDiary")
    check("news: after an update they are due", env.WFDiaryDB.newsSeen, "")
end

-- 6. a text is cut by letters, not by bytes (half of a Russian prologue was lost)
do
    local ru = ("\208\150"):rep(200)
    check("cut: letters of two bytes", WFD:CutText(ru, 120), ("\208\150"):rep(120))
    check("cut: a text that fits stays", WFD:CutText(ru, 200), ru)
    -- (another language than the game's: its own words for the coins)
    local was, G, S, K = WFD.locale, env.GOLD_AMOUNT, env.SILVER_AMOUNT, env.COPPER_AMOUNT
    env.GOLD_AMOUNT, env.SILVER_AMOUNT, env.COPPER_AMOUNT = "%d Gg", "%d Ss", "%d Kk"
    check("coins: the game's words", WFD:CoinWords(3884), "38 Ss 84 Kk")
    WFD.locale = was == "deDE" and "enUS" or "deDE"
    check("coins: the words of the diary's language", WFD:CoinWords(3884), was == "deDE" and "38 silver 84 copper" or "38 Silber 84 Kupfer")
    WFD.locale, env.GOLD_AMOUNT, env.SILVER_AMOUNT, env.COPPER_AMOUNT = was, G, S, K
    check("cut: plain letters", WFD:CutText("abcdef", 3), "abc")
    WFD:SetPrologue(("\208\150"):rep(5000))
    check("cut: a long prologue is kept", #WFD:Prologue(), 10000)
end

-- 7. a quick note from the chat: capitals and letters stay, a line for each, nothing is cut off silently
do
    local C, idx = WFD.C, WFD:DayIndex()
    local cmd, said, opened = env.SlashCmdList.WOWFOREVERDIARY, nil, nil
    local wasPrint, wasAfter, wasUI, wasZone, wasReady = env.print, env.C_Timer.After, WFD.UI, WFD.zoneName, WFD.ready
    env.print = function(s) said = s end
    env.C_Timer.After = function(_, fn) fn() end
    WFD.UI = { EditDayNote = function(_, day) opened = day end }
    WFD.ready, WFD.zoneName = true, "Westfall"
    C.dayNotes = nil
    local function notes() return C.dayNotes and C.dayNotes[idx] end
    cmd("  Note  Übung mit HOGGER, 100% Spaß ")
    check("note: hour, place and the text as typed", notes() and notes():gsub("^%d%d:%d%d", "HH:MM"), "HH:MM, Westfall: Übung mit HOGGER, 100% Spaß")
    check("note: it is confirmed", said and said:find("Übung mit HOGGER, 100% Spaß", 1, true) ~= nil, true)
    WFD.zoneName = nil
    cmd("notiz |cff0070dd|Hitem:1|h[Klinge]|h|r gefunden")
    check("note: a second line, a link by its name", notes():gsub("%d%d:%d%d", "HH:MM"), "HH:MM, Westfall: Übung mit HOGGER, 100% Spaß\nHH:MM: [Klinge] gefunden")
    -- the window, only for the word alone; other words that begin alike are parts of the book
    check("note: no window yet", opened, nil)
    cmd("note")
    check("note: without text the window of today", opened, idx)
    opened = nil
    -- a full page: two bytes for a letter count once, what does not fit is told and nothing changes
    C.dayNotes[idx] = ("Ж"):rep(1985)
    cmd("note Abc")
    check("note: fits by letters", WFD:Letters(notes()), 1985 + 1 + #"HH:MM: Abc")
    local full = notes()
    cmd("note Zu viel")
    check("note: a full page stays as it is", notes(), full)
    check("note: what was not written is told", said:find("Zu viel", 1, true) ~= nil and said:find("2000", 1, true) ~= nil, true)
    -- not into the diary of the demo, nor into one that is put aside
    for _, state in ipairs({ "demo", "paused" }) do
        local was = WFD[state]
        C.dayNotes, opened = nil, nil
        WFD[state] = true
        cmd("note nicht hier")
        cmd("note")
        check("note: nothing in " .. state, notes(), nil)
        check("note: no window in " .. state, opened, nil)
        WFD[state] = was
    end
    env.print, env.C_Timer.After, WFD.UI, WFD.zoneName, WFD.ready = wasPrint, wasAfter, wasUI, wasZone, wasReady
end

-- 7b. the creature of a boss: only one of its name, whether its kill is told before or after the end of the fight
do
    local C = WFD.C
    local keep = { C.runs, C.events, C.mobs, C.encounters, env.IsInInstance, env.GetInstanceInfo }
    local function text(name) return string.format(WFD.L["First victory over the boss %s!"], name) end
    -- entries of before: a wrong creature goes, the right one is found, a number stays
    C.mobs = { Geist = { name = "Geist" }, Faldrim = { name = "Faldrim" }, [639] = { name = "VanCleef" } }
    C.events = { { k = "boss", s = text("Faldrim"), npc = "Geist" }, { k = "boss", s = text("Infurnus"), npc = "Geist" },
        { k = "boss", s = text("Edwin"), npc = 639 } }
    C.runs = { { name = "Halle", t0 = 1, t1 = 2, day = 1, party = {}, bosses = {}, deaths = {}, loot = {}, last = { name = "Infurnus", npc = "Geist" } } }
    env.IsInInstance = function() return true, "party" end
    env.GetInstanceInfo = function() return "Testhalle" end
    fire("PLAYER_ENTERING_WORLD")
    check("boss: old entries put right", tostring(C.events[1].npc) .. " " .. tostring(C.events[2].npc) .. " " .. tostring(C.events[3].npc)
        .. " " .. tostring(C.runs[1].last.npc), "Faldrim nil 639 nil")
    local function kill(name) C.mobs[name] = C.mobs[name] or { name = name } WFD:Signal("kill", name, C.mobs[name]) end
    local function won(name) fire("ENCOUNTER_END", 1, name, 1, 5, 1) return C.events[#C.events] end
    kill("Geist")
    local ev = won("Durgen")
    check("boss: not the creature slain before it", ev.s .. tostring(ev.npc), text("Durgen") .. "nil")
    kill("Geist")
    check("boss: nor the one after it", ev.npc, nil)
    kill("Durgen")
    check("boss: its own kill, told later", ev.npc, "Durgen")
    check("boss: the run knows it too", C.runs[#C.runs].last.npc, "Durgen")
    kill("Magmatus")
    ev = won("Magmatus")
    check("boss: its own kill, told before", ev.npc, "Magmatus")
    env.IsInInstance = function() return false, "none" end
    fire("PLAYER_ENTERING_WORLD")
    C.runs, C.events, C.mobs, C.encounters, env.IsInInstance, env.GetInstanceInfo = table.unpack(keep, 1, 6)
end

-- 8. companions: a note of one's own, and the lines in the tooltip of a player
do
    local C, S = WFD.C, WFD.S
    local wasList, wasName, wasSecret, wasTip = C.companions, env.UnitName, env.issecretvalue, env.GameTooltip
    local who, unit, lines = {}, "mouseover", nil
    env.UnitName = function() return who[1], who[2] end
    local tip = { GetUnit = function() return who[1], unit end, Show = function() end,
        AddLine = function(_, text) lines[#lines + 1] = text end }
    env.GameTooltip = tip
    local function over(name, second, guid)
        who, lines = { name, second }, {}
        __tips[2](tip, { guid = guid or "Player-1-A" })
        return table.concat(lines, " / ")
    end
    local t = os.time({ year = 2026, month = 12, day = 3, hour = 12 })
    C.companions = {
        ["Boris-Fordering"] = { name = "Boris", surname = "Fordering", groups = 2, kills = 0, days = { true }, last = t, zone = "Westfall" },
        ["Boris-Stein"] = { name = "Boris", surname = "Stein", groups = 1, kills = 0, days = { true }, last = t },
        ["Alt"] = { name = "Alt", groups = 1, kills = 0, days = {} },
    }
    local day = os.date(WFD.loc.date, t)
    check("tooltip: a companion", over("Boris", "Fordering"), "Diary: 2 times grouped, last on " .. day .. " in Westfall")
    check("tooltip: the same first name is another", over("Boris", "Stein"), "Diary: " .. WFD:Count("%d times grouped", 1) .. ", last on " .. day)
    check("tooltip: the first name alone is nobody", over("Boris"), "")
    check("tooltip: a stranger", over("Mira", "Stein"), "")
    check("tooltip: an entry without a day", over("Alt"), "Diary: " .. WFD:Count("%d times grouped", 1))
    check("tooltip: a creature of that name", over("Boris", "Fordering", "Creature-0-1-1-1-99-1"), "")
    -- the note: one line, by letters, without codes; an empty one is gone
    WFD:SetCompanionNote("Boris-Fordering", " Guter |cffff0000Heiler|r\nund Freund ")
    check("companion note: one plain line", WFD:CompanionNote("Boris-Fordering"), "Guter Heiler und Freund")
    check("tooltip: with the note", over("Boris", "Fordering"):match(" / (.*)$"), "Guter Heiler und Freund")
    WFD:SetCompanionNote("Boris-Stein", ("Ж"):rep(300))
    check("companion note: cut by letters", WFD:CompanionNote("Boris-Stein"), ("Ж"):rep(200))
    WFD:SetCompanionNote("Boris-Stein", "  ")
    check("companion note: emptied", C.companions["Boris-Stein"].note, nil)
    WFD:SetCompanionNote("Niemand", "x")
    check("companion note: nobody is made up", C.companions["Niemand"], nil)
    -- switched off, in the demo, put aside: no line
    S.companionTip = false
    check("tooltip: switched off", over("Boris", "Fordering"), "")
    S.companionTip = true
    for _, state in ipairs({ "demo", "paused" }) do
        local was = WFD[state]
        WFD[state] = true
        check("tooltip: none in " .. state, over("Boris", "Fordering"), "")
        WFD[state] = was
    end
    -- a secret name, unit or player
    local hidden
    env.issecretvalue = function(v) return v ~= nil and v == hidden end
    for _, h in ipairs({ "Boris", "Fordering", "mouseover", "Player-1-A" }) do
        hidden = h
        check("tooltip: secret " .. h, over("Boris", "Fordering"), "")
    end
    env.issecretvalue = wasSecret
    -- cleaning up: strangers go, whoever has a note stays
    local n, list = WFD:CleanCompanions(true)
    check("cleanup: with a note they stay", C.companions["Boris-Fordering"] ~= nil and C.companions["Boris-Stein"] == nil, true)
    C.companions = { A = { name = "A", groups = 1, kills = 0, days = { true }, note = "Freund" }, B = { name = "B", groups = 1, kills = 0, days = { true } } }
    n, list = WFD:CleanCompanions(false)
    check("cleanup: only the stranger", n .. " " .. table.concat(list, ","), "1 B")
    C.companions, env.UnitName, env.issecretvalue, env.GameTooltip = wasList, wasName, wasSecret, wasTip
end

-- 9. a picture of the world alone: interface and names away for a moment, and back whatever happens
do
    local C, S = WFD.C, WFD.S
    local keep = { env.C_Timer.After, env.C_CVar, env.UIParent, env.Screenshot, env.InCombatLockdown, env.GetTime, env.print, WFD.ready, C.events }
    local clock, timers, shots, said, fight, alpha = 5000, {}, {}, nil, false, 1
    local vars = { UnitNameOwn = "0", UnitNameFriendlyPlayerName = "1", nameplateShowEnemies = "1", screenshotFormat = "jpeg",
        MaxUnitNameDistance = "80", WorldTextScale_v2 = "1.000000" }
    local refuse
    env.C_Timer.After = function(s, fn) timers[#timers + 1] = { at = clock + s, fn = fn } end
    env.C_CVar = { GetCVar = function(n) return vars[n] end, SetCVar = function(n, v) if not refuse then vars[n] = v end end }
    env.UIParent = { GetAlpha = function() return alpha end, SetAlpha = function(_, a) alpha = a end }
    -- frames that do not fade with the interface: one without a parent, one in the world, one told to stay, a forbidden one
    local function frame(parent, stays, a)
        local f = { a = a or 1 }
        f.IsVisible = function() return true end
        f.GetParent = function() return parent end
        f.IsIgnoringParentAlpha = function() return stays end
        f.GetAlpha = function() return f.a end
        f.SetAlpha = function(_, x) f.a = x end
        f.GetRegions = function() return f.region end
        return f
    end
    env.WorldFrame = frame(nil)
    local frames = { env.WorldFrame, frame(nil), frame(env.WorldFrame, false, 0.5), frame(env.UIParent, true), frame(env.UIParent, false), frame(nil) }
    frames[5].region = frame(frames[5], true, 0.7)
    frames[6].IsForbidden = function() return true end
    env.EnumerateFrames = function(f)
        if not f then return frames[1] end
        for i, x in ipairs(frames) do if x == f then return frames[i + 1] end end
    end
    local map = true
    env.Minimap = { IsShown = function() return map end, Hide = function() map = false end, Show = function() map = true end }
    local function others()
        local s = {}
        for i, f in ipairs(frames) do s[i] = f.a end
        return table.concat(s, " ") .. " " .. frames[5].region.a .. " " .. tostring(map)
    end
    local before = others()
    env.InCombatLockdown = function() return fight end
    env.GetTime = function() return clock end
    env.print = function(s) said = s end
    env.Screenshot = function() shots[#shots + 1] = { alpha = alpha, name = vars.UnitNameFriendlyPlayerName, plates = vars.nameplateShowEnemies, own = vars.UnitNameOwn,
        far = vars.MaxUnitNameDistance, text = vars.WorldTextScale_v2 } end
    WFD.ready, S.screenshots, S.shotBlocked, S.cleanShots = true, true, nil, true
    local function pass(s)          -- so many seconds go by
        local till = clock + s
        while true do
            table.sort(timers, function(a, b) return a.at < b.at end)
            if not timers[1] or timers[1].at > till then break end
            local t = table.remove(timers, 1)
            clock = t.at
            t.fn()
        end
        clock = till
    end
    local function whole() return alpha .. vars.UnitNameFriendlyPlayerName .. vars.nameplateShowEnemies .. vars.UnitNameOwn .. tostring(S.namesWere) end
    local cmd = env.SlashCmdList.WOWFOREVERDIARY
    local d = WFD:Day()
    d.shots = nil
    -- the player's own
    cmd("foto")
    check("clean picture: not before the names are gone", #shots, 0)
    pass(0.5)
    check("clean picture: what does not fade by itself goes too", others(), "1 0 0 0 1 1 0 false")
    check("clean picture: taken without interface and names", #shots == 1 and shots[1].alpha .. shots[1].name .. shots[1].plates .. shots[1].own, "0000")
    fire("SCREENSHOT_SUCCEEDED")
    check("clean picture: everything is back", whole(), "1110nil")
    check("clean picture: the others are back", others(), before)
    check("clean picture: name of the target and numbers of the fight away", shots[1].far .. shots[1].text, "00")
    check("clean picture: and as they were", vars.MaxUnitNameDistance .. " " .. vars.WorldTextScale_v2, "80 1.000000")
    check("clean picture: noted as such", d.shots and #d.shots == 1 and d.shots[1].clean, true)
    fire("SCREENSHOT_SUCCEEDED")
    check("clean picture: one with the interface is another entry", #d.shots .. tostring(d.shots[2].clean), "2nil")
    -- the game never answers
    pass(5)
    cmd("photo")
    pass(0.5)
    check("clean picture: still covered", alpha, 0)
    pass(2)
    check("clean picture: back without an answer", whole(), "1110nil")
    -- a fight begins while the names go; the picture follows after it
    cmd("photo")
    fire("PLAYER_REGEN_DISABLED")
    fight = true
    check("clean picture: a fight brings all back", whole(), "1110nil")
    pass(3)
    check("clean picture: none in the fight", #shots, 2)
    fight = false
    fire("PLAYER_REGEN_ENABLED")
    pass(1)
    check("clean picture: after the fight", #shots, 3)
    fire("SCREENSHOT_SUCCEEDED")
    -- asked for in the fight
    fight = true
    cmd("photo")
    check("clean picture: told in a fight", said and said:find("after the fight", 1, true) ~= nil, true)
    pass(400)
    fight = false
    fire("PLAYER_REGEN_ENABLED")
    pass(1)
    check("clean picture: not minutes later", #shots, 3)
    -- the game refuses to give the names back in time: kept in the saved file, back at the next chance
    cmd("photo")
    pass(0.5)
    refuse = true
    fire("SCREENSHOT_SUCCEEDED")
    check("clean picture: refused names are remembered", S.namesWere and S.namesWere.UnitNameFriendlyPlayerName, "1")
    refuse = nil
    fire("PLAYER_REGEN_ENABLED")
    check("clean picture: and come back later", whole(), "1110nil")
    -- a picture that fails
    local works = env.Screenshot
    env.Screenshot = function() error("no") end
    cmd("photo")
    pass(0.5)
    check("clean picture: an error brings all back", whole(), "1110nil")
    check("clean picture: the error is noted", #errors > 0 and table.remove(errors):find("picture", 1, true) ~= nil, true)
    env.Screenshot = works
    -- milestones: clean, two in one moment share one picture, in a fight it waits
    pass(60)
    C.events = {}
    local a = WFD:Milestone("level", "Stufe 9", true)
    local b = WFD:Milestone("first", "Erste", true)
    pass(1.5)
    check("milestone picture: clean, one for both", #shots .. tostring(a.clean) .. tostring(a.shot ~= nil) .. tostring(b.shot), "5truetruenil")
    fire("SCREENSHOT_SUCCEEDED")
    pass(60)
    fight = true
    local boss = WFD:Milestone("boss", "Boss", true)
    pass(20)
    check("milestone picture: waits for the end of the fight", boss.shot, nil)
    fight = false
    fire("PLAYER_REGEN_ENABLED")
    pass(1)
    check("milestone picture: then it is taken", boss.shot ~= nil and boss.clean, true)
    fire("SCREENSHOT_SUCCEEDED")
    -- a milestone while the player's own picture is taken: right after it
    pass(60)
    local before2 = #shots
    cmd("photo")
    local late = WFD:Milestone("level", "Stufe 11", true)
    pass(1)
    fire("SCREENSHOT_SUCCEEDED")
    pass(4)
    check("milestone picture: after the player's own", #shots - before2 .. tostring(late.clean), "2true")
    fire("SCREENSHOT_SUCCEEDED")
    -- a speech bubble out of reach (in an instance): the picture is not called clean
    pass(60)
    env.C_ChatBubbles = { GetAllChatBubbles = function(all) return all and { { IsForbidden = function() return true end } } or {} end }
    local spoken = WFD:Milestone("boss", "Boss 2", true)
    pass(2)
    check("milestone picture: with a bubble of an instance not clean", tostring(spoken.shot ~= nil) .. tostring(spoken.clean), "truenil")
    fire("SCREENSHOT_SUCCEEDED")
    env.C_ChatBubbles = nil
    -- someone else's character is chosen: its name may stand in the picture, so it is not called clean; a creature is no
    -- harm, and where the game keeps the target secret the picture is not called clean either
    local units = { env.UnitExists, env.UnitIsUnit, env.UnitPlayerControlled, env.issecretvalue }
    local function chosen(player, hidden)
        pass(60)
        env.UnitExists = function(u) return u == "target" end
        env.UnitIsUnit = function() return false end
        env.UnitPlayerControlled = function() return player end
        env.issecretvalue = function(v) return v == hidden and hidden ~= nil end
        local ev = WFD:Milestone("level", "Stufe 12", true)
        pass(2)
        fire("SCREENSHOT_SUCCEEDED")
        env.UnitExists, env.UnitIsUnit, env.UnitPlayerControlled, env.issecretvalue = units[1], units[2], units[3], units[4]
        return tostring(ev.shot ~= nil) .. tostring(ev.clean)
    end
    check("milestone picture: with a player chosen not clean", chosen(true), "truenil")
    check("milestone picture: with a creature chosen clean", chosen(false), "truetrue")
    check("milestone picture: with a secret target not clean", chosen("hidden", "hidden"), "truenil")
    -- leaving the game in this very moment
    cmd("photo")
    fire("PLAYER_LOGOUT")
    check("clean picture: back when the game is left", whole(), "1110nil")
    -- switched off: as before, with the interface
    pass(60)
    S.cleanShots = false
    local plain = WFD:Milestone("level", "Stufe 10", true)
    pass(1)
    check("milestone picture: switched off", tostring(plain.clean) .. shots[#shots].alpha .. shots[#shots].name, "nil11")
    fire("SCREENSHOT_SUCCEEDED")
    check("clean picture: at the end all is whole", whole(), "1110nil")
    S.cleanShots, S.screenshots, d.shots = true, false, nil
    env.EnumerateFrames, env.Minimap, env.WorldFrame = nil, nil, nil
    env.C_Timer.After, env.C_CVar, env.UIParent, env.Screenshot, env.InCombatLockdown, env.GetTime, env.print, WFD.ready, C.events = table.unpack(keep, 1, 9)
end

------------------------------------------------------------------------ report
for _, e in ipairs(loadErrors) do print("LOAD  " .. e) end
for _, e in ipairs(errors) do failed[#failed + 1] = "handler error " .. e end
if #failed == 0 then
    print("OK: " .. passed .. " replay checks")
    os.exit(0)
end
print(#failed .. " replay check(s) failed:")
for _, e in ipairs(failed) do print("  " .. e) end
os.exit(1)
