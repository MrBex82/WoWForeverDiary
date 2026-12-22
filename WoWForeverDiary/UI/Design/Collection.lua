-- Long collections on the travel desk: a scrolling area that only builds what is in view (an album of hundreds of
-- creatures with their 3D pictures stays quick), and a view made of a filter bar (chips, search, order), the
-- collection in groups and a column on the right for the card of what was chosen.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local floor, max, min = math.floor, math.max, math.min

-- A word written in gold ink that leads somewhere: small, no box and no arrow, a fine line under it that darkens
-- under the mouse (the tools above a list in the book, 8.12.: "Filter: All" and "Order and search" as links in the
-- writing of the body, with arrows, looked thrown together).
local function inkWord(parent, onClick, key)
    local b = CreateFrame("Button", nil, parent)
    b.fs = K.Text(b, "small", key or "gold")
    b.fs:SetPoint("LEFT", 0, 0)
    b.fs:SetWordWrap(false)
    b.line = b:CreateTexture(nil, "ARTWORK")
    b.line:SetHeight(1)
    b.line:SetPoint("TOPLEFT", b.fs, "BOTTOMLEFT", 0, -1)
    b.line:SetPoint("TOPRIGHT", b.fs, "BOTTOMRIGHT", 0, -1)
    local function paint(a)
        local r, g, bl = UI.Tok(key or "gold")
        b.line:SetColorTexture(r, g, bl, a)
    end
    paint(0.3)
    function b:SetLabel(t)
        self.fs:SetText(t)
        self:SetSize(math.ceil(self.fs:GetStringWidth()) + 2, math.ceil(self.fs:GetStringHeight()) + 6)
    end
    b:SetScript("OnEnter", function() paint(0.9) end)
    b:SetScript("OnLeave", function() paint(0.3) end)
    b:SetScript("OnClick", function(self) onClick(self) end)
    UI.Skin.Add(b, function() paint(0.3) end)
    return b
end

------------------------------------------------------------------------
-- The scrolling area that builds only what is in view
------------------------------------------------------------------------
-- kinds = { [kind] = { make = function(parent) return frame end, fill = function(frame, item) end } }
-- items = { { kind, x, y, w, h, ... }, ... } with y from the top of the content
function K.Virtual(parent)
    local sf = K.Scroll(parent)
    sf.virtual = true          -- only the rows in view are made: leaves out of view look empty to the page audit
    local v = { sf = sf, kinds = {}, free = {}, active = {}, items = {} }

    local function release(item)
        local f = v.active[item]
        if not f then return end
        v.active[item] = nil
        f:Hide()
        f:ClearAllPoints()
        local list = v.free[f.vkind]
        list[#list + 1] = f
    end

    local function acquire(kind)
        v.free[kind] = v.free[kind] or {}
        local f = table.remove(v.free[kind])
        if not f then
            f = v.kinds[kind].make(sf.content)
            f.vkind = kind
        end
        return f
    end

    function v:SetKinds(kinds) self.kinds = kinds end

    -- new content: everything in view is filled again
    function v:SetItems(items, total, keepScroll)
        for item in pairs(self.active) do release(item) end
        self.items = items
        -- (a page of the folio begins at a row, never inside one; a group heading stays with its first row)
        local breaks, seen, first = {}, {}, nil
        local function add(y)
            if not seen[y] then seen[y] = true breaks[#breaks + 1] = y - 4 end
        end
        for _, item in ipairs(items) do
            local y = item.y
            if item.kind == "head" then
                first = true
                add(y)
            elseif first then
                -- (the first row under a heading: the cards of a row share its y)
                if first == true then first = y end
                if y ~= first then first = nil add(y) end
            else
                add(y)
            end
        end
        table.sort(breaks)
        sf.breaks = breaks
        -- the room after the last entry (its gap, the margin) is no content: it may reach into the foot of the last
        -- leaf (K.CutPages, tail). Counted, it pushed one row of cards onto a leaf of its own and left the one before
        -- it with 350 of 588 px: bestiary fol. 9 at 120 %, 17.12.
        local low = 0
        for _, item in ipairs(items) do low = math.max(low, item.y + item.h) end
        sf.tail = math.max(0, (total or 0) - low)
        sf:SetContentHeight(total or 0)
        if not keepScroll then sf:ScrollTo(0) else sf:ScrollTo(sf:GetVerticalScroll()) end
        self:Update()
    end

    function v:Update()
        local top = sf:GetVerticalScroll() or 0
        local h = sf:GetHeight()
        if not h or h <= 0 then h = self.viewH or 700 end
        local lo, hi = top - 160, top + h + 160
        for item in pairs(self.active) do
            if item.y + item.h < lo or item.y > hi then release(item) end
        end
        for _, item in ipairs(self.items) do
            if not self.active[item] and item.y + item.h >= lo and item.y <= hi then
                local f = acquire(item.kind)
                self.active[item] = f
                f:ClearAllPoints()
                f:SetPoint("TOPLEFT", sf.content, "TOPLEFT", item.x, -item.y)
                f:SetSize(item.w, item.h)
                f:Show()
                UI.cardK = item.k          -- (the size of the cards of this list, see UI/Parts.lua)
                local ok, err = pcall(self.kinds[item.kind].fill, f, item)
                UI.cardK = nil
                if not ok then WFD:Error("list " .. tostring(item.kind), err) end
            end
        end
    end

    -- scroll so that an item is in view
    function v:Reveal(pred)
        for _, item in ipairs(self.items) do
            if pred(item) then
                local h = sf:GetHeight() or 0
                local top = sf:GetVerticalScroll() or 0
                if sf.paged then
                    if item.y < top or item.y + item.h > top + h then sf:PageTo(sf:PageAt(item.y)) end
                elseif item.y < top or item.y + item.h > top + h then sf:ScrollTo(item.y - 40) end
                return item
            end
        end
    end

    -- a page that begins inside a group carries its heading again on top ("Dun Morogh (continued)"): the room for
    -- it is kept free when the pages are cut (sf.reserveAt, see K.Scroll)
    local HEAD_ROOM = 46
    local function headAbove(y)
        local h
        for _, item in ipairs(v.items) do
            if item.y > y + 6 then break end
            if item.kind == "head" then h = item end
        end
        return h
    end
    sf.reserveAt = function(y)
        local h = headAbove(y)
        if not h or h.y >= y then return 0 end          -- (no group above, or its heading begins the page)
        return HEAD_ROOM
    end
    function v:PlaceContinued()
        local off = sf.pageOff or 0
        -- (not on a list that is hidden, as the second half beside "At a glance", nor on a blank leaf past its end:
        -- the heading hangs from the leaf, which stays)
        local h = off > 0 and sf:IsShown() and not sf.blank and self.kinds.head and headAbove(sf:GetVerticalScroll() or 0)
        if not h then
            if self.cont then self.cont:Hide() end
            return
        end
        if not self.cont then self.cont = self.kinds.head.make(sf.slot) end
        local c = self.cont
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", sf.slot, "TOPLEFT", h.x, -(off - HEAD_ROOM + 2))
        c:SetSize(h.w, h.h)
        c:Show()
        -- (where the heading and "(continued)" do not fit, the heading alone: "Wald von Elwynn" at 150 %, U5 11.12.)
        self.kinds.head.fill(c, { title = (h.title or "") .. " " .. L["(continued)"], short = h.short and (h.short .. " " .. L["(continued)"]) or h.title,
            right = h.right, frac = h.frac, w = h.w })
    end
    sf.onScroll = function()
        v:Update()
        v:PlaceContinued()
    end
    sf:HookScript("OnHide", function() if v.cont then v.cont:Hide() end end)
    sf:HookScript("OnShow", function() v:PlaceContinued() end)
    return v
end

------------------------------------------------------------------------
-- A group heading inside a collection: the name, a figure and a thin bar of how much of it is found
------------------------------------------------------------------------
local function makeHead(parent)
    local f = CreateFrame("Frame", nil, parent)
    f.text = K.Text(f, "heading", "title")
    f.text:SetPoint("BOTTOMLEFT", 0, 9)
    f.text:SetWordWrap(false)
    f.right = K.Text(f, "small", "soft", "RIGHT")
    f.right:SetPoint("BOTTOMRIGHT", 0, 11)
    f.rule = K.Fill(f, "line", "ARTWORK", 0)
    f.rule:SetHeight(1)
    f.rule:SetPoint("BOTTOMLEFT", 0, 4)
    f.rule:SetPoint("BOTTOMRIGHT", 0, 4)
    f.bar = K.Fill(f, "gold", "ARTWORK", 1)
    f.bar:SetHeight(2)
    f.bar:SetPoint("BOTTOMLEFT", 0, 3)
    return f
end
local function fillHead(f, item)
    f.right:SetText(item.right or "")
    local w = max(40, item.w - f.right:GetStringWidth() - 16)
    f.text:SetWidth(w)
    f.text:SetText(item.title or "")
    -- a long heading in a narrow column (a day with its date at 150 %) gets smaller writing, down to 80 %, before it
    -- is cut (layoutcheck 8.12.)
    local font, size = UI.TypeFont("heading")
    local _, _, flags = f.text:GetFont()
    f.text:SetFont(font, size, flags or "")
    local tw = (f.text.GetUnboundedStringWidth and f.text:GetUnboundedStringWidth()) or f.text:GetStringWidth() or 0
    local fits = true
    if tw > w and tw > 0 then fits = K.ShrinkTo(f.text, font, size, flags, floor(size * 0.8), w, tw) end
    -- still too wide at 80 %: the shorter form of the heading where the part has one (a day without its weekday)
    if item.short and not fits then
        f.text:SetFont(font, size, flags or "")
        f.text:SetText(item.short)
        tw = (f.text.GetUnboundedStringWidth and f.text:GetUnboundedStringWidth()) or f.text:GetStringWidth() or 0
        if tw > w and tw > 0 then K.ShrinkTo(f.text, font, size, flags, floor(size * 0.8), w, tw) end
    end
    local frac = item.frac
    f.bar:SetShown(frac ~= nil and frac > 0)
    if frac then f.bar:SetWidth(max(1, item.w * min(1, frac))) end
end

------------------------------------------------------------------------
-- The collection view
------------------------------------------------------------------------
-- def = {
--   key, label (head bar), group (register group key),
--   chips = { { key, label }, ... }, sorts = { { key, label }, ... }, search = true,  (labels: English keys,
--   translated when the view is built: the language is only known after loading)
--   summary = function() return { { value, label }, ... } end,
--   data = function(state) return { { title, right, frac, items = { entry, ... } }, ... } end,
--   cell = { w, h, gap, make, fill }  (a grid of cards)   or   row = { h, make, fill }  (one line each)
--   empty = function(state) return text end,
--   page = function(rp, V) end,      -- optional: the right page set by the part itself, in place of the glance
--   waiting = function(rp, V) end,   -- optional: the right page while the part has nothing yet (what comes, how)

--   detail = function(report, key)              (or a report of its own in that column, see Report.lua;
--                                                V:Select(key) opens it)
--   keyOf = function(entry) return key end      (to leaf through the cards in the order shown)
--   newAt = function(entry) return time end     (when an entry came in: what came after the part was last read
--                                                stands once more at the top under "New since I last read" and
--                                                carries a mark in the margin, see UI.IsNew)
--   extra = { { label, fn } }                  (buttons at the end of the filter bar)
-- }
-- the part of the register a view stands for (its route leads to the view instead of the book), its name,
-- and the place in the register a view lights up
UI.PART_VIEW, UI.PART_LABEL, UI.VIEW_PLACE = UI.PART_VIEW or {}, UI.PART_LABEL or {}, UI.VIEW_PLACE or {}

-- a click on a line of a list: its report opens in the column beside it
-- At a glance: short lists out of a part's own orders and choices (def.glance), used on the right page of the part
-- and on the overview of its group. UI.COLLECTION holds the definitions of the parts that are lists.
UI.COLLECTION = UI.COLLECTION or {}

-- the name of a sort or a chip of a part (the heading of a short list)
local function glanceLabel(def, g)
    for _, x in ipairs((g.sort and def.sorts) or (g.chip and def.chips) or {}) do
        if x[1] == (g.sort or g.chip) then return L[x[2]] end
    end
end

-- what a line of the list says (def.glanceLine, else what the row of the list writes)
local swallow = setmetatable({}, { __index = function(t) return t end, __call = function() end,
    __newindex = function() end })
local function glanceLine(def, e)
    if def.glanceLine then return def.glanceLine(e) end
    if not (def.row and def.row.fill) then return end
    local said
    local row = setmetatable({ Set = function(_, o) said = o end }, { __index = function() return swallow end,
        __newindex = function() end })
    pcall(def.row.fill, row, { entry = e })
    return said
end

-- the name an entry of a part shows (for the layout check: the entry with the longest name)
function UI.EntryName(def, e)
    local o = glanceLine(def, e)
    return o and o.name
end

-- true when one of the part's lists at a glance names anything: a glance of only its title leaves the right page
-- blank (the gallery with no boss beside its second picture, which stood unseen on the next leaf, play test 10.12.)
function UI.GlanceHasLines(def, scope)
    for _, g in ipairs(def.glance or {}) do
        local head, list = UI.GlanceList(def, g, 1, nil, scope)
        if head and list and #list > 0 then return true end
    end
    return false
end

-- the heading and the first n entries ({ e, key, o = what its line says }) of the list in the order or choice g
-- (skip: keys already shown above, left out so that two lists do not name the same entries)
function UI.GlanceList(def, g, n, skip, scope)
    local head = glanceLabel(def, g)
    if not head then return end
    local CHIP0, SORT0 = def.chips and def.chips[1][1], def.sorts and def.sorts[1][1]
    local secs = def.data({ chip = g.chip or CHIP0, sort = g.sort or SORT0, q = "", scope = scope }) or {}
    local list, seen = {}, {}
    for _, sec in ipairs(secs) do
        for _, e in ipairs(sec.items or {}) do
            -- (a part without keys: the entry itself, a line that opens nothing)
            local key
            if def.keyOf then key = def.keyOf(e) elseif not e.hint then key = e end
            if key ~= nil and not seen[key] and not (skip and skip[key]) and #list < (n or g.n or 3) then
                seen[key] = true
                list[#list + 1] = { e = e, key = key, o = glanceLine(def, e) }
            end
        end
    end
    return head, list
end

-- a frame lights up in the accent for a moment (the entry a note or a link led to)
local lit = CreateFrame("Frame")
lit:Hide()
function UI.LightUp(f)
    if not f.lightUp then
        f.lightUp = K.Fill(f, "gold", "OVERLAY", 7)
        f.lightUp:SetAllPoints()
    end
    local glow = f.lightUp
    if lit.glow and lit.glow ~= glow then lit.glow:Hide() end
    lit.glow, lit.t = glow, 0
    glow:Show()
    glow:SetAlpha(0)
    lit:SetScript("OnUpdate", function(self, dt)
        self.t = self.t + dt
        -- two soft pulses, then gone
        local a = self.t < 1.6 and 0.28 * math.abs(math.sin(self.t * math.pi / 0.8)) or 0
        glow:SetAlpha(a)
        if self.t >= 1.6 or not glow:GetParent():IsVisible() then
            glow:Hide()
            self:SetScript("OnUpdate", nil)
            self:Hide()
        end
    end)
    lit:Show()
end

function UI.SelectIn(view, key)
    local v = UI.ViewInstance(view)
    if v and v.Select then v:Select(key) end
end

local PAD = 20

function UI.CollectionView(def)
    UI.VIEW_PLACE[def.key] = { def.group, def.part or def.key }
    UI.PART_LABEL[def.part or def.key] = def.label        -- the name in the register (an English key)
    UI.PART_VIEW[def.part or def.key] = UI.PART_VIEW[def.part or def.key] or def.key
    UI.COLLECTION[def.part or def.key] = def
    UI:RegisterView({
        key = def.key,
        build = function(outer)
            -- the open book on the desk: the list on its left page, the report of a line on its right page;
            -- everything of the view lies inside the book (host), with room for its shadow
            local book, host = K.BookHost(outer)
            local CHIP0, SORT0 = def.chips and def.chips[1][1], def.sorts and def.sorts[1][1]
            local V = { state = { chip = CHIP0, sort = SORT0, q = "" }, book = book, def = def }
            -- what is chosen here is written into the place in the history (nothing while a route is laid out)
            local function note(k, v, default)
                local cur = UI.Router.cur
                if V.restoring or not cur or cur.view ~= def.key then return end
                if v == default or v == "" then v = nil end
                UI.Router.Note(k, v)
            end
            V.note = note

            -- the summary: a sentence in the voice of the diary (def.lead), then a row of figures
            V.tiles = {}
            V.top = CreateFrame("Frame", nil, host)
            V.top:SetPoint("TOPLEFT", 0, 0)
            V.top:SetPoint("TOPRIGHT", 0, 0)
            -- the title of the page, as in the old book: the name of the part, centred, with the ornament below
            V.ptitle = K.Text(V.top, "display", "title", "CENTER")
            V.pdiv = K.Divider(V.top)
            V.porn = K.Headpiece(V.top)
            V.lead = K.Text(V.top, "body", "ink")
            -- in the styles of the book the figures are one line in the margin, as on the page of today
            V.figline = K.Text(V.top, "small", "rubric")
            V.figline:SetJustifyH("LEFT")
            V.figline:SetSpacing(2)
            V.lead:SetJustifyH("LEFT")
            V.lead:SetSpacing(2)

            -- (def.scope: a part that is also kept for the whole account. Two words under the title choose whose it is,
            -- this character's or everybody's; the choice is kept, WFD.S.scope. def.scope() tells whether there is
            -- anybody else to show: with one character only the words stay away)
            if def.scope then
                V.whose = K.Segmented(V.top, { { "own", L["This character"] }, { "account", L["All characters"] } },
                    function() return V.state.scope or "own" end,
                    function(key)
                        V.state.scope = key == "account" and key or nil
                        WFD.S.scope = WFD.S.scope or {}
                        WFD.S.scope[def.key] = V.state.scope
                        note("scope", key)
                        -- (an open entry may not stand on the other side)
                        if V.detail:IsShown() then V:CloseDetail() end
                        V:Refresh()
                    end)
            end

            -- the filter bar
            V.chips = {}
            for _, ch in ipairs(def.chips or {}) do
                local b = K.Button(V.top, L[ch[2]], "secondary", function(self)
                    V.state.chip = self.key
                    note("chip", self.key, CHIP0)
                    V:Refresh()
                end)
                b.key, b.minH = ch[1], 28
                V.chips[#V.chips + 1] = b
            end
            -- the chips folded into one button (a narrow window, big writing): a menu of them
            -- (written like "Order and search", not a boxed button: "Filter: All" stood in a box beside it, 8.12.)
            V.filter = K.Button(V.top, "", "ghost", function(self)
                local items = {}
                for _, b in ipairs(V.chips) do items[#items + 1] = { b.key, b.label:GetText() } end
                K.Menu(self, items, V.state.chip, function(key)
                    for _, b in ipairs(V.chips) do if b.key == key then b:Click() end end
                end)
            end)
            V.filter:AddArrow("down")
            V.filter.minH = 28
            V.filter:Hide()
            if def.search ~= false then
                local e = K.Box(V.top, "inset", "line", "EditBox")
                e:SetSize(floor(190 * UI.FK() + 0.5), 28)
                e:SetAutoFocus(false)
                e:SetTextInsets(8, 8, 0, 0)
                e:SetFontObject(ChatFontNormal)
                UI.Skin.Add(e, function(s)
                    local font, size = UI.TypeFont("body")
                    s:SetFont(font, size, "")
                    s:SetTextColor(UI.Tok("ink"))
                end)
                e.hint = K.Text(e, "body", "muted")
                e.hint:SetPoint("LEFT", 8, 0)
                e.hint:SetText(L["Filter by name"])
                e:SetScript("OnTextChanged", function(s)
                    s.hint:SetShown((s:GetText() or "") == "" and not s:HasFocus())
                    local q = (s:GetText() or ""):lower()
                    if q ~= V.state.q then
                        V.state.q = q
                        note("q", q, "")
                        V:Refresh()
                    end
                end)
                e:SetScript("OnEditFocusGained", function(s)
                    s.hint:Hide()
                    if K.IsBook() then s:SetSurface(nil, nil) else s:SetSurface("inset", "gold") end
                end)
                e:SetScript("OnEditFocusLost", function(s)
                    s.hint:SetShown((s:GetText() or "") == "")
                    if K.IsBook() then s:SetSurface(nil, nil) else s:SetSurface("inset", "line") end
                end)
                e:SetScript("OnEscapePressed", function(s) s:ClearFocus() end)
                e:SetScript("OnEnterPressed", function(s) s:ClearFocus() end)
                V.search = e
            end
            if def.sorts then
                local sorts = {}
                for _, so in ipairs(def.sorts) do sorts[#sorts + 1] = { so[1], L[so[2]] } end
                V.sortKeys = {}
                for _, so in ipairs(def.sorts) do V.sortKeys[#V.sortKeys + 1] = so[1] end
                V.sort = K.Dropdown(V.top, sorts, function() return V.state.sort end, function(v)
                    V.state.sort = v
                    note("sort", v, SORT0)
                    V:Refresh()
                end, 190)
            end
            -- a chip other than the first, or words in the filter: one button takes it all back
            function V:Filtered()
                return (self.state.chip ~= CHIP0) or (self.state.q or "") ~= ""
            end
            function V:ClearFilter()
                self.state.chip, self.state.q = CHIP0, ""
                note("chip", nil)
                note("q", nil)
                if self.search then
                    self.search:SetText("")
                    self.search:ClearFocus()
                    self.search.hint:Show()
                end
                self:Refresh()
            end
            -- in the book the search and the order wait behind one link
            V.tools = K.Button(V.top, L["Order and search"], "ghost", function()
                V.toolsOpen = not V.toolsOpen
                V:Arrange()
                if V.toolsOpen and V.search then V.search:SetFocus() end
            end)
            V.tools:AddArrow("down")
            V.tools.minH = 28
            V.clear = K.Button(V.top, L["Reset filter"], "ghost", function() V:ClearFilter() end)
            V.clear:AddArrow("close")
            V.clear.minH = 28
            V.emptyClear = K.Button(host, L["Reset filter"], "secondary", function() V:ClearFilter() end)
            V.extra = {}
            for _, x in ipairs(def.extra or {}) do
                V.extra[#V.extra + 1] = K.Button(V.top, L[x[1]], "ghost", function() x[2]() end)
            end
            -- in the book: two quiet lines of small writing instead of buttons. Above, the chips and on the right
            -- "See also:" with the ways to the related parts (a cross reference, as in old books); below, "Sorted:"
            -- with the order as a word in gold, and the search as a line to write on (8.12.)
            V.bk = {}
            V.bk.sortPre = K.Text(V.top, "small", "muted")
            V.bk.sortPre:SetText(L["Sorted:"])
            V.bk.sort = inkWord(V.top, function(self)
                local items = {}
                for _, so in ipairs(def.sorts or {}) do items[#items + 1] = { so[1], L[so[2]] } end
                K.Menu(self, items, V.state.sort, function(key)
                    V.state.sort = key
                    note("sort", key, SORT0)
                    V:Refresh()
                end)
            end)
            V.bk.filter = inkWord(V.top, function(self)
                local items = {}
                for _, b in ipairs(V.chips) do items[#items + 1] = { b.key, b.label:GetText() } end
                K.Menu(self, items, V.state.chip, function(key)
                    for _, b in ipairs(V.chips) do if b.key == key then b:Click() end end
                end)
            end)
            V.bk.clear = inkWord(V.top, function() V:ClearFilter() end, "rubric")
            V.bk.filterPre = K.Text(V.top, "small", "muted")
            V.bk.filterPre:SetText(L["Showing:"])
            V.bk.clear:SetLabel(L["Reset filter"])
            V.bk.seePre = K.Text(V.top, "small", "muted")
            V.bk.seePre:SetText(L["See also:"])
            V.bk.see = {}
            for _, x in ipairs(def.extra or {}) do
                local wd = inkWord(V.top, function() x[2]() end, "rubric")
                wd:SetLabel(L[x[1]])
                V.bk.see[#V.bk.see + 1] = wd
            end
            if V.search then
                V.search.under = V.search:CreateTexture(nil, "ARTWORK")
                K.Thin(V.search.under)
                V.search.under:SetPoint("BOTTOMLEFT", 0, 2)
                V.search.under:SetPoint("BOTTOMRIGHT", 0, 2)
                V.search.under:Hide()
            end
            V.rule = K.Rule(host, "line")

            -- the collection
            V.list = K.Virtual(host)
            V.list.sf:SetTopFade("card")          -- (the head of the page scrolls away under the running head)
            local kinds = { head = { make = makeHead, fill = fillHead } }
            -- what is new since the part was last read: a stroke of red ink in the margin beside it
            local part = def.part or def.key
            local function markNew(f, item)
                local on = def.newAt and UI.IsNew(part, def.newAt(item.entry)) or false
                if on and not f.newMark then
                    f.newMark = K.Fill(f, "rubric", "OVERLAY", 6)
                    f.newMark:SetWidth(3)
                    f.newMark:SetPoint("TOPRIGHT", f, "TOPLEFT", -3, -4)
                    f.newMark:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", -3, 4)
                end
                if f.newMark then f.newMark:SetShown(on) end
            end
            -- the entry open on the right page: a gold rule at its left edge (K.ChosenMark)
            local function markChosen(f, item)
                local key = item.entry
                if def.keyOf and key ~= nil then key = def.keyOf(key) end
                K.ChosenMark(f, V.selected ~= nil and key == V.selected)
            end
            function V:PaintChosen()
                for _, l in ipairs({ self.list, self.list2 }) do
                    for item, f in pairs(l.active or {}) do
                        if item.kind == "row" or item.kind == "cell" then markChosen(f, item) end
                    end
                end
            end
            local function marked(fill)
                return function(f, item)
                    fill(f, item)
                    markNew(f, item)
                    markChosen(f, item)
                end
            end
            -- a line of the list lights its name in gold under the mouse, as every line that leads somewhere (U2.3)
            local function lit(make)
                return function(...)
                    local f = make(...)
                    if f and f.HookScript and f.name and f.name.SetTextColor then
                        f:HookScript("OnEnter", function(s) K.HoverGold(s.name, true) end)
                        f:HookScript("OnLeave", function(s) K.HoverGold(s.name, false) end)
                    end
                    return f
                end
            end
            if def.cell then kinds.cell = { make = lit(def.cell.make), fill = marked(def.cell.fill) } end
            if def.row then kinds.row = { make = lit(def.row.make), fill = marked(def.row.fill) } end
            V.list:SetKinds(kinds)
            -- the same list goes on on the right page while nothing is chosen (the next page of it)
            V.list2 = K.Virtual(host)
            V.list2:SetKinds(kinds)
            V.list2.sf:Hide()
            V.list.sf.turnsView, V.list2.sf.turnsView = true, true          -- (the wheel turns both pages)
            V.empty = K.Text(host, "body", "soft", "CENTER")
            V.empty:SetSpacing(3)
            V.emptyPlace = K.Empty(host)
            V.emptyPlace:Hide()

            -- the column for the card
            V.detail = CreateFrame("Frame", nil, host)
            V.detail:SetPoint("TOPRIGHT", 0, 0)
            V.detail:SetPoint("BOTTOMRIGHT", 0, 0)
            V.detail:Hide()
            V.prev = K.IconButton(V.detail, "left", { L["Previous"] }, function() V:Step(-1) end, 28)
            V.prev:SetPoint("TOPLEFT", 12, -10)
            V.next = K.IconButton(V.detail, "right", { L["Next"] }, function() V:Step(1) end, 28)
            V.next:SetPoint("LEFT", V.prev, "RIGHT", 4, 0)
            V.pos = K.Text(V.detail, "small", "soft", "CENTER")
            V.pos:SetPoint("LEFT", V.next, "RIGHT", 6, 0)
            V.close = K.IconButton(V.detail, "close", { CLOSE or "Close" }, function() V:CloseDetail() end, 28)
            V.close:SetPoint("TOPRIGHT", -12, -10)
            V.close:SetFlat(true)
            V.dock = CreateFrame("Frame", nil, V.detail)
            V.dock:SetPoint("TOPLEFT", 0, -46)
            V.dock:SetPoint("BOTTOMRIGHT", 0, 0)
            -- in the styles of the book the way to the card before and after are the arrows in the corners at the
            -- foot of the page, as in the old book (placed in ShowingCard; the buttons above stay in Modern)
            V.cprev = K.CornerArrow(V.detail, -1, L["Previous"], function() V:Step(-1) end)
            V.cnext = K.CornerArrow(V.detail, 1, L["Next"], function() V:Step(1) end)

            -- a report of its own in the column: a card on the leather, written by def.detail
            if def.detail then
                V.sheet = CreateFrame("Frame", nil, V.dock)
                V.sheet:SetPoint("TOPLEFT", 10, 0)
                V.sheet:SetPoint("BOTTOMRIGHT", -10, 10)
                V.report = K.Report(V.sheet)
                V.report:SetAllPoints(V.sheet)
                V.report.fill = function() V:FillDetail() end
                V.report.scroll:SetFade("card")
            end
            -- the right page while nothing is chosen: the part at a glance (its figures, then def.overview), so the
            -- open book never shows an empty page
            V.side = CreateFrame("Frame", nil, host)
            V.side:SetPoint("TOPRIGHT", 0, 0)
            V.side:SetPoint("BOTTOMRIGHT", 0, 0)
            V.side:Hide()
            V.glanceRp = K.Report(V.side)
            V.glanceRp:SetPoint("TOPLEFT", 10, 0)
            V.glanceRp:SetPoint("BOTTOMRIGHT", -10, 10)
            V.glanceRp.fill = function() V:FillGlance() end
            function V:FillGlance()
                if not self.glance then return end
                local rp = self.glanceRp
                rp:Begin()
                -- (a part with nothing in it yet: what will stand here and how it comes, def.waiting, so the right
                -- page of the open book is not left blank; Verbesserungsliste 8.12., the mounts)
                if self.waiting then
                    local ok, err = pcall(def.waiting, rp, self)
                    if not ok then WFD:Error("view " .. def.key, err) end
                    rp:End()
                    return
                end
                -- (a part that sets its right page itself: the shelf of the library, 10.12.)
                if def.page then
                    local ok, err = pcall(def.page, rp, self)
                    if not ok then WFD:Error("view " .. def.key, err) end
                    rp:End()
                    return
                end
                -- (the right page while nothing is chosen, where a chosen entry will stand: the title of the part, its
                -- telling and the list stay on the left page, so the list never changes sides, Einheit-Plan step 3)
                rp:Title(L["At a glance"], "display")
                self.glanceShown = {}
                local tiles = def.summary and def.summary(self.state) or {}
                if #tiles > 0 then rp:Tiles(tiles, 2, tiles.say) end
                -- the cross reference of the part (beside the chips while a report stands here): below the sentence it
                -- belongs to and in line with it (it stood above, indented as a line of a list)
                for _, x in ipairs(def.extra or {}) do
                    rp:Line({ name = L["See also:"] .. " " .. L[x[1]], bare = true, asLink = true, tight = true, indent = -4,
                        go = function() x[2]() end })
                end
                if #(def.extra or {}) > 0 then rp:Gap(6) end
                -- (all characters: who of them has how many stands first)
                if def.overview and self.state.scope then
                    local ok, err = pcall(def.overview, rp, self)
                    if not ok then WFD:Error("view " .. def.key, err) end
                end
                for _, g in ipairs(def.glance or {}) do
                    local ok, err = pcall(self.GlanceAt, self, rp, g)
                    if not ok then WFD:Error("view " .. def.key, err) end
                end
                if def.overview and not self.state.scope then
                    local ok, err = pcall(def.overview, rp, self)
                    if not ok then WFD:Error("view " .. def.key, err) end
                end
                rp:End()
            end
            -- g = { sort = key } or { chip = key }: the first entries of the list in that order or choice, each a way
            -- to its report
            function V:GlanceAt(rp, g)
                -- an entry named in a list above is not named again (a short history: the second list stays away)
                local shown = self.glanceShown or {}
                local head, list = UI.GlanceList(def, g, nil, shown, self.state.scope)
                if not head then return end
                if #list == 0 then return end
                for _, x in ipairs(list) do shown[x.key] = true end
                rp:Head(head)
                for _, x in ipairs(list) do
                    local o = x.o
                    if o and o.name then
                        local key = x.key
                        -- (a long name runs onto a second line instead of ending in "...": "Erste Quest abgeschlossen:
                        -- Die Be...", D8 Bedienung-Plan 11.12.)
                        rp:Line({ name = o.name, nameKey = o.nameKey, sub = o.sub, icon = o.icon, coords = o.coords,
                            col = o.ring or o.col, right = o.right, link = o.link, wrap = true,
                            go = def.keyOf and function()
                                if def.detail then V:Select(key) else V:Spotlight(key) end
                            end or nil })
                    end
                end
            end
            function V:FillDetail()
                if self.selected == nil or not self.report then return end
                self.report:Begin()
                local ok, err = pcall(def.detail, self.report, self.selected)
                if not ok then WFD:Error("view " .. def.key, err) end
                self.report:End()
            end
            function V:Select(key)
                self.selected = key
                self:OpenDetail()
                self:FillDetail()
                self.report.scroll:ScrollTo(0)
                self:ShowingCard(key)
                self:PaintChosen()
            end

            -- the card of Parts.lua (Cards) opens in the column while this view is on the desk
            function V:OpenDetail()
                if not self.detail:IsShown() then
                    self.detail:Show()
                    self.keepScroll = not K.TwoPages() or nil          -- (one sheet: the list keeps its leaf behind the entry)
                    self:Arrange()
                end
                return self.dock
            end
            function V:CloseDetail()
                self.selected = nil
                self:PaintChosen()
                note("key", nil)
                self.detail:Hide()
                self.book:SetFolio(nil, nil)
                self.keepScroll = not K.TwoPages() or nil
                self:Arrange()
                if UI.PaintBack then UI.PaintBack() end
            end
            function V:Step(dir)
                local cur = self.selected
                if cur == nil or #self.order == 0 then return end
                local at = 1
                for i, k in ipairs(self.order) do if k == cur then at = i break end end
                -- (no way round: before the first and after the last entry the link stays dimmed and does nothing)
                local key = self.order[at + dir]
                if key == nil then return false end
                self:Select(key)
            end
            function V:ShowingCard(key)
                note("key", key)
                local at
                for i, k in ipairs(self.order) do if k == key then at = i break end end
                self.pos:SetText("")
                self.book:SetFolio(nil, at and string.format(L["%d of %d"], at, #self.order) or nil)
                local many = #self.order > 1
                local book = K.IsBook()
                self.prev:SetShown(many and not book)
                self.next:SetShown(many and not book)
                self.cprev:SetShown(many and book)
                self.cnext:SetShown(many and book)
                self.cprev:SetEnabled(at ~= nil and at > 1)
                self.cnext:SetEnabled(at ~= nil and at < #self.order)
                self.prev:SetEnabled(at ~= nil and at > 1)
                self.next:SetEnabled(at ~= nil and at < #self.order)
                -- (in the book the way back to the list is the reading ribbon and the running head, no cross)
                self.close:SetShown(not book)
                if book then
                    local page = self.book.right
                    K.PlaceCornerArrows(self.cprev, page, self.cnext, page)
                end
                -- (room at the foot of the card for the arrows, which grow with the writing)
                self.dock:SetPoint("BOTTOMRIGHT", 0, (many and book) and (K.CornerArrowSize() - 10) or 0)
                self.list:Reveal(function(item) return item.entry and def.keyOf and def.keyOf(item.entry) == key end)
                if UI.PaintBack then UI.PaintBack() end
                if UI.PageTurned then UI.PageTurned() end
            end

            -- leafing: the list keeps the left page and turns a page at a time, beside the part at a glance or a card
            -- on the right page; only a part without anything at a glance lets its list run over both pages (left
            -- fol. n, right n + 1)
            -- (one sheet: an open entry takes the whole sheet, its list waits behind it)
            function V:Covered()
                return not K.TwoPages() and self.detail:IsShown() and self.selected ~= nil or false
            end
            function V:Flowing()
                return K.TwoPages() and not self.detail:IsShown() and not self.glance and self.anyEntries and true or false
            end
            function V:SpreadOf(p)
                return math.ceil(p / 2)
            end
            function V:NumSpreads()
                if self:Covered() and self.report then return max(1, self.report.scroll:NumPages()) end
                local n = self.list.sf:NumPages()
                if not self:Flowing() then return n end
                return math.ceil(n / 2)
            end
            function V:ShowSpread(k)
                local sf, sf2 = self.list.sf, self.list2.sf
                if not self:Flowing() then
                    sf2:Hide()
                    if self:Covered() then sf:Hide() return end
                    sf:Show()
                    -- (the list alone on the left page: one leaf is one spread)
                    if k then
                        k = max(1, min(self:NumSpreads(), k))
                        self.spread = k
                        sf:PageTo(k)
                    end
                    return
                end
                k = max(1, min(self:NumSpreads(), k or 1))
                self.spread = k
                sf:Show()
                sf2:Show()
                local left = 2 * k - 1
                sf:PageTo(left)
                sf2:PageTo(left + 1, true)
            end
            function V:Turn(dir)
                if self:Flowing() then
                    local to = (self.spread or 1) + dir
                    if to >= 1 and to <= self:NumSpreads() then self:ShowSpread(to) end
                    return
                end
                if self:Covered() then
                    if not (self.report and self.report.scroll:Turn(dir)) then self:Step(dir) end
                    return
                end
                if self.list.sf:Turn(dir) then
                    self.spread = self.list.sf.page
                    return
                end
                if self.selected ~= nil and self.detail:IsShown() then self:Step(dir) end
            end
            function V:Folio()
                if self:Covered() and self.report then return tostring(self.report.scroll.page or 1) end
                return tostring(self:Flowing() and (self.spread or 1) or (self.list.sf.page or 1))
            end
            function V:Folios() return self:NumSpreads() end

            function V:PlaceTop(w)
                local x, y, rowH = PAD, -12, 0
                local bare = false          -- (the title and the telling head the list, beside the glance as well)
                self.ptitle:SetShown(not bare)
                -- the gilt headpiece over the title (10.12.)
                -- (on one sheet of big writing the choice whose it is takes its room: else the first row of cards of the
                -- angler's log went over to the next leaf, layoutcheck 22.12.)
                local piece = not bare and not (self.scoped and not K.TwoPages())
                self.porn:SetShown(piece)
                self.pdiv:SetShown(piece)
                self.porn:ClearAllPoints()
                self.porn:SetPoint("TOP", self.top, "TOPLEFT", w / 2, y)
                if piece then y = y - K.HEADPIECE_H end
                K.Recolor(self.ptitle, K.PageTitleKey(), "display")
                self.ptitle:SetWidth(max(60, w - 2 * PAD))
                self.ptitle:SetText(L[def.label])
                self.ptitle:ClearAllPoints()
                self.ptitle:SetPoint("TOP", self.top, "TOPLEFT", w / 2, y)
                if not bare then
                    y = y - self.ptitle:GetStringHeight() - 8
                    self.pdiv:SetWidth(min(240, w - 2 * PAD))
                    self.pdiv:ClearAllPoints()
                    self.pdiv:SetPoint("TOP", self.top, "TOPLEFT", w / 2, y)
                    -- (12 less where the choice stands in the place of the line: it is set 12 higher below)
                    y = y - (piece and 9 + 14 or 12)
                end
                -- whose it is, in the middle under the title
                if self.whose then
                    self.whose:SetShown(self.scoped and true or false)
                    if self.scoped then
                        self.whose:Measure(w - 2 * PAD)
                        self.whose:ClearAllPoints()
                        self.whose:SetPoint("TOP", self.top, "TOPLEFT", w / 2, y + 12)
                        y = y + 12 - self.whose:GetHeight() - 1
                    end
                end
                -- first the telling, then the counting
                local ok, text = pcall(function() return def.lead and def.lead(self.state) end)
                text = ok and not bare and text or nil
                self.lead:SetShown(text ~= nil)
                if text then
                    self.lead:SetWidth(max(60, w - 2 * PAD))
                    self.lead:SetText(text)
                    self.lead:ClearAllPoints()
                    self.lead:SetPoint("TOPLEFT", self.top, "TOPLEFT", PAD, y - 2)
                    y = y - 2 - self.lead:GetStringHeight() - 10
                end
                local tiles = def.summary and def.summary(self.state) or {}
                -- (at a glance the figures stand on the right page)
                -- (and a part with nothing in it has no figures worth a line yet)
                if self.glance or self.anyEntries == false then tiles = {} end
                local bookFig = K.IsBook() and #tiles > 0
                self.figline:SetShown(bookFig)
                if bookFig then
                    -- a sentence where the part has one, else the figures in a row, parted by commas (not by "|",
                    -- which looked like a form, 8.12.)
                    local text
                    if tiles.say then
                        text = UI.SayText(tiles.say, tiles)
                    else
                        local parts = {}
                        for _, t in ipairs(tiles) do parts[#parts + 1] = tostring(t[1]) .. " " .. tostring(t[2]) end
                        text = table.concat(parts, ",  ")
                    end
                    self.figline:SetWidth(max(60, w - 2 * PAD))
                    self.figline:SetText(text)
                    self.figline:ClearAllPoints()
                    self.figline:SetPoint("TOPLEFT", self.top, "TOPLEFT", PAD, y)
                    y = y - self.figline:GetStringHeight() - 12
                    tiles = {}
                end
                for i, t in ipairs(tiles) do
                    local f = self.tiles[i]
                    if not f then
                        f = K.Box(self.top, "inset", nil)
                        f.value = K.Text(f, "value", "ink")
                        f.value:SetPoint("TOPLEFT", 10, -7)
                        f.label = K.Text(f, "small", "muted")
                        f.label:SetPoint("TOPLEFT", f.value, "BOTTOMLEFT", 0, -2)
                        f.mark = K.Fill(f, "rubric", "ARTWORK", 1, 0.7)
                        f.mark:SetWidth(2)
                        f.mark:SetPoint("TOPLEFT", 0, -6)
                        f.mark:SetPoint("BOTTOMLEFT", 0, 6)
                        self.tiles[i] = f
                    end
                    -- in the book a figure is a note in the margin, elsewhere a small box
                    local book = K.IsBook()
                    local bg = "inset"
                    if book then bg = nil end
                    f:SetSurface(bg, nil)
                    f.mark:SetShown(book)
                    f.value:SetText(t[1])
                    f.label:SetText(t[2])
                    local tw = max(f.value:GetStringWidth(), f.label:GetStringWidth()) + 22
                    local th = 7 + f.value:GetStringHeight() + 2 + f.label:GetStringHeight() + 8
                    if x > PAD and x + tw > w - PAD then x, y = PAD, y - rowH - 8 end
                    f:SetSize(tw, th)
                    f:ClearAllPoints()
                    f:SetPoint("TOPLEFT", self.top, "TOPLEFT", x, y)
                    f:Show()
                    x = x + tw + 8
                    rowH = max(rowH, th)
                end
                UI.HideRest(self.tiles, #tiles)
                if #tiles > 0 then y = y - rowH - 12 end
                -- chips, then search, order and the extra buttons; a line breaks where the room ends
                x, rowH = PAD, 0
                if K.IsBook() then return self:BookTools(w, y) end
                for _, f in pairs({ self.bk.sortPre, self.bk.sort, self.bk.filter, self.bk.filterPre, self.bk.clear, self.bk.seePre }) do f:Hide() end
                for _, f in ipairs(self.bk.see) do f:Hide() end
                if self.search then
                    local e = self.search
                    e.under:Hide()
                    if not e:HasFocus() then e:SetSurface("inset", "line") end
                    -- back to the box of the other styles: the body writing, inset from its edge
                    local font, size = UI.TypeFont("body")
                    e:SetFont(font, size, "")
                    e.hint:SetFont(font, size, "")
                    e:SetTextInsets(8, 8, 0, 0)
                    e.hint:ClearAllPoints()
                    e.hint:SetPoint("LEFT", 8, 0)
                    e:SetSize(floor(190 * UI.FK() + 0.5), 28)
                end
                local function put(f, gapAfter)
                    local fw, fh = f:GetWidth(), f:GetHeight()
                    if x > PAD and x + fw > w - PAD then x, y = PAD, y - rowH - 8 rowH = 0 end
                    f:ClearAllPoints()
                    f:SetPoint("TOPLEFT", self.top, "TOPLEFT", x, y)
                    x = x + fw + (gapAfter or 6)
                    rowH = max(rowH, fh)
                end
                -- the chips; when they would need more than one row they fold into one button with a menu
                local need = 0
                for _, b in ipairs(self.chips) do need = need + b:GetWidth() + 4 end
                local fold = #self.chips > 3 and need > w - 2 * PAD
                self.filter:SetShown(fold)
                local book = K.IsBook()
                for _, b in ipairs(self.chips) do
                    local on = b.key == self.state.chip
                    b.style = book and (on and "tabOn" or "tab") or (on and "primary" or "secondary")
                    K.Repaint(b)
                    b:SetShown(not fold)
                    if not fold then put(b, 4) end
                end
                if fold then
                    local label
                    for _, b in ipairs(self.chips) do if b.key == self.state.chip then label = b.label:GetText() end end
                    -- (in the book a link in ink, not a box, 8.12.)
                    self.filter.style = book and "ghost" or (self.state.chip ~= CHIP0 and "primary" or "secondary")
                    K.Repaint(self.filter)
                    self.filter:SetLabel(L["Filter"] .. ": " .. (label or ""))
                    put(self.filter, 4)
                end
                if #self.chips > 0 then x = x + 12 end
                -- in the book: search and order behind a link, open while they are in use
                local inUse = (self.state.q or "") ~= "" or (self.state.sort ~= SORT0)
                local closed = book and not self.toolsOpen and not inUse and (self.search or self.sort) and true or false
                -- (a part with nothing in it yet has nothing to order or search, 8.12.)
                local bare = self.anyEntries == false and not inUse
                self.tools:SetShown(closed and not bare)
                if closed and not bare then put(self.tools) end
                if self.search then
                    self.search:SetShown(not closed and not bare)
                    if not closed and not bare then
                        local _, fsz = UI.TypeFont("body")
                        self.search:SetSize(floor(190 * UI.FK() + 0.5), max(28, fsz + 14))
                        put(self.search)
                    end
                end
                self.clear:SetShown(self:Filtered())
                if self.clear:IsShown() then put(self.clear) end
                if self.sort then
                    self.sort:SetShown(not closed and not bare)
                    if not closed and not bare then self.sort:Refresh() put(self.sort) end
                end
                for _, b in ipairs(self.extra) do put(b) end
                y = y - rowH - 12
                self.top:SetHeight(-y)
                return -y
            end

            -- the tools in the book (see V.bk): two lines of small writing, the rule below them
            function V:BookTools(w, y)
                local bk = self.bk
                local book = true
                for _, f in ipairs({ self.filter, self.tools, self.clear }) do f:Hide() end
                if self.sort then self.sort:Hide() end
                for _, b in ipairs(self.extra) do b:Hide() end
                local inUse = (self.state.q or "") ~= "" or (self.state.sort ~= SORT0)
                local bare = (self.anyEntries == false or self.fewEntries) and not inUse
                -- line 1: the chips, one pattern in every list (U2.2, 11.12.): two to four as a row of words, five and
                -- more (or where they would need two lines) folded into "Showing:" with a menu
                local x, rowH = PAD, 0
                local need = 0
                for _, b in ipairs(self.chips) do need = need + b:GetWidth() + 4 end
                local fold = not bare and (#self.chips >= 5 or (#self.chips > 1 and need > w - 2 * PAD))
                for _, b in ipairs(self.chips) do
                    local on = b.key == self.state.chip
                    b.style = on and "tabOn" or "tab"
                    K.Repaint(b)
                    b:SetShown(not fold and not bare)
                    if not fold and not bare then
                        b:ClearAllPoints()
                        b:SetPoint("TOPLEFT", self.top, "TOPLEFT", x, y)
                        x = x + b:GetWidth() + 4
                        rowH = max(rowH, b:GetHeight())
                    end
                end
                bk.filter:SetShown(fold)
                bk.filterPre:SetShown(fold)
                if fold then
                    bk.filterPre:ClearAllPoints()
                    bk.filterPre:SetPoint("TOPLEFT", self.top, "TOPLEFT", x, y - 7)
                    x = x + bk.filterPre:GetStringWidth() + 5
                    local label
                    for _, b in ipairs(self.chips) do if b.key == self.state.chip then label = b.label:GetText() end end
                    bk.filter:SetLabel(label or "")
                    bk.filter:ClearAllPoints()
                    bk.filter:SetPoint("TOPLEFT", self.top, "TOPLEFT", x, y - 4)
                    x = x + bk.filter:GetWidth()
                    rowH = max(rowH, bk.filter:GetHeight() + 4)
                end
                -- the cross reference: on the right of the chips where there is room, else on a line of its own
                local sw = 0
                -- (measured anew: a word keeps the width of the writing it was labelled in, and at another size it ran
                -- over the fold, layoutcheck 8.12.)
                for _, wd in ipairs(bk.see) do wd:SetLabel(wd.fs:GetText() or "") sw = sw + wd:GetWidth() + 10 end
                -- (while the right page sums the part up, the cross reference stands there, under its title: the tools
                -- then fit on one line and the list gets the room, Bedienung-Plan D5, 11.12.)
                local hasSee = #bk.see > 0 and not self.glance
                bk.seePre:SetShown(hasSee)
                for _, wd in ipairs(bk.see) do wd:SetShown(hasSee) end
                if hasSee then
                    sw = sw + bk.seePre:GetStringWidth() + 6
                    local sy = y - 4
                    if x > PAD and x + 16 + sw > w - PAD then
                        y = y - rowH - 6
                        rowH, sy = 0, y
                    end
                    local sx = w - PAD - sw + 10
                    bk.seePre:ClearAllPoints()
                    bk.seePre:SetPoint("TOPLEFT", self.top, "TOPLEFT", sx, sy - 3)
                    sx = sx + bk.seePre:GetStringWidth() + 6
                    for _, wd in ipairs(bk.see) do
                        wd:ClearAllPoints()
                        wd:SetPoint("TOPLEFT", self.top, "TOPLEFT", sx, sy)
                        sx = sx + wd:GetWidth() + 10
                    end
                    rowH = max(rowH, bk.seePre:GetStringHeight() + 8)
                end
                -- line 2: "Sorted:" with the order in gold, the reset where a filter is set, the search on the right;
                -- on the line of the chips where no cross reference stands there
                local any2 = not bare and (self.sort ~= nil or self.search ~= nil)
                local h2 = 0
                if hasSee or rowH == 0 then
                    if rowH > 0 then y = y - rowH - 6 end
                    x = PAD
                else
                    x = x + 16
                    h2 = rowH
                end
                bk.sortPre:SetShown(any2 and self.sort ~= nil)
                bk.sort:SetShown(any2 and self.sort ~= nil)
                if any2 and self.sort then
                    local label
                    for _, so in ipairs(def.sorts or {}) do if so[1] == self.state.sort then label = L[so[2]] end end
                    bk.sort:SetLabel(label or "")
                    if x > PAD and x + bk.sortPre:GetStringWidth() + 5 + bk.sort:GetWidth() > w - PAD then
                        y = y - h2 - 6
                        x, h2 = PAD, 0
                    end
                end
                if any2 and self.sort then
                    local label
                    for _, so in ipairs(def.sorts or {}) do if so[1] == self.state.sort then label = L[so[2]] end end
                    bk.sort:SetLabel(label or "")
                    bk.sortPre:ClearAllPoints()
                    bk.sortPre:SetPoint("TOPLEFT", self.top, "TOPLEFT", x, y - 3)
                    x = x + bk.sortPre:GetStringWidth() + 5
                    bk.sort:ClearAllPoints()
                    bk.sort:SetPoint("TOPLEFT", self.top, "TOPLEFT", x, y)
                    x = x + bk.sort:GetWidth() + 14
                    h2 = bk.sort:GetHeight()
                end
                bk.clear:SetShown(self:Filtered())
                if self:Filtered() then
                    bk.clear:SetLabel(L["Reset filter"])
                    -- (on the line of the chips it may not fit any more: then on the next one, review 11.12.)
                    if x > PAD and x + bk.clear:GetWidth() > w - PAD then
                        y = y - h2 - 6
                        x, h2 = PAD, 0
                    end
                    bk.clear:ClearAllPoints()
                    bk.clear:SetPoint("TOPLEFT", self.top, "TOPLEFT", x, y)
                    x = x + bk.clear:GetWidth() + 14
                    h2 = max(h2, bk.clear:GetHeight())
                end
                if self.search then
                    self.search:SetShown(any2)
                    self.search.under:SetShown(any2)
                    if any2 then
                        local r, g, b = UI.Tok("muted")
                        self.search.under:SetColorTexture(r, g, b, 0.6)
                        self.search:SetSurface(nil, nil)
                        local sw2 = floor(125 * UI.FK() + 0.5)          -- (narrow enough to stand beside the order)
                        -- the search is written in the small writing of the line beside it, on a hairline
                        local font, fsz = UI.TypeFont("small")
                        self.search:SetFont(font, fsz, "")
                        self.search.hint:SetFont(font, fsz, "")
                        self.search:SetTextInsets(0, 0, 0, 0)
                        self.search.hint:ClearAllPoints()
                        self.search.hint:SetPoint("LEFT", 0, 0)
                        local sh = max(20, fsz + 8)
                        -- (narrower where the rest of the line still holds its hint: the search stood alone on a line
                        -- of its own under the milestones and the quest book, Bedienung-Plan 11.12.)
                        -- (and where even that does not fit, the hint says only "Search": the milestones kept their
                        -- search alone on a line under "Newest first", 17.12.)
                        self.search.hint:SetText(L["Filter by name"])
                        local least = floor((self.search.hint:GetStringWidth() or 0) + 11)
                        if x > PAD and x + sw2 > w - PAD and w - PAD - x < least then
                            self.search.hint:SetText(L["Search"])
                            local short = floor((self.search.hint:GetStringWidth() or 0) + 11)
                            if w - PAD - x >= short then least = short else self.search.hint:SetText(L["Filter by name"]) end
                        end
                        if x > PAD and x + sw2 > w - PAD and w - PAD - x >= least then sw2 = floor(w - PAD - x) end
                        self.search:SetSize(sw2, sh)
                        self.search:ClearAllPoints()
                        if x + sw2 > w - PAD then
                            y = y - h2 - 4
                            h2 = 0
                            self.search:SetPoint("TOPLEFT", self.top, "TOPLEFT", PAD, y + 3)
                        else
                            self.search:SetPoint("TOPRIGHT", self.top, "TOPLEFT", w - PAD, y + 3)
                        end
                        h2 = max(h2, sh - 4)
                    end
                end
                if h2 > 0 then y = y - h2 - 6 end
                y = y - 6
                self.top:SetHeight(-y)
                return -y
            end

            -- the groups and their entries, laid out for the width of the list
            function V:Arrange()
                local W = self.w or host:GetWidth() or 0
                local H = self.fullH and self.fullH - K.BookH() or host:GetHeight() or 0
                if W <= 0 then return end
                local dw = 0
                -- nothing chosen and room for two pages: the part at a glance on the right page
                local was = self.glance
                -- (a part with nothing in it yet has nothing to sum up: its empty page stands alone)
                local any, items = self:Filtered(), false
                local total = 0
                for _, sec in ipairs(self.sections or {}) do
                    if #(sec.items or {}) > 0 then any, items = true, true end
                    total = total + #(sec.items or {})
                end
                self.anyEntries = any
                -- (a short list needs no filter and no order: they come from six entries on, U2.2 11.12.; a filter in
                -- use keeps them, so it can be undone)
                self.fewEntries = not self:Filtered() and total < 6
                -- nothing listed and nothing searched for (a choice of chips may be on: "no trading partner yet"):
                -- the part's waiting page, what will stand here and how it comes
                self.waiting = def.waiting ~= nil and not items and (self.state.q or "") == ""
                self.glance = (not self.detail:IsShown()) and K.TwoPages() and (self.waiting
                    or any and (def.page ~= nil or def.overview ~= nil or UI.GlanceHasLines(def, self.state.scope) or (def.summary ~= nil and #def.summary(self.state) > 0)))
                    or false
                self.side:SetShown(self.glance)
                -- the list on the left page; on the right one the entry, or the part at a glance while none is chosen
                local two = K.TwoPages()
                dw = two and W - K.Fold(W) or W
                self.detail:SetWidth(dw)
                self.side:ClearAllPoints()
                self.side:SetPoint("TOPRIGHT", host, "TOPRIGHT", 0, 0)
                self.side:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", 0, 0)
                self.side:SetWidth(dw)
                if self.glance and not was then self:FillGlance() end
                local lw = two and W - dw or W
                V.book:Lay(two and lw or nil)
                -- the head of the page (title, telling, figures, filters) is the top of the scrolling page: it
                -- scrolls away with the list, as the head of a printed page does, and leaves the room to the entries
                local sf = self.list.sf
                local holder = sf.content
                if self.top:GetParent() ~= holder then
                    self.top:SetParent(holder)
                    self.rule:SetParent(holder)
                end
                self.top:ClearAllPoints()
                self.top:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
                self.top:SetWidth(lw)
                local topH = self:PlaceTop(lw)
                self.topH = topH
                self.rule:ClearAllPoints()
                self.rule:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, -topH)
                self.rule:SetWidth(lw)
                sf:ClearAllPoints()
                sf:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
                sf:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 0, 0)
                sf:SetWidth(lw)
                self.list.viewH = H
                sf.content:SetWidth(lw)

                local items, y = {}, topH + 1 + 14
                local inner = lw - 2 * PAD          -- (a leafed page has no scroll bar)
                self.order = {}
                local n = 0
                for _, sec in ipairs(self.sections or {}) do
                    if #sec.items > 0 then
                        if sec.title then
                            items[#items + 1] = { kind = "head", x = PAD, y = y, w = inner, h = 36, title = sec.title, short = sec.short, right = sec.right, frac = sec.frac }
                            y = y + 36 + 10
                        end
                        if def.cell then
                            -- (cards that grow with the writing: def.cell.grow)
                            local gk = def.cell.grow and UI.FK() or 1
                            local gap = def.cell.gap or 12
                            -- (at least three cards to a row on the page: with big writing the cards grow only as
                            -- far as three still fit)
                            local three = (inner - 2 * gap) / (3 * def.cell.w)
                            if three >= 1 then gk = min(gk, three) end
                            -- (a page filled with rows: when one whole row more fits with the cards a little
                            -- smaller, they are made so; room kept for the heading of a group going on)
                            local pageH = H - 46 - 16
                            local rows = max(1, floor((pageH + gap) / (def.cell.h * gk + gap)))
                            local fit = ((pageH + gap) / (rows + 1) - gap) / def.cell.h
                            if fit >= gk * 0.85 then gk = fit end
                            -- (one sheet: a row of cards fits under the head of the page, else fol. 1 stays half empty)
                            -- (and two groups of one row each share a leaf)
                            if not two and def.cell.grow then
                                local under = y < H and (H - y - gap - 4) / def.cell.h or 0
                                if under >= 1 then gk = min(gk, under) end
                                gk = max(1, min(gk, (H / 2 - 46 - gap - 10) / def.cell.h))
                            end
                            local cw, ch = floor(def.cell.w * gk), floor(def.cell.h * gk)
                            local cols = max(1, floor((inner + gap) / (cw + gap)))
                            local off = floor((inner - (cols * cw + (cols - 1) * gap)) / 2)
                            for i, e in ipairs(sec.items) do
                                local col, row = (i - 1) % cols, floor((i - 1) / cols)
                                items[#items + 1] = { kind = "cell", x = PAD + off + col * (cw + gap), y = y + row * (ch + gap), w = cw, h = ch, entry = e, k = gk }
                            end
                            y = y + (floor((#sec.items - 1) / cols) + 1) * (ch + gap) + 10
                        else
                            local rh = floor(def.row.h * math.max(1, UI.FONT_SCALE or 1) + 0.5)
                            for _, e in ipairs(sec.items) do
                                items[#items + 1] = { kind = "row", x = PAD - 6, y = y, w = inner + 12, h = rh, entry = e }
                                y = y + rh
                            end
                            y = y + 14
                        end
                        -- (the news at the top stand again in their place below: they are leafed through there)
                        for _, e in ipairs(sec.items) do
                            n = n + 1
                            local k
                            if not sec.news and def.keyOf then k = def.keyOf(e) end
                            if k ~= nil then self.order[#self.order + 1] = k end
                        end
                    end
                end
                if not self.keepScroll then self.spread = 1 end
                self.list:SetItems(items, y + 20, self.keepScroll)
                local sf2 = self.list2.sf
                sf2:ClearAllPoints()
                sf2:SetPoint("TOPLEFT", host, "TOPLEFT", lw, 0)
                sf2:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", lw, 0)
                sf2:SetWidth(dw)
                sf2.content:SetWidth(lw)
                self.list2.viewH = H
                self.list2:SetItems(items, y + 20, true)
                self.keepScroll = nil
                -- (from one page of the list beside a card to the list over both pages: the spread that holds
                -- the page that was open)
                local flowing = self:Flowing()
                if flowing and not self.flowing then self.spread = self:SpreadOf(sf.page or 1) end
                self.flowing = flowing
                self:ShowSpread(self.spread or 1)
                -- nothing at all: an empty place that tells how it fills (def.empty gives a table); nothing because
                -- of a filter: the words, and the way back to everything as a button below them
                local said = n == 0 and (def.empty and def.empty(self.state) or L["Nothing here yet."]) or nil
                -- a part that is still empty says so the same way everywhere: its picture, "Nothing here yet.", and
                -- its own sentence on how it fills
                if type(said) == "string" and said ~= L["Nothing matches this choice."] and not self:Filtered() then
                    said = { icon = UI.PartIcon and UI.PartIcon(def.part or def.key), title = L["Nothing here yet."],
                        hint = said ~= L["Nothing here yet."] and said or nil }
                end
                local place = type(said) == "table" and not self:Filtered()
                self.empty:SetShown(n == 0 and not place)
                self.emptyPlace:SetShown(place)
                self.emptyClear:SetShown(n == 0 and self:Filtered())
                if place then
                    local b = said.button
                    self.emptyPlace:Set(said.icon, said.title, said.hint, b and b[1], b and function()
                        if type(b[2]) == "table" then UI.Router.Go(b[2]) else b[2]() end
                    end)
                    self.emptyPlace:Measure(lw - 80)
                    self.emptyPlace:ClearAllPoints()
                    self.emptyPlace:SetPoint("TOP", sf, "TOP", 0, -40 - topH)
                elseif n == 0 then
                    self.empty:SetWidth(max(100, lw - 80))
                    self.empty:ClearAllPoints()
                    self.empty:SetPoint("TOP", sf, "TOP", 0, -50 - topH)
                    self.empty:SetText(type(said) == "table" and (said.filtered or L["Nothing matches this choice."]) or said)
                    self.emptyClear:ClearAllPoints()
                    self.emptyClear:SetPoint("TOP", self.empty, "BOTTOM", 0, -14)
                end
                if self.detail:IsShown() and self.selected ~= nil then
                    self:ShowingCard(self.selected)
                end
            end

            function V:Refresh(keepScroll)
                local ok, sections = pcall(def.data, self.state)
                if not ok then WFD:Error("view " .. def.key, sections) sections = {} end
                -- what came in since the part was last read stands once more at the top (not while a filter
                -- or the search chooses: then the list shows only what was asked for)
                if def.newAt and not self:Filtered() and not self.state.scope then
                    local news, seen = {}, {}
                    for _, sec in ipairs(sections) do
                        for _, e in ipairs(sec.items or {}) do
                            if not seen[e] and UI.IsNew(def.part or def.key, def.newAt(e)) then
                                seen[e] = true
                                news[#news + 1] = e
                            end
                        end
                    end
                    if #news > 0 then
                        table.sort(news, function(a, b) return (def.newAt(a) or 0) > (def.newAt(b) or 0) end)
                        table.insert(sections, 1, { title = L["New since I last read"], right = tostring(#news), items = news, news = true })
                    end
                end
                self.sections = sections
                self.keepScroll = keepScroll
                self:Arrange()
                if self.glance then self:FillGlance() end
            end

            function V:Layout(w, h)
                self.w, self.fullH = w - K.BOOK_W, h          -- inside the book
                self:Arrange()
            end

            function V:Show(route)
                -- the route says everything: what it does not name is back at its start
                self.restoring = true
                self.state.chip = route.chip or CHIP0
                self.state.sort = route.sort or SORT0
                self.state.q = route.q or ""
                if def.scope then
                    -- (the choice "All characters" of the days before 0.5.1 was one of the chips: old bookmarks)
                    local want = route.scope
                    if route.chip == "account" then want, self.state.chip = "account", CHIP0 end
                    local others = def.scope()
                    -- (a card asked for by its name alone is this character's own)
                    if not want and route.key == nil and others then want = WFD.S.scope and WFD.S.scope[def.key] end
                    self.state.scope = want == "account" and want or nil
                    self.scoped = others or self.state.scope ~= nil
                end
                if self.search and (self.search:GetText() or "") ~= self.state.q then
                    self.search:SetText(self.state.q)
                    self.search.hint:SetShown(self.state.q == "" and not self.search:HasFocus())
                end
                self.selected = nil
                self.detail:Hide()
                self.book:SetFolio(nil, nil)
                self:Refresh()
                if route.key ~= nil then
                    if def.detail then self:Select(route.key) elseif def.keyOf then self:Spotlight(route.key) end
                end
                self.restoring = nil
                if self.state.scope then note("scope", self.state.scope) end
            end

            -- a list without a card: the entry is scrolled into view and lights up for a moment
            function V:Spotlight(key)
                local item = self.list:Reveal(function(it) return it.entry and def.keyOf(it.entry) == key end)
                local f = item and self.list.active[item]
                if f then UI.LightUp(f) end
            end
            function V:Hide()
                self.selected = nil
                self.detail:Hide()
            end
            -- the way back to the list while an entry is open (the reading ribbon, the running head)
            function V:BackTarget()
                if self.detail:IsShown() and self.selected ~= nil then
                    return function() self:CloseDetail() end, L[def.label]
                end
            end
            function V:Head()
                local g = UI.NAV_GROUP[def.group]
                return L[def.label], g and L[g.label], g and UI.GroupRoute(g)
            end
            UI.OnRestyle(function() if host:IsVisible() then V:Arrange() end end)
            return V
        end,
    })
end

