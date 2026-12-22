-- Export tab: copy your diary as text or JSON, plus settings
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local format, concat = string.format, table.concat

------------------------------------------------------------------------
-- Text export
------------------------------------------------------------------------
function WFD:ExportText()
    local C = self.C
    local out = {}
    local function add(s) out[#out + 1] = s end
    add(format("=== %s ===", format(L["Travel Diary of %s"], WFD:FullName(C) or "?")))
    add(format("%s %s", C.race or "", C.class or ""))
    add(L["Born:"] .. " " .. date(WFD.loc.date .. " %H:%M", C.born))
    add("")
    -- the prologue in one's own words stands before day 1
    if (C.prologue or "") ~= "" then
        add(format("--- %s ---", L["Prologue, in my own words"]))
        add(C.prologue)
        add("")
    end
    for idx = 1, self:NumDays() do
        local f = self:DayFacts(idx)
        add(format("--- %s - %s ---", format(L["Day %d"], idx), self:DateStr(idx)))
        add(self:Narrate(idx))
        if f then
            local d = f.d
            add("")
            add(format("%s: %d | %s: %d/%d | %s: %d | XP: +%d | %s: %.1f km | %s: %s",
                L["Enemies slain"], d.killTotal, L["Quests completed"], #d.qd, #d.qa,
                L["People spoken to"], f.npcCount, d.xp, L["Distance travelled"], f.km,
                L["Time online"], self:DurationText(d.online)))
            add(format("%s: %s | %s: %s | %s: %s | %s: %d",
                L["Income"], self:CoinText(f.income), L["Expenses"], self:CoinText(f.spend),
                L["Net"], self:CoinText(f.net), L["Deaths"], d.deaths))
            if #f.mobs > 0 then
                local t = {}
                for i = 1, math.min(10, #f.mobs) do t[#t + 1] = format("%s x%d", f.mobs[i].name, f.mobs[i].n) end
                add(L["Fallen foes"] .. ": " .. concat(t, ", "))
            end
            if #f.items > 0 then
                local t = {}
                for i = 1, math.min(12, #f.items) do t[#t + 1] = format("%s x%d", self:ItemName(f.items[i].link), f.items[i].n) end
                add(L["Loot"] .. ": " .. concat(t, ", "))
            end
        end
        add("")
    end
    -- a hardcore character who fell: the inscription and the life told close the diary
    if C.obituary and self.Eulogy then
        add(format("--- %s ---", L["In memoriam"]))
        if (C.epitaph or "") ~= "" then add(C.epitaph) add("") end
        for _, para in ipairs(self:Eulogy()) do add(para) add("") end
    end
    return concat(out, "\n")
end

------------------------------------------------------------------------
-- JSON export
------------------------------------------------------------------------
local function esc(s)
    s = tostring(s)
    s = s:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n"):gsub("\r", ""):gsub("\t", "\\t")
    s = s:gsub("[%c]", "")
    return '"' .. s .. '"'
end

local function isArray(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n == #t
end

local function enc(v, out)
    local tv = type(v)
    if tv == "number" then
        -- JSON knows no infinity; "%d" cuts big numbers (copper, time stamps) on some systems, "%.0f" does not
        if v ~= v or v == math.huge or v == -math.huge then
            out[#out + 1] = "null"
        else
            out[#out + 1] = (v == math.floor(v)) and format("%.0f", v) or format("%.3f", v)
        end
    elseif tv == "boolean" then
        out[#out + 1] = v and "true" or "false"
    elseif tv == "string" then
        out[#out + 1] = esc(v)
    elseif tv == "table" then
        if next(v) == nil then
            out[#out + 1] = "[]"
        elseif isArray(v) then
            out[#out + 1] = "["
            for i = 1, #v do
                if i > 1 then out[#out + 1] = "," end
                enc(v[i], out)
            end
            out[#out + 1] = "]"
        else
            out[#out + 1] = "{"
            local first = true
            local keys = {}
            for k in pairs(v) do keys[#keys + 1] = k end
            table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
            for _, k in ipairs(keys) do
                if not first then out[#out + 1] = "," end
                first = false
                out[#out + 1] = esc(k) .. ":"
                enc(v[k], out)
            end
            out[#out + 1] = "}"
        end
    else
        out[#out + 1] = "null"
    end
end

function WFD:ExportJSON()
    local C = self.C
    local data = {
        character = { name = C.name, surname = C.surname, realm = C.realm, class = C.class, race = C.race, born = C.born, startZone = C.startZone,
            startLevel = C.startLevel, prologue = C.prologue, epitaph = C.epitaph },
        obituary = C.obituary and { time = C.obituary.t, day = C.obituary.day, level = C.obituary.level, zone = C.obituary.zone,
            by = C.obituary.by, story = self.Eulogy and self:Eulogy() or nil } or nil,
        totals = self:Totals(),
        days = {},
    }
    for idx = 1, self:NumDays() do
        local f = self:DayFacts(idx)
        if f then
            local d = f.d
            local day = {
                day = idx, date = self:DateStr(idx), story = self:Narrate(idx),
                kills = {}, quests = {}, npcs = {}, loot = {}, zones = {}, events = {},
                killTotal = d.killTotal, xp = d.xp, deaths = d.deaths, jumps = d.jumps or 0,
                income = d.income, spend = d.spend,
                kmWalked = f.km, levels = d.levels,
            }
            day.onlineSeconds = math.floor(d.online or 0)
            for _, m in ipairs(f.mobs) do day.kills[#day.kills + 1] = { name = m.name, count = m.n, boss = m.boss or false } end
            for _, id in ipairs(d.qd) do
                local q = C.quests[id]
                day.quests[#day.quests + 1] = { id = id, title = q and q.title or "?", xp = q and q.xp or 0 }
            end
            for _, n in ipairs(f.npcList) do day.npcs[#day.npcs + 1] = { name = n.name, talks = n.n } end
            for _, it in ipairs(f.items) do
                day.loot[#day.loot + 1] = { item = self:ItemName(it.link), count = it.n, quality = it.q }
            end
            for _, z in ipairs(f.zones) do day.zones[#day.zones + 1] = { zone = z.k, seconds = math.floor(z.v) } end
            for _, ev in ipairs(f.events) do day.events[#day.events + 1] = { kind = ev.k, text = ev.s, time = ev.t, screenshot = ev.shot } end
            data.days[#data.days + 1] = day
        end
    end
    local out = {}
    enc(data, out)
    return concat(out)
end

------------------------------------------------------------------------
-- For the printed book (N5, 20.12.): everything Book.html in the addon folder needs to set the diary as a book,
-- already told and translated by the game (the page itself knows no language of the diary). Pasted by hand,
-- nothing leaves the computer. Kind "wfd-book", version 1.
------------------------------------------------------------------------
-- the pictures of a day for the book: when they were taken (the clock of the computer, as in the name of the file),
-- where, what for, and whether only the world is in it (clean). The page finds the files itself, the diary knows none but those it took at a milestone.
local function shotsOf(C, idx)
    local out = {}
    local function clock(t) return date("%Y%m%d%H%M%S", t) end
    for _, s in ipairs(C.days[idx] and C.days[idx].shots or {}) do
        if type(s) == "table" and type(s.t) == "number" then
            local place = (s.sub and s.sub ~= s.zone and (s.sub .. ", ") or "") .. (s.zone or "")
            out[#out + 1] = { t = s.t, from = clock(s.t), to = s.to and clock(s.to) or nil, n = s.n or 1,
                place = place ~= "" and place or nil, time = date("%H:%M", s.t), clean = s.clean }
        end
    end
    for _, ev in ipairs(C.events or {}) do
        if ev.day == idx and type(ev.shot) == "string" and ev.t then
            local m, d, y, clk = ev.shot:match("_(%d%d)(%d%d)(%d%d)_(%d%d%d%d%d%d)")
            if m then
                out[#out + 1] = { t = ev.t, from = "20" .. y .. m .. d .. clk, n = 1, place = ev.s, time = date("%H:%M", ev.t), moment = true, clean = ev.clean }
            end
        end
    end
    table.sort(out, function(a, b) return a.from < b.from end)
    for _, s in ipairs(out) do s.t = nil end
    return #out > 0 and out or nil
end

function WFD:ExportBook()
    local C = self.C
    local name = WFD:FullName(C) or UnitName("player") or "?"
    local days = self:NumDays()
    local function day(t) return t and date(self.loc.date, t) or nil end
    local book = {
        kind = "wfd-book", version = 1, lang = self.locale,
        labels = {
            title = L["Travel Diary"], of = L["of"], chapter = L["Chapter"], contents = L["Contents"],
            prologue = L["Prologue, in my own words"], own = L["My own thoughts:"], keepsakes = L["Keepsakes"],
            deeds = L["Heroic deeds"], found = L["Found"], honours = L["Honours"], memoriam = L["In memoriam"],
            colophon = L["COLOPHON"],
        },
        hero = { name = name, realm = C.realm, race = C.race, class = C.class, level = self:LevelAt(time()),
            faction = UnitFactionGroup and UnitFactionGroup("player") or nil,
            begun = C.born and format(L["Begun on %s"], day(C.born)) or nil },
        prologue = (C.prologue or "") ~= "" and C.prologue or nil,
        chapters = {}, deeds = {}, finds = {}, honours = {},
    }
    for _, ch in ipairs(UI.Chapters()) do
        local e = { roman = ch.roman, title = ch.title, sub = ch.sub, days = {} }
        for _, d in ipairs(ch.days) do
            local own = C.dayNotes and C.dayNotes[d]
            e.days[#e.days + 1] = { head = self:LongDate(d) .. " (" .. format(L["Day %d"], d) .. ")",
                story = self:Narrate(d), own = (own or "") ~= "" and own or nil,
                date = date("%Y%m%d", self:DayTime(d)), shots = shotsOf(C, d) }
        end
        book.chapters[#book.chapters + 1] = e
    end
    -- the keepsakes: the deeds told as in the diary, the rare and epic finds, the honours reached
    for _, e in ipairs(self:Deeds()) do
        local s = self:IsDeed(e) and e.day and self:DeedSentence(e)
        if s then book.deeds[#book.deeds + 1] = { when = self:LongDate(e.day), text = s } end
    end
    for _, ev in ipairs(C.events or {}) do
        if (ev.k == "epic" or ev.k == "rareitem") and ev.day and ev.s then
            book.finds[#book.finds + 1] = { when = self:LongDate(ev.day), text = ev.s, epic = ev.k == "epic" }
        end
    end
    if self.HonourState then
        for _, h in ipairs(self:HonourState()) do
            if h.tier > 0 then
                book.honours[#book.honours + 1] = { name = L[h.def.name], text = self:HonourText(h.def, h.def.tiers[h.tier]),
                    tier = h.tier, of = h.n }
            end
        end
    end
    -- the end: the eulogy of a hardcore character who fell, and the colophon as on the last spread
    if C.obituary and self.Eulogy then
        book.epitaph = (C.epitaph or "") ~= "" and C.epitaph or nil
        book.eulogy = self:Eulogy()
    end
    local kind, info = self:BookEnd()
    local first = C.days and C.days[1]
    local zone = C.startZone or (first and self:MainZone(first))
    local close, finis
    if kind == "fate" then
        close, finis = format(L["who fell on %s in %s at level %d."], day(info.t) or "?", info.zone or "?", info.level or 0), "Finis"
    elseif kind == "level" then
        close = info.t and format(L["who reached level %d on %s."], info.level, day(info.t)) or format(L["who reached level %d."], info.level)
        finis = "Finis"
    else
        finis = L["To be continued."]
    end
    book.colophon = {
        ends = kind == "open" and L["Here ends for now"] or L["Here ends"], of = L["the travel diary of"],
        begun = C.born and format(L["begun on %s"], day(C.born)) or nil,
        zone = type(zone) == "string" and zone ~= "" and format(L["in %s,"], zone) or nil,
        days = format(L["%s on the road"], self:Count("%d days", days)), close = close, finis = finis,
        foot = L["Set and kept by WoW Forever Diary"],
    }
    local out = {}
    enc(book, out)
    return concat(out)
end

------------------------------------------------------------------------
-- My journey so far (N4, 20.12.): the whole character in a few sentences in the first person, to copy into a chat,
-- a forum or Discord. Only what the diary holds; a hardcore character who fell is told by the eulogy instead.
------------------------------------------------------------------------
function WFD:ShareText(md)
    local C = self.C
    local name = WFD:FullName(C) or UnitName("player") or "?"
    local days = self:NumDays()
    local out = {}
    local who = format(L["%s, level %d, %s %s"], name, self:LevelAt(time()), C.race or "", C.class or "")
    out[#out + 1] = md and ("**" .. who .. "**") or who
    out[#out + 1] = ""
    local p = {}
    if C.obituary and self.Eulogy then
        for _, para in ipairs(self:Eulogy()) do p[#p + 1] = para end
    else
        -- the beginning
        if C.fresh and C.startZone then
            p[#p + 1] = self:Count("I came into the world in %s and have been on the road for %d {day|days}.", self:Place(C.startZone, "in"), days)
        else
            p[#p + 1] = self:Count("I began this diary at level %d and have kept it for %d {day|days}.", C.startLevel or 1, days)
        end
        -- the areas, and the one stayed in longest
        local zt, nz, best, bestT = {}, 0, nil, 0
        for _, d in pairs(C.days or {}) do
            for z, t in pairs(d.zones or {}) do zt[z] = (zt[z] or 0) + t end
        end
        for z, t in pairs(zt) do
            nz = nz + 1
            if t > bestT then best, bestT = z, t end
        end
        if nz > 1 and best then
            p[#p + 1] = self:Count("My road led through %d {area|areas}, I stayed longest in %s.", nz, self:Place(best, "in"))
        end
        -- at most two of the strongest things: the longest tale, then a boss, a heroic deed or a rare foe
        local story
        for _, st in ipairs(self:QuestStories()) do
            if st.done and st.title and (not story or #st.parts > #story.parts) then story = st end
        end
        if story then
            p[#p + 1] = self:Count("The longest tale was %s, %d {quest|quests} long.", self:Quote(story.title), #story.parts)
        end
        local bosses, lastBoss, rares = 0, nil, 0
        for _, ev in ipairs(C.events or {}) do
            if ev.k == "boss" then
                bosses = bosses + 1
                local m = ev.npc and C.mobs and C.mobs[ev.npc]
                if m and m.name then lastBoss = m.name end
            elseif ev.k == "rare" then
                rares = rares + 1
            end
        end
        local heroic = 0
        for _, e in ipairs(self:Deeds()) do if self:IsDeed(e) and e.k ~= "escape" then heroic = heroic + 1 end end
        if bosses == 1 and lastBoss then
            p[#p + 1] = format(L["I defeated the boss %s."], lastBoss)
        elseif bosses > 1 and lastBoss then
            p[#p + 1] = self:Count("I defeated %d {boss|bosses}, the last was %s.", bosses, lastBoss)
        elseif heroic > 0 then
            p[#p + 1] = self:Count("I stood alone against a stronger foe %d {time|times}.", heroic)
        elseif rares > 0 then
            p[#p + 1] = self:Count("I brought down %d rare {foe|foes}.", rares)
        end
        -- the falls, with the last hand that felled me
        local tt = self:Totals()
        if tt.deaths > 0 then
            local last
            for day = 1, days do
                local d = C.days[day]
                local list = d and type(d.deathBy) == "table" and d.deathBy
                if list and #list > 0 then last = list[#list] end
            end
            if last then
                p[#p + 1] = self:Count("I died %d {time|times}, last at the hands of %s.", tt.deaths, last)
            else
                p[#p + 1] = self:Count("I died %d {time|times}.", tt.deaths)
            end
        elseif days > 1 then
            p[#p + 1] = L["I have never died."]
        end
        -- company
        local m = self:Mourners(1)[1]
        if m and m.n >= 2 then p[#p + 1] = self:Count("I travelled most often with %s, %d {time|times}.", m.name, m.n) end
    end
    out[#out + 1] = table.concat(p, " ")
    local tt = self:Totals()
    local figures = format(L["%s foes slain  |  %s quests  |  %s km on foot"], self:Int(tt.kills), self:Int(tt.quests),
        self:Dec((tt.steps * 0.9144) / 1000))
    out[#out + 1] = ""
    out[#out + 1] = md and ("*" .. figures .. "*") or figures
    local foot = L["From my travel diary, kept with WoW Forever Diary"]
    out[#out + 1] = md and ("-# " .. foot) or ("(" .. foot .. ")")
    return concat(out, "\n")
end

------------------------------------------------------------------------
-- The transcript window (opened from the settings)
------------------------------------------------------------------------
function UI:ShowTranscript(kind)
    local pop = self.transcript
    if not pop then
        local K = UI.Kit
        pop = K.Floating("Transcript", 600, 480, L["Transcript"])
        local hint = K.Text(pop.body, "small", "railSoft")
        hint:SetPoint("TOPLEFT", 0, 0)
        hint:SetText(L["Ctrl+C copies the selection."])
        local box = K.Box(pop.body, "inset", "line")
        box:SetPoint("TOPLEFT", 0, -22)
        box:SetPoint("BOTTOMRIGHT", 0, 0)
        local sf = CreateFrame("ScrollFrame", nil, box)
        sf:SetPoint("TOPLEFT", 10, -10)
        sf:SetPoint("BOTTOMRIGHT", -10, 10)
        local eb = CreateFrame("EditBox", nil, sf)
        eb:SetMultiLine(true)
        eb:SetAutoFocus(false)
        UI.Skin.Add(eb, function(e)
            local font = UI.TypeFont("small")
            e:SetFont(font, UI.FS(11), "")
            e:SetTextColor(UI.Tok("ink"))
        end)
        eb:SetShadowOffset(0, 0)
        eb:SetWidth(600 - 32 - 20)
        eb:SetMaxLetters(0)
        sf:SetScrollChild(eb)
        eb:SetScript("OnEscapePressed", function(self) self:ClearFocus(); pop:Hide() end)
        eb:SetScript("OnTextChanged", function(self, user)
            if user and pop.text and self:GetText() ~= pop.text then self:SetText(pop.text) end
        end)
        sf:EnableMouseWheel(true)
        sf:SetScript("OnMouseWheel", function(self, delta)
            local range = self:GetVerticalScrollRange() or 0
            self:SetVerticalScroll(math.max(0, math.min(range, (self:GetVerticalScroll() or 0) - delta * 60)))
        end)
        pop.edit, pop.sf, pop.box, pop.hint = eb, sf, box, hint
        -- my journey so far: plain text or Discord (Markdown), the choice is kept
        pop.format = K.Segmented(pop.body, { { "text", L["Plain text"] }, { "md", L["Discord (Markdown)"] } },
            function() return WFD.S and WFD.S.shareMd and "md" or "text" end,
            function(v) if WFD.S then WFD.S.shareMd = v == "md" or nil end UI:ShowTranscript("share") end)
        pop.format:SetPoint("TOPRIGHT", 0, 2)
        self.transcript = pop
    end
    local share = kind == "share"
    pop.title:SetText(share and L["My journey so far"] or kind == "book" and L["For the printed book"]
        or kind == "errors" and L["Report of errors"] or L["Transcript"])
    pop.hint:SetText(kind == "errors" and L["Ctrl+C copies. Paste it into a comment on the addon's page."]
        or kind == "book" and L["Ctrl+C copies. Then open Book.html in the addon folder and paste it there."]
        or L["Ctrl+C copies the selection."])
    pop.format:SetShown(share)
    if share then pop.format:Refresh() end
    pop.box:SetPoint("TOPLEFT", 0, share and -36 or -22)
    local ok, text = pcall(function()
        if share then return WFD:ShareText(WFD.S and WFD.S.shareMd) end
        if kind == "json" then return WFD:ExportJSON() end
        if kind == "book" then return WFD:ExportBook() end
        if kind == "errors" then return WFD:ErrorReport() end
        if kind == "markdown" then return WFD:ExportMarkdown() end
        return WFD:ExportText()
    end)
    if not ok then text = "Error: " .. tostring(text) end
    pop.text = text
    pop.edit:SetText(text)
    pop.sf:SetVerticalScroll(0)
    pop:Show()
    pop.edit:SetFocus()
    pop.edit:HighlightText()
end

------------------------------------------------------------------------
-- Forum / Discord export (Markdown): chapters, days, own thoughts
------------------------------------------------------------------------
function WFD:ExportMarkdown()
    local C = self.C
    local out = {}
    local function add(s) out[#out + 1] = s end
    add("# " .. format(L["Travel Diary of %s"], WFD:FullName(C) or "?"))
    add("*" .. (C.race or "") .. " " .. (C.class or "") .. "*  ")
    add("*" .. format(L["Begun on %s"], self:LongDate(1)) .. "*")
    add("")
    for _, ch in ipairs(UI.Chapters()) do
        add("## " .. L["Chapter"] .. " " .. ch.roman .. " - " .. ch.title)
        add("*" .. ch.sub .. "*")
        add("")
        for _, day in ipairs(ch.days) do
            local f = self:DayFacts(day)
            add("### " .. self:LongDate(day) .. " (" .. format(L["Day %d"], day) .. ")")
            add("")
            add((self:Narrate(day):gsub("\n\n", "\n\n")))
            local own = C.dayNotes and C.dayNotes[day]
            if own and own ~= "" then
                add("")
                add("> **" .. L["My own thoughts:"] .. "** " .. own:gsub("\n", "\n> "))
            end
            if f then
                local d = f.d
                add("")
                add(format("**%s:** %d  |  **%s:** %d  |  **XP:** +%d  |  **%s:** %s",
                    L["Enemies slain"], d.killTotal, L["Quests completed"], #d.qd, d.xp,
                    L["Net"], (f.net < 0 and "-" or "+") .. self:CoinText(math.abs(f.net))))
            end
            add("")
        end
    end
    local t = self:Totals()
    add("---")
    add(format(L["In total: %d kills  |  %d quests  |  %s online  |  %.1f km on foot  |  %d deaths  |  %d jumps"],
        t.kills, t.quests, self:DurationText(t.online), (t.steps * 0.9144) / 1000, t.deaths, t.jumps))
    return concat(out, "\n")
end
