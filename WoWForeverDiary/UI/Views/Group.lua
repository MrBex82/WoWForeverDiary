-- The overview of a group on the travel desk: its crest and name, one card for every part (its figure, a line on
-- what it holds, what is new). A click on a card opens the part.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local R = UI.Router
local floor, max, min, format = math.floor, math.max, math.min, string.format

local PAD, GAP = 18, 14
local CP, RING = 10, 32          -- (a card of a part is a compact line: up to six fit one page beside the head)
local GROUP_EXTRA
-- the picture of a part that has no page in the book any more, and its line
local VIEW_ICON = { bestiary = "beast", fishbook = "fish", treasures = "loot", honour = "honour", tasks = "task",
    collection = "album", people = "people", quests = "quests", atlas = "atlas", runs = "runs", fates = "skull",
    companions = "party", stable = "mount", standing = "banner", ledger = "stats", milestones = "level", firsts = "first", deeds = "deed", stories = "quests",
    records = "records", levels = "level", yearbook = "journal", recap = "time", gallery = "gallery", landmarks = "sight", fishwaters = "fish", wardrobe = "loot", spells = "level", prologue = "quill",
    library = "journal", family = "kin", capsule = "capsule", memoriam = "skull", diary = "quill" }
local VIEW_SUB = { bestiary = "A collector's album of every creature slain",
    fishbook = "A collector's album of everything the line brought up" }

local function partInfo(key)
    local lay = UI.LAYOUT and UI.LAYOUT[key]
    return VIEW_ICON[key] or "journal", VIEW_SUB[key] or (lay and lay[3])
end

-- the line under a part: what it holds, or for an empty part that the diary fills it; a part I write myself (the
-- time capsule) keeps its own line, it does not fill by itself (11.12.)
local SELF_WRITTEN = { capsule = true }
local function emptyLine(key, empty, sub)
    if empty and not SELF_WRITTEN[key] then return L["Fills as soon as there is something to tell."] end
    return sub and L[sub] or ""
end

-- what stands in the tooltip of an empty part (nil: it holds something, or one writes it oneself)
function UI.EmptyHint(key)
    if UI.IsEmptyPart(key) and not SELF_WRITTEN[key] then return L["Fills as soon as there is something to tell."] end
end

-- the picture of a part (its empty page shows it too)
function UI.PartIcon(key) return UI.Icon((partInfo(key))) end

-- the right page of a group: what its parts that are no lists add (true when something was written)
GROUP_EXTRA = {
    -- the regions entered last, each a way to the world map
    world = function(rp)
        local list = {}
        for name, z in pairs(WFD.C and WFD.C.zones or {}) do
            if type(z) == "table" and z.first then list[#list + 1] = { name = name, z = z } end
        end
        if #list == 0 then return false end
        table.sort(list, function(a, b) return a.z.first > b.z.first end)
        rp:Head(L["Where I have been"])
        for i = 1, min(3, #list) do
            local x = list[i]
            rp:Line({ name = x.name, sub = format(L["Day %d"], x.z.day or WFD:DayIndex(x.z.first) or 1),
                col = { 0.90, 0.66, 0.16 }, mark = "check", markKey = "white",
                go = function() R.Go({ view = "world" }) end })
        end
        return true
    end,
    -- the purse: what came in, what went out, what is left; a click opens the ledger
    people = function(rp)
        local t = WFD:Totals()
        local inc, sp = t.income or 0, t.spend or 0
        if inc == 0 and sp == 0 then return false end
        local bal = inc - sp
        local open = function() R.Go(UI.PartRoute("ledger")) end
        rp:Head(UI.PartLabel("ledger"))
        rp:Tiles({ { UI.CoinIcons(inc, 12), L["Income"], open, "pos" },
            { UI.CoinIcons(sp, 12), L["Expenses"], open, "neg" },
            { (bal < 0 and "-" or "") .. UI.CoinIcons(bal, 12), L["Balance"], open, bal < 0 and "neg" or "ink" } }, 3,
            L["{1} came in, {2} went out, {3} on balance."])
        return true
    end,
    -- the family: my other characters, the one played last on top, each a way to the family book
    keep = function(rp)
        if not WFD.Family then return false end
        local list = {}
        for _, f in ipairs(WFD:Family()) do
            if not f.me and f.e.last then list[#list + 1] = f end
        end
        if #list == 0 then return false end
        table.sort(list, function(a, b) return a.e.last > b.e.last end)
        rp:Head(UI.PartLabel("family"))
        for i = 1, min(3, #list) do
            local e = list[i].e
            local path, coords = UI.ClassCrest(e.classFile)
            local col = UI.ClassColor(e.classFile)
            rp:Line({ name = e.name or "?", icon = path, coords = coords, col = { col[1], col[2], col[3] },
                sub = format(L["Last seen %s"], date(WFD.loc.date, e.last)), right = format(L["Level %d"], e.level or 0),
                go = function() R.Go(UI.PartRoute("family")) end })
        end
        return true
    end,
}

local function newCard(parent)
    local c = K.Card(parent)
    c:EnableMouse(true)
    c.hl = c:CreateTexture(nil, "ARTWORK", nil, 0)
    c.hl:SetTexture(UI.WHITE)
    c.hl:SetAllPoints()
    c.hl:Hide()
    c.ring = UI.Circle(c, RING, { 1, 1, 1, 1 }, "ARTWORK", 1)
    c.ring:SetPoint("TOPLEFT", CP, -CP)
    c.icon = c:CreateTexture(nil, "ARTWORK", nil, 3)
    c.icon:SetSize(RING - 6, RING - 6)
    c.icon:SetPoint("CENTER", c.ring, "CENTER")
    c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    UI.Round(c.icon, c)
    c.stat = K.Text(c, "value", "ink", "RIGHT")
    c.stat:SetPoint("TOPRIGHT", -CP, -CP)
    c.new = K.Text(c, "small", "gold", "RIGHT")
    c.new:SetPoint("TOPRIGHT", c.stat, "BOTTOMRIGHT", 0, -3)
    c.name = K.Text(c, "heading", "title")
    c.name:SetPoint("TOPLEFT", c.ring, "TOPRIGHT", 10, 0)
    c.name:SetWordWrap(false)
    c.sub = K.Text(c, "small", "soft")
    c.sub:SetWordWrap(false)
    c.name.mayCut, c.sub.mayCut = true, true          -- (the tooltip of the card shows them whole)
    c:SetScript("OnEnter", function(self)
        local r, g, b = UI.Tok("gold")
        self.hl:SetVertexColor(r, g, b, 0.08)
        self.hl:Show()
        self.borderKey = "gold"
        K.Repaint(self)
        K.ShowFull(self, "ANCHOR_RIGHT", self.name, self.sub)
    end)
    c:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
        self.hl:Hide()
        self.borderKey = "line"
        K.Repaint(self)
    end)
    c:SetScript("OnMouseUp", function(self) if self.key then R.Go(UI.PartRoute(self.key)) end end)
    function c:Set(key, col, counts)
        self.key = key
        local icon, sub = partInfo(key)
        local empty = UI.IsEmptyPart and UI.IsEmptyPart(key)
        self.ring:SetVertexColor(col[1], col[2], col[3], 1)
        self.icon:SetTexture(UI.Icon(icon))
        self.icon:SetDesaturated(empty and true or false)
        self.name:SetText(UI.PartLabel(key))
        self.sub:SetText(emptyLine(key, empty, sub))
        K.Recolor(self.sub, empty and "muted" or "soft")
        local v = UI.PartStat and UI.PartStat(key)
        self.stat:SetText(v ~= nil and tostring(v) or "")
        local n = counts[key] or 0
        self.new:SetText(n > 0 and format(L["%d new"], n) or "")
    end
    -- one line for the name and the figure, one below for what the part holds and what is new
    -- (tight: 1 smaller margins, 2 also without the line below; the tooltip shows it)
    function c:Measure(w, tight)
        tight = tight or 0
        local CP = tight > 0 and 6 or CP
        self:SetWidth(w)
        self.ring:ClearAllPoints()
        self.ring:SetPoint("TOPLEFT", CP, -CP)
        self.stat:ClearAllPoints()
        self.stat:SetPoint("TOPRIGHT", -CP, -CP)
        self.sub:SetShown(tight < 2)
        local left = CP + RING + 10
        local statW = self.stat:GetStringWidth() or 0
        local newW = ((self.new:GetText() or "") ~= "") and (self.new:GetStringWidth() or 0) or 0
        self.name:SetWidth(max(40, w - left - CP - statW - 10))
        self.new:ClearAllPoints()
        self.new:SetPoint("TOPRIGHT", self.stat, "BOTTOMRIGHT", 0, -3)
        self.sub:ClearAllPoints()
        self.sub:SetPoint("TOPLEFT", self.name, "BOTTOMLEFT", 0, -4)
        self.sub:SetWidth(max(40, w - left - CP - (newW > 0 and (newW + 10) or 0)))
        local h = max(RING, self.name:GetStringHeight() + (tight < 2 and (4 + self.sub:GetStringHeight()) or 0),
            self.stat:GetStringHeight() + (newW > 0 and (3 + self.new:GetStringHeight()) or 0))
        return CP + h + CP
    end
    return c
end

-- In the book a part is a line of the table of contents, not a card (idea 4, 8.12.: cards looked like an app and cut
-- names and lines with "..."): its picture, the name in the hand of the headings, dots leading to its figure, below it
-- what it holds, wrapped whole; under the mouse the name turns gold.
local function newEntry(parent)
    local c = CreateFrame("Button", nil, parent)
    c.icon = c:CreateTexture(nil, "ARTWORK", nil, 3)
    c.icon:SetSize(24, 24)
    c.icon:SetPoint("TOPLEFT", 0, -1)
    c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    UI.Round(c.icon, c)
    c.name = K.Text(c, "heading", "title")
    c.name:SetWordWrap(false)
    c.stat = K.Text(c, "strong", "ink", "RIGHT")
    c.dots = K.Text(c, "small", "muted")
    c.dots:SetWordWrap(false)
    c.dots:SetText(string.rep(" .", 80))
    c.dots.mayCut = true          -- (filler, cut where the figure begins)
    c.sub = K.Text(c, "small", "soft")
    c.new = K.Text(c, "small", "gold", "RIGHT")
    c:SetScript("OnEnter", function(self) K.Recolor(self.name, "gold") end)
    c:SetScript("OnLeave", function(self) K.Recolor(self.name, "title") end)
    c:SetScript("OnClick", function(self) if self.key then R.Go(UI.PartRoute(self.key)) end end)
    function c:Set(key, col, counts)
        self.key = key
        local icon, sub = partInfo(key)
        local empty = UI.IsEmptyPart and UI.IsEmptyPart(key)
        self.icon:SetTexture(UI.Icon(icon))
        self.icon:SetDesaturated(empty and true or false)
        self.name:SetText(UI.PartLabel(key))
        K.Recolor(self.name, "title")
        self.sub:SetText(emptyLine(key, empty, sub))
        K.Recolor(self.sub, empty and "muted" or "soft")
        local v = UI.PartStat and UI.PartStat(key)
        self.stat:SetText(v ~= nil and tostring(v) or "")
        local n = counts[key] or 0
        self.new:SetText(n > 0 and format(L["%d new"], n) or "")
    end
    function c:Measure(w, tight)
        tight = tight or 0
        self:SetWidth(w)
        local left = 34
        local statW = ((self.stat:GetText() or "") ~= "") and (self.stat:GetStringWidth() or 0) or 0
        local room = w - left - statW - 24
        local nameW = (self.name.GetUnboundedStringWidth and self.name:GetUnboundedStringWidth()) or self.name:GetStringWidth() or 0
        -- a name longer than its room wraps rather than being cut
        self.name:SetWordWrap(nameW > room)
        self.name:SetWidth(max(40, nameW > room and room or nameW + 2))
        self.name:ClearAllPoints()
        self.name:SetPoint("TOPLEFT", left, 0)
        self.stat:ClearAllPoints()
        self.stat:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", 0, -(self.name:GetStringHeight() or 16))
        local dots = statW > 0 and nameW <= room
        self.dots:SetShown(dots)
        if dots then
            self.dots:ClearAllPoints()
            self.dots:SetPoint("BOTTOMLEFT", self.name, "BOTTOMLEFT", nameW + 6, 1)
            self.dots:SetPoint("BOTTOMRIGHT", self.name, "BOTTOMLEFT", w - left - statW - 6, 1)
        end
        local newW = ((self.new:GetText() or "") ~= "") and (self.new:GetStringWidth() or 0) or 0
        self.new:ClearAllPoints()
        self.new:SetPoint("TOPRIGHT", self, "TOPRIGHT", 0, -(self.name:GetStringHeight() + 3))
        self.sub:SetShown(tight < 2)
        self.sub:ClearAllPoints()
        self.sub:SetPoint("TOPLEFT", self.name, "BOTTOMLEFT", 0, -3)
        self.sub:SetWidth(max(40, w - left - (newW > 0 and (newW + 10) or 0)))
        local h = self.name:GetStringHeight() + (tight < 2 and (3 + self.sub:GetStringHeight()) or 0)
        return max(26, h + 2)
    end
    return c
end

UI:RegisterView({
    key = "group",
    build = function(outer)
        local book, host = K.BookHost(outer)
        local v = { cards = {} }
        local scroll = K.Scroll(host)
        scroll:SetAllPoints(host)
        local area = scroll.content
        -- the right page of the open book: what is new in the group, and the first entry of every list in it
        v.side = K.Report(host)
        v.side:Hide()

        -- the head: the crest of the group, its name, how many parts and what is new
        v.ring = UI.Circle(area, 46, { 1, 1, 1, 1 }, "ARTWORK", 0)
        v.rim = UI.Circle(area, 52, { 1, 1, 1, 1 }, "BACKGROUND", 0)
        v.icon = area:CreateTexture(nil, "ARTWORK", nil, 2)
        v.icon:SetSize(38, 38)
        v.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        UI.Round(v.icon, area)
        v.title = K.Text(area, "display", "title")
        v.title:SetWordWrap(false)
        v.sub = K.Text(area, "body", "soft")
        v.rule = K.GoldRule(area)

        function v:Fill()
            local g = UI.NAV_GROUP[self.group]
            if not g then return end
            local col = UI.GROUP_COLOURS[g.key] or { 0.4, 0.3, 0.2 }
            self.ring:SetVertexColor(col[1], col[2], col[3], 1)
            local r, gg, b = UI.Tok("gold")
            self.rim:SetVertexColor(r, gg, b, 1)
            self.icon:SetTexture(UI.Icon(g.icon))
            self.title:SetText(L[g.label])
            local counts = UI.NewCounts and UI.NewCounts() or {}
            local parts = UI.PartsOf(g)
            local new = 0
            local book = K.IsBook()
            self.entries = self.entries or {}
            local pool, other = book and self.entries or self.cards, book and self.cards or self.entries
            for i, key in ipairs(parts) do
                local c = pool[i] or (book and newEntry(area) or newCard(area))
                pool[i] = c
                c:Set(key, col, counts)
                c:Show()
                new = new + (counts[key] or 0)
            end
            UI.HideRest(pool, #parts)
            UI.HideRest(other, 0)
            self.list = pool
            self.n = #parts
            self.sub:SetText(format(L["%d parts"], #parts) .. (new > 0 and (", " .. format(L["%d new since I last read"], new)) or ""))
            self.parts, self.counts, self.col = parts, counts, col
        end

        -- the right page: what came in since I last read, part by part, then the first entry of every list (the
        -- first of its short lists at a glance), each a way to it
        function v:FillSide()
            local rp = self.side
            rp:Begin()
            rp:Title(L["At a glance"], "display")
            local parts, counts, col = self.parts or {}, self.counts or {}, self.col or { 0.4, 0.3, 0.2 }
            local said = false
            for _, key in ipairs(parts) do
                local n = counts[key] or 0
                if n > 0 then
                    if not said then rp:Head(L["New since I last read"]) said = true end
                    rp:Line({ name = UI.PartLabel(key), icon = UI.Icon((partInfo(key))), col = col,
                        right = format(L["%d new"], n), go = function() R.Go(UI.PartRoute(key)) end })
                end
            end
            local any = said
            for _, key in ipairs(parts) do
                local def = UI.COLLECTION and UI.COLLECTION[key]
                local g = def and def.glance and def.glance[1]
                if g and not (UI.IsEmptyPart and UI.IsEmptyPart(key)) then
                    local head, list = UI.GlanceList(def, g, 1)
                    local x = list and list[1]
                    if x and x.o and x.o.name then
                        any = true
                        rp:Head(UI.PartLabel(key))
                        local o, entry = x.o, x.key
                        rp:Line({ name = o.name, nameKey = o.nameKey, icon = o.icon, coords = o.coords, col = o.ring or o.col,
                            -- (under the one entry: what it is, def.glance[1].one, not the name of the order: "Oldest
                            -- first" under the first milestone read as a mistake, 11.12.; L["My first milestone"]
                            -- L["Fastest through"] L["My best find"] L["Next tier soon"] L["Most recent"])
                            sub = g.one and L[g.one] or head, right = o.right, link = o.link, wrap = true,     -- (whole, not cut: B9, 8.12.)
                            go = function()
                                local route = UI.PartRoute(key)
                                if def.keyOf then route.key = entry end
                                R.Go(route)
                            end })
                    end
                end
            end
            -- what the parts that are no lists have to say (the purse, the regions, the family)
            local extra = GROUP_EXTRA[self.group]
            if extra then
                local ok, said = pcall(extra, rp)
                if ok and said then any = true end
                if not ok then WFD:Error("group", said) end
            end
            if not any then rp:Text(L["Nothing new since I last read."], "soft", "body") end
            rp:End()
        end

        function v:Arrange()
            local BW = host:GetWidth() or 0
            if BW <= 0 then BW = self.w or 0 end
            -- the open book when it is wide enough: the crest and the parts on the left page, the group at a glance
            -- on the right one; else one page with the crest and the parts
            local spread = K.TwoPages()
            local half = K.Fold(BW)
            book:Lay(spread and half or nil)
            scroll:ClearAllPoints()
            scroll:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
            scroll:SetPoint("BOTTOMRIGHT", host, spread and "BOTTOMLEFT" or "BOTTOMRIGHT", spread and half or 0, 0)
            local was = self.side:IsShown()
            self.side:ClearAllPoints()
            self.side:SetPoint("TOPLEFT", host, "TOPLEFT", half + 12, 0)
            self.side:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", -12, 0)
            self.side:SetShown(spread)
            if spread and not was then pcall(self.FillSide, self) end
            local W = (spread and half or BW) - 2 * 24
            if W <= 0 then return end
            local x0, y = 24, 12
            -- the head of the page, as in the old book: the crest in the middle, the name large below it, the
            -- figures in a line under the name, then the ornament
            local cx = x0 + W / 2
            self.rim:ClearAllPoints()
            self.rim:SetPoint("TOP", area, "TOPLEFT", cx, -y)
            self.ring:ClearAllPoints()
            self.ring:SetPoint("CENTER", self.rim, "CENTER")
            self.icon:ClearAllPoints()
            self.icon:SetPoint("CENTER", self.rim, "CENTER")
            -- (one sheet of big writing: without the crest, so the parts fit the leaf)
            for _, t in ipairs({ self.rim, self.ring, self.icon }) do t:SetShown(spread) end
            if spread then y = y + (self.rim:GetHeight() or 52) + 6 end
            K.Recolor(self.title, K.PageTitleKey(), "display")
            self.title:SetJustifyH("CENTER")
            self.title:SetWidth(W)
            self.title:ClearAllPoints()
            self.title:SetPoint("TOP", area, "TOPLEFT", cx, -y)
            y = y + self.title:GetStringHeight() + 6
            self.sub:SetJustifyH("CENTER")
            self.sub:SetWidth(W)
            self.sub:ClearAllPoints()
            self.sub:SetPoint("TOP", area, "TOPLEFT", cx, -y)
            y = y + self.sub:GetStringHeight() + 8
            self.rule:Hide()
            self.pdiv = self.pdiv or K.Divider(area)
            self.pdiv:SetWidth(min(240, W))
            self.pdiv:ClearAllPoints()
            self.pdiv:SetPoint("TOP", area, "TOPLEFT", cx, -y)
            y = y + 9 + 12
            local list = self.list or self.cards
            local entries = list == self.entries
            local cols = entries and 1 or ((W >= 900) and 3 or ((W >= 560) and 2 or 1))
            local cw = (W - (cols - 1) * GAP) / cols
            -- the overview fits one leaf (as in the old book): with many parts or large writing the cards close up,
            -- then lose their second line
            local H = scroll:GetHeight() or 0
            local top, used = y, y
            for tight = 0, 2 do
                y = top
                local step = entries and (tight > 0 and 8 or 14) or (tight > 0 and 4 or 8)
                for i = 1, self.n or 0, cols do
                    local rowH = 0
                    for k = i, min(self.n, i + cols - 1) do rowH = max(rowH, list[k]:Measure(cw, tight)) end
                    for k = i, min(self.n, i + cols - 1) do
                        local c = list[k]
                        c:ClearAllPoints()
                        c:SetPoint("TOPLEFT", area, "TOPLEFT", x0 + (k - i) * (cw + GAP), -y)
                        c:SetHeight(rowH)
                    end
                    y = y + rowH + step
                end
                used = y + 6 + 14
                self.tight = tight
                if H < 100 or used <= H then break end
            end
            scroll:SetContentHeight(used)
            scroll.onePage = spread or nil          -- (one sheet of big writing may run on)
            self:PlaceSide()
        end
        -- the group at a glance stands beside the first page; a second page of parts (big writing) stands alone
        function v:PlaceSide()
            local spread = K.TwoPages()
            local first = (scroll.page or 1) == 1
            local was = self.side:IsShown()
            self.side:SetShown(spread and first)
            if spread and first and not was then pcall(self.FillSide, self) end
        end
        function v:Turn(dir)
            if scroll:Turn(dir) then self:PlaceSide() end
        end
        scroll.turnsView = true
        scroll.onePage = true          -- (K.PageAudit reports an overview that runs over its leaf)
        v.scroll = scroll

        function v:Refresh()
            local ok, err = pcall(self.Fill, self)
            if not ok then WFD:Error("group", err) end
            self:Arrange()
            if self.side:IsShown() then
                ok, err = pcall(self.FillSide, self)
                if not ok then WFD:Error("group", err) end
            end
        end
        function v:Show(route)
            if route.group ~= self.group then scroll:ScrollTo(0) end
            self.group = route.group
            self:Refresh()
        end
        function v:Layout(w, h) self.w = w - K.BOOK_W self:Arrange() end
        scroll.onResize = function() v:Arrange() end
        UI.OnRestyle(function() if host:IsVisible() then v:Refresh() end end)
        function v:Head()
            local g = UI.NAV_GROUP[self.group]
            return g and L[g.label] or "", nil
        end
        return v
    end,
})
