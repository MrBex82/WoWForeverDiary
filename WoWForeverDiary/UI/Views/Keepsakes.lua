-- The last parts of the old book on the travel desk: the landmarks, the waters and tackle, the library, the family
-- book, the time capsule and, for a hardcore character who fell, the page in memoriam.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local R = UI.Router
local K = UI.Kit
local floor, max, min, format = math.floor, math.max, math.min, string.format

-- (labels are keys, translated when the view is built:
-- L["All"] L["Found"] L["Books"] L["Notes"] L["Plaques"] L["To read later"] L["Newest first"] L["A to Z"] L["By area"])

-- a part that only shows when it has something (the register asks)
UI.PART_ENABLED = UI.PART_ENABLED or {}

------------------------------------------------------------------------
-- Landmarks
------------------------------------------------------------------------
UI.CollectionView({
    key = "landmarks", label = "Landmarks", group = "world",
    chips = { { "all", "All" }, { "found", "Found" } },
    lead = function()
        local _, found, total = WFD:LandmarkState()
        if (found or 0) == 0 then return nil end
        return WFD:Count("I have found %d of %d landmarks.", found, total)
    end,
    -- each group with its share found (the whole is in the lead already: "11 / 81 landmarks" said it twice, 8.12.)
    summary = function()
        local groups, found, total = WFD:LandmarkState()
        local out = {}
        for _, g in ipairs(groups or {}) do
            out[#out + 1] = { g.found .. " / " .. g.total, L[g.def.label], nil, g.found >= g.total and g.total > 0 and "pos" or nil }
        end
        if #out == 0 then out[1] = { (found or 0) .. " / " .. (total or 0), L["Landmarks"] } end
        return out
    end,
    data = function(state)
        local groups = WFD:LandmarkState()
        local out = {}
        for _, g in ipairs(groups) do
            local items = {}
            for _, it in ipairs(g.items) do
                -- what is still waiting stays a secret: it is counted, not named
                if it.found and UI.ListMatches(state.q, it.name) then items[#items + 1] = it end
            end
            table.sort(items, function(a, b) return (a.t or 0) > (b.t or 0) end)
            if state.chip ~= "found" and g.found < g.total and (state.q or "") == "" then
                items[#items + 1] = { pending = g.total - g.found }
            end
            if #items > 0 then
                out[#out + 1] = { title = L[g.def.label], right = g.found .. " / " .. g.total, frac = g.found / max(1, g.total), items = items }
            end
        end
        return out
    end,
    row = {
        h = 44,
        make = UI.ListRow,
        fill = function(row, item)
            local it = item.entry
            if it.pending then
                row:Set({ icon = "Interface\\Icons\\INV_Misc_QuestionMark", ring = { 0.46, 0.39, 0.30 },
                    name = format(L["%d still to find"], it.pending), nameKey = "muted" })
                return
            end
            row:Set({ icon = UI.IconPath({ it.icon }, "sight"), ring = WFD.METALS and WFD.METALS[3].col or { 0.86, 0.62, 0.18 },
                name = it.name, sub = it.t and date(WFD.loc.date .. " %H:%M", it.t) or nil,
                right = it.day and format(L["Day %d"], it.day) or nil,
                go = function(button)
                    if button == "RightButton" then UI:OpenDay(it.day) return end
                    UI.SelectIn("landmarks", it.id)
                end })
        end,
    },
    -- the report of a landmark found: when, the moment it is kept as, and where on the map
    detail = function(rp, id)
        local found, group
        for _, g in ipairs((WFD:LandmarkState())) do
            for _, it in ipairs(g.items) do if it.id == id and it.found then found, group = it, g end end
        end
        if not found then return end
        rp:Kicker(L[group.def.label])
        rp:Title(found.name)
        rp:Icons({ { UI.IconPath({ found.icon }, "sight") } })
        rp:DayLink(found.day, found.t)
        for _, ev in ipairs(WFD.C.events or {}) do
            if ev.k == "landmark" and ev.landmark == id then
                if ev.gear and next(ev.gear) then rp:Picture(ev, 140) end
                if ev.map then
                    rp:Link(L["Show on the world map"], nil, function() UI.Router.Go({ view = "world", map = ev.map }) end)
                end
                break
            end
        end
    end,
    keyOf = function(it) return it.id end,
    newAt = function(it) return it.found and it.t or nil end,
    empty = function()
        local _, _, total = WFD:LandmarkState()
        if total == 0 then return L["This game client knows none of the landmarks."] end
        return L["Nothing matches this choice."]
    end,
})

------------------------------------------------------------------------
-- Waters and tackle
------------------------------------------------------------------------
UI.PART_ENABLED.fishwaters = function()
    local C = WFD.C
    return C and (next(C.catchZone or {}) ~= nil or next(C.tackle or {}) ~= nil)
end

UI.ReportView({
    key = "fishwaters", label = "Waters and tackle", group = "hunt", spread = true,
    fill = function(rp)
        local C = WFD.C
        rp:Title(L["Waters and tackle"], "display")
        rp:Text(L["Where it bites, and what I fished with"], "soft", "small", 12)
        rp:Tiles({ { C.catchCasts or 0, L["Casts in all"] }, { C.catchLured or 0, L["Casts with a lure"] } }, 2,
            L["{1} {1:cast|casts} in all, {2} of them with a lure."])
        local waters = {}
        for map, z in pairs(C.catchZone or {}) do
            if (z.casts or 0) > 0 then waters[#waters + 1] = { map = map, z = z } end
        end
        table.sort(waters, function(a, b) return a.z.casts > b.z.casts end)
        rp:Head(L["Waters"], tostring(#waters))
        if #waters == 0 then rp:Text(L["Nothing has bitten yet."], "soft", "body") end
        for i, w in ipairs(waters) do
            local rate = min(1, (w.z.loot or 0) / max(1, w.z.casts))
            local map = w.map
            rp:Line({ name = WFD:MapName(map) or "?", num = i, col = { 0.34, 0.58, 0.86 },
                right = WFD:Count("%d caught in %d casts", w.z.loot or 0, w.z.casts), frac = rate,
                go = function() R.Go({ view = "world", map = map }) end,
                tip = { WFD:MapName(map) or "?", L["Show on the world map"] } })
        end
        -- the tackle on the right page
        rp:Turn()
        local rods = {}
        for id, r in pairs(C.tackle or {}) do rods[#rods + 1] = { id = id, r = r } end
        table.sort(rods, function(a, b) return (a.r.n or 0) > (b.r.n or 0) end)
        rp:Head(L["Tackle"], tostring(#rods))
        if #rods == 0 then rp:Text(L["No fishing pole seen yet."], "soft", "body") end
        for _, e in ipairs(rods) do
            local icon, label = UI.TackleLook(e.id, e.r)
            rp:Line({ name = e.r.name or "?", icon = icon, col = { 0.55, 0.45, 0.30 }, sub = label,
                right = WFD:Count("%d casts", e.r.n or 0), link = e.r.link })
        end
    end,
})

------------------------------------------------------------------------
-- The library
------------------------------------------------------------------------
local LEATHER = {
    { 0.45, 0.18, 0.12 }, { 0.16, 0.30, 0.22 }, { 0.20, 0.24, 0.42 }, { 0.42, 0.30, 0.12 }, { 0.34, 0.14, 0.30 },
    { 0.50, 0.38, 0.20 },
}
local function spine(id, b)
    if b.kind == "plaque" then return { 0.18, 0.25, 0.34 } end      -- (a copy of a plaque: bound in blue cloth)
    if b.kind == "note" then return { 0.78, 0.68, 0.46 } end
    local h = 0
    for i = 1, #id do h = (h * 31 + id:byte(i)) % 9973 end
    return LEATHER[h % #LEATHER + 1]
end
local function kindWord(b)
    if b.kind == "plaque" then return L["Copy of a plaque"] end
    if b.kind == "note" then return L["Note"] end
    return L["Book"]
end

------------------------------------------------------------------------
-- The shelf: the right page of the library (10.12., the plan of a shelf taken up again). Books stand as
-- leather spines, as thick as they have pages, with the title on a label; the plaques stand beside them as a row
-- of copies bound in blue cloth, numbered; notes lie flat in a pile. A spine shows its book on the mouse and
-- opens it on a click; a book to read later has a red ribbon.
------------------------------------------------------------------------
local SHELF_H, BOARD, ROWS, INSET, CAP = 176, 12, 3, 12, 10
local ROMAN = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII" }

local function hashOf(id)
    local h = 0
    for i = 1, #id do h = (h * 31 + id:byte(i)) % 9973 end
    return h
end
local function pageCount(b)
    local n = 0
    for _ in pairs(b.pages or {}) do n = n + 1 end
    return n
end

local function spineTip(s)
    local e = s.entry
    if not e then return end
    local b = e.b
    local n = pageCount(b)
    local lines = { kindWord(b) .. (b.zone and (", " .. b.zone) or "") .. (b.t and (", " .. date(WFD.loc.date, b.t)) or ""),
        WFD:Count("%d {page|pages}", n) }
    if b.later then lines[#lines + 1] = { L["To read later"], 0.9, 0.45, 0.4 } end
    K.ShowTip(s, b.title or "?", lines, "ANCHOR_TOP")
end

-- the pictures (tools/gen_foliant.lua, shelf_*): spines in grey leather and cloth that take the colour of the book,
-- their gilt apart; the bands and the label stand at these fractions of the height
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\foliant\\"
local SPINE_LABEL, CLOTH_LABEL = { 0.20, 0.80 }, { 0.22, 0.86 }
local CLOTH_MARK = 0.115                   -- the middle of the field at the head of a copy, for its number

local function picture(parent, name, layer, sub)
    local t = parent:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0)
    t:SetTexture(MEDIA .. name)
    return t
end

local function makeSpine(parent)
    local s = CreateFrame("Button", nil, parent)
    s.leather = picture(s, "shelf_spine", "ARTWORK", 0)
    s.leather:SetAllPoints()
    s.gilt = picture(s, "shelf_spine_gilt", "ARTWORK", 1)
    s.gilt:SetAllPoints()
    s.title = s:CreateFontString(nil, "OVERLAY")
    s.title:SetWordWrap(false)
    s.title:SetRotation(math.pi / 2)
    s.mark = s:CreateFontString(nil, "OVERLAY")
    s.ribbon = picture(s, "ribbon", "OVERLAY", 1)
    s.ribbon:SetTexCoord(0, 0.5, 0, 100 / 128)
    s.ribbon:SetVertexColor(0.62, 0.12, 0.10)
    s.ribbon:SetSize(6, 38)
    s.ribbon:SetPoint("TOPRIGHT", s, "TOPRIGHT", -5, 10)
    -- the shadow it throws on the back of the shelf
    s.cast = parent:CreateTexture(nil, "BORDER", nil, 3)
    s.cast:SetColorTexture(0, 0, 0, 0.35)
    s:SetScript("OnEnter", function(self)
        self:SetPoint("BOTTOMLEFT", self.at[1], self.at[2] + 4)
        self.leather:SetVertexColor(min(1, self.col[1] * 1.3), min(1, self.col[2] * 1.3), min(1, self.col[3] * 1.3))
        spineTip(self)
    end)
    s:SetScript("OnLeave", function(self)
        self:SetPoint("BOTTOMLEFT", self.at[1], self.at[2])
        self.leather:SetVertexColor(self.col[1], self.col[2], self.col[3])
        GameTooltip:Hide()
    end)
    s:SetScript("OnHide", function(self) self.cast:Hide() end)
    s:SetScript("OnClick", function(self) if self.entry then UI.SelectIn("library", self.entry.id) end end)
    return s
end

local function paintSpine(s, e, w, h, col, mark)
    s.entry = e
    s:SetSize(w, h)
    local cloth = mark ~= nil
    s.leather:SetTexture(MEDIA .. (cloth and "shelf_cloth" or "shelf_spine"))
    s.gilt:SetTexture(MEDIA .. (cloth and "shelf_cloth_gilt" or "shelf_spine_gilt"))
    -- (old leather: the colour of the book drawn a third towards brown, not as bright as on the list)
    local function aged(i, brown) return min(1, (col[i] * 0.66 + brown * 0.34) * 0.92) end
    s.col = { aged(1, 0.34), aged(2, 0.22), aged(3, 0.13) }
    s.leather:SetVertexColor(s.col[1], s.col[2], s.col[3])
    -- the title runs up the label (turned on its side, so its width is the height of the label)
    local lab = cloth and CLOTH_LABEL or SPINE_LABEL
    local top, bottom = floor(h * lab[1]), floor(h * (1 - lab[2]))
    local size = cloth and 9 or (w >= 30 and 11 or 10)
    s.title:SetFont(UI.HEAD, size, "")
    s.title:SetTextColor(0.96, 0.84, 0.52)
    s.title:SetShadowColor(0, 0, 0, 0.9)
    s.title:SetShadowOffset(1, -1)
    s.title:SetSize(max(10, h - top - bottom - 10), size + 4)
    s.title:ClearAllPoints()
    s.title:SetPoint("CENTER", s, "TOP", 0, -(top + (h - top - bottom) / 2))
    s.title:SetText(e.b.title or "?")
    s.mark:SetFont(UI.HEAD, 9, "")
    s.mark:SetTextColor(0.96, 0.80, 0.45)
    s.mark:SetShadowColor(0, 0, 0, 0.9)
    s.mark:SetShadowOffset(1, -1)
    s.mark:ClearAllPoints()
    s.mark:SetPoint("CENTER", s, "TOP", 0, -floor(h * CLOTH_MARK))
    s.mark:SetText(mark or "")
    s.mark:SetShown(cloth)
    s.ribbon:SetShown(e.b.later and true or false)
    s:Show()
end

local function makeNote(parent)
    local n = CreateFrame("Button", nil, parent)
    n.paper = picture(n, "shelf_note", "ARTWORK", 0)
    n.paper:SetAllPoints()
    n.paper:SetTexCoord(0, 1, 0, 12 / 16)
    n:SetScript("OnEnter", function(self) self.paper:SetVertexColor(1, 0.92, 0.75); spineTip(self) end)
    n:SetScript("OnLeave", function(self) self.paper:SetVertexColor(1, 1, 1); GameTooltip:Hide() end)
    n:SetScript("OnClick", function(self) if self.entry then UI.SelectIn("library", self.entry.id) end end)
    return n
end

local function makeShelf(parent)
    local f = CreateFrame("Frame", nil, parent)
    f.back = picture(f, "shelf_back", "BACKGROUND", 0)
    f.back:SetAllPoints()
    f.sideL = picture(f, "shelf_post", "BORDER", 4)
    f.sideR = picture(f, "shelf_post", "BORDER", 4)
    f.sideR:SetTexCoord(1, 0, 0, 1)
    f.capT = picture(f, "shelf_board", "BORDER", 5)       -- the top of the case
    f.boards = {}
    for i = 1, ROWS do
        local b = { wood = picture(f, "shelf_board", "BORDER", 5), shadow = picture(f, "shelf_shade", "BORDER", 2),
            under = picture(f, "shelf_shade", "BORDER", 6) }
        b.shadow:SetAlpha(0.75)
        b.under:SetAlpha(0.5)
        f.boards[i] = b
    end
    f.spines, f.notes = {}, {}
    f.more = K.Text(f, "small", "soft", "CENTER")
    return f
end

local function drawShelf(f, w)
    local list = WFD:Library()
    local books, plaques, notes = {}, {}, {}
    for _, e in ipairs(list) do
        local kind = e.b.kind or "book"
        if kind == "plaque" then plaques[#plaques + 1] = e
        elseif kind == "note" then notes[#notes + 1] = e
        else books[#books + 1] = e end
    end
    -- the thick books first, then the row of copies in the order they were read
    table.sort(books, function(a, b) return pageCount(a.b) > pageCount(b.b) end)
    local h = f:GetHeight()
    local POST = 8
    f.sideL:ClearAllPoints()
    f.sideL:SetPoint("TOPLEFT", 0, CAP); f.sideL:SetPoint("BOTTOMLEFT"); f.sideL:SetWidth(POST)
    f.sideR:ClearAllPoints()
    f.sideR:SetPoint("TOPRIGHT", 0, CAP); f.sideR:SetPoint("BOTTOMRIGHT"); f.sideR:SetWidth(POST)
    f.capT:ClearAllPoints()
    f.capT:SetPoint("BOTTOMLEFT", f, "TOPLEFT", -3, 0); f.capT:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 3, 0)
    f.capT:SetHeight(CAP)
    local rows = f.rows or 1
    for i, b in ipairs(f.boards) do
        local shown = i <= rows
        for _, t in pairs(b) do t:SetShown(shown) end
        if shown then
            local y = h - i * (SHELF_H + BOARD)       -- (from the bottom of the frame)
            b.wood:ClearAllPoints()
            b.wood:SetPoint("BOTTOMLEFT", -3, y); b.wood:SetPoint("BOTTOMRIGHT", 3, y); b.wood:SetHeight(BOARD)
            -- the board above throws its shadow on the back; this one darkens what stands just under it
            b.shadow:ClearAllPoints()
            b.shadow:SetPoint("TOPLEFT", POST, -(i - 1) * (SHELF_H + BOARD)); b.shadow:SetPoint("TOPRIGHT", -POST, -(i - 1) * (SHELF_H + BOARD))
            b.shadow:SetHeight(46)
            b.under:ClearAllPoints()
            b.under:SetPoint("TOPLEFT", b.wood, "BOTTOMLEFT", 3, 0); b.under:SetPoint("TOPRIGHT", b.wood, "BOTTOMRIGHT", -3, 0)
            b.under:SetHeight(8)
            if i == rows then b.under:Hide() end
        end
    end
    -- set the pieces row by row, left to right; what does not fit is told below
    local row, x, ns, nn, left = 1, INSET, 0, 0, 0
    local inner = w - INSET
    local function base(r) return h - r * (SHELF_H + BOARD) + BOARD - 2 end
    local function room(width)
        if x + width > inner then
            row, x = row + 1, INSET
        end
        return row <= rows
    end
    local function put(e, width, height, col, mark, lean)
        if not room(width) then left = left + 1 return end
        ns = ns + 1
        local s = UI.Take(f.spines, ns, function() return makeSpine(f) end)
        s:SetFrameLevel(f:GetFrameLevel() + 2)
        paintSpine(s, e, width, height, col, mark)
        s.at = { x, base(row) }
        s:ClearAllPoints()
        s:SetPoint("BOTTOMLEFT", x, base(row))
        -- a thin shadow on the back of the shelf to the right of the spine (the light comes from the upper left)
        s.cast:ClearAllPoints()
        s.cast:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", x + width, base(row))
        s.cast:SetSize(3, height - 6)
        s.cast:Show()
        x = x + width + 1
    end
    for _, e in ipairs(books) do
        local n = pageCount(e.b)
        local width = min(46, max(22, 18 + n * 2))
        local height = SHELF_H - 14 - (hashOf(e.id) % 5) * 8
        put(e, width, height, spine(e.id, e.b))
    end
    if #books > 0 and #plaques > 0 then x = x + 6 end
    for i, e in ipairs(plaques) do
        put(e, 26, SHELF_H - 36, spine(e.id, e.b), ROMAN[(i - 1) % #ROMAN + 1])
    end
    -- the notes in piles of up to six, beside the rest
    if #notes > 0 then x = x + 8 end
    local pile = 0
    for i, e in ipairs(notes) do
        if pile == 0 and not room(76) then left = left + (#notes - i + 1) break end
        nn = nn + 1
        local n = UI.Take(f.notes, nn, function() return makeNote(f) end)
        n:SetFrameLevel(f:GetFrameLevel() + 2 + pile)
        n.entry = e
        n:SetSize(72 - (pile % 2) * 4, 12)
        n:ClearAllPoints()
        n:SetPoint("BOTTOMLEFT", x + (pile % 2) * 3, base(row) + pile * 8)
        n:Show()
        pile = pile + 1
        if pile == 6 then pile = 0; x = x + 78 end
    end
    UI.HideRest(f.spines, ns)
    UI.HideRest(f.notes, nn)
    if left > 0 then
        f.more:SetText(WFD:Count("%d more {stands|stand} in the list on the left.", left))
        f.more:ClearAllPoints()
        f.more:SetPoint("TOP", f, "BOTTOM", 0, -4)
        f.more:Show()
    else
        f.more:Hide()
    end
end

local function shelfPage(rp)
    local list = WFD:Library()
    rp:Title(L["My shelf"], "display")
    -- as many boards as the shelf needs (a book of average thickness), up to three
    local perRow = max(1, floor((rp.w - INSET) / 30))
    local rows = min(ROWS, max(1, math.ceil(#list / perRow)))
    if #list == 0 then rows = 1 end
    local h = rows * (SHELF_H + BOARD)
    rp:Gap(CAP)
    local f = rp:Piece("shelf", h, makeShelf, function(fr, w)
        fr.rows = rows
        drawShelf(fr, w)
    end)
    if f.more:IsShown() then rp:Gap(14) end
    local thick, pages
    for _, e in ipairs(list) do
        local n = pageCount(e.b)
        if (e.b.kind or "book") == "book" and n > (pages or 1) then thick, pages = e, n end
    end
    if thick then
        rp:Say(L["The thickest is {1} with {2} {2:page|pages}."],
            { { thick.b.title or "?", nil, function() UI.SelectIn("library", thick.id) end }, { pages } })
    end
    if #list == 0 then
        rp:Text(L["The shelf is empty. Every book, note and plaque I read will stand here."], "soft", "body", 8)
    else
        rp:Text(L["A spine shows its book, a click opens it."], "soft", "small", 8)
    end
end

UI.CollectionView({
    key = "library", label = "Library", group = "keep",
    glance = { { chip = "later" } },
    chips = { { "all", "All" }, { "book", "Books" }, { "note", "Notes" }, { "plaque", "Plaques" }, { "later", "To read later" } },
    sorts = { { "new", "Newest first" }, { "name", "A to Z" }, { "zone", "By area" } },
    lead = function()
        local n = #WFD:Library()
        if n == 0 then return nil end
        return WFD:Count("%d {book, note or plaque stands|books, notes and plaques stand} on my shelf.", n)
    end,
    summary = function()
        local list = WFD:Library()
        local later = 0
        for _, e in ipairs(list) do if e.b.later then later = later + 1 end end
        local out = { { #list, L["Library"] }, { later, L["To read later"] } }
        out.say = L["{2} of them {2:waits|wait} to be read later."]
        return out
    end,
    data = function(state)
        local list = {}
        for _, e in ipairs(WFD:Library()) do
            local kind = e.b.kind or "book"
            local ok = state.chip == "all" or (state.chip == "later" and e.b.later) or kind == state.chip
            if ok and UI.ListMatches(state.q, e.b.title, e.b.zone) then list[#list + 1] = e end
        end
        if state.sort == "name" then
            table.sort(list, function(a, b) return (a.b.title or "") < (b.b.title or "") end)
        elseif state.sort == "zone" then
            table.sort(list, function(a, b)
                if (a.b.zone or "") ~= (b.b.zone or "") then return (a.b.zone or "") < (b.b.zone or "") end
                return (a.b.title or "") < (b.b.title or "")
            end)
            return UI.ListGroupBy(list, function(e) return e.b.zone or L["Other"] end)
        else
            table.sort(list, function(a, b) return (a.b.t or 0) > (b.b.t or 0) end)
        end
        return { { items = list } }
    end,
    row = {
        h = 44,
        make = UI.ListRow,
        fill = function(row, item)
            local e = item.entry
            local b = e.b
            local missing = not WFD:BookComplete(b)
            row:Set({ icon = UI.Icon("journal"), ring = spine(e.id, b), name = b.title or "?",
                sub = kindWord(b) .. (b.zone and (", " .. b.zone) or "") .. (b.t and (", " .. date(WFD.loc.date, b.t)) or ""),
                right = b.later and L["To read later"] or nil, right2 = missing and L["Pages are missing"] or nil,
                go = function() UI.SelectIn("library", e.id) end })
        end,
    },
    detail = function(rp, id) UI.BookReport(rp, id) end,          -- (Parts.lua, Cards)
    page = function(rp) shelfPage(rp) end,
    keyOf = function(e) return e.id end,
    empty = function()
        if #WFD:Library() == 0 then return L["The shelf is empty. Every book, note and plaque I read will stand here."] end
        return L["Nothing matches this choice."]
    end,
})

------------------------------------------------------------------------
-- The family book
------------------------------------------------------------------------
local RACES = {
    { level = 10 }, { level = 20 }, { level = 30 }, { level = 40 }, { level = 50 }, { level = 60 },
    { first = "dungeon" }, { first = "mount" }, { first = "gold" }, { first = "blue" }, { first = "epic" }, { first = "boss" },
}
local function raceLabel(r)
    if r.level then return format(L["Level %d"], r.level) end
    for _, def in ipairs(WFD.FIRSTS or {}) do
        if def.key == r.first then return L[def.label] end
    end
    return r.first
end

-- only the parts of a line that say something (no realm: it said the same on every line, 8.12.)
local function filled(bits)
    local out = {}
    for _, b in ipairs(bits) do if b and b:find("%S") then out[#out + 1] = b end end
    return out
end

UI.ReportView({
    key = "family", label = "Family book", group = "keep", spread = true,
    fill = function(rp)
        if WFD.UpdateFamily then WFD.UpdateFamily() end
        local fam = WFD:Family()
        rp:Title(L["Family book"], "display")
        rp:Text(WFD:Count("%d characters on this account", #fam), "soft", "small", 12)
        for _, f in ipairs(fam) do
            local e = f.e
            local path, coords = UI.ClassCrest(e.classFile)
            local col = UI.ClassColor(e.classFile)
            -- under the name only the character (race and class, and the cross of the fallen); the title and the day
            -- last seen in the tooltip (8.12.)
            local bits = { (((e.race or "") .. " " .. (e.class or "")):gsub("^%s+", "")) }
            if e.dead then bits[#bits + 1] = L["In memoriam"] end
            local more = {}
            local title = e.titleKey and WFD:HonourDef(e.titleKey)
            if title then more[#more + 1] = L[title.name] end
            if not f.me and not e.dead and e.last then more[#more + 1] = format(L["Last seen %s"], date(WFD.loc.date, e.last)) end
            local tip = { e.name or "?" }
            if #more > 0 then tip[#tip + 1] = table.concat(more, ", ") end
            tip[#tip + 1] = WFD:Count("%d days of life, %d creatures slain, %d quests completed", e.days or 0, e.kills or 0, e.quests or 0)
            tip[#tip + 1] = L["Deaths"] .. ": " .. (e.deaths or 0) .. "   " .. L["On foot"] .. ": " .. WFD:Dec(e.km or 0) .. " km"
            tip[#tip + 1] = L["Time online"] .. ": " .. WFD:DurationText(e.online or 0)
            tip[#tip + 1] = format(L["%d honour points"], e.points or 0)
            rp:Line({ name = (e.name or "?") .. (f.me and (" (" .. L["me"] .. ")") or ""), nameKey = e.dead and "muted" or "ink",
                icon = path, coords = coords, col = e.dead and { 0.46, 0.39, 0.30 } or { col[1], col[2], col[3] },
                sub = table.concat(filled(bits), ", "), right = format(L["Level %d"], e.level or 0),
                tip = tip })
        end
        -- the races between them on the right page
        rp:Turn()
        if #fam < 2 then
            rp:Text(L["Once I log in with my other characters, they will appear here."], "soft", "body")
            return
        end
        -- who got there first, by calendar day
        local races = {}
        for _, r in ipairs(RACES) do
            local best
            for _, f in ipairs(fam) do
                local d = r.level and f.e.levels and f.e.levels[r.level] or (r.first and f.e.firsts and f.e.firsts[r.first])
                if d and (not best or d < best.day) then best = { name = f.e.name, day = d, cls = f.e.classFile } end
            end
            if best then races[#races + 1] = { r = r, best = best } end
        end
        if #races > 0 then
            rp:Head(L["Who got there first?"])
            for _, x in ipairs(races) do
                -- (the crest of the winner, where an empty grey disc stood, 8.12.)
                local path, coords = UI.ClassCrest(x.best.cls)
                local col = UI.ClassColor(x.best.cls)
                rp:Line({ name = raceLabel(x.r), right = x.best.name .. ", " .. format(L["Day %d"], x.best.day),
                    icon = path, coords = coords, col = { col[1], col[2], col[3] } })
            end
        end
        -- the quickest to every tenth level, by time in the world
        local pace = {}
        for _, r in ipairs(RACES) do
            if r.level then
                local best, mine, n = nil, nil, 0
                for _, f in ipairs(fam) do
                    local secs = f.e.pace and f.e.pace[r.level]
                    if secs then
                        n = n + 1
                        if f.me then mine = secs end
                        if not best or secs < best.secs then best = { name = f.e.name, secs = secs, cls = f.e.classFile } end
                    end
                end
                if best and n >= 2 then pace[#pace + 1] = { r = r, best = best, mine = mine } end
            end
        end
        if #pace > 0 then
            rp:Head(L["Quickest to the level"])
            for _, x in ipairs(pace) do
                local path, coords = UI.ClassCrest(x.best.cls)
                local col = UI.ClassColor(x.best.cls)
                rp:Line({ name = raceLabel(x.r), right = x.best.name .. ", " .. WFD:DurationText(x.best.secs),
                    icon = path, coords = coords, col = { col[1], col[2], col[3] },
                    sub = (x.mine and x.mine > x.best.secs) and (L["me"] .. ": " .. WFD:DurationText(x.mine)) or nil })
            end
        end
        -- the hall of fame: the highest tiers earned anywhere in the family
        local best = {}
        for _, f in ipairs(fam) do
            for key, tier in pairs(f.e.honours or {}) do
                if WFD:HonourDef(key) and (not best[key] or tier > best[key].tier) then best[key] = { key = key, tier = tier, who = f.e.name } end
            end
        end
        local top = {}
        for _, b in pairs(best) do top[#top + 1] = b end
        table.sort(top, function(a, b) if a.tier ~= b.tier then return a.tier > b.tier end return a.key < b.key end)
        if #top > 0 then
            rp:Head(L["Hall of fame"])
            for i = 1, min(5, #top) do
                local h = WFD:HonourDef(top[i].key)
                local metal = WFD:MetalOf(top[i].tier, #h.tiers)
                -- (one line, as the races above it: the right page held no more, 8.12.)
                rp:Line({ name = L[h.name], right = L[metal.name] .. ", " .. (top[i].who or "?"), icon = UI.IconPath(h.icon, "honour"),
                    col = { metal.col[1], metal.col[2], metal.col[3] } })
            end
        end
    end,
})

------------------------------------------------------------------------
-- The time capsule
------------------------------------------------------------------------
local function refreshCapsule()
    local v = UI.ViewInstance("capsule")
    if v then v:Refresh() end
end

local function writeLetter()
    local C = WFD.C
    UI:Ask({
        title = L["Time capsule"], text = L["Dear me, when you read this ..."], ok = L["Save"],
        input = { value = C.capsuleDraft or "", lines = 8, max = 2000 },
        onOk = function(text)
            C.capsuleDraft = (text and text:find("%S")) and text or nil
            refreshCapsule()
        end,
    })
end

local function seal(kind, value)
    local C = WFD.C
    if not (C.capsuleDraft and C.capsuleDraft:find("%S")) then writeLetter() return end
    if WFD:SealLetter(C.capsuleDraft, kind, value) then
        UI.Sound("IG_QUEST_LIST_COMPLETE", 878)
        refreshCapsule()
    end
end

UI.ReportView({
    key = "capsule", label = "Time capsule", group = "keep", spread = true,
    fill = function(rp)
        local C = WFD.C
        -- (in the book the ways on are links in ink, not golden buttons, 8.12.)
        local act = UI.Kit.IsBook() and "ghost" or "primary"
        rp:Title(L["Time capsule"], "display")
        rp:Text(L["Letters to my future self"], "soft", "small", 12)
        -- the letter being written
        rp:Head(L["Dear me, when you read this ..."])
        local draft = C.capsuleDraft
        if draft and draft:find("%S") then
            rp:Paragraph(draft, "soft", false, true)
            rp:Button(L["Change the letter"], writeLetter, "ghost")
            rp:Kicker(L["Seal the letter and open it ..."])
            rp:Button(L["in a week"], function() seal("days", 7) end, act)
            rp:Button(L["in a month"], function() seal("days", 30) end, act)
            local lvl, cap = UnitLevel("player") or 1, (GetMaxPlayerLevel and GetMaxPlayerLevel()) or 60
            if lvl < cap then
                local goal = min(cap, (floor(lvl / 10) + 1) * 10)
                rp:Button(format(L["at level %d"], goal), function() seal("level", goal) end, act)
            end
            rp:Text(L["Until then the letter stays sealed. Not even I can read it."], "muted", "small")
        else
            rp:Button(L["Write a letter"], writeLetter, act)
        end
        rp:Turn()
        -- the letters on the right page: sealed ones first (soonest to open on top), then the opened ones, newest first
        local letters = {}
        for i, l in ipairs(C.capsules or {}) do letters[#letters + 1] = { l = l, i = i } end
        table.sort(letters, function(a, b)
            local ao, bo = a.l.opened ~= nil, b.l.opened ~= nil
            if ao ~= bo then return not ao end
            if ao then return a.l.opened > b.l.opened end
            return a.i < b.i
        end)
        rp:Head(L["Letters to my future self"], tostring(#letters))
        -- (the way to the first letter is the button on the left page)
        if #letters == 0 then rp:Empty(UI.Icon("capsule"), L["No letters yet."]) end
        for _, e in ipairs(letters) do
            local l = e.l
            local open = l.opened ~= nil
            local sub
            if open then
                sub = format(L["Opened on %s"], date(WFD.loc.date, l.opened))
            elseif l.openDay then
                local left = l.openDay - WFD:DayIndex()
                sub = format(L["Sealed, opens on day %d"], l.openDay) .. (left > 0 and ("  (" .. WFD:Count("in %d days", left) .. ")") or "")
            else
                sub = format(L["Sealed, opens at level %d"], l.openLevel or 0)
            end
            rp:Line({ name = format(L["Written on day %d, at level %d"], l.day or 0, l.level or 0), wrap = true, sub = sub,
                subKey = open and "muted" or "neg", icon = UI.Icon("capsule"),
                col = open and { 0.86, 0.62, 0.18 } or { 0.55, 0.12, 0.10 }, go = UI.DayGo(l.day) })
            if open then rp:Paragraph(l.text or "", "soft", false, true) end
        end
    end,
})

------------------------------------------------------------------------
-- In memoriam
------------------------------------------------------------------------
UI.PART_ENABLED.memoriam = function() return WFD.C and WFD.C.obituary ~= nil end

UI.ReportView({
    key = "memoriam", label = "In memoriam", group = "diary", spread = true,
    fill = function(rp)
        local C = WFD.C
        local o = C.obituary
        rp:Gap(10)
        rp:Kicker(L["In memoriam"], "muted")
        if not o then
            rp:Text(L["Nobody has defeated me yet. Long may it last!"], "soft", "body")
            return
        end
        rp:Title(C.name or "?", "display")
        rp:Text(UI.Upper((C.race or "") .. "  -  " .. (C.class or "") .. "  -  " .. format(L["Level %d"], o.level or 0)), "soft", "small", 4)
        rp:Text(date(WFD.loc.date, C.born) .. "  -  " .. date(WFD.loc.date, o.t), "ink", "body", 12)
        local killerId
        if o.by then for id, m in pairs(C.mobs or {}) do if m.name == o.by then killerId = id break end end end
        rp:Picture({ npc = killerId, gear = o.gear, s = o.by and format(L["Killed by %s"], o.by) or L["The last moment"] }, 190)
        rp:Text(format(L["Fell in %s"], (o.sub and o.sub ~= "" and (o.sub .. ", ") or "") .. (o.zone or "?"))
            .. (WFD.AtLight and WFD:AtLight(o.gh) or "")
            .. "\n" .. (o.by and format(L["Slain by %s"], o.by) or L["No foe was near."]), "ink", "body", 10)
        local tt = WFD:Totals()
        rp:Text(WFD:Count("%d days of life, %d creatures slain, %d quests completed", tt.days, tt.kills, tt.quests)
            .. "\n" .. format(L["%s in the diary"], WFD:DurationText(tt.online)), "soft", "body", 14)
        -- the inscription, in one's own words
        rp:Kicker(L["Inscription, in my own words"], "muted")
        rp:Inscription(WFD:Epitaph(), function(text) WFD:SetEpitaph(text) end, L["A line for the stone ..."], WFD.MAX_EPITAPH)
        -- a life told, the last hour and the companions on the right page
        rp:Turn()
        rp:Head(L["A life"])
        for _, para in ipairs(WFD:Eulogy()) do rp:Paragraph(para) end
        local hour = WFD:LastHour(6)
        if #hour > 1 then
            rp:Head(L["The last hour"])
            for _, e in ipairs(hour) do
                rp:Text(date("%H:%M", e.t) .. "   " .. e.s, e.last and "ink" or "soft", "body", 2)
            end
            rp:Gap(8)
        end
        local mourners = WFD:Mourners(5)
        if #mourners > 0 then
            rp:Head(L["Remembered by"])
            local names = {}
            for _, m in ipairs(mourners) do names[#names + 1] = WFD:Count("%s, %d times together", m.name, m.n) end
            rp:Text(table.concat(names, "  -  "), "ink", "body", 10)
        end
        rp:Paragraph(L["\"Here the journey ends, but not the story.\""], "muted")
        rp:Flourish()
        local last = o.t and WFD:DayIndex(o.t)
        if UI.DayGo(last) then rp:Button(L["Read the last day"], UI.DayGo(last), "ghost") end
    end,
})
