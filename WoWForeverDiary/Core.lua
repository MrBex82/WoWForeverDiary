-- WoW Forever Diary - Core: event bus, saved data, day logic, shared helpers
local ADDON, WFD = ...
_G.WoWForeverDiary = WFD

local floor, min, format = math.floor, math.min, string.format
local time, date = time, date

WFD.version = "0.5.3"
-- The number of the way the diary is stored. Raise it only when an update converts old data (and must be able to
-- put the old state back): then, and only then, the first start keeps one copy for 30 days.
WFD.SCHEMA = 1
WFD.gameLocale = GetLocale()
WFD.locale = WFD.gameLocale

-- Localisation: English phrases are the keys. Each Locales\*.lua fills its own tables via WFD:NewLocale();
-- the chosen language (WFDiaryDB.language, default: game language) is copied into L and WFD.loc at ADDON_LOADED.
local L = setmetatable({}, { __index = function(_, k) return k end })
WFD.L = L

-- selectable languages, in display order
WFD.languages = { "enUS", "deDE", "frFR", "esES", "ptBR", "ruRU", "koKR", "zhTW" }
local locales = {}

local loc = {
    date = "%m/%d/%Y",
    dayMonth = "%m/%d",
    weekdays = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" },
    months = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" },
}
-- d is a date("*t") table
function loc.longDate(d)
    return format("%s, %s %d, %d", loc.weekdays[d.wday], loc.months[d.month], d.day, d.year)
end
WFD.loc = loc

-- Returns the translation table, the format table (falls back to the English formats)
-- and extra(code), a table of overrides for just one of the codes (e.g. esMX).
function WFD:NewLocale(codes)
    if type(codes) == "string" then codes = { codes } end
    local tl, tloc = {}, setmetatable({}, { __index = loc })
    for _, code in ipairs(codes) do locales[code] = { L = tl, loc = tloc, extra = {} } end
    return tl, tloc, function(code) return locales[code].extra end
end

-- the translations of one language (nil for a language without a file), and every language with a file
function WFD:LocaleStrings(code) return locales[code] and locales[code].L end
function WFD:LocaleCodes()
    local list = {}
    for code in pairs(locales) do list[#list + 1] = code end
    table.sort(list)
    return list
end

function WFD:ApplyLanguage(code)
    if not locales[code] then code = "enUS" end
    local def = locales[code]
    if def then
        for k, v in pairs(def.L) do L[k] = v end
        for k, v in pairs(def.extra) do L[k] = v end
        for k, v in pairs(def.loc) do loc[k] = v end
    end
    self.locale = code
    if self.UI and self.UI.ApplyScriptFonts then self.UI.ApplyScriptFonts(code) end
end

function WFD:GetGameLanguage() return self.gameLocale end

------------------------------------------------------------------------
-- Event bus
------------------------------------------------------------------------
-- /wfd perf: time and calls per event, signal and ticker. Off by default: the hot paths pay one "if".
-- Kept apart: the time spent in town, in the field and in instances, and every single call that took long enough
-- to be felt (PERF_SLOW). "part" is a piece of a measured call, "signal" runs inside one: neither counts twice there.
local PERF_SLOW = 8         -- ms; a frame at 60 frames a second lasts 16
local perf, perfPlaces, perfSlow
local perfPlace = "field"
local profNow = debugprofilestop
local function profNote(kind, name, t0)
    local key = kind .. " " .. name
    local e = perf[key]
    if not e then e = { n = 0, ms = 0, max = 0 }; perf[key] = e end
    local dt = profNow() - t0
    e.n = e.n + 1
    e.ms = e.ms + dt
    if dt > e.max then e.max = dt end
    if kind == "event" or kind == "ticker" then
        local p = perfPlaces[perfPlace]
        if p then p.ms = p.ms + dt end
    end
    if dt >= PERF_SLOW then
        perfSlow[#perfSlow + 1] = { key = key, ms = dt, t = time(), place = perfPlace }
        if #perfSlow > 20 then table.remove(perfSlow, 1) end
    end
end

-- wraps a ticker or timer function so that /wfd perf can time it (kind "part": a piece of something measured already)
function WFD.Prof(name, fn, kind)
    return function(...)
        if not perf then return fn(...) end
        local t0 = profNow()
        local a, b = fn(...)
        if perf then profNote(kind or "ticker", name, t0) end
        return a, b
    end
end

-- where the character is while measuring, and for how long (told every two seconds by the footsteps)
function WFD:PerfPlace(secs)
    if not perf then return end
    perfPlace = (IsInInstance and IsInInstance() and "instance") or (IsResting and IsResting() and "town") or "field"
    local p = perfPlaces[perfPlace]
    if not p then p = { secs = 0, ms = 0 }; perfPlaces[perfPlace] = p end
    p.secs = p.secs + secs
end

function WFD:PerfStart()
    perf, perfPlaces, perfSlow = {}, {}, {}
    self.perfSince = GetTime()
    if self.S then self.S.perf = { on = true } end
end
function WFD:PerfStop()
    perf = nil
    if self.S then self.S.perf = nil end
end
-- (a measuring survives /reload and logging in again: it was lost after ten minutes of play, 9.12.)
function WFD:PerfKeep()
    if perf and self.S then
        self.S.perf = { on = true, data = perf, places = perfPlaces, slow = perfSlow, secs = GetTime() - (self.perfSince or GetTime()) }
    end
end
function WFD:PerfResume()
    local k = self.S and self.S.perf
    if not (k and k.on) then return end
    -- (a measuring begun before the places were kept apart starts anew)
    if type(k.places) ~= "table" then return self:PerfStart() end
    perf = type(k.data) == "table" and k.data or {}
    perfPlaces = k.places
    perfSlow = type(k.slow) == "table" and k.slow or {}
    self.perfSince = GetTime() - (tonumber(k.secs) or 0)
end
function WFD:PerfReport()
    local p = "|cffffd100WoW Forever Diary:|r "
    if not perf then print(p .. L["Performance measuring is off: /wfd perf on"]) return end
    local rows = {}
    for k, e in pairs(perf) do rows[#rows + 1] = { k = k, e = e } end
    table.sort(rows, function(a, b) return a.e.ms > b.e.ms end)
    print(p .. format(L["Measured for %.0f s"], GetTime() - (self.perfSince or GetTime())))
    -- (kept in the saved settings too, to be read outside the game)
    local lines = { format("%.0f s", GetTime() - (self.perfSince or GetTime())) }
    if self.S then self.S.perfLast = lines end
    for i = 1, math.min(#rows, 12) do
        local e = rows[i].e
        local line = format("  %-34s %6d x  %8.2f ms  max %6.2f", rows[i].k, e.n, e.ms, e.max)
        print(line)
        lines[#lines + 1] = line
    end
    for _, name in ipairs({ "town", "field", "instance" }) do
        local e = perfPlaces[name]
        if e and e.secs > 0 then
            local line = format("  %-9s %6.0f s  %8.2f ms  %.3f ms/s", name, e.secs, e.ms, e.ms / e.secs)
            print(line)
            lines[#lines + 1] = line
        end
    end
    for i = math.max(1, #perfSlow - 4), #perfSlow do
        local e = perfSlow[i]
        local line = format("  slow: %s  %s  %.1f ms  %s", date("%d.%m. %H:%M:%S", e.t), e.key, e.ms, e.place)
        print(line)
        lines[#lines + 1] = line
    end
    if UpdateAddOnMemoryUsage then
        UpdateAddOnMemoryUsage()
        print("  " .. format(L["Memory %.0f KB"], GetAddOnMemoryUsage("WoWForeverDiary")))
        lines[#lines + 1] = format("memory %.0f KB", GetAddOnMemoryUsage("WoWForeverDiary"))
    end
    local c = self.C
    if c then
        local parts = {}
        for k, v in pairs(c) do
            if type(v) == "table" then
                local n = 0
                for _ in pairs(v) do n = n + 1 end
                parts[#parts + 1] = k .. "=" .. n
            end
        end
        table.sort(parts)
        print("  " .. L["Saved:"] .. " " .. table.concat(parts, " "))
    end
end

local handlers = {}
local initFns = {}
local evf = CreateFrame("Frame")
WFD.evf = evf

-- Errors are noted quietly (the last 20, kept across sessions in WFDiaryDB.errors); the chat says once per
-- session that something was noted, /wfd errors shows the list to copy for a report.
local seenErrors, toldError = {}, false
function WFD:Error(where, err)
    local key = tostring(err)
    -- a "secret value" refusal (inside instances) is expected and harmless: that event is simply skipped, quietly
    if key:find("secret", 1, true) then return end
    if seenErrors[key] then return end
    seenErrors[key] = true
    local list = WFDiaryDB
    if list then
        list.errors = list.errors or {}
        local e = list.errors
        e[#e + 1] = { t = time(), where = tostring(where), text = key, v = WFD.version }
        while #e > 20 do table.remove(e, 1) end
    end
    if not toldError then
        toldError = true
        local line = L["Something went wrong and was noted. /wfd errors shows it."]
        line = line:gsub("/wfd errors", function(t) return "|cffffd100" .. WFD:ChatLink("errors", t) .. "|r" end, 1)
        print("|cffff5555WoW Forever Diary:|r " .. line)
    end
end

-- The report of errors to paste into a comment: version, game, settings, and the noted errors (no names, no diary text)
function WFD:ErrorReport()
    local build, number = "?", "?"
    if GetBuildInfo then build, number = GetBuildInfo() end
    local S, e = WFD.S or {}, WFDiaryDB and WFDiaryDB.errors or {}
    local out = {
        "WoW Forever Diary " .. tostring(WFD.version),
        "Game " .. tostring(build) .. " (" .. tostring(number) .. "), client " .. tostring(GetLocale and GetLocale() or "?"),
        "Diary language " .. tostring(WFDiaryDB and WFDiaryDB.language or "game") .. ", style " .. tostring(S.theme or "codex")
            .. ", writing " .. tostring(S.fontScale or 1) .. ", voice " .. tostring(WFD.C and WFD.C.voice or "wry"),
        "Errors noted: " .. #e,
    }
    for _, x in ipairs(e) do
        out[#out + 1] = date("%d.%m. %H:%M", x.t or 0) .. "  " .. tostring(x.v) .. "  " .. tostring(x.where) .. ": " .. tostring(x.text)
    end
    return table.concat(out, "\n")
end

-- /wfd errors: the noted errors, newest last; /wfd errors clear forgets them
function WFD:ShowErrors(clear)
    local p = "|cffffd100WoW Forever Diary:|r "
    local e = WFDiaryDB and WFDiaryDB.errors or {}
    if clear then
        if WFDiaryDB then WFDiaryDB.errors = nil end
        print(p .. L["The list of errors is empty again."])
        return
    end
    if #e == 0 then print(p .. L["No errors noted."]) return end
    for _, x in ipairs(e) do
        print(p .. date("%d.%m. %H:%M", x.t or 0) .. "  " .. tostring(x.v) .. "  " .. tostring(x.where) .. ": " .. tostring(x.text))
    end
end

-- Registers fn(event, ...) for a game event. Unknown events are ignored silently.
function WFD:On(event, fn)
    local h = handlers[event]
    if not h then
        h = {}
        handlers[event] = h
        if not pcall(evf.RegisterEvent, evf, event) then
            handlers[event] = nil
            return
        end
    end
    h[#h + 1] = fn
end
-- (the measuring of /wfd perf is kept over a reload)
WFD:On("PLAYER_LOGOUT", function() WFD:PerfKeep() end)

-- Internal signals between modules: "kill", "death", "loot", "milestone" ...
local signals = {}
function WFD:OnSignal(name, fn)
    local s = signals[name]
    if not s then
        s = {}
        signals[name] = s
    end
    s[#s + 1] = fn
end

function WFD:Signal(name, ...)
    local s = signals[name]
    if not s then return end
    local t0 = perf and profNow()
    for i = 1, #s do
        local ok, err = pcall(s[i], ...)
        if not ok then self:Error("signal " .. name, err) end
    end
    if t0 and perf then profNote("signal", name, t0) end
end

-- Something in the diary changed: the open page is redrawn (WFD.dirty) and WFD.rev counts up, so that a check
-- that runs on a timer can skip its work while nothing changed.
WFD.rev = 0
function WFD:Touch()
    self.dirty = true
    self.rev = self.rev + 1
end

-- A timer function that does its work only after a change (WFD:Touch), or at the latest every `every` seconds
-- (for what grows without a change being noted, such as the steps walked).
function WFD.OnChange(every, fn)
    local seen, last = -1, 0
    return function(...)
        local now = GetTime()
        if WFD.rev == seen and now - last < every then return end
        seen, last = WFD.rev, now
        return fn(...)
    end
end

-- Registers fn() to run once the character data is ready (PLAYER_LOGIN).
function WFD:OnInit(fn) initFns[#initFns + 1] = fn end

evf:SetScript("OnEvent", function(_, event, ...)
    local h = handlers[event]
    if not h then return end
    local t0 = perf and profNow()
    for i = 1, #h do
        local ok, err = pcall(h[i], event, ...)
        if not ok then WFD:Error(event, err) end
    end
    if t0 and perf then profNote("event", event, t0) end
end)

-- If the game refuses a call, note which one (/wfd geblockt lists them); a refused screenshot turns screenshots off.
-- Everything is kept, from the very first line on, even refusals that happen while the addons are still loading.
WFD.blockedLog = {}
local function refused(event, addon, fn)
    fn = tostring(fn or "?")
    local entry = { fn = fn, addon = tostring(addon), t = time(), event = event, loaded = WFD.S ~= nil }
    table.insert(WFD.blockedLog, 1, entry)
    while #WFD.blockedLog > 20 do table.remove(WFD.blockedLog) end
    if WFD.S then
        WFD.S.blocked = WFD.S.blocked or {}
        table.insert(WFD.S.blocked, 1, entry)
        while #WFD.S.blocked > 8 do table.remove(WFD.S.blocked) end
    end
    if addon ~= ADDON then return end
    if fn:find("Screenshot") and WFD.S then
        if WFD.LiftVeil then WFD.LiftVeil() end
        WFD.S.screenshots = false
        WFD.S.shotBlocked = true
        print("|cffffd100WoW Forever Diary:|r " .. L["This game client does not allow addons to take screenshots. Screenshots at milestones are now switched off."])
    else
        print("|cffffd100WoW Forever Diary:|r " .. format(L["The game blocked the function %s. Please tell the author."], fn))
    end
end
WFD:On("ADDON_ACTION_FORBIDDEN", refused)
WFD:On("ADDON_ACTION_BLOCKED", refused)

------------------------------------------------------------------------
-- Saved variables
------------------------------------------------------------------------
-- Saved data of the wrong kind (a file edited by hand, or written by something else) stopped the start half way.
-- Looked at before anything reads it: what cannot be used is taken out and put aside in "damaged" (the values as they
-- were, for BACKUP_DAYS), the rest of the diary stays. Sound data and missing fields are left alone.
local BACKUP_DAYS = 30

local KINDS = {
    account = {
        table = { "blocked", "catches", "charNames", "compPos", "creatures", "errors", "family", "familyOut", "floatPos", "hints",
            "layoutCheck", "library", "notebook", "notebookFrom", "perf", "places", "pos", "scope", "styleBack", "toastPos", "tour", "worldLayers" },
        number = { "angle", "compScale", "fontScale", "scale", "toastSize" },
        string = { "binding", "coverMode", "language", "newsSeen", "notify", "openAt", "theme" },
        -- lists that hold nothing but tables
        entries = { "blocked", "catches", "creatures", "errors", "family", "library", "places" },
    },
    diary = {
        table = { "anniversaryShown", "announced", "auctions", "backup", "booksRead", "boughtFrom", "capsules", "catch",
            "catchZone", "challenges", "companions", "crafts", "dayNotes", "days", "deeds", "encounters", "events",
            "fates", "firsts", "gather", "gatherTally", "honourTiers", "instances", "landmarks", "levelPlayed",
            "levelTimes", "marks", "mobs", "monthly", "mounts", "myGoals", "nemesis", "npcs", "obituary", "partSeen",
            "previous", "qtrace", "quests", "rares", "rep", "rests", "runs", "showcase", "sighted", "skills", "spells",
            "tackle", "talentRanks", "talents", "taxiNodes", "tough", "traders", "wardrobe", "weekly", "zoneAlias",
            "zoneMaps", "zones" },
        number = { "born", "catchTotal", "deathTotal", "fishCaught", "gatherCount", "hearthCount", "itemTotal",
            "killTotal", "npcCount", "questTotal", "startLevel", "subCount", "wealth", "xpTotal" },
        string = {},
        entries = { "auctions", "capsules", "catch", "challenges", "companions", "days", "deeds", "events", "fates", "firsts", "gather",
            "mobs", "monthly", "nemesis", "npcs", "quests", "rep", "rests", "runs", "sighted", "spells", "traders",
            "wardrobe", "weekly", "zones" },
    },
}

-- of those the ones numbered one after the other
local LISTS_IN_A_ROW = { blocked = true, capsules = true, deeds = true, errors = true, events = true, fates = true, rests = true, runs = true }

local repairs = {}          -- what was taken out, told at login
local function checkSaved(saved, which)
    local kinds, bad = KINDS[which], nil
    local function aside(name, value, note)
        bad = bad or {}
        bad[name] = value
        repairs[#repairs + 1] = which .. ": " .. name .. " " .. note
    end
    if type(saved) ~= "table" then
        aside("everything", saved, "was a " .. type(saved))
        saved = {}
    end
    for _, want in ipairs({ "table", "number", "string" }) do
        for _, key in ipairs(kinds[want]) do
            local v = saved[key]
            if v ~= nil and type(v) ~= want then
                aside(key, v, "was a " .. type(v))
                saved[key] = nil
            end
        end
    end
    for _, key in ipairs(kinds.entries) do
        local list, out, n = saved[key], nil, 0
        for k, e in pairs(list or {}) do
            -- (the days are counted: a day under a name belongs nowhere)
            if type(e) ~= "table" or (key == "days" and type(k) ~= "number") then
                out = out or {}
                out[k] = e
                n = n + 1
            end
        end
        if out then
            -- (a list in a row closes up again, one kept by number or name just loses the entry)
            local size = #list
            for k in pairs(out) do list[k] = nil end
            if LISTS_IN_A_ROW[key] then
                local at = 0
                for i = 1, size do
                    local e = list[i]
                    if e ~= nil then
                        at = at + 1
                        if at ~= i then list[at], list[i] = e, nil end
                    end
                end
            end
            aside(key .. " (entries)", out, "- " .. n .. " of the wrong kind")
        end
    end
    -- without its first day the diary would count from today: the oldest event tells it
    if which == "diary" and not saved.born and bad then
        for _, ev in ipairs(saved.events or {}) do
            if type(ev.t) == "number" and ev.t < (saved.born or math.huge) then saved.born = ev.t end
        end
    end
    local old = saved.damaged
    if type(old) ~= "table" or type(old.values) ~= "table" or time() - (tonumber(old.t) or 0) > BACKUP_DAYS * 86400 then
        old = nil
    end
    if bad then
        old = old or { values = {} }
        old.t, old.version = time(), WFD.version
        for k, v in pairs(bad) do old.values[k] = v end
    end
    saved.damaged = old
    return saved
end

WFD:On("ADDON_LOADED", function(_, name)
    if name ~= ADDON then return end
    WFDiaryDB = checkSaved(WFDiaryDB or {}, "account")
    local S = WFDiaryDB
    -- (what is new is shown to those who had an earlier version, not to a new reader: UI/Views/News.lua)
    if S.newsSeen == nil then S.newsSeen = next(S) and "" or "all" end
    -- screenshots at milestones are off unless switched on; the old default (on) is turned off once
    if not S.shotsOffByDefault then
        S.screenshots = false
        S.shotsOffByDefault = true
    end
    if S.screenshots == nil then S.screenshots = false end
    if S.cleanShots == nil then S.cleanShots = true end
    S.chat = nil            -- the old switch for milestones in the chat is gone: the diary no longer writes there
    if S.minimap == nil then S.minimap = true end
    if S.toasts == nil then S.toasts = true end
    if S.recap == nil then S.recap = true end
    -- the cover: never, once (the very first time the diary is opened), or at the first opening of every session.
    -- The old switch (on by default) becomes "once"; whoever had it already saw the cover.
    if S.coverMode == nil then
        if S.cover ~= nil then S.coverSeen = true end
        S.coverMode = (S.cover == false) and "never" or "once"
    end
    S.cover = nil
    if S.memoryPage == nil then S.memoryPage = true end
    if S.memoryToast == nil then S.memoryToast = true end
    if S.itemTip == nil then S.itemTip = true end
    if S.unitTip == nil then S.unitTip = true end
    if S.companionTip == nil then S.companionTip = true end
    S.angle = S.angle or 215
    S.scale = S.scale or 1          -- (new books open at full size; 90 % looked small on 1920x1080, 11.12.)
    WFD.S = S
    WFD:PerfResume()
    -- refusals that happened before the settings were loaded
    S.blocked = S.blocked or {}
    for i = #WFD.blockedLog, 1, -1 do
        local e = WFD.blockedLog[i]
        if not e.loaded then
            e.loaded = true
            table.insert(S.blocked, 1, e)
        end
    end
    WFD:ApplyLanguage(S.language or WFD.gameLocale)
    -- the key binding (Bindings.xml) as the game's key binding list shows it
    _G.BINDING_HEADER_WOWFOREVERDIARY = "WoW Forever Diary"
    _G.BINDING_NAME_WOWFOREVERDIARY_TOGGLE = (L["open or close the diary"]:gsub("^%l", string.upper))
    _G.BINDING_NAME_WOWFOREVERDIARY_PHOTO = (L["take a picture without the interface and without names"]:gsub("^%l", string.upper))
    WFDiaryChar = checkSaved(WFDiaryChar or {}, "diary")
end)

-- A copy of the diary as the last version left it (the diary put aside and an older copy are not part of it).
function WFD:SnapshotDiary(C)
    local function copy(v)
        if type(v) ~= "table" then return v end
        local out = {}
        for k, x in pairs(v) do out[k] = copy(x) end
        return out
    end
    local data = {}
    for k, v in pairs(C) do
        if k ~= "previous" and k ~= "backup" and k ~= "damaged" then data[k] = copy(v) end
    end
    C.backup = { version = C.lastVersion or "?", t = time(), data = data }
end

WFD:On("PLAYER_LOGIN", function()
    for i = 1, #repairs do WFD:Error("saved data", repairs[i]) end
    repairs = {}
    local C = WFDiaryChar
    -- A new character with the name of a deleted one finds that one's diary (the game keeps it by name).
    -- The GUID tells them apart; diaries from before it was kept are checked by class.
    -- The old diary is not thrown away but put aside (only the last one), /wfd restore brings it back.
    local guid = UnitGUID("player")
    local _, classFile = UnitClass("player")
    if C.born and ((C.guid and guid and C.guid ~= guid) or (not C.guid and C.classFile and classFile and C.classFile ~= classFile)) then
        C.previous = nil
        WFDiaryChar = { previous = C }
        C = WFDiaryChar
        WFD.startedOver = true
    end
    C.guid = C.guid or guid
    -- Only a change in how the diary is stored (WFD.SCHEMA goes up) gets a copy of what the last version left;
    -- an ordinary update does not. The copy is dropped again after BACKUP_DAYS, so the saved file does not stay
    -- twice as large for good. Diaries from 0.4.0 on are already in the format of schema 1.
    if C.backup and (time() - (C.backup.t or 0)) > BACKUP_DAYS * 86400 then C.backup = nil end
    if C.born and not C.schema then
        local maj, mi = tostring(C.lastVersion or ""):match("^(%d+)%.(%d+)")
        if maj and (tonumber(maj) > 0 or tonumber(mi) >= 4) then C.schema = 1 end
    end
    if C.born and C.schema ~= WFD.SCHEMA then WFD:SnapshotDiary(C) end
    C.schema = WFD.SCHEMA
    C.lastVersion = WFD.version
    if not C.born then
        C.born = time()
        C.name = UnitName("player")
        C.realm = GetRealmName()
        C.class, C.classFile = UnitClass("player")
        C.race = UnitRace("player")
        C.startLevel = UnitLevel("player")
        C.fresh = (UnitLevel("player") == 1 and UnitXP("player") == 0)
    end
    -- (noted at every login: diaries from before 0.5.1 know only the first name)
    C.surname = select(2, WFD:PlayerNames("player")) or C.surname
    if WFD.HasSurnames() then
        for key, e in pairs(C.companions or {}) do
            if type(e) == "table" and e.name and not e.surname and key:sub(1, #e.name + 1) == e.name .. "-" then
                e.surname = key:sub(#e.name + 2)
            end
        end
    end
    -- the folk as the game names it in every language (N6: the narrator's lines of a folk), kept since 20.12.
    if not C.raceFile and UnitRace then C.raceFile = select(2, UnitRace("player")) end
    -- Before 0.5.0 the quest book was loaded twice for a while (19.12. and 20.12.), so every hand-in and new quest
    -- was noted twice in a row: once only, those days lose the second entry and the count of quests follows.
    if not C.questTwiceFixed then
        C.questTwiceFixed = true
        local from = time({ year = 2026, month = 12, day = 19, hour = 0 })
        for idx, d in pairs(C.days or {}) do
            if type(idx) == "number" and C.born and C.born + (idx - 1) * 86400 >= from then
                for _, key in ipairs({ "qd", "qa" }) do
                    local list = d[key]
                    if list then
                        for i = #list, 2, -1 do
                            if list[i] == list[i - 1] then
                                table.remove(list, i)
                                if key == "qd" and (C.questTotal or 0) > 0 then C.questTotal = C.questTotal - 1 end
                            end
                        end
                    end
                end
            end
        end
    end
    C.days = C.days or {}
    C.mobs = C.mobs or {}
    C.npcs = C.npcs or {}
    C.quests = C.quests or {}
    C.events = C.events or {}
    C.zones = C.zones or {}
    C.skills = C.skills or {}
    C.nemesis = C.nemesis or {}
    C.wealth = C.wealth or 0
    WFD.realC = C
    WFD.C = C
    WFD.ready = true
    for i = 1, #initFns do
        local ok, err = pcall(initFns[i])
        if not ok then WFD:Error("init", err) end
    end
    if WFD.startedOver then
        print("|cffffd100WoW Forever Diary:|r " .. L["The diary found here belonged to an earlier character of the same name. It has been put aside and a new diary has been started for you. |cffffd100/wfd restore|r brings it back."])
    end
    local idx = WFD:DayIndex()
    local msg = L["Travel diary active. Today is |cffffd100day %d|r. |cffffd100/wfd|r opens the diary."]
    -- the day in the line is a link: a click opens the diary at Start
    msg = format(msg, idx):gsub("|cffffd100(.-)|r", function(t) return "|cffffd100" .. WFD:ChatLink("today", t) .. "|r" end, 1)
    print("|cffffd100WoW Forever Diary:|r " .. msg)
end)

------------------------------------------------------------------------
-- Links in the chat: |Haddon:WoWForeverDiary:<what>|h ... |h. The game hands a click on them to EventRegistry
-- ("SetItemRef"); a client without it gets the plain words.
------------------------------------------------------------------------
local LINK_TO = {
    today = function() if WFD.UI and WFD.UI.OpenStart then WFD.UI:OpenStart() end end,
    errors = function() WFD:ShowErrors() end,
}
function WFD:ChatLink(what, text)
    if not (type(EventRegistry) == "table" and EventRegistry.RegisterCallback) then return text end
    return "|Haddon:WoWForeverDiary:" .. what .. "|h" .. text .. "|h"
end
WFD:OnInit(function()
    if not (type(EventRegistry) == "table" and EventRegistry.RegisterCallback) then return end
    EventRegistry:RegisterCallback("SetItemRef", function(_, link)
        local what = type(link) == "string" and link:match("^addon:WoWForeverDiary:(%w+)")
        local go = what and LINK_TO[what]
        if go and not (InCombatLockdown and InCombatLockdown() and what == "today") then pcall(go) end
    end, WFD)
end)

------------------------------------------------------------------------
-- Days
------------------------------------------------------------------------
local function noon(t)
    local d = date("*t", t)
    return time({ year = d.year, month = d.month, day = d.day, hour = 12, min = 0, sec = 0 })
end

-- The moment day idx begins (midnight), kept once it was worked out: asking the calendar takes three calls, and the
-- honours, the tasks and the registers ask for the day of every person and place on record.
local midnights, midnightsBorn = {}, nil
local function midnight(born, idx)
    if midnightsBorn ~= born then midnights, midnightsBorn = {}, born end
    local m = midnights[idx]
    if not m then
        local d = date("*t", noon(born) + (idx - 1) * 86400)
        m = time({ year = d.year, month = d.month, day = d.day, hour = 0, min = 0, sec = 0 })
        -- (where the clocks change at midnight the hour may not exist: the day begins after it)
        if date("*t", m).day ~= d.day then m = m + 3600 end
        midnights[idx] = m
    end
    return m
end

-- Day 1 is the calendar day the character was born.
function WFD:DayIndex(t)
    local C = self.C
    if not C then return 1 end
    t = t or time()
    local born = C.born
    if not born then return 1 end
    -- a guess of whole days, at most one off (the clocks change twice a year)
    local idx = floor((t - midnight(born, 1)) / 86400) + 1
    if t < midnight(born, idx) then return idx - 1 end
    if t >= midnight(born, idx + 1) then return idx + 1 end
    return idx
end

function WFD:DayTime(idx) return noon(self.C.born) + (idx - 1) * 86400 end

function WFD:DateStr(idx)
    return date(self.loc.date, self:DayTime(idx))
end

function WFD:Day(idx)
    local C = self.C
    idx = idx or self:DayIndex()
    local d = C.days[idx]
    if not d then
        d = {
            kills = {}, killTotal = 0, qa = {}, qd = {}, npcs = {},
            income = {}, spend = {}, loot = {}, zones = {}, deaths = 0, xp = 0,
            online = 0, steps = 0, jumps = 0, path = {}, kcells = {}, dpos = {},
            levels = {}, instances = {}, flights = 0, deathBy = {},
        }
        C.days[idx] = d
    end
    return d
end

function WFD:NumDays() return self:DayIndex() end

-- the area a day spent the longest time in
function WFD:MainZone(d)
    local best, bestT
    for z, t in pairs(d and d.zones or {}) do
        if not bestT or t > bestT then best, bestT = z, t end
    end
    return best
end

-- the level at a moment, from the times the levels were reached
function WFD:LevelAt(t)
    local C = self.C
    local lvl = C.startLevel or 1
    for l, tt in pairs(C.levelTimes or {}) do
        if tt <= t and l > lvl then lvl = l end
    end
    return lvl
end

------------------------------------------------------------------------
-- Footsteps of past days, packed into a string: five letters per map cell (cell number in three,
-- how often it was walked in two). A table of cells is about five times larger in the saved file.
------------------------------------------------------------------------
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local VAL = {}
for i = 1, 64 do VAL[B64:byte(i)] = i - 1 end
local function letter(n) return B64:sub(n + 1, n + 1) end

function WFD:PackCells(t)
    local keys = {}
    for k in pairs(t) do keys[#keys + 1] = k end
    table.sort(keys)
    local out = {}
    for i, k in ipairs(keys) do
        local v = min(4095, floor((t[k] or 0) + 0.5))
        out[i] = letter(floor(k / 4096)) .. letter(floor(k / 64) % 64) .. letter(k % 64) .. letter(floor(v / 64)) .. letter(v % 64)
    end
    return table.concat(out)
end

-- the cells of a map on one day as a table, whether stored packed or not
local unpacked = setmetatable({}, { __mode = "v" })
function WFD:PathCells(p)
    if type(p) ~= "string" then return p end
    local t = unpacked[p]
    if t then return t end
    t = {}
    for i = 1, #p - 4, 5 do
        local a, b, c, d, e = p:byte(i, i + 4)
        t[VAL[a] * 4096 + VAL[b] * 64 + VAL[c]] = VAL[d] * 64 + VAL[e]
    end
    unpacked[p] = t
    return t
end

function WFD:SumCells(p)
    local n = 0
    if type(p) == "string" then
        for i = 4, #p - 1, 5 do
            local d, e = p:byte(i, i + 1)
            n = n + VAL[d] * 64 + VAL[e]
        end
    elseif type(p) == "table" then
        for _, v in pairs(p) do n = n + v end
    end
    return n
end

-- at login: days gone by are packed, their old log lines dropped. Today stays a table, it is still being walked.
function WFD:PackOldDays()
    local C = self.C
    if not C or not C.days then return end
    local today = self:DayIndex()
    for idx, d in pairs(C.days) do
        d.log = nil
        if idx < today then
            -- footsteps, flights and the places of the kills: all cell -> count
            for _, cells in ipairs({ d.path or {}, d.fpath or {}, d.kcells or {} }) do
                for map, p in pairs(cells) do
                    if type(p) == "table" then cells[map] = self:PackCells(p) end
                end
            end
        end
    end
end

-- Milestones feed the lifeline band, the narrator and (optionally) take a screenshot.
-- Remembers what the character wore, so the diary can paint the moment later.
function WFD:CaptureGear()
    local gear = {}
    if not GetInventoryItemID then return gear end
    for slot = 1, 19 do
        local id = GetInventoryItemID("player", slot)
        if id then gear[slot] = id end
    end
    return gear
end

-- a death, or the first death among the first times: kept in the diary, never announced
function WFD:IsDeathEvent(ev)
    return ev and (ev.k == "death" or (ev.k == "first" and ev.first == "death")) or false
end

function WFD:Milestone(kind, text, shot, extra)
    if self.paused or not self.C then return end
    local ev = { t = time(), day = self:DayIndex(), k = kind, s = text }
    -- the hour in the world, for "at sunrise" in the story
    if GetGameTime then ev.gh = GetGameTime() end
    if extra then for k, v in pairs(extra) do ev[k] = v end end
    if shot then
        ev.gear = self:CaptureGear()
        local map, x, y = self:PlayerPos()
        if map then ev.map, ev.x, ev.y = map, x, y end
    end
    local list = self.C.events
    list[#list + 1] = ev
    self:Touch()          -- (before those who listen look at the diary)
    self:Signal("milestone", ev)
    if shot and self.S and self.S.screenshots and not self.S.shotBlocked then
        C_Timer.After(0.8, function() self:MomentShot(ev) end)          -- (Modules/Pictures.lua)
    end
    self:Touch()
    return ev
end

------------------------------------------------------------------------
-- Helpers
------------------------------------------------------------------------
function WFD:CoinText(c)
    c = floor(c or 0)
    local neg = c < 0
    if neg then c = -c end
    local g, s, k = floor(c / 10000), floor((c % 10000) / 100), c % 100
    local G, S, K = GOLD_AMOUNT_SYMBOL or "g", SILVER_AMOUNT_SYMBOL or "s", COPPER_AMOUNT_SYMBOL or "c"
    -- "1G" rather than "1G 0S 0K"
    local parts = {}
    if g > 0 then parts[#parts + 1] = g .. G end
    if s > 0 then parts[#parts + 1] = s .. S end
    if k > 0 or #parts == 0 then parts[#parts + 1] = k .. K end
    return (neg and "-" or "") .. table.concat(parts, " ")
end

-- money in words for a sentence ("23 Silber 47 Kupfer"), with the game's own words; only the two largest
-- coins, so it stays readable. Without those words in the client: the short form.
local COIN_WORDS = {
    enUS = { "%d gold", "%d silver", "%d copper" }, deDE = { "%d Gold", "%d Silber", "%d Kupfer" },
    frFR = { "%d or", "%d argent", "%d cuivre" }, esES = { "%d oro", "%d plata", "%d cobre" },
    ptBR = { "%d ouro", "%d prata", "%d cobre" }, ruRU = { "%d зол.", "%d сер.", "%d мед." },
    koKR = { "%d골드", "%d실버", "%d코퍼" }, zhTW = { "%d金", "%d銀", "%d銅" },
}
function WFD:CoinWords(c)
    c = floor(math.abs(c or 0))
    local G, S, K = GOLD_AMOUNT, SILVER_AMOUNT, COPPER_AMOUNT
    -- (a diary in another language than the game's: "38 Silber" stood in English sentences)
    local own = self.locale ~= self.gameLocale and COIN_WORDS[self.locale]
    if own then G, S, K = own[1], own[2], own[3] end
    if not (G and S and K) then return self:CoinText(c) end
    local g, s, k = floor(c / 10000), floor((c % 10000) / 100), c % 100
    local parts = {}
    if g > 0 then
        parts[1] = format(G, g)
        if s > 0 then parts[2] = format(S, s) end
    elseif s > 0 then
        parts[1] = format(S, s)
        if k > 0 then parts[2] = format(K, k) end
    else
        parts[1] = format(K, k)
    end
    return table.concat(parts, " ")
end

-- Counted texts: a translation may write "{Kill|Kills}" (Russian "{one|few|many}"), and each braced group takes
-- the form for the number before it (or after it, when none comes before). The English wordings live here,
-- since English keys are their own text.
local COUNTED_EN = {
    ["%d kills"] = "%d {kill|kills}",
    ["%d bosses"] = "%d {boss|bosses}",
    ["%d levels gained"] = "%d {level|levels} gained",
    ["%d days with entries"] = "%d {day|days} with entries",
    ["%d quests"] = "%d {quest|quests}",
    ["%d creatures"] = "%d {creature|creatures}",
    ["%d days"] = "%d {day|days}",
    ["%d casts"] = "%d {cast|casts}",
    ["%d caught in %d casts"] = "%d caught in %d {cast|casts}",
    ["%d kills today"] = "%d {kill|kills} today",
    ["%d quests today"] = "%d {quest|quests} today",
    ["%d kinds, %d slain"] = "%d {kind|kinds}, %d slain",
    ["%d days, %d kills, %d quests"] = "%d {day|days}, %d {kill|kills}, %d {quest|quests}",
    ["%d days of life, %d creatures slain, %d quests completed"] =
        "%d {day|days} of life, %d {creature|creatures} slain, %d {quest|quests} completed",
    ["%d enemies fell that day."] = "%d {enemy|enemies} fell that day.",
    ["%d kills together"] = "%d {kill|kills} together",
    ["%d treasures collected"] = "%d {treasure|treasures} collected",
    ["%d tiers earned"] = "%d {tier|tiers} earned",
    ["in %d days"] = "in %d {day|days}",
    ["%d characters on this account"] = "%d {character|characters} on this account",
    ["%d books on the shelf"] = "%d {book|books} on the shelf",
    ["Spoken to %d times"] = "Spoken to %d {time|times}",
    ["Slain %d times"] = "Slain %d {time|times}",
    ["Killed me %d times"] = "Killed me %d {time|times}",
    ["I slew them %d times."] = "I slew them %d {time|times}.",
    ["Got me %d times."] = "Got me %d {time|times}.",
    ["%d times grouped"] = "%d {time|times} grouped",
    ["%d mounts"] = "%d {mount|mounts}",
    ["%d rides"] = "%d {ride|rides}",
    ["%d factions"] = "%d {faction|factions}",
    ["%d years ago today, %s brought me down in %s."] = "%d {year|years} ago today, %s brought me down in %s.",
    ["%d years ago today I fell in %s."] = "%d {year|years} ago today I fell in %s.",
    ["The road led through %d areas, the longest stay was in %s."] = "The road led through %d {area|areas}, the longest stay was in %s.",
    ["Most often in company with %s, %d times."] = "Most often in company with %s, %d {time|times}.",
    ["%d creatures slain, %d quests completed."] = "%d {creature|creatures} slain, %d {quest|quests} completed.",
    ["%s, %d times together"] = "%s, %d {time|times} together",
    ["%d lots sold"] = "%d {lot|lots} sold",
    ["%d lots bought"] = "%d {lot|lots} bought",
    ["%s came into the world in %s and lived %d days."] = "%s came into the world in %s and lived %d {day|days}.",
    ["%s began this diary at level %d and kept it for %d days."] = "%s began this diary at level %d and kept it for %d {day|days}.",
}

function WFD:Count(key, ...)
    local text = rawget(L, key) or COUNTED_EN[key] or key
    local args, out, pos, argi, lastN = { ... }, {}, 1, 0, nil
    while true do
        local a, b, tok = text:find("(%%[%-%d%.]*[dsf%%])", pos)
        local c, d = text:find("%b{}", pos)
        if not a and not c then break end
        if a and (not c or a < c) then
            out[#out + 1] = text:sub(pos, b)
            if tok ~= "%%" then
                argi = argi + 1
                if tok:sub(-1) == "d" then lastN = args[argi] end
            end
            pos = b + 1
        else
            out[#out + 1] = text:sub(pos, c - 1)
            local n = tonumber(lastN or args[argi + 1]) or 0
            local forms = {}
            for f in (text:sub(c + 1, d - 1) .. "|"):gmatch("([^|]*)|") do forms[#forms + 1] = f end
            local i = (#forms >= 3 and self.loc.plural) and self.loc.plural(n) or (n == 1 and 1 or #forms)
            out[#out + 1] = forms[i] or forms[#forms]
            pos = d + 1
        end
    end
    out[#out + 1] = text:sub(pos)
    return format(table.concat(out), ...)
end

-- a whole number with the thousands mark of the diary language (28,223 / 28.223 / 28 223)
function WFD:Int(v)
    local s = format("%.0f", math.abs(v or 0))
    local sep = (self.loc and self.loc.thousands) or ","
    s = s:reverse():gsub("(%d%d%d)", "%1" .. sep:reverse()):reverse()
    if s:sub(1, #sep) == sep then s = s:sub(#sep + 1) end
    return ((v or 0) < 0 and "-" or "") .. s
end

-- a number with one decimal, written the way the diary language writes it (3.2 or 3,2)
function WFD:Dec(v)
    local s = format("%.1f", v or 0):gsub("%.0$", "")   -- 7 km rather than 7.0 km
    local sep = self.loc and self.loc.decimal
    return sep and (s:gsub("%.", sep)) or s
end

-- a quotation in the marks of the diary language ("..." or „...")
function WFD:Quote(s)
    local q = self.loc and self.loc.quotes
    return (q and q[1] or "\"") .. tostring(s or "") .. (q and q[2] or "\"")
end

-- case: "in" (where), "to" (where to), "over" (above). Languages without loc.place keep the name as it is,
-- their sentences carry the preposition themselves.
function WFD:Place(name, case)
    local f = self.loc and self.loc.place
    if f and type(name) == "string" and name ~= "" and name ~= "?" then return f(name, case or "in") end
    return name
end

-- the name of a spell; newer clients only know C_Spell, older ones only GetSpellInfo
function WFD:SpellName(id)
    if not id then return nil end
    if C_Spell and C_Spell.GetSpellName then
        local ok, n = pcall(C_Spell.GetSpellName, id)
        if ok and type(n) == "string" and n ~= "" then return n end
    end
    if C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, id)
        if ok and type(info) == "table" and info.name then return info.name end
    end
    if GetSpellInfo then
        local n = GetSpellInfo(id)
        if type(n) == "string" and n ~= "" then return n end
    end
end

-- A marker on the world map (the game's own map pin; TomTom too, if it is installed). Returns true if one was set.
function WFD:SetMapMarker(map, x, y, title)
    if not (map and x and y) then return false end
    local done = false
    local tt = _G.TomTom
    if tt and tt.AddWaypoint then
        done = pcall(tt.AddWaypoint, tt, map, x, y, { title = title, from = "WoW Forever Diary" }) or done
    end
    if C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates
        and (not C_Map.CanSetUserWaypointOnMap or C_Map.CanSetUserWaypointOnMap(map)) then
        local ok = pcall(C_Map.SetUserWaypoint, UiMapPoint.CreateFromCoordinates(map, x, y))
        if ok and C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
            pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, true)
        end
        done = ok or done
    end
    if done then
        print("|cffffd100WoW Forever Diary:|r " .. format(L["Marker set on the map: %s (%d, %d)"],
            title or self:MapName(map), floor(x * 100 + 0.5), floor(y * 100 + 0.5)))
    else
        print("|cffffd100WoW Forever Diary:|r " .. L["No marker can be set on this map."])
    end
    return done
end

function WFD:Sum(tbl)
    local n = 0
    for _, v in pairs(tbl) do n = n + (type(v) == "number" and v or 0) end
    return n
end

function WFD:PlayerPos()
    if not (C_Map and C_Map.GetBestMapForUnit) then return end
    local map = C_Map.GetBestMapForUnit("player")
    if not map then return end
    local pos = C_Map.GetPlayerMapPosition(map, "player")
    if not pos then return end
    local x, y = pos:GetXY()
    if not x or (x == 0 and y == 0) then return end
    return map, x, y
end

function WFD:CellKey(x, y)
    return min(99, floor(x * 100)) * 100 + min(99, floor(y * 100))
end

-- The name of a map as the diary uses it. The map of some clients names a zone in another language than the game
-- ("Stormwind" on a German client): a zone on record for this map keeps the name the game gave it when you were
-- there, otherwise the list of the language file puts the map's name right.
function WFD:MapName(mapID)
    local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(mapID)
    if not info then return "Map " .. tostring(mapID) end
    local C = self.C
    if info.mapType == 3 and C and C.zoneMaps and C.zones then
        local best, visits
        for name, id in pairs(C.zoneMaps) do
            local z = id == mapID and C.zones[name]
            if z and (not best or (z.visits or 0) > visits or ((z.visits or 0) == visits and name < best)) then
                best, visits = name, z.visits or 0
            end
        end
        if best then return best end
    end
    local fix = self.loc and self.loc.zoneFix
    return (info.name and fix and fix[info.name]) or info.name or ("Map " .. tostring(mapID))
end

-- A value the game keeps secret (who a unit is, inside some dungeons) as nil. Everything a unit or a window of the game
-- tells goes through this before it is kept: a secret value can be stored without an error and throws only later, when
-- the page that tells it is opened.
function WFD.Known(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

function WFD:ParseGUID(guid)
    if type(guid) ~= "string" or (issecretvalue and issecretvalue(guid)) then return end
    local kind, _, _, _, _, id = strsplit("-", guid)
    return kind, tonumber(id)
end

-- Surnames: in WoW Forever a character has a first name and a surname, and the game gives the surname where the other
-- versions give the realm (UnitName, second value). Two characters may share a first name.
function WFD.HasSurnames()
    local toc = GetBuildInfo and select(4, GetBuildInfo()) or 0
    return toc >= 16000 and toc < 20000
end
-- a character or companion by its whole name (anything with .name and maybe .surname)
function WFD:FullName(e)
    local name = e and e.name or nil
    return name and e.surname and (name .. " " .. e.surname) or name
end
-- first name, surname and whole name of a player nearby; nothing while the game keeps the name secret
function WFD:PlayerNames(unit)
    local name, second = UnitName(unit)
    if issecretvalue and (issecretvalue(name) or issecretvalue(second)) then return end
    if not name or name == "" then return end
    if not WFD.HasSurnames() or not second or second == "" then return name, nil, name end
    return name, second, name .. " " .. second
end

-- the first n letters of a text; a letter of another script takes two to four bytes, and cutting by bytes lost half of
-- a Russian text and ended inside a letter
function WFD:CutText(text, n)
    local seen = 0
    for at in text:gmatch("()[^\128-\191]") do
        seen = seen + 1
        if seen > n then return text:sub(1, at - 1) end
    end
    return text
end

-- a line typed by the player without display codes; a thing linked into it is written by its name
function WFD:PlainLine(text)
    text = (text or ""):gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|H.-|h(.-)|h", "%1"):gsub("|c%x%x%x%x%x%x%x%x", "")
        :gsub("|cn.-:", ""):gsub("|r", ""):gsub("[\r\n]+", " ")
    return strtrim(text)
end

-- A quick note for today ("/wfd note text"): one line with the hour and the place below what is written there already.
-- true, or false where the page of the day has no room for it: then nothing is written, and nothing is cut off.
WFD.MAX_DAY_NOTE = 2000          -- letters, as many as the window of the note takes
function WFD:Letters(s) return (select(2, s:gsub("[^\128-\191]", ""))) end
function WFD:AddDayNote(text)
    text = self:PlainLine(text)
    if text == "" then return false end
    local C, idx = self.C, self:DayIndex()
    local zone = self.zoneName
    local line = date("%H:%M") .. (zone and zone ~= "" and (", " .. zone) or "") .. ": " .. text
    local was = C.dayNotes and C.dayNotes[idx] or ""
    local all = was:find("%S") and (was:gsub("%s+$", "") .. "\n" .. line) or line
    if self:Letters(all) > self.MAX_DAY_NOTE then return false, line end
    self:Day()          -- (the note needs its page)
    C.dayNotes = C.dayNotes or {}
    C.dayNotes[idx] = all
    self:Touch()
    return true, line
end

-- "/wfd note": with text a quick note, without it the window with the notes of today
function WFD:NoteCommand(text)
    local p = "|cffffd100WoW Forever Diary:|r "
    if self.demo then print(p .. L["Leave demo mode first."]) return end
    if self.paused or not self.C then print(p .. L["Type /reload to finish."]) return end
    if not text:find("%S") then
        -- (a moment later: the Enter that sent the command does not belong into the window)
        C_Timer.After(0, function() self.UI:EditDayNote(self:DayIndex()) end)
        return
    end
    local ok, line = self:AddDayNote(text)
    if ok then
        print(p .. format(L["Noted: %s"], line))
        if self.UI.inShell and self.UI.holder and self.UI.holder:IsShown() then self.UI:Reflow() end
    elseif line then
        print(p .. format(L["The notes of today are full (%d letters). Not noted: %s"], self.MAX_DAY_NOTE, line))
    end
end

function WFD:ItemName(link)
    return link and link:match("%[(.+)%]") or "?"
end

function WFD:DurationText(sec)
    sec = floor(sec or 0)
    local h, m = floor(sec / 3600), floor((sec % 3600) / 60)
    if h > 0 then return format(L["%dh %02dm"], h, m) end
    return format(L["%dm"], m)
end

-- Converts a Blizzard format string (e.g. "You receive loot: %s.") into a match pattern.
function WFD:Pattern(gs)
    if not gs then return nil end
    gs = gs:gsub("%%(%d)%$([sd])", "%%%2")   -- positional args (%1$s) as used by some locales
    local p = gs:gsub("([%(%)%.%[%]%+%-%*%?%^%$])", "%%%1")
    p = p:gsub("%%s", "(.-)")
    p = p:gsub("%%d", "(%%d+)")
    return "^" .. p .. "$"
end

-- Deletes the diary put aside for good (asked first, Settings)
function WFD:DropPrevious()
    if self.demo or not WFDiaryChar then return end
    WFDiaryChar.previous = nil
end

-- Swaps the diary with the one put aside (an earlier character of the same name, or the diary
-- replaced by a moving code); the current one is put aside in turn, so the swap can be undone.
function WFD:RestorePrevious()
    if self.demo then
        print("|cffffd100WoW Forever Diary:|r " .. L["Leave demo mode first."])
        return
    end
    local cur = WFDiaryChar
    local old = cur and cur.previous
    if type(old) ~= "table" or not old.born then
        print("|cffffd100WoW Forever Diary:|r " .. L["No diary has been put aside."])
        return
    end
    cur.previous = nil
    old.previous = cur.born and cur or nil
    -- it belongs to this character now, or it would be put aside again at the next login
    old.guid = UnitGUID("player") or old.guid
    WFDiaryChar = old
    self.paused = true          -- nothing more is written into the diary that was just put aside
    print("|cffffd100WoW Forever Diary:|r " .. L["The diary put aside is back. The interface is reloaded."])
    self:Reload()
end

-- Reloads the interface. Some game clients refuse ReloadUI() from an addon: then a dialog with a secure button
-- of the game does it (UI:AskReload), and failing that the player is told to type /reload.
function WFD:Reload(text)
    if self.UI and self.UI.AskReload then
        self.UI:AskReload(text)
        return
    end
    if not pcall(ReloadUI) then print("|cffffd100WoW Forever Diary:|r " .. L["Type /reload to finish."]) end
end

-- Brings back the copy made before the last update. The diary as it is now is put aside (/wfd restore undoes it).
function WFD:RestoreBackup()
    if self.demo then
        print("|cffffd100WoW Forever Diary:|r " .. L["Leave demo mode first."])
        return
    end
    local cur = WFDiaryChar
    local b = cur and cur.backup
    if type(b) ~= "table" or type(b.data) ~= "table" or not b.data.born then
        print("|cffffd100WoW Forever Diary:|r " .. L["There is no copy from before an update."])
        return
    end
    local old = b.data
    cur.backup, cur.previous = nil, nil
    old.previous = cur
    old.guid = UnitGUID("player") or old.guid
    -- the next login should not take the old version number for a reason to copy again
    WFDiaryChar = old
    self.paused = true
    print("|cffffd100WoW Forever Diary:|r " .. format(L["The copy from before the update to version %s is back. The interface is reloaded."], WFD.version))
    self:Reload()
end

------------------------------------------------------------------------
-- Slash commands
------------------------------------------------------------------------
SLASH_WOWFOREVERDIARY1 = "/wfd"
SLASH_WOWFOREVERDIARY2 = "/tagebuch"
SLASH_WOWFOREVERDIARY3 = "/diary"
SlashCmdList["WOWFOREVERDIARY"] = function(msg)
    msg = strtrim(msg or "")
    if not WFD.ready then return end
    -- a note keeps its capitals: it is taken before the command is made small
    local word, rest = msg:match("^(%S+)%s*(.*)$")
    word = word and strlower(word)
    if word == "note" or word == "notiz" then return WFD:NoteCommand(rest) end
    msg = strlower(msg)
    if msg == "" or msg == "show" then
        WFD.UI:Toggle()
    elseif msg == "demo" then
        WFD:ToggleDemo()
    elseif msg == "shot" then
        WFD.S.screenshots = not WFD.S.screenshots
        print("|cffffd100WoW Forever Diary:|r " .. (WFD.S.screenshots and L["Screenshots at milestones: on"] or L["Screenshots at milestones: off"]))
    elseif msg == "photo" or msg == "foto" then
        WFD:Photo()
    elseif msg == "minimap" then
        WFD.S.minimap = not WFD.S.minimap
        WFD.UI:UpdateMinimapButton()
    elseif msg == "blocked" or msg == "geblockt" then
        local list = WFD.S.blocked or {}
        if #list == 0 then print("|cffffd100WoW Forever Diary:|r -") end
        for _, b in ipairs(list) do
            print("|cffffd100WoW Forever Diary:|r " .. date("%d.%m. %H:%M:%S", b.t) .. "  " .. tostring(b.event) .. "  " .. tostring(b.addon) .. "  " .. b.fn)
        end
    elseif msg == "errors" or msg == "fehler" then
        WFD:ShowErrors()
    elseif msg == "errors clear" or msg == "fehler leeren" then
        WFD:ShowErrors(true)
    elseif msg == "perf on" then
        WFD:PerfStart()
        print("|cffffd100WoW Forever Diary:|r " .. L["Performance measuring is on, read it with /wfd perf"])
    elseif msg == "perf off" then
        WFD:PerfStop()
    elseif msg == "perf" then
        WFD:PerfReport()
    elseif msg == "recap" or msg == "woche" then
        WFD.UI:ShowRecap(true)
    elseif msg == "memory" or msg == "erinnerung" then
        WFD.UI:ShowMemory(true)
    elseif msg == "companion" and WFD.UI.ShowCompanion then
        WFD.UI:ShowCompanion()
    elseif msg == "export" and WFD.UI.ShowMovingExport then
        WFD.UI:ShowMovingExport()
    elseif msg == "import" and WFD.UI.ShowMovingImport then
        WFD.UI:ShowMovingImport()
    elseif msg == "killdebug" and WFD.KillDebug then
        WFD:KillDebug()
    elseif msg == "layoutcheck small" and WFD.UI.LayoutCheckAll then
        WFD.UI:LayoutCheckAll(true)
    elseif msg == "layoutcheck all" and WFD.UI.LayoutCheckAll then
        WFD.UI:LayoutCheckAll()
    elseif msg == "layoutcheck book" and WFD.UI.LayoutCheckAll then
        WFD.UI:LayoutCheckAll(false, { "codex", "parchment" })
    elseif msg == "layoutcheck large" and WFD.UI.LayoutCheckAll then
        WFD.UI:LayoutCheckAll(false, { "codex", "parchment" }, { 1.75, 2 })
    elseif msg == "tour all" and WFD.UI.TourAll then
        WFD.UI:TourAll()
    elseif msg == "paint" and WFD.UI.PaintReport then
        WFD.UI:PaintReport()
    elseif msg == "questcheck" and WFD.QuestReport then
        WFD:QuestReport()
    elseif msg == "repcheck" and WFD.RepReport then
        WFD:RepReport()
    elseif msg == "mapcheck" and WFD.MapReport then
        WFD:MapReport()
    elseif msg == "pages" and WFD.UI.PagesReport then
        WFD.UI:PagesReport()
    elseif msg == "layoutcheck" and WFD.UI.LayoutCheck then
        WFD.UI:LayoutCheck()
    elseif msg == "tour" and WFD.UI.Tour then
        WFD.UI:Tour()
    elseif msg == "idtest" and WFD.IdTest then
        WFD:IdTest()
    elseif msg == "cleanup" or msg == "cleanup yes" then
        local doIt = msg == "cleanup yes"
        local n, list = WFD:CleanCompanions(doIt)
        local p = "|cffffd100WoW Forever Diary:|r "
        if n == 0 then print(p .. L["No companions to remove."])
        elseif doIt then print(p .. format(L["%d companions removed."], n))
        else
            print(p .. format(L["%d companions would be removed (strangers from battlegrounds): %s"], n,
                table.concat(list, ", ", 1, math.min(#list, 15)) .. (#list > 15 and ", ..." or "")))
            print(p .. L["Type /wfd cleanup yes to remove them."])
        end
    elseif msg == "restore" then
        WFD:RestorePrevious()
    elseif msg == "resettoast" then
        WFD.UI:ResetToastPlace()
        print("|cffffd100WoW Forever Diary:|r " .. L["The notes are back at the top of the screen."])
    elseif msg == "restore backup" or msg == "backup" then
        WFD:RestoreBackup()
    elseif msg == "help" or msg == strlower(L["Help"]) then
        -- (L["open the look back at the week"] L["find strangers from battlegrounds among the companions"]
        -- L["list what the game blocked"] L["list the commands in the chat"])
        for _, h in ipairs({ { "/wfd", "open or close the diary" }, { "/wfd demo", "explore with invented data" },
            { "/wfd note", "add a line to the notes of today, without text open them" },
            { "/wfd photo", "take a picture without the interface and without names" },
            { "/wfd shot", "screenshots on or off" }, { "/wfd minimap", "minimap button on or off" },
            { "/wfd export", "moving code of this character" }, { "/wfd import", "read a moving code" },
            { "/wfd companion", "show or hide the companion" },
            { "/wfd memory", "show today's memory again" }, { "/wfd restore", "bring back the diary put aside" },
            { "/wfd backup", "bring back the copy from before the last update" },
            { "/wfd resettoast", "put the notes back at the top of the screen" },
            { "/wfd recap", "open the look back at the week" },
            { "/wfd cleanup", "find strangers from battlegrounds among the companions" },
            { "/wfd blocked", "list what the game blocked" },
            { "/wfd help", "list the commands in the chat" },
            { "/wfd bestiary", "open a part: today, bestiary, honour, ledger, atlas, settings ... or a day number" } }) do
            print("|cffffd100" .. h[1] .. "|r - " .. L[h[2]])
        end
    elseif WFD.UI:OpenPart(msg) then
        -- "/wfd bestiary", "/wfd 12": the book opens at that part or day
    else
        -- an unknown word: the window opens with a note that leads to the help
        local UI = WFD.UI
        UI:OpenShell()
        UI:Notice(format(L["The diary does not know \"%s\"."], msg), function() UI.Router.Go({ view = "help" }) end, L["Help"])
    end
end
