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
        -- the entry head as at milestones: where, level, day and hour in one line, the sentence of that day that
        -- names the place, then the picture without a plaque and the ways on (D1, Bedienung-Plan 11.12.)
        local ev
        for _, e in ipairs(WFD.C.events or {}) do
            if e.k == "landmark" and e.landmark == id then ev = e break end
        end
        rp:EntryHead({ zone = ev and ev.zone, t = found.t, day = found.day, terms = { found.name } })
        if ev and ev.gear and next(ev.gear) then rp:Picture(ev, 140, true) end
        rp:OpenDay(found.day)
        if ev and ev.map then
            rp:Link(L["Show on the world map"], nil, function() UI.Router.Go({ view = "world", map = ev.map }) end)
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
        rp:Tiles({ { C.catchCasts or 0, L["Casts in all"] }, { C.catchLured or 0, L["Casts with a lure"] } },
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
-- The shelf: the right page of the library (10.12.; second design after the play test). The case fills the page:
-- a crown with its name, boards with brass plates (the books, the copies of plaques), a plinth. Books stand as
-- leather spines as thick as they have pages, the title up a sunk label; copies of plaques in blue cloth,
-- numbered; notes lie in a pile. A spine shows its book on the mouse; a click takes it out: the shelf shrinks to a
-- strip over the reading page with a gap where the book stood, and a click on the strip puts it back.
------------------------------------------------------------------------
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\foliant\\"
local CROWN, PLINTH, POST, BOARD, INSET = 30, 14, 9, 14, 8
local MIN_ROW, MAX_ROW = 150, 250
local ROMAN = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII" }
-- the pictures (tools/gen_foliant.lua, shelf_*) and where their label stands (fractions of the height)
local STYLES = {
    { leather = "shelf_spine", gilt = "shelf_spine_gilt", label = { 0.20, 0.80 } },
    { leather = "shelf_spine2", gilt = "shelf_spine2_gilt", label = { 0.17, 0.83 } },
    cloth = { leather = "shelf_cloth", gilt = "shelf_cloth_gilt", label = { 0.22, 0.86 }, mark = 0.115 },
}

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
local function picture(parent, name, layer, sub)
    local t = parent:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0)
    t:SetTexture(MEDIA .. name)
    return t
end
-- old leather: the colour of the book drawn a third towards brown
local function aged(col)
    local function a(i, brown) return min(1, (col[i] * 0.66 + brown * 0.34) * 0.92) end
    return { a(1, 0.34), a(2, 0.22), a(3, 0.13) }
end
UI.BookLeather = function(id, b) return aged(spine(id, b)) end      -- (the plate over a book, Parts.lua)

local function spineTip(s)
    local e = s.entry
    if not e then return end
    local b = e.b
    local lines = { kindWord(b) .. (b.zone and (", " .. b.zone) or "") .. (b.t and (", " .. date(WFD.loc.date, b.t)) or ""),
        WFD:Count("%d {page|pages}", pageCount(b)) }
    if b.later then lines[#lines + 1] = { L["To read later"], 0.9, 0.45, 0.4 } end
    K.ShowTip(s, b.title or "?", lines, "ANCHOR_TOP")
end
local function open(e) UI.SelectIn("library", e.id) end

-- the books in the order they stand, each with its width and its style; the rows they fill
local function sorted()
    local books, copies, notes = {}, {}, {}
    for _, e in ipairs(WFD:Library()) do
        local kind = e.b.kind or "book"
        if kind == "plaque" then copies[#copies + 1] = e
        elseif kind == "note" then notes[#notes + 1] = e
        else books[#books + 1] = e end
    end
    table.sort(books, function(a, b) return pageCount(a.b) > pageCount(b.b) end)
    return books, copies, notes
end
local function widthOf(e)
    if (e.b.kind or "book") == "plaque" then return 36 end
    return min(62, max(30, 26 + pageCount(e.b) * 2))
end
-- rows: { kind = "book"|"plaque", items = { {e, w} ... }, pile = { notes } }; at most maxRows, the rest counted
local function pack(inner, maxRows)
    local books, copies, notes = sorted()
    local rows, left = {}, 0
    local function newRow(kind)
        if #rows >= maxRows then return nil end
        local r = { kind = kind, items = {}, used = 0, first = #rows == 0 or rows[#rows].kind ~= kind }
        rows[#rows + 1] = r
        return r
    end
    local function place(list, kind)
        local r
        for _, e in ipairs(list) do
            local w = widthOf(e)
            if not r or r.used + w > inner then r = newRow(kind) end
            if not r then left = left + 1 else
                r.items[#r.items + 1] = { e = e, w = w }
                r.used = r.used + w + 2
            end
        end
        return r
    end
    local last = place(books, "book")
    -- the notes lie beside the books, in piles of six
    for i = 1, #notes, 6 do
        if not last or last.kind ~= "book" or last.used + 86 > inner then last = newRow("book") end
        if not last then left = left + (#notes - i + 1) break end
        local pile = {}
        for j = i, min(#notes, i + 5) do pile[#pile + 1] = notes[j] end
        last.piles = last.piles or {}
        last.piles[#last.piles + 1] = pile
        last.used = last.used + 86
    end
    place(copies, "plaque")
    return rows, left
end

------------------------------------------------------------------------
-- a spine (also the small ones of the strip)
local function makeSpine(parent)
    local s = CreateFrame("Button", nil, parent)
    s.leather = picture(s, "shelf_spine", "ARTWORK", 0)
    s.leather:SetAllPoints()
    s.gilt = picture(s, "shelf_spine_gilt", "ARTWORK", 1)
    s.gilt:SetAllPoints()
    s.title = s:CreateFontString(nil, "OVERLAY")
    s.title:SetWordWrap(false)
    s.title:SetRotation(math.pi / 2)
    -- (the tooltip of the spine names the whole book; turned writing is measured upright, so the layout check
    -- leaves it out of its overlaps, U5 11.12.)
    s.title.mayCut, s.title.turned = true, true
    s.mark = s:CreateFontString(nil, "OVERLAY")
    s.ribbon = picture(s, "ribbon", "OVERLAY", 1)
    s.ribbon:SetTexCoord(0, 0.5, 0, 100 / 128)
    s.ribbon:SetVertexColor(0.62, 0.12, 0.10)
    s.ribbon:SetSize(7, 44)
    s.ribbon:SetPoint("TOPRIGHT", s, "TOPRIGHT", -5, 12)
    s.cast = parent:CreateTexture(nil, "BORDER", nil, 3)
    s.cast:SetColorTexture(0, 0, 0, 0.4)
    s:SetScript("OnEnter", function(self)
        self:SetPoint("BOTTOMLEFT", self.at[1], self.at[2] + 6)
        self.leather:SetVertexColor(min(1, self.col[1] * 1.3), min(1, self.col[2] * 1.3), min(1, self.col[3] * 1.3))
        spineTip(self)
    end)
    s:SetScript("OnLeave", function(self)
        self:SetPoint("BOTTOMLEFT", self.at[1], self.at[2])
        self.leather:SetVertexColor(self.col[1], self.col[2], self.col[3])
        GameTooltip:Hide()
    end)
    s:SetScript("OnHide", function(self) self.cast:Hide() end)
    s:SetScript("OnClick", function(self) if self.entry then open(self.entry) end end)
    return s
end

local function paintSpine(s, e, w, h, mark)
    s.entry = e
    s:SetSize(w, h)
    local style = mark and STYLES.cloth or STYLES[hashOf(e.id) % 2 + 1]
    s.leather:SetTexture(MEDIA .. style.leather)
    s.gilt:SetTexture(MEDIA .. style.gilt)
    s.col = aged(spine(e.id, e.b))
    s.leather:SetVertexColor(s.col[1], s.col[2], s.col[3])
    local top, bottom = floor(h * style.label[1]), floor(h * (1 - style.label[2]))
    local size = mark and 11 or (w >= 44 and 14 or (w >= 36 and 13 or 12))
    s.title:SetFont(UI.HEAD, size, "")
    s.title:SetTextColor(0.96, 0.84, 0.52)
    s.title:SetShadowColor(0, 0, 0, 0.9)
    s.title:SetShadowOffset(1, -1)
    s.title:SetSize(max(10, h - top - bottom - 12), size + 4)
    s.title:ClearAllPoints()
    s.title:SetPoint("CENTER", s, "TOP", 0, -(top + (h - top - bottom) / 2))
    s.title:SetText(e.b.title or "?")
    s.mark:SetFont(UI.HEAD, 11, "")
    s.mark:SetTextColor(0.96, 0.80, 0.45)
    s.mark:SetShadowColor(0, 0, 0, 0.9)
    s.mark:SetShadowOffset(1, -1)
    s.mark:ClearAllPoints()
    s.mark:SetPoint("CENTER", s, "TOP", 0, -floor(h * (style.mark or 0.1)))
    s.mark:SetText(mark or "")
    s.mark:SetShown(mark ~= nil)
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
    n:SetScript("OnClick", function(self) if self.entry then open(self.entry) end end)
    return n
end

------------------------------------------------------------------------
-- the case
local function makeCase(parent)
    local f = CreateFrame("Frame", nil, parent)
    f.back = picture(f, "shelf_back", "BACKGROUND", 0)
    f.crown = picture(f, "shelf_crown", "BORDER", 5)
    f.plinth = picture(f, "shelf_board", "BORDER", 5)
    f.sideL = picture(f, "shelf_post", "BORDER", 4)
    f.sideR = picture(f, "shelf_post", "BORDER", 4)
    f.sideR:SetTexCoord(1, 0, 0, 1)
    f.top = picture(f, "shelf_shade", "BORDER", 2)
    f.top:SetAlpha(0.85)
    f.name = f:CreateFontString(nil, "OVERLAY")
    f.boards, f.spines, f.notes = {}, {}, {}
    f.more = K.Text(f, "small", "soft", "CENTER")
    return f
end
local function board(f, i)
    local b = f.boards[i]
    if not b then
        b = { wood = picture(f, "shelf_board", "BORDER", 5), shadow = picture(f, "shelf_shade", "BORDER", 2),
            plate = picture(f, "shelf_plate", "BORDER", 6), word = f:CreateFontString(nil, "OVERLAY") }
        b.shadow:SetAlpha(0.8)
        f.boards[i] = b
    end
    return b
end

local function drawCase(f, w, rows, left)
    local h = f:GetHeight()
    f.back:ClearAllPoints()
    f.back:SetPoint("TOPLEFT", POST, -CROWN); f.back:SetPoint("BOTTOMRIGHT", -POST, PLINTH)
    f.crown:ClearAllPoints()
    f.crown:SetPoint("TOPLEFT", -4, 0); f.crown:SetPoint("TOPRIGHT", 4, 0); f.crown:SetHeight(CROWN)
    f.plinth:ClearAllPoints()
    f.plinth:SetPoint("BOTTOMLEFT", -2, 0); f.plinth:SetPoint("BOTTOMRIGHT", 2, 0); f.plinth:SetHeight(PLINTH)
    f.sideL:ClearAllPoints()
    f.sideL:SetPoint("TOPLEFT", 0, -CROWN); f.sideL:SetPoint("BOTTOMLEFT", 0, PLINTH); f.sideL:SetWidth(POST)
    f.sideR:ClearAllPoints()
    f.sideR:SetPoint("TOPRIGHT", 0, -CROWN); f.sideR:SetPoint("BOTTOMRIGHT", 0, PLINTH); f.sideR:SetWidth(POST)
    f.top:ClearAllPoints()
    f.top:SetPoint("TOPLEFT", POST, -CROWN); f.top:SetPoint("TOPRIGHT", -POST, -CROWN); f.top:SetHeight(40)
    f.name:SetFont(UI.HEAD, 13, "")
    f.name:SetTextColor(0.92, 0.76, 0.42)
    f.name:SetShadowColor(0.08, 0.04, 0.02, 1)
    f.name:SetShadowOffset(0, -1)
    f.name:SetPoint("CENTER", f, "TOP", 0, -22)
    f.name:SetText(L["My shelf"])

    local n = max(1, #rows)
    local rowH = min(MAX_ROW, floor((h - CROWN - PLINTH) / n))
    local ns, nn, copy = 0, 0, 0
    for i = 1, max(n, #f.boards) do
        local b = board(f, i)
        local shown = i <= n
        for _, t in pairs(b) do t:SetShown(shown) end
        local r = rows[i]
        if shown then
            -- the board of row i stands at the foot of its row (the last one is the plinth)
            local floorY = h - CROWN - i * rowH                     -- from the bottom of the frame
            local last = i == n
            b.wood:SetShown(not last)
            b.wood:ClearAllPoints()
            b.wood:SetPoint("BOTTOMLEFT", -2, floorY); b.wood:SetPoint("BOTTOMRIGHT", 2, floorY); b.wood:SetHeight(BOARD)
            b.shadow:SetShown(i > 1)
            b.shadow:ClearAllPoints()
            b.shadow:SetPoint("TOPLEFT", POST, -(CROWN + (i - 1) * rowH) + 0); b.shadow:SetPoint("TOPRIGHT", -POST, -(CROWN + (i - 1) * rowH))
            b.shadow:SetHeight(44)
            -- the brass plate with the name of what stands on it, on the edge of its board
            local word = r and r.first and (r.kind == "plaque" and L["Copies"] or L["Books"]) or nil
            b.word:SetFont(UI.HEAD, 9, "")
            b.word:SetTextColor(0.22, 0.13, 0.05)
            b.word:SetText(word or "")
            local pw = (word and b.word:GetStringWidth() or 0) + 22
            b.plate:SetShown(word ~= nil); b.word:SetShown(word ~= nil)
            b.plate:ClearAllPoints()
            b.plate:SetTexCoord(0, 1, 0, 1)
            b.plate:SetSize(pw, 13)
            local plateY = last and 0 or floorY
            b.plate:SetPoint("BOTTOM", f, "BOTTOMLEFT", w / 2, plateY + 1)
            b.word:ClearAllPoints()
            b.word:SetPoint("CENTER", b.plate, "CENTER", 0, 0)
            local base = (last and PLINTH or (floorY + BOARD)) - 1
            local room = rowH - BOARD - 18
            local x = POST + INSET
            for _, it in ipairs(r and r.items or {}) do
                ns = ns + 1
                local s = UI.Take(f.spines, ns, function() return makeSpine(f) end)
                s:SetFrameLevel(f:GetFrameLevel() + 2)
                local plaque = r.kind == "plaque"
                local sh = plaque and floor(room * 0.86) or floor(room * (0.84 + (hashOf(it.e.id) % 5) * 0.04))
                if plaque then copy = copy + 1 end
                paintSpine(s, it.e, it.w, sh, plaque and ROMAN[(copy - 1) % #ROMAN + 1] or nil)
                s.at = { x, base }
                s:ClearAllPoints()
                s:SetPoint("BOTTOMLEFT", x, base)
                s.cast:ClearAllPoints()
                s.cast:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", x + it.w, base)
                s.cast:SetSize(4, sh - 8)
                s.cast:Show()
                x = x + it.w + 2
            end
            x = x + 10
            for _, pile in ipairs(r and r.piles or {}) do
                for k, e in ipairs(pile) do
                    nn = nn + 1
                    local note = UI.Take(f.notes, nn, function() return makeNote(f) end)
                    note:SetFrameLevel(f:GetFrameLevel() + 2 + k)
                    note.entry = e
                    note:SetSize(76 - (k % 2) * 4, 13)
                    note:ClearAllPoints()
                    note:SetPoint("BOTTOMLEFT", x + (k % 2) * 3, base + (k - 1) * 9)
                    note:Show()
                end
                x = x + 86
            end
        end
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
    local inner = rp.w - 2 * (POST + INSET)
    -- the case fills the page down to the two lines below it
    local pageH = rp.scroll and rp.scroll:GetHeight() or 0
    if pageH < 200 then pageH = 560 end
    local h = max(MIN_ROW + CROWN + PLINTH, floor(pageH - rp.y - 70))
    local maxRows = max(1, floor((h - CROWN - PLINTH) / MIN_ROW))
    local rows, left = pack(inner, maxRows)
    -- (few books: the rows are not drawn higher than a tall book needs)
    h = min(h, CROWN + PLINTH + max(1, #rows) * MAX_ROW)
    local f = rp:Piece("shelf", h, makeCase, function(fr, w) drawCase(fr, w, rows, left) end)
    if f.more:IsShown() then rp:Gap(14) end
    local thick, pages
    for _, e in ipairs(list) do
        local n = pageCount(e.b)
        if (e.b.kind or "book") == "book" and n > (pages or 1) then thick, pages = e, n end
    end
    if thick then
        rp:Say(L["The thickest is {1} with {2} {2:page|pages}."],
            { { thick.b.title or "?", nil, function() open(thick) end }, { pages } })
    end
    if #list == 0 then
        rp:Text(L["The shelf is empty. Every book, note and plaque I read will stand here."], "soft", "body", 8)
    else
        rp:Text(L["Hover over a spine; a click takes the book out."], "soft", "small", 8)
    end
end

------------------------------------------------------------------------
-- the strip over an open book: the tops of the spines, a gap where the open one stood; a click puts it back
local STRIP_H = 64
local function makeStrip(parent)
    local f = CreateFrame("Button", nil, parent)
    f.back = picture(f, "shelf_back", "BACKGROUND", 0)
    f.back:SetPoint("TOPLEFT", POST, -10); f.back:SetPoint("BOTTOMRIGHT", -POST, 10)
    f.top = picture(f, "shelf_board", "BORDER", 5)
    f.top:SetPoint("TOPLEFT", -2, 0); f.top:SetPoint("TOPRIGHT", 2, 0); f.top:SetHeight(10)
    f.foot = picture(f, "shelf_board", "BORDER", 5)
    f.foot:SetPoint("BOTTOMLEFT", -2, 0); f.foot:SetPoint("BOTTOMRIGHT", 2, 0); f.foot:SetHeight(10)
    f.sideL = picture(f, "shelf_post", "BORDER", 4)
    f.sideL:SetPoint("TOPLEFT", 0, -10); f.sideL:SetPoint("BOTTOMLEFT", 0, 10); f.sideL:SetWidth(POST)
    f.sideR = picture(f, "shelf_post", "BORDER", 4)
    f.sideR:SetTexCoord(1, 0, 0, 1)
    f.sideR:SetPoint("TOPRIGHT", 0, -10); f.sideR:SetPoint("BOTTOMRIGHT", 0, 10); f.sideR:SetWidth(POST)
    f.shade = picture(f, "shelf_shade", "BORDER", 2)
    f.shade:SetPoint("TOPLEFT", POST, -10); f.shade:SetPoint("TOPRIGHT", -POST, -10); f.shade:SetHeight(26)
    f.word = f:CreateFontString(nil, "OVERLAY")
    f.word:SetFont(UI.HEAD, 10, "")
    f.word:SetTextColor(0.95, 0.80, 0.45)
    f.word:SetShadowColor(0, 0, 0, 1)
    f.word:SetShadowOffset(1, -1)
    f.word:SetPoint("TOPRIGHT", -POST - 6, -13)
    f.tops, f.gap = {}, {}
    for i = 1, 4 do f.gap[i] = f:CreateTexture(nil, "ARTWORK", nil, 3) end
    f:SetScript("OnEnter", function(self)
        self.word:SetTextColor(1, 0.9, 0.6)
        K.ShowTip(self, L["Put the book back"], { L["The shelf stands on the page again."] }, "ANCHOR_TOP")
    end)
    f:SetScript("OnLeave", function(self) self.word:SetTextColor(0.95, 0.80, 0.45); GameTooltip:Hide() end)
    f:SetScript("OnClick", function()
        local lib = UI.ViewInstance and UI.ViewInstance("library")
        if lib and lib.CloseDetail then lib:CloseDetail() end
    end)
    return f
end
local function drawStrip(f, w, openId)
    f.word:SetText(L["Put back"])
    local books, copies = sorted()
    local all = {}
    for _, l in ipairs({ books, copies }) do for _, e in ipairs(l) do all[#all + 1] = e end end
    local x, n, room = POST + 6, 0, STRIP_H - 20 - 4
    for _, t in ipairs(f.gap) do t:Hide() end
    for _, e in ipairs(all) do
        local bw = max(14, floor(widthOf(e) * 0.6))
        if x + bw > w - POST - 6 then break end
        local sh = floor(room * (0.70 + (hashOf(e.id) % 5) * 0.06))
        if e.id == openId then
            -- the gap: a fine gilt outline where the book stood
            local g = f.gap
            for _, t in ipairs(g) do t:SetColorTexture(0.91, 0.77, 0.42, 0.8); t:ClearAllPoints(); t:Show() end
            g[1]:SetPoint("BOTTOMLEFT", x, 10); g[1]:SetSize(1, sh)
            g[2]:SetPoint("BOTTOMLEFT", x + bw - 1, 10); g[2]:SetSize(1, sh)
            g[3]:SetPoint("BOTTOMLEFT", x, 10 + sh - 1); g[3]:SetSize(bw, 1)
            g[4]:SetPoint("BOTTOMLEFT", x, 10); g[4]:SetSize(bw, 1)
        else
            n = n + 1
            local t = f.tops[n]
            if not t then
                t = { leather = picture(f, "shelf_spine", "ARTWORK", 0), gilt = picture(f, "shelf_spine_gilt", "ARTWORK", 1) }
                f.tops[n] = t
            end
            local plaque = (e.b.kind or "book") == "plaque"
            local style = plaque and STYLES.cloth or STYLES[hashOf(e.id) % 2 + 1]
            t.leather:SetTexture(MEDIA .. style.leather)
            t.gilt:SetTexture(MEDIA .. style.gilt)
            -- only the head of the spine shows above the reading page
            local frac = min(1, sh / 150)
            for _, tx in pairs(t) do
                tx:SetTexCoord(0, 1, 0, frac)
                tx:ClearAllPoints()
                tx:SetPoint("BOTTOMLEFT", x, 10)
                tx:SetSize(bw, sh)
                tx:Show()
            end
            local c = aged(spine(e.id, e.b))
            t.leather:SetVertexColor(c[1], c[2], c[3])
        end
        x = x + bw + 1
    end
    for i = n + 1, #f.tops do for _, tx in pairs(f.tops[i]) do tx:Hide() end end
end
local function stripOver(rp, id)
    rp:Piece("strip", STRIP_H, makeStrip, function(f, w) drawStrip(f, w, id) end)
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
    detail = function(rp, id)                                     -- (Parts.lua, Cards)
        stripOver(rp, id)
        rp:Link(L["Read it over both pages"], nil, function() UI.Router.Go({ view = "reading", book = id }) end)
        UI.BookReport(rp, id)
    end,
    page = function(rp) shelfPage(rp) end,
    keyOf = function(e) return e.id end,
    empty = function()
        if #WFD:Library() == 0 then return L["The shelf is empty. Every book, note and plaque I read will stand here."] end
        return L["Nothing matches this choice."]
    end,
})

------------------------------------------------------------------------
-- A book read as a book: its text runs over both pages, the left one first, and turns leaf by leaf (D6,
-- Bedienung-Plan 11.12.: in the column of the library the text stood on the right page only). The reading
-- ribbon leads back to the shelf.
------------------------------------------------------------------------
UI.ReportView({
    key = "reading", part = "reading", label = "Library", group = "keep", spread = true,
    fill = function(rp, v)
        local id = v.route and v.route.book
        local b = id and WFD:Book(id)
        if not b then rp:Text(L["Nothing matches this choice."], "muted") return end
        rp:Kicker(kindWord(b))
        rp:Title(b.title or "?", "display")
        local meta = {}
        if b.zone then meta[#meta + 1] = b.zone end
        if b.t then meta[#meta + 1] = format(L["Read by %s on %s"], b.who or "?", date(WFD.loc.date, b.t)) end
        if #meta > 0 then rp:Text(table.concat(meta, ", "), "soft", "small", 6) end
        if not WFD:BookComplete(b) then rp:Text(L["Pages are missing: read the rest to complete this book."], "neg", "small", 8) end
        rp:Flourish()
        local first = true
        for para in (WFD:BookText(b) .. "\n\n"):gmatch("(.-)\n\n") do
            if para:find("%S") then
                rp:Paragraph(para, "ink", first)
                first = false
            end
        end
        rp:Flourish()
        rp:Link(L["Back to the shelf"], nil, function() UI.Router.Go({ view = "library", key = id }) end)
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

-- One character of the family: a living one in figures, with the way to say that it is gone; one that is gone (or fell
-- in hardcore) in memoriam, told from its entry and the lists of the account (the game loads nobody else's diary).
local function kinPage(rp, v, key, e)
    local function set(gone)
        WFD:SetGone(key, gone)
        v:Refresh()
    end
    local name = WFD:FullName(e) or "?"
    local over = e.gone or e.dead
    rp:Gap(10)
    rp:Kicker(over and L["In memoriam"] or L["Family book"], over and "muted" or nil)
    rp:Title(name, "display")
    rp:Text(UI.Upper(table.concat(filled({ e.race, e.class, format(L["Level %d"], e.level or 0) }), "  -  ")), "soft", "small", 4)
    local last = e.fell and e.fell.t or e.last
    if e.born and last then rp:Text(date(WFD.loc.date, e.born) .. "  -  " .. date(WFD.loc.date, last), "ink", "body", 12) end
    rp:Text(WFD:Count("%d days of life, %d creatures slain, %d quests completed", e.days or 0, e.kills or 0, e.quests or 0)
        .. "\n" .. format(L["%s in the diary"], WFD:DurationText(e.online or 0)), "soft", "body", 14)
    if e.gone then
        rp:Kicker(L["Inscription, in my own words"], "muted")
        rp:Inscription(e.epitaph or "", function(text) WFD:SetFamilyEpitaph(key, text) end, L["A line for the stone ..."], WFD.MAX_EPITAPH)
    elseif e.dead and e.epitaph then
        rp:Paragraph(e.epitaph, "muted")
    elseif not over then
        if e.ask then rp:Text(L["Another character bears this name now."] .. " " .. format(L["Is %s gone?"], name), "ink", "body", 6) end
        rp:Button(L["This character is gone"], function()
            UI:Confirm({ title = format(L["Is %s gone?"], name), ok = L["Write the page"],
                text = L["The character gets a page in memoriam in the family book. Nothing is deleted, and it can be taken back at any time. If the character is played again, the page goes by itself."],
                onOk = function() set(true) end })
        end, "ghost")
        if e.ask then rp:Button(L["Still there"], function() set(false) end, "ghost") end
    end
    rp:Turn()
    rp:Head(L["A life"])
    for _, para in ipairs(WFD:FamilyEulogy(e)) do rp:Paragraph(para) end
    local pages = 0
    for _, p in ipairs(not WFD.demo and UI.Notebook and UI.Notebook().pages or {}) do if p.byKey == key then pages = pages + 1 end end
    if pages > 0 then
        rp:Link(L["Notebook"], nil, function() R.Go({ view = "notebook" }) end, L["Click to open."], UI.Icon("quill"))
    end
    if over then
        rp:Paragraph(L["\"Here the journey ends, but not the story.\""], "muted")
        rp:Flourish()
    end
    if e.gone then rp:Button(L["Back among the living"], function() set(false) end, "ghost") end
    if over then
        rp:Button(L["Remove for good"], function()
            if WFD:FamilyUnsure(key) then
                UI:Notice(L["Several characters bear this name. Log in once with each one you still play, then it is clear whose kills and catches these are."])
                return
            end
            -- the folder of the character: first name and surname in WoW Forever, the first name elsewhere
            local folder = (e.name or "?") .. (e.surname and ("-" .. e.surname) or WFD.HasSurnames() and "-?" or "")
            local n = WFD:FamilyPages(key)
            UI:Confirm({ title = format(L["Remove %s for good?"], name), ok = L["Remove for good"], danger = true,
                text = L["The page in memoriam goes, and with it this character's kills and catches in the lists of all characters. This cannot be taken back."]
                    .. "\n\n" .. format(L["The saved diary itself lies in the game's folder, where no addon can delete it: WTF, Account, your account, the realm, %s. You can delete that folder while the game is closed. It also holds this character's settings of other addons."], folder),
                check = n > 0 and format(L["Delete the notebook pages of this character too (%d)"], n) or nil,
                onOk = function(_, pagesToo)
                    if not WFD:RemoveFamily(key, pagesToo) then return end
                    R.Go({ view = "family" })
                    UI:Notice(format(L["%s is no longer in the family book."], name))
                end })
        end, "danger")
    end
    rp:Button(format(L["Back to %s"], UI.PartLabel("family")), function() R.Go({ view = "family" }) end, "ghost")
end

UI.ReportView({
    key = "family", label = "Family book", group = "keep", spread = true,
    fill = function(rp, v)
        if WFD.UpdateFamily then WFD.UpdateFamily() end
        local open = v.route and v.route.key
        local kin, mine
        if open then kin, mine = WFD:FamilyEntry(open) end
        if kin and not mine then return kinPage(rp, v, open, kin) end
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
            local over = e.dead or e.gone
            if over then bits[#bits + 1] = L["In memoriam"] end
            if e.ask then bits[#bits + 1] = format(L["Is %s gone?"], WFD:FullName(e) or "?") end
            local more = {}
            local title = e.titleKey and WFD:HonourDef(e.titleKey)
            if title then more[#more + 1] = L[title.name] end
            if not f.me and not over and e.last then more[#more + 1] = format(L["Last seen %s"], date(WFD.loc.date, e.last)) end
            local tip = { WFD:FullName(e) or "?" }
            if #more > 0 then tip[#tip + 1] = table.concat(more, ", ") end
            tip[#tip + 1] = WFD:Count("%d days of life, %d creatures slain, %d quests completed", e.days or 0, e.kills or 0, e.quests or 0)
            tip[#tip + 1] = L["Deaths"] .. ": " .. (e.deaths or 0) .. "   " .. L["On foot"] .. ": " .. WFD:Dec(e.km or 0) .. " km"
            tip[#tip + 1] = L["Time online"] .. ": " .. WFD:DurationText(e.online or 0)
            tip[#tip + 1] = format(L["%d honour points"], e.points or 0)
            if not f.me then tip[#tip + 1] = { L["Click for the page of this character."], 0.5, 0.8, 1 } end
            rp:Line({ name = (WFD:FullName(e) or "?") .. (f.me and (" (" .. L["me"] .. ")") or ""), nameKey = over and "muted" or "ink",
                icon = path, coords = coords, col = over and { 0.46, 0.39, 0.30 } or { col[1], col[2], col[3] },
                sub = table.concat(filled(bits), ", "), right = format(L["Level %d"], e.level or 0),
                go = not f.me and function() R.Go({ view = "family", key = f.key }) end or nil, tip = tip })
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
                if d and (not best or d < best.day) then best = { name = WFD:FullName(f.e), day = d, cls = f.e.classFile } end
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
                        if not best or secs < best.secs then best = { name = WFD:FullName(f.e), secs = secs, cls = f.e.classFile } end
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
                if WFD:HonourDef(key) and (not best[key] or tier > best[key].tier) then best[key] = { key = key, tier = tier, who = WFD:FullName(f.e) } end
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
        rp:Title(L["Time capsule"], "display")
        rp:Text(L["Letters to my future self"], "soft", "small", 12)
        -- the letter being written
        rp:Head(L["Dear me, when you read this ..."])
        local draft = C.capsuleDraft
        if draft and draft:find("%S") then
            rp:Paragraph(draft, "soft", false, true)
            rp:Button(L["Change the letter"], writeLetter, "ghost")
            rp:Kicker(L["Seal the letter and open it ..."])
            rp:Button(L["in a week"], function() seal("days", 7) end)
            rp:Button(L["in a month"], function() seal("days", 30) end)
            local lvl, cap = UnitLevel("player") or 1, (GetMaxPlayerLevel and GetMaxPlayerLevel()) or 60
            if lvl < cap then
                local goal = min(cap, (floor(lvl / 10) + 1) * 10)
                rp:Button(format(L["at level %d"], goal), function() seal("level", goal) end)
            end
            rp:Text(L["Until then the letter stays sealed. Not even I can read it."], "muted", "small")
        else
            rp:Button(L["Write a letter"], writeLetter)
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
        rp:Title(WFD:FullName(C) or "?", "display")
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
        if type(o.last) == "table" and #o.last > 0 and UI.LastSeconds then UI.LastSeconds(rp, o.last, o.by) end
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
