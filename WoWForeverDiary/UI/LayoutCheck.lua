-- /wfd layoutcheck: opens Start, every group and part, every section of the settings and the help in turn and
-- lists writing that runs over the edge of the area it lies in (the window, a box that clips, the width of a
-- scrolling list) or lies on other writing. The findings go to the chat (a short count) and into
-- WFDiaryDB.layoutCheck, one run per size of the writing and style, so that they can be read after a /reload.
-- A tool for testing big writing, not for players.
local ADDON, WFD = ...
local UI = WFD.UI
local floor, max, min, format = math.floor, math.max, math.min, string.format

local SLACK = 2          -- points of overlap that do not count (shadows, rounding)

-- the rectangle the letters of a font string really cover, in the coordinates of the screen
local function inkRect(fs)
    local l, r, t, b = fs:GetLeft(), fs:GetRight(), fs:GetTop(), fs:GetBottom()
    if not (l and r and t and b) then return end
    local s = fs:GetEffectiveScale()
    local w = min(fs:GetStringWidth() or 0, r - l)
    if w <= 0 then return end
    local h = min(fs:GetStringHeight() or 0, max(t - b, fs:GetStringHeight() or 0))
    local j = fs:GetJustifyH()
    if j == "CENTER" then
        l = (l + r) / 2 - w / 2
    elseif j == "RIGHT" then
        l = r - w
    end
    local v = fs:GetJustifyV()
    if v == "BOTTOM" then t = b + h elseif v == "MIDDLE" then t = (t + b) / 2 + h / 2 end
    return l * s, (l + w) * s, t * s, (t - h) * s
end

local function rectOf(f)
    local l, r, t, b = f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
    if not (l and r and t and b) then return end
    local s = f:GetEffectiveScale()
    return { l = l * s, r = r * s, t = t * s, b = b * s }
end

-- every visible font string with the area it must stay in: the nearest frame that clips (a scroll frame
-- only to the sides, its writing may run on below), else the window
local function collect(frame, area, out)
    if frame ~= UI.holder and (frame:GetObjectType() == "ScrollFrame" or (frame.DoesClipChildren and frame:DoesClipChildren())) then
        local rc = rectOf(frame)
        if rc then area = { rc = rc, scroll = frame:GetObjectType() == "ScrollFrame", frame = frame } end
    end
    for _, r in ipairs({ frame:GetRegions() }) do
        if r:GetObjectType() == "FontString" and r:IsVisible() and (r:GetText() or "") ~= "" and r:GetAlpha() > 0.05 then
            out[#out + 1] = { fs = r, area = area }
        end
    end
    for _, ch in ipairs({ frame:GetChildren() }) do
        if ch:IsVisible() then collect(ch, area, out) end
    end
end

local function short(fs)
    local t = (fs:GetText() or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("\n", " ")
    return t:sub(1, 28)
end

-- the open book a font string lies in, when it is open on two pages (K.Spread with a fold: book.split)
local function spreadOf(fs)
    local f = fs:GetParent()
    for _ = 1, 30 do
        if not f then return end
        if f.split and f.fold and f.left and f.right then return f end
        f = f.GetParent and f:GetParent()
    end
end

local stats
local function checkView(tag, issues)
    local root = UI.holder
    local win = rectOf(root)
    if not win then return end
    local list = {}
    collect(root, { rc = win, frame = root }, list)
    stats.views = stats.views + 1
    -- leaves that are mostly empty, headings with nothing under them (K.PageAudit)
    local R = UI.Router
    local v = R and R.cur and UI.ViewInstance and UI.ViewInstance(R.cur.view)
    local sf = v and v.host and UI.Kit.MainScroll(v.host, false)
    for _, msg in ipairs(UI.Kit.PageAudit(sf)) do issues[#issues + 1] = format("%s: %s", tag, msg) end
    stats.strings = stats.strings + #list
    local rects = {}
    for _, e in ipairs(list) do
        local fs, a = e.fs, e.area.rc
        local l, r, t, b = inkRect(fs)
        -- writing scrolled out of its list is not seen and does not count
        if l and not (b >= a.t or t <= a.b or r <= a.l or l >= a.r) then
            rects[#rects + 1] = { fs = fs, area = e.area, l = l, r = r, t = t, b = b }
            -- (the tabs hang out of the book on purpose: their numbers are not over the edge)
            local p = fs:GetParent()
            local over = (p and p.hangsOut) and 0 or max(a.l - l, r - a.r)
            if not e.area.scroll then over = max(over, t - a.t, a.b - b) end
            if over > SLACK then
                issues[#issues + 1] = format("%s: über den Rand (%d) '%s'", tag, floor(over), short(fs))
            end
            -- over the fold of the open book: writing that starts on one page and runs onto the other
            -- (writing on a map printed over both pages lies on the fold on purpose: frames with acrossFold)
            local book = spreadOf(fs)
            local q = fs:GetParent()
            while q and not q.acrossFold do q = q:GetParent() end
            if q then book = nil end
            if book then
                local bl = book:GetLeft()
                if bl then
                    local fold = (bl + book.split) * book:GetEffectiveScale()
                    if l < fold - SLACK and r > fold + SLACK then
                        issues[#issues + 1] = format("%s: über den Falz '%s'", tag, short(fs))
                    end
                end
            end
            -- shortened by the client: a text that wraps and still does not fit ("abgeschnitten"), or one line cut
            -- with "..." ("gekürzt"). Not counted: filler and writing whose tooltip shows it whole (fs.mayCut), and
            -- a text limited to some lines on purpose (SetMaxLines)
            local cut = UI.IsCut and UI.IsCut(fs) or (fs.IsTruncated and fs:IsTruncated())
            if cut and not fs.mayCut then
                -- (how wide the text would be, how wide its room is, its size and where it stands: which text it is
                -- can be told without the game, 9.12.)
                local need = (fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth()) or 0
                local _, size = fs:GetFont()
                local where = format("%d of %d px, %dpt, x %d y %d", floor(need), floor(fs:GetWidth() or 0), floor(size or 0),
                    floor(l - a.l), floor(a.t - t))
                if fs:CanWordWrap() then
                    if (fs:GetMaxLines() or 0) == 0 then
                        issues[#issues + 1] = format("%s: abgeschnitten '%s' (%s)", tag, short(fs), where)
                    end
                else
                    issues[#issues + 1] = format("%s: gekürzt '%s' (%s)", tag, short(fs), where)
                end
            end
        end
    end
    -- overlaps only between writing in the same area (a menu or a tip over a list is meant to cover it)
    for i = 1, #rects do
        local a = rects[i]
        for j = i + 1, #rects do
            local b = rects[j]
            if a.area.frame == b.area.frame and not (a.fs.turned or b.fs.turned or a.fs.overlay or b.fs.overlay) then
                local w = min(a.r, b.r) - max(a.l, b.l)
                local h = min(a.t, b.t) - max(a.b, b.b)
                -- a single letter or sign (an initial, a counter, "?") may lie on other writing
                local single = #short(a.fs) <= 2 or #short(b.fs) <= 2
                if w > SLACK and h > SLACK and not single then
                    issues[#issues + 1] = format("%s: überdeckt '%s' / '%s'", tag, short(a.fs), short(b.fs))
                end
            end
        end
    end
end

-- the round: the same places ui_sim opens
local function stops()
    local list = { { "start", function() UI:OpenStart() end } }
    for _, g in ipairs(UI.NAV or {}) do
        list[#list + 1] = { "group " .. g.key, function() UI.Router.Go(UI.GroupRoute(g)) end }
        for _, key in ipairs(UI.PartsOf(g)) do
            -- (a part kept for the whole account too: this character's side, then the one of all characters)
            local sides = UI.COLLECTION[key] and UI.COLLECTION[key].scope and UI.PartRoute(key).view
            if sides then
                list[#list + 1] = { "all of " .. key, function() UI.Router.Go({ view = sides, scope = "account" }) end }
            end
            list[#list + 1] = { "part " .. key, function() UI.Router.Go(sides and { view = sides, scope = "own" } or UI.PartRoute(key)) end }
            -- a list also with its first entry open on the right page (the report of the entry)
            local view = UI.PART_VIEW and UI.PART_VIEW[key]
            if type(view) == "string" and UI.COLLECTION and UI.COLLECTION[key] and UI.COLLECTION[key].detail then
                list[#list + 1] = { "entry " .. key, function()
                    local v = UI.ViewInstance and UI.ViewInstance(view)
                    if v and v.order and v.order[1] ~= nil and v.Select then v:Select(v.order[1]) end
                end }
                -- and with the entry whose name is the longest (the heads and figures of its report must fit too)
                list[#list + 1] = { "long entry " .. key, function()
                    local v = UI.ViewInstance and UI.ViewInstance(view)
                    local def = UI.COLLECTION[key]
                    if not (v and v.Select and def.keyOf and UI.EntryName) then return end
                    local best, bestLen
                    for _, sec in ipairs(v.sections or {}) do
                        for _, e in ipairs(sec.items or {}) do
                            local k = def.keyOf(e)
                            local name = k ~= nil and UI.EntryName(def, e)
                            if type(name) == "string" then
                                local len = #(name:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
                                if not bestLen or len > bestLen then best, bestLen = k, len end
                            end
                        end
                    end
                    if best ~= nil then v:Select(best) end
                end }
            end
        end
    end
    for i = 1, #UI.SettingsSchema() do
        list[#list + 1] = { "settings " .. i, function() UI.Router.Go({ view = "settings", section = i }) end }
    end
    list[#list + 1] = { "help", function() UI.Router.Go({ view = "help" }) end }
    return list
end

function UI:LayoutCheck(done)
    if not self.inShell then
        if self.OpenStart then self:OpenStart() end
        C_Timer.After(0.5, function() if self.inShell then self:LayoutCheck(done) end end)
        return
    end
    local issues, list = {}, stops()
    stats = { views = 0, strings = 0, errors = {} }
    local fontPct = floor((UI.FONT_SCALE or 1) * 100 + 0.5)
    local w, h = self.holder:GetSize()
    local p = "|cffffd100WoW Forever Diary:|r "
    print(p .. format("Prüfe %d Ansichten bei %d %% Schrift, Fenster %dx%d ...", #list, fontPct, floor(w), floor(h)))
    local i = 0
    local ticker
    -- each place is opened, then checked one tick later, when the game has laid it out
    ticker = C_Timer.NewTicker(0.1, function()
        if i > 0 then
            local ok, err = pcall(checkView, list[i][1], issues)
            if not ok and #stats.errors < 5 then stats.errors[#stats.errors + 1] = tostring(err) end
        end
        i = i + 1
        if i > #list then
            ticker:Cancel()
            if type(WFD.S.layoutCheck) ~= "table" or WFD.S.layoutCheck.issues then WFD.S.layoutCheck = {} end
            WFD.S.layoutCheck[format("%d %s %dx%d", fontPct, UI.THEME or "codex", floor(w), floor(h))] = {
                t = time(), views = #list, issues = issues, stats = stats }
            self:OpenStart()
            print(p .. format("%d Funde, gespeichert in WFDiaryDB.layoutCheck (nach /reload lesbar).", #issues))
            if done then C_Timer.After(0.5, done) end
            for k = 1, min(8, #issues) do print("  " .. issues[k]) end
            for _, e in ipairs(stats.errors) do print("  Fehler: " .. e) end
            return
        end
        local ok, err = pcall(list[i][2])
        if not ok and #stats.errors < 5 then stats.errors[#stats.errors + 1] = list[i][1] .. ": " .. tostring(err) end
    end)
end

-- /wfd tour: opens the same places one after the other and takes a picture of the screen at each, for looking
-- at all of the book at once. The names of the places go into WFDiaryDB.tour in the order of the pictures.
-- A tool for working on the look, not for players.
function UI:Tour(done)
    if not self.inShell then
        if self.OpenStart then self:OpenStart() end
        C_Timer.After(0.5, function() if self.inShell then self:Tour(done) end end)
        return
    end
    local list, i, step = stops(), 0, 0
    local shots = {}
    local p = "|cffffd100WoW Forever Diary:|r "
    print(p .. format("Rundgang: %d Bilder ...", #list))
    local ticker
    -- three ticks a place: open, picture, rest (the game writes the picture in the next frame)
    ticker = C_Timer.NewTicker(0.6, function()
        step = step % 3 + 1
        if step == 1 then
            i = i + 1
            if i > #list then
                ticker:Cancel()
                if type(WFD.S.tour) ~= "table" or WFD.S.tour.stops then WFD.S.tour = {} end
                WFD.S.tour[format("%s %d", UI.THEME or "codex", floor((UI.FONT_SCALE or 1) * 100 + 0.5))] = { t = time(), stops = shots }
                self:OpenStart()
                print(p .. "Rundgang fertig, Liste in WFDiaryDB.tour.")
                if done then C_Timer.After(0.5, done) end
                return
            end
            pcall(list[i][2])
        elseif step == 2 then
            shots[#shots + 1] = { list[i][1], date("%H%M%S") }
            Screenshot()
        end
    end)
end

-- /wfd layoutcheck all and /wfd tour all: the same in every style (and for the check every size of the writing),
-- one after the other; the style and the size of the writing are set back afterwards
local STYLES = { "codex", "parchment", "modern", "contrast" }
local function every(combos, run, small)
    local theme, scale = UI.THEME or "codex", UI.FONT_SCALE or 1
    -- (both figures of the size: "a and f()" would keep only the first)
    local w0, h0
    if UI.holder then w0, h0 = UI.holder:GetSize() end
    -- (kept in the saved settings: a run broken off by closing, reloading or logging out would otherwise leave the
    -- book in the style of the last round; the next loading sets it back, see Themes.lua)
    WFD.S.styleBack = { theme = theme, scale = scale }
    local i = 0
    local function nextOne()
        i = i + 1
        local c = combos[i]
        if not c then
            WFD.S.styleBack = nil
            UI.SetTheme(theme)
            UI.SetFontScale(scale)
            if small and w0 and h0 and UI.holder then UI.holder:SetSize(w0, h0) end
            print("|cffffd100WoW Forever Diary:|r Alle Durchgänge fertig, Stil und Schrift zurückgestellt.")
            return
        end
        UI.SetTheme(c[1])
        UI.SetFontScale(c[2])
        -- the smallest window for this size of the writing
        if small and UI.holder and UI.MinShellSize then UI.holder:SetSize(UI.MinShellSize()) end
        C_Timer.After(1, function() run(nextOne) end)
    end
    nextOne()
end
-- (styles: only these, e.g. { "codex", "parchment" } for /wfd layoutcheck book, the two styles of the book)
-- (sizes: only these sizes of the writing, e.g. { 1.75, 2 } for /wfd layoutcheck large)
function UI:LayoutCheckAll(small, styles, sizes)
    -- the book open first: opening it gives the window its kept size, which would undo the smallest one
    if not self.inShell then
        if self.OpenStart then self:OpenStart() end
        C_Timer.After(0.6, function() if self.inShell then self:LayoutCheckAll(small, styles, sizes) end end)
        return
    end
    local combos = {}
    for _, st in ipairs(styles or STYLES) do
        for _, k in ipairs(sizes or { 1, 1.2, 1.5 }) do combos[#combos + 1] = { st, k } end
    end
    WFD.S.layoutCheck = {}
    every(combos, function(done) UI:LayoutCheck(done) end, small)
end
function UI:TourAll()
    local combos = {}
    for _, st in ipairs(STYLES) do combos[#combos + 1] = { st, UI.FONT_SCALE or 1 } end
    every(combos, function(done) UI:Tour(done) end)
end

-- for looking at one place of the round by hand: UI:ShowStop("long entry bestiary") opens the part, then the stop
function UI:ShowStop(tag)
    local part = tag:match("entry (.+)$")
    for _, s in ipairs(stops()) do
        if part and s[1] == "part " .. part then pcall(s[2]) end
    end
    C_Timer.After(0.3, function()
        for _, s in ipairs(stops()) do if s[1] == tag then pcall(s[2]) end end
    end)
end

-- /wfd pages: the leaves of the open place as the game measures them (height of the page, of the content, where the
-- leaves begin, what lies near the foot of the first leaf), to compare with the load test
-- /wfd paint: for every painted memory in sight, where its land comes from (play test 5.12., "SEN" at the edge):
-- the map of the moment, what the game says of it, its art and the tiles that were laid, and why none were
function UI:PaintReport()
    local p = "|cffffd100WoW Forever Diary:|r "
    local n = 0
    local function mapLine(id)
        local mi = id and C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(id)
        if not mi then return tostring(id) .. " (unbekannt)" end
        return string.format("%s %q Typ %s, Eltern %s", tostring(id), tostring(mi.name), tostring(mi.mapType), tostring(mi.parentMapID))
    end
    for f in pairs(UI.PAINTINGS or {}) do
        if f:IsVisible() then
            n = n + 1
            local ev, li = f.ev or {}, f.landInfo or {}
            print(p .. string.format("Bild %d: %s (Art %s)", n, tostring(ev.s), tostring(ev.k)))
            print("  Karte des Moments: " .. mapLine(ev.map) .. string.format(", Stelle %.3f / %.3f", ev.x or -1, ev.y or -1))
            if li.parent or (ev.map and C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(ev.map)) then
                local mi = C_Map.GetMapInfo(ev.map)
                if mi and mi.parentMapID then print("  Elternkarte: " .. mapLine(mi.parentMapID)) end
            end
            local layers = ev.map and C_Map and C_Map.GetMapArtLayers and C_Map.GetMapArtLayers(ev.map)
            for i, l in ipairs(layers or {}) do
                print(string.format("  Ebene %d: %d x %d, Kacheln %d x %d, Zoom %s bis %s", i, l.layerWidth or 0, l.layerHeight or 0,
                    l.tileWidth or 0, l.tileHeight or 0, tostring(l.minScale), tostring(l.maxScale)))
            end
            if li.map ~= ev.map then print("  |cffff6060Land gezeichnet fuer Karte " .. tostring(li.map) .. ", nicht fuer diese|r") end
            if li.used then
                print(string.format("  Land: ja, Massstab %.3f, Versatz %.0f / %.0f, Bild %.0f x %.0f", li.scale or 0, li.ox or 0, li.oy or 0, li.cw or 0, li.ch or 0))
                print("  Kacheln (Nr=Datei): " .. table.concat(li.tiles or {}, ", "))
            else
                print("  Land: nein (" .. tostring(li.why) .. ")")
            end
            -- (what is really shown: tiles left from a moment painted before would show here)
            local shown = {}
            for idx, t in pairs(f.landTiles or {}) do if t:IsShown() then shown[#shown + 1] = tostring(idx) end end
            print("  Sichtbare Kacheln: " .. (#shown > 0 and table.concat(shown, ", ") or "keine"))
        end
    end
    local here = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    print(p .. "Hier: " .. mapLine(here))
    if n == 0 then print(p .. "Kein gemaltes Andenken zu sehen: den Tag mit dem Bild aufschlagen.") end
end

function UI:PagesReport()
    local K, R = UI.Kit, UI.Router
    local p = "|cffffd100WoW Forever Diary:|r "
    local v = R.cur and UI.ViewInstance(R.cur.view)
    if not (v and v.host and v.host:IsShown()) then print(p .. "Kein Teil offen.") return end
    local sf = K.MainScroll(v.host, false)
    local list = {}
    if sf then list[1] = sf end
    local r = K.RightScroll(v.host)
    if r and r ~= sf then list[#list + 1] = r end
    -- (the diary writes a day twice, for the left and the right page: both cuts must agree)
    for _, rp in ipairs({ v.readL, v.read }) do
        local s = rp and rp.scroll
        if s and s.paged and s ~= sf and s ~= r then list[#list + 1] = s end
    end
    if #list == 0 then print(p .. R.cur.view .. ": nur ein Blatt.") return end
    for _, s in ipairs(list) do
        local H = s.slot and s.slot:GetHeight() or 0
        local pages = s:Pages()
        local cut = {}
        for i = 1, math.min(6, #pages) do cut[#cut + 1] = format("%d-%d", floor(pages[i][1]), floor(pages[i][2])) end
        local br = {}
        for i = 1, math.min(24, #(s.breaks or {})) do br[#br + 1] = floor(s.breaks[i]) end
        print(p .. format("%s: Seite %d hoch, Inhalt %d, %d Blätter (%s), Blatt %d", R.cur.view, floor(H),
            floor(s.contentH or 0), #pages, table.concat(cut, " "), s.page or 1))
        print("  Umbruchstellen: " .. (#br > 0 and table.concat(br, " ") or "aus der Lage")
            .. format(", geschnitten bei %d, sichtbar %s", floor(s.cutH or 0), s:IsVisible() and "ja" or "nein"))
        for _, msg in ipairs(K.PageAudit(s)) do print("  Fund: " .. msg) end
    end
    local ini = UI.lastInitial
    if R.cur.view == "diary" and ini then
        print(format("  Initiale: Zeile %.1f, Kasten %d (Rahmen %d), Buchstabe %s pt, Text daneben %d hoch",
            ini.lineH or 0, ini.box or 0, ini.frameH or 0, tostring(ini.font), floor(ini.beside or 0)))
    end
    if R.cur.view == "settings" and v.panes and v.panes[v.section] then
        for i, c in ipairs(v.panes[v.section].controls) do
            local f = c.frames and c.frames[1]
            local top = f and f.GetTop and f:GetTop()
            local base = sf and sf.content and sf.content:GetTop()
            -- (how far the switch really reaches: the lowest of its parts, against the height it told)
            local low
            for _, fr in ipairs(c.frames or {}) do
                local b = fr and fr.IsShown and fr:IsShown() and fr.GetBottom and fr:GetBottom()
                if b and (not low or b < low) then low = b end
            end
            print(format("  Schalter %d: oben %s, unten %s", i, (top and base) and floor(base - top) or "?",
                (low and base) and floor(base - low) or "?"))
        end
    end
end
