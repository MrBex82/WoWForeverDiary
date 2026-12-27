-- What the parts of the diary need beyond their views: which parts are empty and their figures, the chapters,
-- the order and cards of the albums, the treasures, the collection overview, the times behind the chronicle and
-- the cards written as reports. Each section was a file of its own and keeps its own locals (do ... end).

------------------------------------------------------------------------
-- PagesToday
------------------------------------------------------------------------
do
-- Which parts are still empty, and the figure of each part (Start, the register and the group overviews show them).
local ADDON, WFD = ...
local UI = WFD.UI

------------------------------------------------------------------------
-- Parts with nothing in them yet: dimmed in the contents and on the overview pages
------------------------------------------------------------------------
local EMPTY = {
    milestones = function(C) return #(C.events or {}) == 0 end,
    firsts = function(C) return next(C.firsts or {}) == nil end,
    deeds = function(C) for _, e in ipairs(C.deeds or {}) do if WFD:IsDeed(e) then return false end end return true end,
    stories = function(C) return #WFD:QuestStories(C) == 0 end,
    gallery = function(C)
        for _, ev in ipairs(C.events or {}) do if ev.gear and next(ev.gear) then return false end end
        return true
    end,
    runs = function(C) return #(C.runs or {}) == 0 end,
    gathering = function(C) return next(C.gather or {}) == nil end,
    bestiary = function(C) return next(C.mobs or {}) == nil and next(C.sighted or {}) == nil end,
    nemesis = function(C) return next(C.nemesis or {}) == nil end,
    fates = function() return #WFD:Fates() == 0 end,
    fishbook = function(C) return next(C.catch or {}) == nil end,
    companions = function(C) return next(C.companions or {}) == nil and next(C.traders or {}) == nil end,
    capsule = function(C) return #(C.capsules or {}) == 0 end,
    stable = function(C) return next(C.mounts or {}) == nil end,
    standing = function(C) return next(C.rep or {}) == nil end,
    library = function() return #WFD:Library() == 0 end,
}
function UI.IsEmptyPart(key)
    local fn, C = EMPTY[key], WFD.C
    if not fn or not C then return false end
    local ok, v = pcall(fn, C)
    return ok and v == true
end

------------------------------------------------------------------------
-- The facing page of a group overview: one figure for each part, "at a glance"
------------------------------------------------------------------------
local function countOf(t)
    local n = 0
    for _ in pairs(t or {}) do n = n + 1 end
    return n
end
-- the figure of a part, or nil when it has none (then it gets no box)
local STAT = {
    tasks = function() local _, n = WFD:ChallengeStats() return n end,
    honour = function() local _, sum = WFD:HonourState() return sum.tiers .. "/" .. sum.totalTiers end,
    -- (the moments the part really shows: the contents said 84, the page 74)
    milestones = function(C)
        local n = 0
        for _, ev in ipairs(C.events or {}) do if UI.SEAL[ev.k] and (ev.k ~= "challenge" or ev.all) then n = n + 1 end end
        return n
    end,
    firsts = function(C) return countOf(C.firsts) .. "/" .. #(WFD.FIRSTS or {}) end,
    deeds = function(C) local n = 0 for _, e in ipairs(C.deeds or {}) do if WFD:IsDeed(e) then n = n + 1 end end return n end,
    stories = function(C) return #WFD:QuestStories(C) end,
    levels = function() return WFD:LevelAt(time()) end,
    atlas = function() local _, v, t = WFD:AtlasState() if (t or 0) > 0 then return v .. "/" .. t end end,
    landmarks = function() local _, f, t = WFD:LandmarkState() if (t or 0) > 0 then return f .. "/" .. t end end,
    gathering = function(C) local n = 0 for _, list in pairs(C.gather or {}) do n = n + #list end return n end,
    runs = function(C) return #(C.runs or {}) end,
    bestiary = function(C) local n = 0 for _, m in pairs(C.mobs or {}) do if (m.kills or 0) > 0 then n = n + 1 end end return n end,
    fates = function() return #WFD:Fates() end,
    nemesis = function(C) return countOf(C.nemesis) end,
    fishbook = function() return WFD:CatchSummary().species end,
    -- (people only, not the plaques and objects spoken to: the overview said 154, the part 149; 8.12.)
    people = function(C) local n = 0 for _, e in pairs(C.npcs or {}) do if not e.obj then n = n + 1 end end return n end,
    companions = function(C) return countOf(C.companions) end,
    stable = function(C) return countOf(C.mounts) end,
    standing = function(C) return countOf(C.rep) end,
    -- (with the coins of the game, as on the pages of the ledger; play test 8.12.)
    ledger = function() local t = WFD:Totals() local n = t.income - t.spend return (n < 0 and "-" or "") .. UI.CoinIcons(n, 14) end,
    family = function() return #WFD:Family() end,
    capsule = function(C) return #(C.capsules or {}) end,
    library = function() return #WFD:Library() end,
}

-- the figure of a part (nil when it has none), for Start and the register of the travel desk
function UI.PartStat(key)
    local fn = STAT[key]
    if not fn or not WFD.C then return nil end
    local ok, v = pcall(fn, WFD.C)
    if ok then return v end
end
end

------------------------------------------------------------------------
-- PagesDiary
------------------------------------------------------------------------
do
-- The chapters of the diary, and writing your own thoughts into a day.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local format = string.format

------------------------------------------------------------------------
-- Chapters
------------------------------------------------------------------------
local ROMAN = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV", "XV",
    "XVI", "XVII", "XVIII", "XIX", "XX" }
local function roman(n) return ROMAN[n] or tostring(n) end

local TITLES = {
    { s = "Arrival in %s", case = "in" }, { s = "The roads of %s", case = "in" }, { s = "Under the skies of %s", case = "over" },
    { s = "Shadows over %s", case = "over" }, { s = "Days in %s", case = "in" },
}

function UI.Chapters()
    local C = WFD.C
    local list, cur = {}, nil
    for day = 1, WFD:NumDays() do
        local d = C.days[day]
        if d then
            local zone = WFD:MainZone(d) or (cur and cur.zone) or C.startZone or "?"
            if not cur or zone ~= cur.zone then
                cur = { zone = zone, days = {} }
                list[#list + 1] = cur
            end
            cur.days[#cur.days + 1] = day
        end
    end
    local seen = {}
    for i, ch in ipairs(list) do
        ch.roman = roman(i)
        if i == 1 then
            ch.title = format(L["Awakening in %s"], WFD:Place(ch.zone, "in"))
        elseif seen[ch.zone] then
            ch.title = format(L["Return to %s"], WFD:Place(ch.zone, "to"))
        else
            local tpl = TITLES[((i - 2) % #TITLES) + 1]
            ch.title = format(L[tpl.s], WFD:Place(ch.zone, tpl.case))
        end
        seen[ch.zone] = true
        local d1, d2 = ch.days[1], ch.days[#ch.days]
        local l1 = WFD:LevelAt(WFD:DayTime(d1) - 43200)
        local l2 = WFD:LevelAt(WFD:DayTime(d2) + 43200)
        local lv = (l1 == l2) and format(L["Level %d"], l1) or format(L["Level %d-%d"], l1, l2)
        local dy = (d1 == d2) and format(L["Day %d"], d1) or format(L["Days %d-%d"], d1, d2)
        ch.sub = lv .. ", " .. dy
    end
    return list
end

-- (the days are read on the travel desk now: UI/Views/Diary.lua)

------------------------------------------------------------------------
-- Writing your own thoughts into a day
------------------------------------------------------------------------
function UI:EditDayNote(day)
    local C = WFD.C
    local was = C.dayNotes and C.dayNotes[day] or ""
    UI:Ask({
        title = WFD:LongDate(day), text = L["My own thoughts:"], ok = L["Save"],
        input = { value = was, lines = 8, max = math.max(WFD.MAX_DAY_NOTE, WFD:Letters(was)) },
        onOk = function(text)
            -- (a quick note written while the window was open is kept: it stands below)
            local now = C.dayNotes and C.dayNotes[day] or ""
            local old = was:gsub("%s+$", "")          -- (the quick note takes away empty lines at the end)
            if now ~= was and #now > #old and now:sub(1, #old) == old then
                text = ((text or "") .. "\n" .. now:sub(#old + 1):gsub("^\n", "")):gsub("^%s+", "")
            end
            C.dayNotes = C.dayNotes or {}
            C.dayNotes[day] = (text and text:find("%S")) and text or nil
            UI:Reflow()
        end,
    })
end
end

------------------------------------------------------------------------
-- PagesAppendix
------------------------------------------------------------------------
do
-- What the bestiary and the people need on the travel desk: the order of the album, the trading card of a
-- creature, the roles of people.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local col4 = UI.col4
local max, format = math.max, string.format

-- (the milestones are a view of the travel desk now: UI/Views/Chronicle.lua)

-- (the maps of the regions are the world map of the travel desk now: UI/Views/World.lua)

------------------------------------------------------------------------
-- Bestiary as a collector's album: every creature is a trading card
------------------------------------------------------------------------
local function levelText(m)
    if not m.level then return "?" end
    if m.level == -1 then return "??" end
    return tostring(m.level)
end

local RARITY = {
    normal = { border = { 0.62, 0.58, 0.52, 1 }, bg1 = { 0.12, 0.10, 0.08, 1 }, bg2 = { 0.30, 0.26, 0.21, 1 } },
    elite  = { border = { 1.00, 0.80, 0.32, 1 }, bg1 = { 0.16, 0.10, 0.03, 1 }, bg2 = { 0.42, 0.30, 0.10, 1 } },
    rare   = { border = { 0.72, 0.84, 1.00, 1 }, bg1 = { 0.06, 0.09, 0.18, 1 }, bg2 = { 0.22, 0.30, 0.48, 1 } },
    boss   = { border = { 0.95, 0.30, 0.16, 1 }, bg1 = { 0.16, 0.03, 0.02, 1 }, bg2 = { 0.48, 0.10, 0.06, 1 } },
}
local function rarityOf(m)
    if m.boss then return "boss" end
    if m.rare or m.cls == "rare" or m.cls == "rareelite" then return "rare" end
    if m.cls == "elite" then return "elite" end
    return "normal"
end
UI.RarityOf, UI.LevelText = rarityOf, levelText
local RARITY_TAG = { elite = "Elite", rare = "Rare", boss = "Boss" }
local SKULL = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull"

local TIERS = {           -- collector ranks of the bestiary (also shown on the collection page)
    { 10, "Bronze", { 0.70, 0.42, 0.20, 1 } }, { 25, "Silver", { 0.70, 0.72, 0.76, 1 } },
    { 50, "Gold", { 0.92, 0.72, 0.22, 1 } }, { 100, "Mithril", { 0.45, 0.70, 0.85, 1 } },
    { 200, "Legend", { 0.62, 0.22, 0.70, 1 } },
}
UI.BESTIARY_TIERS = TIERS
local CARD_W, CARD_H = 108, 136

-- collection order: first kill first, numbered like an album
local function collection()
    local arr = {}
    for id, m in pairs(WFD.C.mobs) do arr[#arr + 1] = { id = id, m = m } end
    table.sort(arr, function(a, b)
        if (a.m.first or 0) ~= (b.m.first or 0) then return (a.m.first or 0) < (b.m.first or 0) end
        return (a.m.name or "") < (b.m.name or "")
    end)
    for i, e in ipairs(arr) do e.num = i end
    return arr
end

-- every footstep on a map, all days added up. Days gone by do not change any more,
-- so their sum is kept for the session; only today is added each time.

-- (the album is a view of the travel desk now: UI/Views/Albums.lua; the hunting grounds are a layer of the
-- world map: UI/Views/World.lua)

-- for the album on the travel desk: the creatures in album order
UI.BestiaryCollection = collection

-- Where a long word may be broken: between syllables, as Latin writing does it - before a single consonant
-- between vowels, and before the letters a syllable can start with ("Wald-schreiter", "Mondpirscher-patriarch").
-- Returns the byte positions a break may come before, or an empty list for other scripts.
local VOWEL = {}
for _, v in ipairs({ "a", "e", "i", "o", "u", "y", "ä", "ö", "ü", "é", "è", "ê", "à", "á", "â", "ã", "í", "ó", "ô", "õ", "ú" }) do
    VOWEL[v] = true
end
local ONSET = {}
for _, o in ipairs({ "schr", "schl", "schw", "schm", "schn", "sch", "spr", "str", "chr", "ch", "ck", "ph", "th",
    "pf", "qu", "st", "sp", "br", "bl", "cr", "cl", "dr", "fr", "fl", "gr", "gl", "kr", "kl", "pr", "pl", "tr", "zw" }) do
    ONSET[o] = true
end
local function syllableBreaks(word)
    local chars, at = {}, {}
    for pos, ch in word:gmatch("()([%z\1-\127\194-\244][\128-\191]*)") do
        chars[#chars + 1] = ch:lower()
        at[#at + 1] = pos
    end
    local out, i = {}, 2
    while i < #chars do
        if not VOWEL[chars[i]] and VOWEL[chars[i - 1]] then
            local e = i
            while e < #chars and not VOWEL[chars[e + 1]] do e = e + 1 end
            -- (up to eight consonants in a row: German compounds such as "Matsch-schnapper" have "tschschn")
            if e < #chars and e - i <= 7 then
                local cut = e                      -- before the last consonant ...
                for len = math.min(4, e - i + 1), 2, -1 do
                    if ONSET[table.concat(chars, "", e - len + 1, e)] then cut = e - len + 1 break end
                end
                if cut > 2 and #chars - cut >= 2 then out[#out + 1] = at[cut] end
            end
            i = e + 1
        else
            i = i + 1
        end
    end
    -- the scripts this does not know (Cyrillic, Hangul ...): no breaks offered
    for _, ch in ipairs(chars) do if #ch > 1 and not VOWEL[ch] and not ch:find("^[\195]") then return {} end end
    return out
end

-- the name on the plate of a card: two lines at most, a smaller size before anything is cut, and a word
-- too long for one line broken at its hyphen, else between two syllables near its middle
-- (the card grows with the writing, see Fit: the room for the name with it)
local NAME_W = CARD_W - 20
-- (w: the width for the name before growing, lines: how many lines it may take; by default those of this card)
local function fitName(fs, text, k, w, lines)
    local NAME_W = (w or NAME_W) * (k or 1)
    lines = lines or 2
    -- (the writing of the name grows with the card, and may go below the smallest size of the book: a name of
    -- three words keeps both its lines rather than being cut; a list that keeps its cards smaller than the
    -- writing, so that three fit a row, makes their names smaller with them)
    local shrink = math.min(1, (k or 1) / UI.FK())
    local function px(s) return math.max(8, math.floor(s * (UI.FONT_SCALE or 1) * shrink + 0.5)) end
    local function fits(s, t)
        for w in t:gmatch("[^%s]+") do
            if UI.MeasureWidth(w, px(s), UI.FONT) > NAME_W then return false end
        end
        return UI.Measure(t, px(s), NAME_W, 0, UI.FONT) <= px(s) * (lines + 0.7)
    end
    local function set(s, t)
        fs:SetFont(UI.FONT, px(s), "")
        fs:SetText(t)
    end
    for s = 11, 8, -1 do
        if fits(s, text) then return set(s, text) end
    end
    local long, lw = nil, 0
    for w in text:gmatch("[^%s]+") do
        local ww = UI.MeasureWidth(w, px(8), UI.FONT)
        if ww > lw then long, lw = w, ww end
    end
    if not long then return set(8, text) end
    local a, b = long:match("^(.+%-)(.+)$")
    if not a then
        -- the syllable break after which both halves fit their line, the nearest the middle; failing that,
        -- the one that leaves the longer half shortest
        local best, bestD
        for _, pos in ipairs(syllableBreaks(long)) do
            local wa = UI.MeasureWidth(long:sub(1, pos - 1) .. "-", px(8), UI.FONT)
            local wb = UI.MeasureWidth(long:sub(pos), px(8), UI.FONT)
            local both = wa <= NAME_W and wb <= NAME_W
            local d = both and math.abs(pos - #long / 2) or (1000 + max(wa, wb))
            if not bestD or d < bestD then best, bestD = pos, d end
        end
        if best then a, b = long:sub(1, best - 1) .. "-", long:sub(best) end
    end
    if not a then
        local mid = math.floor(#long / 2)
        while mid > 1 and long:byte(mid + 1) and long:byte(mid + 1) >= 128 and long:byte(mid + 1) < 192 do mid = mid - 1 end
        a, b = long:sub(1, mid) .. "-", long:sub(mid + 1)
    end
    local i = text:find(long, 1, true)
    text = text:sub(1, i - 1) .. a .. "\n" .. b .. text:sub(i + #long)
    for s = 11, 8, -1 do
        if fits(s, text) or s == 8 then return set(s, text) end
    end
end

-- one trading card, built once per pool slot
local function newCard(parent)
    local f = UI.Frame(parent, CARD_W, CARD_H, "Button")
    f.shadow = f:CreateTexture(nil, "BACKGROUND", nil, -7)
    f.shadow:SetTexture(UI.WHITE)
    f.shadow:SetVertexColor(0, 0, 0, 0.35)
    f.shadow:SetPoint("TOPLEFT", 3, -4)
    f.shadow:SetPoint("BOTTOMRIGHT", 3, -4)
    f.bg = f:CreateTexture(nil, "BACKGROUND", nil, -6)
    f.bg:SetPoint("TOPLEFT", 3, -3)
    f.bg:SetPoint("BOTTOMRIGHT", -3, 3)
    f.edge = UI.Frame(f)
    f.edge:SetAllPoints()
    f.window = UI.Frame(f, CARD_W - 16, 78)
    f.window:SetPoint("TOP", 0, -18)
    UI.Backdrop(f.window, nil, 1, 0, { 0, 0, 0, 0.35 }, { 0, 0, 0, 0.8 })
    f.model = CreateFrame("PlayerModel", nil, f.window)
    f.model:SetPoint("TOPLEFT", 1, -1)
    f.model:SetPoint("BOTTOMRIGHT", -1, 1)
    f.num = UI.Text(f, 10, { 1, 0.92, 0.75, 1 }, "LEFT", UI.FONT, true)
    f.num:SetPoint("TOPLEFT", 7, -5)
    f.lvl = UI.Text(f, 10, { 1, 0.92, 0.75, 1 }, "RIGHT", UI.FONT, true)
    f.lvl:SetPoint("TOPRIGHT", -7, -5)
    f.plate = f:CreateTexture(nil, "ARTWORK", nil, 1)
    f.plate:SetTexture(UI.WHITE)
    f.plate:SetVertexColor(0.16, 0.12, 0.08, 1)
    f.plate:SetPoint("TOPLEFT", 6, -100)
    f.plate:SetPoint("BOTTOMRIGHT", -6, 6)
    f.name = UI.Text(f, 10, { 0.96, 0.90, 0.78, 1 }, "CENTER", UI.FONT)
    f.name:SetPoint("TOPLEFT", f.plate, "TOPLEFT", 3, -2)
    f.name:SetPoint("BOTTOMRIGHT", f.plate, "BOTTOMRIGHT", -3, 2)
    f.name:SetJustifyV("MIDDLE")
    if f.name.SetMaxLines then f.name:SetMaxLines(2) end
    -- how many were slain: a small badge inside the lower corner of the picture (across its edge it would
    -- cover the name plate)
    f.badge = UI.CountBadge(f, 20)
    f.badge:SetPoint("BOTTOMRIGHT", f.window, "BOTTOMRIGHT", -3, 3)
    f.badge:SetFrameLevel(f:GetFrameLevel() + 4)
    f.new = UI.Text(f, 10, { 1, 0.95, 0.6, 1 }, "CENTER", UI.HEAD, true)
    f.new:SetPoint("TOPRIGHT", f.window, "TOPRIGHT", -2, -2)
    -- the rarity: a word at the top and a diamond in each corner
    f.tag = UI.Text(f, 8, { 1, 1, 1, 1 }, "CENTER", UI.HEAD, true)
    f.tag:SetPoint("TOP", 0, -5)
    f.corners = {}
    for i, pt in ipairs({ { "TOPLEFT", 4, -4 }, { "TOPRIGHT", -4, -4 }, { "BOTTOMLEFT", 4, 4 }, { "BOTTOMRIGHT", -4, 4 } }) do
        local d = UI.Diamond(f, 9, { 1, 1, 1, 1 }, "OVERLAY", 2)
        d:SetPoint("CENTER", f, pt[1], pt[2], pt[3])
        f.corners[i] = d
    end
    f.over = CreateFrame("Frame", nil, f.window)
    f.over:SetAllPoints()
    f.over:SetFrameLevel(f.model:GetFrameLevel() + 3)
    -- a connoisseur's card: gold rim and a seal of gold wax on the picture
    f.rim = UI.Frame(f.over)
    f.rim:SetPoint("TOPLEFT", -2, 2)
    f.rim:SetPoint("BOTTOMRIGHT", 2, -2)
    UI.Backdrop(f.rim, "tooltip", 8, 2, { 0, 0, 0, 0 }, { 1, 0.82, 0.30, 1 })
    -- (in the lower left corner, the count badge has the lower right one. A word stood here before: it ran under the
    -- badge, in some languages at every size. What the seal means is said in the tooltip)
    f.master = UI.WaxSeal(f.over, 20, { 0.80, 0.58, 0.16 }, { 1, 0.95, 0.72, 0.95 })
    f.master:SetPoint("BOTTOMLEFT", 3, 3)
    -- this one has killed you
    f.skull = f.over:CreateTexture(nil, "OVERLAY")
    f.skull:SetTexture(SKULL)
    f.skull:SetSize(14, 14)
    f.skull:SetPoint("TOPLEFT", 3, -3)
    -- rare creatures and bosses are "shiny": light sweeps over the picture and stars twinkle
    f.shiny = UI.Shiny(f.window)
    -- the "new" mark and the count stay above the picture
    f.new:SetParent(f.over)
    f.badge:SetFrameLevel(f.over:GetFrameLevel() + 2)
    f.sil = UI.Text(f.window, 34, { 0.55, 0.45, 0.30, 0.55 }, "CENTER", UI.HEAD)
    f.sil:SetPoint("CENTER", 0, 0)
    f.sil:SetText("?")
    f.silNote = UI.Text(f.window, 9, { 0.85, 0.74, 0.52, 1 }, "CENTER", UI.FONT, true)
    f.silNote:SetPoint("TOP", 0, -5)
    f.silNote:SetText(L["No portrait"])
    f.silNote:Hide()
    f.q = UI.Text(f, 40, { 0.55, 0.45, 0.30, 0.6 }, "CENTER", UI.HEAD)
    f.q:SetPoint("CENTER", 0, 8)
    f.qsub = UI.Text(f, 10, { 0.88, 0.76, 0.54, 1 }, "CENTER", UI.FONT, true)
    f.qsub:SetPoint("BOTTOM", 0, 14)
    f.hl = f:CreateTexture(nil, "OVERLAY")
    f.hl:SetTexture(UI.WHITE)
    f.hl:SetVertexColor(1, 0.9, 0.6, 0.12)
    f.hl:SetAllPoints()
    f.hl:Hide()
    local function lift(self, up)
        if (self.lifted and true or false) == up or not self.AdjustPointsOffset then return end
        self.lifted = up or nil
        pcall(self.AdjustPointsOffset, self, 0, up and 3 or -3)
        self.shadow:SetVertexColor(0, 0, 0, up and 0.55 or 0.35)
    end
    f:SetScript("OnEnter", function(self)
        if not self.entry then
            local fill = self.spot
            if not fill then return end
            self.hl:Show()
            UI.Kit.TipOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L["Not yet discovered"], 1, 0.86, 0.5)
            GameTooltip:AddLine(format(L["I have been %s of this area least of all. Something may still be waiting there."],
                L[fill.dir]), 0.9, 0.9, 0.9, true)
            GameTooltip:AddLine(L["Click to set a marker on the map."], 0.5, 0.8, 1)
            GameTooltip:Show()
            return
        end
        self.hl:Show()
        if self.entry.hint then
            local h = self.entry.h
            UI.Kit.TipOwner(self, "ANCHOR_RIGHT")
            if self.entry.sighted then
                GameTooltip:SetText(L["Sighted, not yet slain"], 1, 0.86, 0.5)
                if h.n then GameTooltip:AddLine(h.n, 1, 1, 1) end
            else
                GameTooltip:SetText(L["Not yet discovered"], 1, 0.86, 0.5)
            end
            local where = self.entry.zone
            local dir = WFD:Direction(h.x, h.y)
            if dir then where = where .. ", " .. L[dir] end
            GameTooltip:AddLine(where, 0.9, 0.9, 0.9, true)
            if h.lv then GameTooltip:AddLine(format(L["Level %s"], h.lv == -1 and "??" or tostring(h.lv)), 0.8, 0.8, 0.8) end
            local kind = (h.boss and L["Boss"]) or (h.rare and L["Rare"]) or ((h.cls == "elite" or h.cls == "rareelite") and L["Elite"])
            if kind then GameTooltip:AddLine(kind, 1, 0.75, 0.3) end
            if h.who then GameTooltip:AddLine(format(L["Known to %s"], h.who), 0.6, 0.75, 1) end
            if h.m and h.x then
                GameTooltip:AddLine(L["Click to set a marker on the map."], 0.5, 0.8, 1)
                GameTooltip:AddLine(L["Right-click for the map of this region."], 0.5, 0.8, 1)
            elseif h.m then
                GameTooltip:AddLine(L["Click for the map of this region."], 0.5, 0.8, 1)
            end
            GameTooltip:Show()
            return
        end
        local m = self.entry.m
        UI.Kit.TipOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(m.name or "?", 1, 0.86, 0.5)
        local kind = m.ctype and (m.fam and (m.ctype .. ", " .. m.fam) or m.ctype)
        if kind then GameTooltip:AddLine(kind, 0.75, 0.75, 0.75) end
        GameTooltip:AddLine(WFD:Quote(WFD:MarginNote(self.entry.id, m)), 0.95, 0.85, 0.65, true)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(WFD:Count("Slain %d times", m.kills), 0.9, 0.9, 0.9)
        local stage = WFD:MobStage(m)
        if stage == 2 then
            GameTooltip:AddLine(format(L["%d more and I am a connoisseur."], WFD.STAGE_MASTER - m.kills), 0.75, 0.65, 0.45, true)
        else
            GameTooltip:AddLine(L["Connoisseur of this kind"], 1, 0.82, 0.3)
        end
        if m.first then
            local day = WFD:DayIndex(m.first)
            local line = format(L["First slain on day %d"], day)
            local where = m.fz or m.zone
            if where then line = line .. ", " .. where end
            if m.fpl then line = line .. ", " .. format(L["at level %d"], m.fpl) end
            GameTooltip:AddLine(line, 0.7, 0.7, 0.7, true)
        end
        if m.best then GameTooltip:AddLine(L["Best loot"] .. ": " .. m.best, 0.7, 0.7, 0.7) end
        local nem = WFD.C.nemesis[m.name or ""]
        if nem and nem.n > 0 then
            GameTooltip:AddLine(nem.n == 1 and L["Got me once."] or WFD:Count("Got me %d times.", nem.n), 1, 0.35, 0.25)
        end
        GameTooltip:AddLine(L["Click for the wanted poster."], 0.5, 0.8, 1)
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave", function(self)
        self.hl:Hide()
        GameTooltip:Hide()
        lift(self, false)
    end)
    f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    f:HookScript("OnEnter", function(self) lift(self, true) end)
    f:SetScript("OnClick", function(self, button)
        if not self.entry then
            local fill = self.spot
            if fill then WFD:SetMapMarker(fill.map, fill.x, fill.y, self.zone) end
            return
        end
        if self.entry.hint then
            local h = self.entry.h
            if h.m and h.x and button ~= "RightButton" then
                -- only a creature you saw yourself is named; the others stay a secret
                WFD:SetMapMarker(h.m, h.x, h.y, (self.entry.sighted and h.n) or self.entry.zone)
            elseif h.m then
                UI:ShowMapOf(h.m)
            end
            return
        end
        UI:ShowCard("creature", self.entry.id)
    end)

    -- the card grows with the size of the writing (its writing grows, so its picture and plate grow with it;
    -- at 150 % a name of three words did not fit the plate any more)
    function f:Fit(k)
        -- (cards are used again: after another size of the writing was chosen their small texts take it too, else
        -- those made at 200 % lay over each other at 100 %)
        if self.fontK ~= UI.FONT_SCALE then
            self.fontK = UI.FONT_SCALE
            for _, t in ipairs({ { self.num, 10 }, { self.lvl, 10 }, { self.silNote, 9 }, { self.badge.text, 11 },
                { self.new, 10, UI.HEAD }, { self.sil, 34, UI.HEAD }, { self.q, 40, UI.HEAD },
                { self.qsub, 10 } }) do
                t[1]:SetFont(t[3] or UI.FONT, UI.FS(t[2]), "")
            end
        end
        if self.k == k then return end
        self.k = k
        self:SetSize(CARD_W * k, CARD_H * k)
        self.master:SetScale(k)
        self.window:SetSize((CARD_W - 16) * k, 78 * k)
        self.window:ClearAllPoints()
        self.window:SetPoint("TOP", 0, -18 * k)
        self.plate:ClearAllPoints()
        self.plate:SetPoint("TOPLEFT", 6, -100 * k)
        self.plate:SetPoint("BOTTOMRIGHT", -6, 6)
    end
    function f:SetEntry(e, fill, zone)
        self:Fit(UI.cardK or UI.FK())
        self.lifted = nil          -- the card was placed anew
        self.entry = e
        self.spot = (not e) and fill or false     -- false, not nil: the field must exist on the frame
        self.zone = zone
        local fillDir = self.spot and self.spot.dir
        if e and e.hint then
            -- a covered card: no name, no picture - only the level and where to look
            local h = e.h
            self.window:Hide()
            self.num:Hide()
            self.plate:Hide()
            self.name:Hide()
            self.badge:Hide()
            self.tag:SetText("")
            for _, d in ipairs(self.corners) do d:Hide() end
            self.shadow:Show()
            self.lvl:Show()
            self.lvl:SetText(h.lv and format(L["Lv %s"], h.lv == -1 and "??" or tostring(h.lv)) or "")
            self.q:Show()
            self.qsub:Show()
            local edge = (h.boss and { 0.75, 0.25, 0.15, 0.8 }) or (h.rare and { 0.45, 0.60, 0.95, 0.8 })
                or ((h.cls == "elite" or h.cls == "rareelite") and { 0.90, 0.70, 0.25, 0.8 }) or { 0.62, 0.48, 0.24, 0.7 }
            UI.Backdrop(self.edge, "tooltip", 12, 3, { 0, 0, 0, 0 }, edge)
            UI.Gradient(self.bg, "VERTICAL", { 0.06, 0.04, 0.03, 0.9 }, { 0.16, 0.11, 0.07, 0.9 })
            self.q:SetText("?")
            local dir = WFD:Direction(h.x, h.y)
            self.qsub:SetText(dir and L[dir] or "")
            UI.FitText(self.qsub, CARD_W - 12, 10, 8, UI.FONT)
            self.new:SetText("")
            self.model:ClearModel()
            self.modelId = nil
            self.silNote:Hide()
            return
        end
        local filled = e ~= nil
        self.window:SetShown(filled)
        self.num:SetShown(filled)
        self.lvl:SetShown(filled)
        self.plate:SetShown(filled)
        self.name:SetShown(filled)
        self.badge:SetShown(filled)
        self.q:SetShown(not filled)
        self.qsub:SetShown(not filled)
        self.shadow:SetShown(filled)
        if not filled then
            self.tag:SetText("")
            for _, d in ipairs(self.corners) do d:Hide() end
            UI.Backdrop(self.edge, "tooltip", 12, 3, { 0, 0, 0, 0 }, { 0.45, 0.32, 0.16, 0.45 })
            self.bg:SetTexture(UI.WHITE)
            self.bg:SetVertexColor(0.55, 0.42, 0.22, 0.10)
            self.q:SetText("?")
            self.qsub:SetText(fillDir and format(L["perhaps %s"], L[fillDir]) or L["not yet found"])
            UI.FitText(self.qsub, CARD_W - 12, 10, 8, UI.FONT)
            self.new:SetText("")
            self.model:ClearModel()
            self.modelId = nil
            self.silNote:Hide()
            return
        end
        local m = e.m
        local rk = rarityOf(m)
        local r = RARITY[rk]
        UI.Backdrop(self.edge, "tooltip", rk == "normal" and 12 or 14, 3, { 0, 0, 0, 0 }, r.border)
        UI.Gradient(self.bg, "VERTICAL", r.bg1, r.bg2)
        self.tag:SetText(RARITY_TAG[rk] and UI.Raise(L[RARITY_TAG[rk]]) or "")
        self.tag:SetTextColor(col4(r.border))
        for _, d in ipairs(self.corners) do
            d:SetShown(rk ~= "normal")
            d:SetVertexColor(col4(r.border))
        end
        local stage = WFD:MobStage(m)
        self.shiny:SetShiny(rk == "rare" or rk == "boss", r.border)
        self.rim:SetShown(stage == 3)
        self.master:SetShown(stage == 3)
        local nem = WFD.C.nemesis[m.name or ""]
        self.skull:SetShown(nem ~= nil and (nem.n or 0) > 0)
        self.num:SetText(format("#%03d", e.num))
        self.lvl:SetText(format(L["Lv %s"], levelText(m)))
        -- number left, rarity in the middle, level right: with large writing the number gives way to the rarity
        self.tag:SetFont(UI.HEAD, UI.FS(8), "")      -- a card is used again: back to the full size first
        self.tag:ClearAllPoints()
        self.tag:SetPoint("TOP", 0, -5)
        local half = self.tag:GetStringWidth() / 2
        if half > 0 then
            local mid = CARD_W / 2
            if 7 + self.num:GetStringWidth() + 3 > mid - half then self.num:SetText("") end
            if mid + half + 6 > CARD_W - 7 - self.lvl:GetStringWidth() then
                -- centred, the word would touch the level: it moves into the left corner, where the number was
                self.num:SetText("")
                self.tag:ClearAllPoints()
                self.tag:SetPoint("TOPLEFT", 7, -5)
                local room = CARD_W - 14 - self.lvl:GetStringWidth() - 6
                if half * 2 > room then UI.FitText(self.tag, room, 8, 6, UI.HEAD) end
                -- still too wide (the writing does not get smaller than it may): into the corner of the picture
                if self.tag:GetStringWidth() > room then
                    self.tag:ClearAllPoints()
                    self.tag:SetPoint("TOPLEFT", self.window, "TOPLEFT", 3, -2)
                end
            end
        end
        fitName(self.name, m.name or "?", self.k)
        self.badge:SetCount(UI.ShortCount(m.kills), UI.BADGE_COLOURS[rarityOf(m)] or UI.BADGE_COLOURS.normal)
        -- new since the bestiary was last looked at (shown once: the next look counts it as read)
        local isNew = UI.IsNew and UI.IsNew("bestiary", m.first)
        self.new:SetText(isNew and L["NEW"] or "")
        -- known only by its name (the game kept the ID secret in some dungeons): the picture of the same name elsewhere
        local mid = UI.ModelIdFor(e.id, m.name)
        if not mid then
            self.modelId = nil
            self.model.wantId = nil
            self.model:ClearModel()
            self.sil:SetTextColor(0.85, 0.72, 0.48, 0.9)
            self.sil:Show()
            self.silNote:Show()
        elseif self.modelId ~= mid then
            self.modelId = mid
            self.sil:SetTextColor(0.55, 0.45, 0.30, 0.55)
            self.silNote:Hide()
            UI.LoadCreature(self.model, mid, 0.65, self.sil)
        end
    end
    return f
end

-- the trading card is used by the album on the travel desk as well
UI.NewCreatureCard, UI.CREATURE_CARD_W, UI.CREATURE_CARD_H = newCard, CARD_W, CARD_H
UI.FitCardName = fitName          -- (the cards of the angler's log name their catch the same way)

local function kindsText(n) return n == 1 and L["1 kind"] or format(L["%d kinds"], n) end
UI.KindsText = kindsText

------------------------------------------------------------------------
-- most telling role first
local ROLE_ORDER = { "flight", "trainer", "bank", "auction", "stable", "merchant", "quest", "petition", "talk" }
local ROLE_ICONS = {
    flight = { "Ability_Mount_Gryphon_01", "Ability_Mount_Wyvern_01", "Spell_Nature_Swiftness" },
    trainer = { "INV_Misc_Book_11", "INV_Misc_Book_09" }, bank = { "INV_Misc_Coin_01" },
    auction = { "INV_Misc_Coin_02" }, stable = { "Ability_Hunter_BeastTaming" }, merchant = { "INV_Misc_Bag_10" },
    quest = { "INV_Scroll_03" }, petition = { "INV_Letter_15" }, talk = { "INV_Misc_Note_01" },
}
UI.ROLE_ORDER, UI.ROLE_ICONS = ROLE_ORDER, ROLE_ICONS      -- the person cards use them too

-- (the register of people is a view of the travel desk now: UI/Views/Registers.lua)

-- (the ledger is a view of the travel desk now: UI/Views/People.lua)

------------------------------------------------------------------------
-- Quest book: grouped by region, in the order the regions were reached
------------------------------------------------------------------------
-- (the quest book is a view of the travel desk now: UI/Views/Registers.lua)

-- (the settings are a view of the travel desk now: UI/Views/Settings.lua)
end

------------------------------------------------------------------------
-- PagesFishing
------------------------------------------------------------------------
do
-- The angler's log: a collector's album of everything the line brought up, by water, with the waters
-- and the tackle on a last page. Built like the bestiary, but its cards are drawn straight on the page.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local min, format = math.min, string.format

local CARD_W, CARD_H = 108, 130          -- (room for a name of three lines: "Roher Langzahniger Matschschnapper")

local TIERS = {           -- ranks of the log, by the number of different catches
    { 5, "Bronze", { 0.70, 0.42, 0.20, 1 } }, { 15, "Silver", { 0.70, 0.72, 0.76, 1 } },
    { 30, "Gold", { 0.92, 0.72, 0.22, 1 } }, { 60, "Mithril", { 0.45, 0.70, 0.85, 1 } },
    { 100, "Legend", { 0.62, 0.22, 0.70, 1 } },
}
UI.FISH_TIERS = TIERS

local KINDS = {
    fish     = { label = "Fish", col = { 0.30, 0.62, 0.80, 1 } },
    junk     = { label = "Junk", col = { 0.58, 0.56, 0.52, 1 } },
    treasure = { label = "Treasure", col = { 0.92, 0.72, 0.22, 1 } },
    other    = { label = "Odds and ends", col = { 0.70, 0.55, 0.38, 1 } },
}
UI.FISH_KINDS = KINDS

-- quality colours that read on the dark card
local QCOL = {
    [0] = { 0.62, 0.62, 0.62, 1 }, [1] = { 0.95, 0.92, 0.84, 1 }, [2] = { 0.40, 0.90, 0.30, 1 },
    [3] = { 0.45, 0.66, 1.00, 1 }, [4] = { 0.75, 0.45, 0.95, 1 }, [5] = { 1.00, 0.60, 0.15, 1 },
}
UI.FISH_QCOL = QCOL

local TACKLE_ICONS = {
    rod  = { "INV_Fishingpole_02", "INV_Fishingpole_01" },
    lure = { "INV_Misc_Food_15", "INV_Misc_Bait_01", "INV_Misc_Gem_Pearl_03" },
    gear = { "INV_Misc_Cape_06", "INV_Misc_Bag_08" },
}
local TACKLE_LABEL = { rod = "Fishing pole", lure = "Lure", gear = "Fishing gear" }

local function kindOf(e) return KINDS[e.kind or "other"] or KINDS.other end

-- when the game cannot tell the icon: one that suits the kind, never a fish for a chest
local KIND_ICONS = {
    fish     = { "INV_Misc_Fish_02", "INV_Misc_Fish_03" },
    junk     = { "INV_Misc_Bag_09", "INV_Misc_Rune_01" },
    treasure = { "INV_Box_01", "INV_Misc_Gem_Pearl_05" },
    other    = { "INV_Misc_Bag_08", "INV_Misc_Note_01" },
}

-- the item's own picture: kept at the catch, else asked from the game by the item number (no link needed)
local function instantIcon(id)
    local fn = GetItemInfoInstant or (C_Item and C_Item.GetItemInfoInstant)
    if fn and id then
        local ok, _, _, _, _, icon = pcall(fn, id)
        if ok and icon then return icon end
    end
end

local function iconOf(e, id)
    if e.icon then return e.icon end
    local inst = instantIcon(id)
    if inst then return inst end
    local path = e.link and WFD:ItemIcon(e.link)
    if path then return path end
    return UI.IconPath(KIND_ICONS[e.kind or "other"] or KIND_ICONS.other, "loot")
end
UI.FishIcon = iconOf

-- collection order: first catch first, numbered like an album; each catch lives on the water that gave most
local function collection()
    local arr = {}
    for id, e in pairs(WFD.C.catch or {}) do
        local best, bn = nil, -1
        for map, n in pairs(e.zones or {}) do
            if n > bn then best, bn = map, n end
        end
        arr[#arr + 1] = { id = id, e = e, map = best, zone = best and WFD:MapName(best) or "?" }
    end
    table.sort(arr, function(a, b)
        if (a.e.first or 0) ~= (b.e.first or 0) then return (a.e.first or 0) < (b.e.first or 0) end
        return (a.e.name or "") < (b.e.name or "")
    end)
    for i, a in ipairs(arr) do a.num = i end
    return arr
end

-- for the album on the travel desk
UI.CatchCollection = collection
UI.CATCH_CARD_W, UI.CATCH_CARD_H = CARD_W, CARD_H

------------------------------------------------------------------------
-- One card, drawn on the page
------------------------------------------------------------------------
-- a covered card: a catch another character made - only the kind and who knows it
-- (both cards grow with the size of the writing, as the cards of the bestiary: their writing grows with it)
local function drawHint(pool, canvas, x, y, a)
    local k = UI.cardK or UI.FK()          -- (UI.cardK: the size a list gives its cards)
    local CARD_W, CARD_H = CARD_W * k, CARD_H * k
    local h = a.h
    local kind = KINDS[h.kind or "other"] or KINDS.other
    local sh = pool:Rect({ 0, 0, 0 }, 0.20, "BACKGROUND", -3)
    sh:SetSize(CARD_W, CARD_H)
    sh:SetPoint("TOPLEFT", canvas, "TOPLEFT", x + 3, y - 4)
    local rim = pool:Rect(kind.col, 0.55, "BACKGROUND", -2)
    rim:SetSize(CARD_W, CARD_H)
    rim:SetPoint("TOPLEFT", canvas, "TOPLEFT", x, y)
    local body = pool:Grad("VERTICAL", { 0.06, 0.04, 0.03, 0.9 }, { 0.16, 0.11, 0.07, 0.9 }, "BACKGROUND", -1)
    body:SetPoint("TOPLEFT", rim, "TOPLEFT", 2, -2)
    body:SetPoint("BOTTOMRIGHT", rim, "BOTTOMRIGHT", -2, 2)
    local tag = pool:Text(8, kind.col, UI.HEAD, "CENTER")
    tag:SetText(UI.Raise(L[kind.label]))
    tag:SetWidth(CARD_W)
    tag:SetPoint("TOPLEFT", canvas, "TOPLEFT", x, y - 7)
    local q = pool:Text(40, { 0.55, 0.45, 0.30, 0.7 }, UI.HEAD, "CENTER")
    q:SetText("?")
    q:SetWidth(CARD_W)
    q:SetPoint("TOPLEFT", canvas, "TOPLEFT", x, y - 36 * k)
    local who = pool:Text(9, { 0.88, 0.76, 0.54, 1 }, UI.FONT, "CENTER")
    who:SetText(h.who and format(L["Known to %s"], h.who) or L["not yet found"])
    who:SetWidth(CARD_W - 12)
    who:SetHeight(24 * k)
    if who.SetMaxLines then who:SetMaxLines(2) end
    who:SetJustifyV("MIDDLE")
    who:SetPoint("TOPLEFT", canvas, "TOPLEFT", x + 6, y - CARD_H + 30 * k)
    -- like the covered cards of the bestiary: a click leads to where it bites (the map of its water, if known)
    local map = WFD.C.zoneMaps and WFD.C.zoneMaps[a.zone]
    local lines = { L["Not yet discovered"], a.zone, h.who and format(L["Known to %s"], h.who) or "" }
    local go
    if type(map) == "number" then
        lines[#lines + 1] = L["Click for the map of this region."]
        go = function() UI.Router.Go({ view = "world", map = map }) end
    elseif UI.PART_VIEW.fishwaters then
        lines[#lines + 1] = L["Click to open."]
        go = function() UI.Router.Go(UI.PartRoute("fishwaters")) end
    end
    local hot = pool:Hot(lines, go)
    hot:SetPoint("TOPLEFT", canvas, "TOPLEFT", x, y)
    hot:SetSize(CARD_W, CARD_H)
end

local function drawCard(pool, canvas, x, y, a)
    if a.hint then return drawHint(pool, canvas, x, y, a) end
    local k = UI.cardK or UI.FK()          -- (UI.cardK: the size a list gives its cards)
    local CARD_W, CARD_H = CARD_W * k, CARD_H * k
    local e = a.e
    local kind = kindOf(e)
    local qc = QCOL[min(5, e.q or 1)] or QCOL[1]
    -- shadow, body, rim
    local sh = pool:Rect({ 0, 0, 0 }, 0.30, "BACKGROUND", -3)
    sh:SetSize(CARD_W, CARD_H)
    sh:SetPoint("TOPLEFT", canvas, "TOPLEFT", x + 3, y - 4)
    local rim = pool:Rect(kind.col, 1, "BACKGROUND", -2)
    rim:SetSize(CARD_W, CARD_H)
    rim:SetPoint("TOPLEFT", canvas, "TOPLEFT", x, y)
    local body = pool:Grad("VERTICAL", { 0.08, 0.06, 0.04, 1 }, { 0.24, 0.19, 0.13, 1 }, "BACKGROUND", -1)
    body:SetPoint("TOPLEFT", rim, "TOPLEFT", 2, -2)
    body:SetPoint("BOTTOMRIGHT", rim, "BOTTOMRIGHT", -2, 2)
    -- number and kind
    local num = pool:Text(9, { 1, 0.92, 0.75, 1 }, UI.FONT, "LEFT")
    num:SetText(format("#%03d", a.num))
    num:SetPoint("TOPLEFT", canvas, "TOPLEFT", x + 7, y - 6)
    local tag = pool:Text(8, kind.col, UI.HEAD, "RIGHT")
    tag:SetText(UI.Raise(L[kind.label]))
    tag:SetWordWrap(false)
    -- a long kind in a long language: first in small letters, then without the number
    local room = CARD_W - 14 - num:GetStringWidth() - 6
    if tag:GetStringWidth() > room then tag:SetText(L[kind.label]) end
    if tag:GetStringWidth() > room then
        num:SetText("")
        room = CARD_W - 14
    end
    tag:SetWidth(room)
    tag:SetPoint("TOPRIGHT", canvas, "TOPLEFT", x + CARD_W - 7, y - 6)
    -- the picture
    local pl = pool:Plaque(x + CARD_W / 2, y - 48 * k, 46 * k, iconOf(e, a.id), qc, true, UI.ShortCount(e.n or 0))
    -- the name, two lines at most
    local nm = pool:Text(10, qc, UI.FONT, "CENTER")
    -- (smaller before anything is cut, a word too long for its line broken between two syllables)
    if UI.FitCardName then UI.FitCardName(nm, e.name or "?", k, 108 - 12, 3) else nm:SetText(e.name or "?") end
    nm:SetWidth(CARD_W - 12)
    nm:SetHeight(38 * k)
    nm:SetWordWrap(true)
    if nm.SetMaxLines then nm:SetMaxLines(3) end
    nm:SetPoint("TOPLEFT", canvas, "TOPLEFT", x + 6, y - 84 * k)
    nm:SetJustifyV("MIDDLE")
    local isNew = e.day and e.day == WFD:NumDays()
    if isNew then
        local nw = pool:Text(9, { 1, 0.95, 0.6, 1 }, UI.HEAD, "CENTER")
        nw:SetText(L["NEW"])
        nw:SetPoint("CENTER", pl, "TOPRIGHT", -2, -2)
    end
    local hot = pool:Hot(nil, function() UI:ShowCard("catch", a.id) end, e.link)
    hot:SetPoint("TOPLEFT", canvas, "TOPLEFT", x, y)
    hot:SetSize(CARD_W, CARD_H)
end

UI.DrawCatchCard = drawCard

-- the picture and the kind of a piece of tackle (the waters and tackle on the travel desk)
function UI.TackleLook(id, r)
    local fallback = TACKLE_ICONS[r.kind or "rod"] or TACKLE_ICONS.rod
    return instantIcon(id) or (r.link and WFD:ItemIcon(r.link)) or UI.IconPath(fallback, "loot"),
        L[TACKLE_LABEL[r.kind or "rod"] or "Fishing pole"]
end
end

------------------------------------------------------------------------
-- PagesExtra
------------------------------------------------------------------------
do
-- More of the appendix: in memoriam, book of honour, treasure album, companions
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local floor = math.floor

-- (in memoriam is a view of the travel desk now: UI/Views/Keepsakes.lua)

------------------------------------------------------------------------
-- Book of honour: achievements Classic never had, climbing from bronze to legend
------------------------------------------------------------------------

local function progressText(e)
    local v = e.value
    if e.def.m == "km" then v = WFD:Dec(floor(v * 10) / 10) end
    return tostring(v) .. " / " .. tostring(e.next or e.def.tiers[e.n])
end

local function honourTip(e)
    local h = e.def
    if e.hidden then
        return { "???", L[h.secret], L["A secret honour. Keep exploring!"] }
    end
    local lines = { L[h.name] }
    if WFD.C and WFD.C.title == h.key then lines[#lines + 1] = "|cffffd100" .. L["My title"] .. "|r" end
    if WFD:InShowcase(h.key) then lines[#lines + 1] = "|cffffd100" .. L["In the showcase"] .. "|r" end
    for i, g in ipairs(h.tiers) do
        local m = WFD:MetalOf(i, e.n)
        local mark = (i <= e.tier) and ("|cff40c040" .. L["earned"] .. "|r") or ("|cffb0a080" .. progressText({ value = e.value, def = h, n = e.n, next = g }) .. "|r")
        lines[#lines + 1] = "|cff" .. UI.Hex(UI.MetalInk(m.col)) .. L[m.name] .. "|r  " .. WFD:HonourText(h, g) .. "  " .. mark
    end
    if e.tier > 0 then
        lines[#lines + 1] = (WFD.C and WFD.C.title == h.key) and L["Click to give up this title."] or L["Click to make this my title."]
        lines[#lines + 1] = WFD:InShowcase(h.key) and L["Right-click to take it out of the showcase."] or L["Right-click to put it in the showcase."]
    end
    return lines
end

-- (the book of honour is a view of the travel desk now: UI/Views/Trophies.lua)

-- (the landmarks are a view of the travel desk now: UI/Views/Keepsakes.lua)

------------------------------------------------------------------------
-- Treasure album: a display case of every notable find, grouped by kind (the slot it is worn in, weapons, goods)
------------------------------------------------------------------------
-- frame colours (bright) and ink colours (readable on parchment) per item quality
local QFRAME = {
    [2] = { 0.18, 0.80, 0.10, 1 }, [3] = { 0.10, 0.48, 0.92, 1 }, [4] = { 0.66, 0.25, 0.95, 1 }, [5] = { 1, 0.55, 0.05, 1 },
}
local QINK = {
    [2] = { 0.40, 0.90, 0.30, 1 }, [3] = { 0.40, 0.66, 1.0, 1 }, [4] = { 0.78, 0.50, 1.0, 1 }, [5] = { 1, 0.62, 0.20, 1 },
}
-- the same colours deepened for the light parchment (read at drawing time: the look is set after loading)
local QINK_PARCHMENT = {
    [2] = { 0.10, 0.45, 0.05, 1 }, [3] = { 0.05, 0.28, 0.65, 1 }, [4] = { 0.45, 0.12, 0.62, 1 }, [5] = { 0.68, 0.32, 0.00, 1 },
}
local function qink(q)
    if UI.THEME == "parchment" then return QINK_PARCHMENT[q] or QINK[q] end
    return QINK[q]
end
local QNAME = { [2] = "Uncommon", [3] = "Rare", [4] = "Epic", [5] = "Legendary" }

-- the game's own name for a quality ("Selten", "Rar", "Episch" ...), else ours
local function qualityName(q)
    return _G["ITEM_QUALITY" .. q .. "_DESC"] or L[QNAME[q] or "?"]
end

-- what kind of thing a find is: the slot it is worn in, in the order of the character sheet, then weapons,
-- then the other kinds of goods. Names come from the game, in the language of the client.
local SLOT_ORDER = {
    "INVTYPE_HEAD", "INVTYPE_NECK", "INVTYPE_SHOULDER", "INVTYPE_CLOAK", "INVTYPE_CHEST", "INVTYPE_BODY",
    "INVTYPE_TABARD", "INVTYPE_WRIST", "INVTYPE_HAND", "INVTYPE_WAIST", "INVTYPE_LEGS", "INVTYPE_FEET",
    "INVTYPE_FINGER", "INVTYPE_TRINKET", "weapon", "INVTYPE_SHIELD", "INVTYPE_HOLDABLE", "INVTYPE_RANGED",
    "INVTYPE_THROWN", "INVTYPE_RELIC", "INVTYPE_AMMO", "INVTYPE_QUIVER", "INVTYPE_BAG",
}
local SLOT_SAME = {
    INVTYPE_ROBE = "INVTYPE_CHEST", INVTYPE_WEAPON = "weapon", INVTYPE_2HWEAPON = "weapon",
    INVTYPE_WEAPONMAINHAND = "weapon", INVTYPE_WEAPONOFFHAND = "weapon", INVTYPE_RANGEDRIGHT = "INVTYPE_RANGED",
}
local SLOT_RANK = {}
for i, k in ipairs(SLOT_ORDER) do SLOT_RANK[k] = i end
-- the plural names of the auction house, where the client has them
local CLASS_PLURAL = {
    [0] = "AUCTION_CATEGORY_CONSUMABLES", [1] = "AUCTION_CATEGORY_CONTAINERS", [3] = "AUCTION_CATEGORY_GEMS",
    [7] = "AUCTION_CATEGORY_TRADE_GOODS", [9] = "AUCTION_CATEGORY_RECIPES", [12] = "AUCTION_CATEGORY_QUEST_ITEMS",
    [15] = "AUCTION_CATEGORY_MISCELLANEOUS",
}

-- key, heading and rank of the group a found item belongs to
local function treasureGroup(link)
    local fn = GetItemInfoInstant or (C_Item and C_Item.GetItemInfoInstant)
    local itype, loc, classID
    if fn and link then
        local ok, _, t, _, l, _, cid = pcall(fn, link)
        if ok then itype, loc, classID = t, l, cid end
    end
    loc = loc and (SLOT_SAME[loc] or loc)
    if loc and SLOT_RANK[loc] then
        local name = (loc == "weapon") and (rawget(_G, "AUCTION_CATEGORY_WEAPONS") or itype) or rawget(_G, loc)
        return loc, name or itype or L["Other"], SLOT_RANK[loc]
    end
    if classID then
        local plural = CLASS_PLURAL[classID] and rawget(_G, CLASS_PLURAL[classID])
        return "class" .. classID, plural or itype or L["Other"], 100 + classID
    end
    return "other", L["Other"], 999
end

local DOLL_OF = {
    INVTYPE_HEAD = "head", INVTYPE_NECK = "neck", INVTYPE_SHOULDER = "shoulder", INVTYPE_CLOAK = "back",
    INVTYPE_CHEST = "chest", INVTYPE_WRIST = "wrist", INVTYPE_HAND = "hand", INVTYPE_WAIST = "waist",
    INVTYPE_LEGS = "legs", INVTYPE_FEET = "feet", INVTYPE_FINGER = "finger", INVTYPE_TRINKET = "trinket",
    weapon = "main", INVTYPE_SHIELD = "off", INVTYPE_HOLDABLE = "off", INVTYPE_RANGED = "ranged", INVTYPE_THROWN = "ranged",
}

-- the items worn right now
local function wornNow()
    local set = {}
    if GetInventoryItemID then
        for slot = 1, 19 do
            local ok, id = pcall(GetInventoryItemID, "player", slot)
            if ok and id then set[id] = true end
        end
    end
    return set
end

-- a creature named as the source of a find, for its wanted poster

-- (the treasures are a view of the travel desk now: UI/Views/Trophies.lua)

------------------------------------------------------------------------
-- Class crests
------------------------------------------------------------------------
local CLASS_ATLAS = "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes"

-- class crest: the icon from the character creation atlas, if this client has it
local function classCrest(classFile)
    local tc = classFile and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[classFile]
    if tc and UI.Has(CLASS_ATLAS) then
        local inset = 0.012
        return CLASS_ATLAS, { tc[1] + inset, tc[2] - inset, tc[3] + inset, tc[4] - inset }
    end
    return UI.Icon("people"), nil
end
UI.ClassCrest = classCrest

-- (companions and trading partners are a view of the travel desk now: UI/Views/People.lua)

------------------------------------------------------------------------
-- For the views of the travel desk (UI/Views/Trophies.lua)
------------------------------------------------------------------------
-- every notable find once, with its group (the slot it is worn in, weapons, goods) and its place on the doll
function UI.TreasureList()
    local C = WFD.C
    local agg, list = {}, {}
    for d = 1, WFD:NumDays() do
        local day = C.days[d]
        if day then
            for id, e in pairs(day.loot or {}) do
                if (e.q or 1) >= 2 then
                    local a = agg[id]
                    if not a then
                        a = { id = id, link = e.link, q = e.q, n = 0, day = d, src = e.src }
                        agg[id] = a
                        list[#list + 1] = a
                    end
                    a.n = a.n + e.n
                end
            end
        end
    end
    for _, a in ipairs(list) do
        a.gkey, a.gname, a.rank = treasureGroup(a.link)
        a.slot = DOLL_OF[a.gkey]
    end
    return list
end
UI.TreasureInk, UI.TreasureFrame, UI.QualityName = qink, QFRAME, qualityName
UI.WornNow = wornNow
UI.HonourTip, UI.HonourProgressText = honourTip, progressText
end

------------------------------------------------------------------------
-- PagesExplore
------------------------------------------------------------------------
do
-- Exploring and collecting: the collection overview with next goals, and the atlas of both continents.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local format = string.format

------------------------------------------------------------------------
-- Everything worth collecting, counted once per build of the book
------------------------------------------------------------------------
local function gather()
    local honours, sum = WFD:HonourState()
    local groups, lmFound, lmTotal = WFD:LandmarkState()
    local conts, zVisited, zTotal = WFD:AtlasState()
    local kinds = 0
    for _ in pairs(WFD.C.mobs) do kinds = kinds + 1 end
    local tiers = UI.BESTIARY_TIERS or {}
    local nextTier
    for _, t in ipairs(tiers) do
        if kinds < t[1] then nextTier = t break end
    end
    local catches = 0
    for _ in pairs(WFD.C.catch or {}) do catches = catches + 1 end
    local nextFish
    for _, t in ipairs(UI.FISH_TIERS or {}) do
        if catches < t[1] then nextFish = t break end
    end
    local dFound, dTotal = 0, 0
    for _, g in ipairs(groups) do
        if g.def.key == "dungeons" or g.def.key == "raids" then
            dFound, dTotal = dFound + g.found, dTotal + g.total
        end
    end
    local sFound, sTotal = 0, 0
    for _, e in ipairs(honours) do
        if e.def.secret then
            sTotal = sTotal + 1
            if not e.hidden then sFound = sFound + 1 end
        end
    end
    return {
        honours = honours, sum = sum, groups = groups, lmFound = lmFound, lmTotal = lmTotal,
        conts = conts, zVisited = zVisited, zTotal = zTotal, kinds = kinds, nextTier = nextTier,
        catches = catches, nextFish = nextFish, lastFish = (UI.FISH_TIERS or {})[#(UI.FISH_TIERS or {})],
        lastTier = tiers[#tiers], dFound = dFound, dTotal = dTotal, sFound = sFound, sTotal = sTotal,
    }
end

UI.CollectionState = gather       -- the "Today" page shows the next goals too

------------------------------------------------------------------------
-- The collection: one bar per collection, and what to do next
------------------------------------------------------------------------
-- (the collection is a view of the travel desk now: UI/Views/Goals.lua)

-- a place you have not seen yet, the same one all day long
local function destination(g)
    local mainCont, best = nil, -1
    for _, e in ipairs(g.conts) do
        if e.secs > best then mainCont, best = e.id, e.secs end
    end
    local cand = {}
    for _, grp in ipairs(g.groups) do
        local cont = grp.def.cont
        if grp.def.key ~= "raids" and (cont == nil or cont == mainCont) then
            for _, it in ipairs(grp.items) do
                if not it.found then cand[#cand + 1] = { it = it, grp = grp } end
            end
        end
    end
    if #cand == 0 then return nil end
    return cand[(WFD:NumDays() * 7919) % #cand + 1], mainCont
end

-- the map a landmark can be pointed to on: its own map (a zone or a city), or the zone around a dungeon.
-- Small places inside a zone have no map and no known position: nothing is guessed for them.
local landmarkMaps
-- the zone around the entrance of a dungeon, as the area ID of that zone (names then come from the game in every
-- language). Only entrances that lie in one clear zone: Blackrock Mountain lies between two and is left out.
local DUNGEON_ZONE = {
    [2437] = 1637,  -- Ragefire Chasm: Orgrimmar
    [1581] = 40,    -- The Deadmines: Westfall
    [718] = 17,     -- Wailing Caverns: The Barrens
    [209] = 130,    -- Shadowfang Keep: Silverpine Forest
    [717] = 1519,   -- The Stockade: Stormwind City
    [719] = 331,    -- Blackfathom Deeps: Ashenvale
    [721] = 1,      -- Gnomeregan: Dun Morogh
    [491] = 17,     -- Razorfen Kraul: The Barrens
    [796] = 85,     -- Scarlet Monastery: Tirisfal Glades
    [722] = 17,     -- Razorfen Downs: The Barrens
    [1337] = 3,     -- Uldaman: Badlands
    [1176] = 440,   -- Zul'Farrak: Tanaris
    [2100] = 405,   -- Maraudon: Desolace
    [1477] = 8,     -- The Temple of Atal'Hakkar: Swamp of Sorrows
    [2557] = 357,   -- Dire Maul: Feralas
    [2057] = 139,   -- Stratholme: Eastern Plaguelands
    [2017] = 28,    -- Scholomance: Western Plaguelands
}
local function landmarkMap(it)
    if not (C_Map and C_Map.GetMapChildrenInfo and C_Map.SetUserWaypoint) then return nil end
    if not landmarkMaps then
        landmarkMaps = {}
        for _, cont in ipairs(WFD.CONTINENTS) do
            local ok, kids = pcall(C_Map.GetMapChildrenInfo, cont, nil, true)
            if ok and type(kids) == "table" then
                for _, k in ipairs(kids) do
                    if k.name and k.mapID and not landmarkMaps[k.name] then landmarkMaps[k.name] = k.mapID end
                end
            end
        end
    end
    -- the map of a name: the same name, or the only map whose name contains it ("Brachland" - "Das Brachland")
    local function find(name)
        if not name or name == "" then return nil end
        if landmarkMaps[name] then return landmarkMaps[name] end
        local found, count = nil, 0
        for n, mid in pairs(landmarkMaps) do
            if n:find(name, 1, true) then found, count = mid, count + 1 end
        end
        return count == 1 and found or nil
    end
    local id = landmarkMaps[it.name]
    if not id and DUNGEON_ZONE[it.id] and C_Map.GetAreaInfo then
        local ok, zoneName = pcall(C_Map.GetAreaInfo, DUNGEON_ZONE[it.id])
        id = ok and find(zoneName) or nil
    end
    if id and C_Map.CanSetUserWaypointOnMap and not C_Map.CanSetUserWaypointOnMap(id) then return nil end
    return id
end

-- the waypoint of the game, in the middle of the map: the arrow shows the way into the area
local function setWaypoint(mapID)
    local ok = pcall(function()
        local pt = UiMapPoint and UiMapPoint.CreateFromCoordinates and UiMapPoint.CreateFromCoordinates(mapID, 0.5, 0.5)
            or { uiMapID = mapID, position = CreateVector2D(0.5, 0.5) }
        C_Map.SetUserWaypoint(pt)
    end)
    -- separately: in instances the game may refuse super tracking, the waypoint still stands
    if ok and C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
        pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, true)
    end
    if ok then
        print("|cffffd100WoW Forever Diary:|r " .. format(L["Waypoint set: %s"], WFD:MapName(mapID)))
    end
    return ok
end

-- (the atlas is the world map of the travel desk now: UI/Views/World.lua)

------------------------------------------------------------------------
-- Tasks: the day, the week and the month on one spread, every text in full
------------------------------------------------------------------------
-- (the tasks are a view of the travel desk now: UI/Views/Goals.lua)

-- for Start on the travel desk: the destination of the day (nil when every landmark was seen) and the way to it
UI.DayDestination = function(g)
    g = g or gather()
    local dest = destination(g)
    if not dest then return nil end
    local mapID = landmarkMap(dest.it)
    return { name = dest.it.name, icon = UI.IconPath({ dest.it.icon }, "sight"), group = WFD.L[dest.grp.def.label],
        go = mapID and function() return setWaypoint(mapID) end or nil }
end
end

------------------------------------------------------------------------
-- PagesChronicle
------------------------------------------------------------------------
do
-- The time behind the chronicle: played time at a moment, and how long each level took.
local ADDON, WFD = ...
local max, min = math.max, math.min

------------------------------------------------------------------------
-- Time in the world when a moment happened (played seconds)
------------------------------------------------------------------------
function WFD:PlayedAt(t)
    local C = self.C
    local di = self:DayIndex(t)
    local total = 0
    for d = 1, di - 1 do
        local day = C.days[d]
        if day then total = total + (day.online or 0) end
    end
    local day = C.days[di]
    if day and day.t0 and day.t1 and day.t1 > day.t0 then
        total = total + (day.online or 0) * max(0, min(1, (t - day.t0) / (day.t1 - day.t0)))
    end
    return total
end

-- { { level, secs, day, running } } for every level whose start and end are known
function WFD:LevelSteps()
    local C = self.C
    local reach, levels = {}, {}
    for lvl, t in pairs(C.levelTimes or {}) do
        reach[lvl] = (C.levelPlayed and C.levelPlayed[lvl]) or self:PlayedAt(t)
        levels[#levels + 1] = lvl
    end
    table.sort(levels)
    local steps = {}
    for i = 1, #levels - 1 do
        local a, b = levels[i], levels[i + 1]
        if b == a + 1 then
            steps[#steps + 1] = { level = a, secs = max(0, reach[b] - reach[a]), day = self:DayIndex(C.levelTimes[b]) }
        end
    end
    local top = levels[#levels]
    if top then
        local total = 0
        for _, day in pairs(C.days) do total = total + (day.online or 0) end
        steps[#steps + 1] = { level = top, secs = max(0, total - reach[top]), running = true }
    end
    return steps
end

-- (records, the level timeline and the gallery are views of the travel desk now: UI/Views/Chronicle.lua)
end

------------------------------------------------------------------------
-- Cards
------------------------------------------------------------------------
do
-- The cards of the desk, written as reports for the column of their view: the wanted poster (bestiary), the calling
-- card (people, in Registers.lua), the catch (angler's log) and a book of the library. They flow in the width of the
-- column instead of a fixed card that is scaled down. UI:ShowCard leads every kind to its view.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local floor, min, format = math.floor, math.min, string.format

local levelText = UI.LevelText      -- "12", "??" for a skull, "?" when unknown (section PagesAppendix above)

------------------------------------------------------------------------
-- Wanted poster
------------------------------------------------------------------------
local RARITY = {
    boss   = { label = "Boss" },
    rare   = { label = "Rare" },
    elite  = { label = "Elite" },
    normal = { label = "Normal" },
}
local function rarityOf(m) return RARITY[UI.RarityOf(m)] end
-- marks for one kind of creature: always one more to reach
local MARKS = { 5, 25, 100, 250, 500, 1000 }

-- the wanted poster as a report in the column of the bestiary, written for its width
function UI.CreatureReport(rp, id)
    local C = WFD.C
    local m = C.mobs and C.mobs[id]
    if not m then return end
    local r = rarityOf(m)
    local R = UI.Router
    rp:Kicker(L["WANTED"])
    rp:Title(m.name or "?")
    rp:Chips({ { L[r.label], "gold" }, { format(L["Level %s"], levelText(m)), "ink" }, m.ctype and { m.ctype, "soft" } or nil })
    local mid = UI.ModelIdFor(id, m.name)
    rp:Model(mid, 170, not mid and L["In this place the game keeps secret what the creatures look like."] or nil)
    rp:Text(WFD:Quote(WFD:MarginNote(id, m)), "soft", "body")
    local rank, count = 1, 0
    for _, o in pairs(C.mobs) do
        count = count + 1
        if o.kills > m.kills then rank = rank + 1 end
    end
    local nem = C.nemesis and C.nemesis[m.name or ""]
    rp:Tiles({ { m.kills, L["Slain"], nil, "neg" }, { "#" .. rank, format(L["of %d kinds"], count) },
        { nem and nem.n or 0, L["Killed me"],
            nem and function() R.Go({ view = "fates", chip = "nemesis", key = "n:" .. m.name }) end, nem and "neg" or nil } },
        -- (in the book a sentence: the captions alone read "13 Erlegt, ... 0 Hat mich getötet"; 8.12.)
        format(L["Slain {1} {1:time|times}, {2} of %d kinds, and it killed me {3} {3:time|times}."], count))
    -- the next mark for this kind
    local prev, nextMark = 0, nil
    for _, mk in ipairs(MARKS) do
        if m.kills < mk then nextMark = mk break end
        prev = mk
    end
    if nextMark then
        rp:Text(format(L["Next mark: %d slain"], nextMark), "gold", "small", 4)
        rp:Progress((m.kills - prev) / (nextMark - prev), m.kills .. " / " .. nextMark)
    else
        rp:Text(L["Every mark reached"], "gold", "small", 8)
    end
    -- where it lives, and when
    local map = m.zone and C.zoneMaps and C.zoneMaps[m.zone]
    if m.zone then
        rp:Link(L["Seen in"] .. " " .. m.zone, nil, type(map) == "number" and function() R.Go({ view = "world", map = map }) end or nil,
            type(map) == "number" and L["Click for the map of this region."] or nil)
    end
    local fd = m.first and WFD:DayIndex(m.first)
    rp:DayLink(fd, m.first, L["First kill"] .. (m.fpl and (", " .. format(L["Level %s"], tostring(m.fpl))) or ""))
    if m.last and m.last ~= m.first then rp:DayLink(WFD:DayIndex(m.last), m.last, L["Last kill"]) end
    if m.best then
        rp:Head(L["Best loot"])
        local q = WFD.qualityColors[m.bestQ or 1] or WFD.qualityColors[1]
        rp:Icons({ { WFD:ItemIcon(m.best) or UI.Icon("loot"), { q[1], q[2], q[3] }, m.best } })
    end
end

------------------------------------------------------------------------
-- A catch: what the line brought up
------------------------------------------------------------------------
local CATCH_MARKS = { 5, 25, 100, 250, 500, 1000 }

-- the catch as a report in the column of the angler's log, written for its width
function UI.CatchReport(rp, id)
    local C = WFD.C
    local e = C.catch and C.catch[id]
    if not e then return end
    local k = UI.FISH_KINDS[e.kind or "other"] or UI.FISH_KINDS.other
    local qc = UI.FISH_QCOL[min(5, e.q or 1)] or UI.FISH_QCOL[1]
    rp:Kicker(L["CAUGHT"])
    rp:Title(e.name or "?")
    rp:Chips({ { L[k.label], "gold" } })
    rp:Icons({ { UI.FishIcon(e, id), { qc[1], qc[2], qc[3] }, e.link } })
    local waters = {}
    for map, cnt in pairs(e.zones or {}) do waters[#waters + 1] = { map = map, n = cnt } end
    table.sort(waters, function(a, b) return a.n > b.n end)
    local share = (C.catchTotal or 0) > 0 and (e.n or 0) / C.catchTotal or 0
    rp:Tiles({ { e.n or 0, L["Caught"] }, { format("%d%%", floor(share * 100 + 0.5)), L["Of all catches"] },
        { #waters, L["Waters"] } }, L["Caught {1} {1:time|times}, {2} of all catches, in {3} {3:water|waters}."])
    local prev, nextMark = 0, nil
    for _, mk in ipairs(CATCH_MARKS) do
        if (e.n or 0) < mk then nextMark = mk break end
        prev = mk
    end
    if nextMark then
        rp:Text(format(L["Next mark: %d caught"], nextMark), "gold", "small", 4)
        rp:Progress(((e.n or 0) - prev) / (nextMark - prev), (e.n or 0) .. " / " .. nextMark)
    end
    rp:DayLink(e.first and WFD:DayIndex(e.first), e.first, L["First catch"])
    if e.last and e.last ~= e.first then rp:DayLink(WFD:DayIndex(e.last), e.last, L["Last catch"]) end
    if (e.lured or 0) > 0 then rp:Text(L["On a lure"] .. ": " .. e.lured, "soft", "body") end
    rp:Head(L["WHERE IT BIT"], tostring(#waters))
    for i = 1, min(8, #waters) do
        local w = waters[i]
        rp:Link(WFD:MapName(w.map) or "?", w.n .. "x", function() UI.Router.Go({ view = "world", map = w.map }) end,
            L["Click for the map of this region."])
    end
end

------------------------------------------------------------------------
-- A book of the library
------------------------------------------------------------------------
-- a book, note or plaque as a report in the column of the library: the title on a leather plate in the colour of
-- the book, what it is below; a ribbon at the right marks it to read later (a click lays it in or takes it out);
-- the text with an initial
local K = UI.Kit
local floor, min, format = math.floor, math.min, string.format
local PLATE_H = 104
local function makePlate(parent)
    local f = CreateFrame("Frame", nil, parent)
    local media = "Interface\\AddOns\\" .. ADDON .. "\\Media\\foliant\\"
    f.leather = f:CreateTexture(nil, "ARTWORK", nil, 0)
    f.leather:SetTexture(media .. "shelf_spine")
    f.leather:SetTexCoord(0.15, 0.85, 0.32, 0.68)
    f.rules = {}
    for i = 1, 8 do f.rules[i] = f:CreateTexture(nil, "ARTWORK", nil, 2) end
    f.title = f:CreateFontString(nil, "OVERLAY")
    f.title:SetJustifyH("CENTER")
    f.title:SetMaxLines(2)
    f.meta = K.Text(f, "small", "soft", "CENTER")
    f.later = K.Text(f, "small", "muted", "CENTER")
    f.ribbon = CreateFrame("Button", nil, f)
    f.ribbon.t = f.ribbon:CreateTexture(nil, "ARTWORK")
    f.ribbon.t:SetAllPoints()
    f.ribbon.t:SetTexture(media .. "ribbon")
    f.ribbon.t:SetTexCoord(0, 20 / 32, 0, 100 / 128)
    f.ribbon:SetScript("OnEnter", function(self)
        K.ShowTip(self, self.isLater and L["No longer read later"] or L["Read later"], { L["A click on the ribbon."] }, "ANCHOR_LEFT")
    end)
    f.ribbon:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return f
end
local function drawPlate(f, w, b, id)
    local col = UI.BookLeather and UI.BookLeather(id, b) or { 0.30, 0.18, 0.10 }
    f.title:SetFont(UI.HEAD, 17, "")
    f.title:SetTextColor(0.96, 0.84, 0.52)
    f.title:SetShadowColor(0, 0, 0, 0.9)
    f.title:SetShadowOffset(1, -1)
    f.title:SetWidth(w - 120)
    f.title:SetText(b.title or "?")
    local tw = min(w - 120, f.title:GetStringWidth() + 2)
    local th = f.title:GetStringHeight()
    local pw, ph = floor(tw + 48), floor(th + 22)
    f.leather:ClearAllPoints()
    f.leather:SetPoint("TOP", f, "TOP", 0, -6)
    f.leather:SetSize(pw, ph)
    f.leather:SetVertexColor(min(1, col[1] * 0.8), min(1, col[2] * 0.8), min(1, col[3] * 0.8))
    f.title:ClearAllPoints()
    f.title:SetPoint("CENTER", f.leather, "CENTER", 0, 0)
    f.title:SetWidth(tw)
    -- two gilt frames round the plate: a rule and a finer one inside it
    local r = f.rules
    for i, inset in ipairs({ 2, 5 }) do
        local a = (i - 1) * 4
        local alpha = i == 1 and 0.95 or 0.55
        for k = 1, 4 do r[a + k]:SetColorTexture(0.90, 0.72, 0.38, alpha); r[a + k]:ClearAllPoints() end
        r[a + 1]:SetPoint("TOPLEFT", f.leather, inset, -inset); r[a + 1]:SetPoint("TOPRIGHT", f.leather, -inset, -inset); r[a + 1]:SetHeight(1)
        r[a + 2]:SetPoint("BOTTOMLEFT", f.leather, inset, inset); r[a + 2]:SetPoint("BOTTOMRIGHT", f.leather, -inset, inset); r[a + 2]:SetHeight(1)
        r[a + 3]:SetPoint("TOPLEFT", f.leather, inset, -inset); r[a + 3]:SetPoint("BOTTOMLEFT", f.leather, inset, inset); r[a + 3]:SetWidth(1)
        r[a + 4]:SetPoint("TOPRIGHT", f.leather, -inset, -inset); r[a + 4]:SetPoint("BOTTOMRIGHT", f.leather, -inset, inset); r[a + 4]:SetWidth(1)
    end
    local kind = b.kind == "plaque" and L["Copy of a plaque"] or (b.kind == "note" and L["Note"] or L["Book"])
    f.meta:SetWidth(w - 40)
    f.meta:SetText(kind .. (b.zone and (", " .. b.zone) or "") .. ", "
        .. format(L["Read by %s on %s"], b.who or "?", b.t and date(WFD.loc.date, b.t) or "?"))
    f.meta:ClearAllPoints()
    f.meta:SetPoint("TOP", f.leather, "BOTTOM", 0, -8)
    f.later:SetWidth(w - 40)
    f.later:SetText(b.later and L["Marked to read later. A click on the ribbon takes it out."]
        or L["A click on the ribbon marks it to read later."])
    K.Recolor(f.later, b.later and "neg" or "muted")
    f.later:ClearAllPoints()
    f.later:SetPoint("TOP", f.meta, "BOTTOM", 0, -3)
    -- the ribbon hangs from the head of the page: long and red while the book waits, short and dull when not
    local rb = f.ribbon
    rb.isLater = b.later and true or false
    rb:ClearAllPoints()
    rb:SetPoint("TOPRIGHT", f, "TOPRIGHT", -6, 0)
    rb:SetSize(14, b.later and 80 or 38)
    if b.later then rb.t:SetVertexColor(0.66, 0.14, 0.11) else rb.t:SetVertexColor(0.42, 0.24, 0.17) end
    rb:SetScript("OnClick", function()
        b.later = (not b.later) or nil
        UI.SelectIn("library", id)
        local lib = UI.ViewInstance and UI.ViewInstance("library")
        if lib and lib.host:IsShown() then lib:Refresh(true) end
    end)
    -- the height it all takes: the leather, the line under it and the hint (each may run to two lines)
    return 6 + ph + 8 + f.meta:GetStringHeight() + 3 + f.later:GetStringHeight() + 4
end

function UI.BookReport(rp, id)
    local b = WFD:Book(id)
    if not b then return end
    rp:Piece("bookplate", PLATE_H, makePlate, function(f, w) return drawPlate(f, w, b, id) end)
    if not WFD:BookComplete(b) then rp:Text(L["Pages are missing: read the rest to complete this book."], "neg", "small", 8) end
    rp:Flourish()
    local first = true
    for p in (WFD:BookText(b) .. "\n\n"):gmatch("(.-)\n\n") do
        if p:find("%S") then
            rp:Paragraph(p, "ink", first)
            first = false
        end
    end
end

------------------------------------------------------------------------
-- Every way to a card (the search, the old pages, links) leads to the report in its view
------------------------------------------------------------------------
local REPORT_VIEW = { person = "people", creature = "bestiary", catch = "fishbook", book = "library" }

function UI:ShowCard(kind, key)
    if not self.holder then return end
    local view = REPORT_VIEW[kind]
    if not view then return end
    local R = UI.Router
    if R.cur and R.cur.view == view then UI.SelectIn(view, key) else self:OpenShell({ view = view, key = key }) end
end
end
