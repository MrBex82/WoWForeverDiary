-- Treasures and the book of honour on the travel desk: lists in groups, with chips and an order. A treasure shows
-- its item in the tooltip and leads to the day it was found; an honour has two visible buttons, one for your
-- title and one for the showcase (no hidden right-click any more).
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local max, min, format = math.max, math.min, string.format

-- (labels are keys, translated when the view is built:
-- L["Uncommon"] L["Rare"] L["Epic"] L["Legendary"] L["Best per slot"] L["Worn now"] L["By slot"] L["Best first"]
-- L["Newest first"] L["Earned"] L["In progress"] L["Secret"] L["By category"] L["Closest to the next tier"] L["All"])

local matches = UI.Matches

local function openDay(day) UI:OpenDay(day) end

------------------------------------------------------------------------
-- Treasures
------------------------------------------------------------------------
UI.PART_VIEW.treasures = "treasures"

local function makeItemRow(parent)
    local r = K.Box(parent, nil, nil, "Button")
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r.frame = K.Box(r, nil, nil)
    r.frame:SetSize(34, 34)
    r.frame:SetPoint("LEFT", 8, 0)
    r.icon = r.frame:CreateTexture(nil, "ARTWORK")
    r.icon:SetPoint("TOPLEFT", 2, -2)
    r.icon:SetPoint("BOTTOMRIGHT", -2, 2)
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.worn = K.Glyph(r.frame, "check", 12, "pos")
    r.worn:SetPoint("TOPRIGHT", 4, 4)
    r.count = K.Text(r, "strong", "soft", "RIGHT")
    r.count:SetPoint("RIGHT", -12, 0)
    r.name = K.Text(r, "strong", "ink")
    r.name:SetPoint("TOPLEFT", r.frame, "TOPRIGHT", 10, -1)
    r.name:SetWordWrap(false)
    r.name.mayCut = true          -- (the tooltip of the item shows its name whole)
    r.sub = K.Text(r, "small", "muted")
    r.sub:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -3)
    r.sub:SetWordWrap(false)
    r:SetScript("OnEnter", function(self)
        self:SetSurface("hover")
        if self.link then
            UI.Kit.TipOwner(self, "ANCHOR_RIGHT")
            if not pcall(GameTooltip.SetHyperlink, GameTooltip, self.link) then GameTooltip:SetText(self.name:GetText() or "?") end
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L["Click: the report. Right-click: the day."], 0.5, 0.8, 1)
            GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function(self) self:SetSurface(nil) GameTooltip:Hide() end)
    r:SetScript("OnClick", function(self, button)
        if button == "RightButton" then openDay(self.day) return end
        local v = UI.ViewInstance("treasures")
        if v then v:Select(self.id) end
    end)
    return r
end

-- the report of one treasure: the item, how often and where it was found, and who dropped it
local function treasureReport(rp, id)
    local a
    for _, x in ipairs(UI.TreasureList()) do if x.id == id then a = x break end end
    if not a then return end
    local q = min(5, a.q)
    local ink = UI.TreasureInk(q) or { 1, 1, 1 }
    rp:Kicker(UI.QualityName(q) .. (a.gname and (", " .. a.gname) or ""))
    rp:Title("|cff" .. UI.Hex(ink) .. WFD:ItemName(a.link) .. "|r")
    rp:Icons({ { WFD:ItemIcon(a.link) or UI.Icon("loot"), ink, a.link } })
    if UI.WornNow()[a.id] then rp:Text(L["worn right now"], "pos", "body") end
    -- every day it was found
    local C, days = WFD.C, {}
    for d = 1, WFD:NumDays() do
        local e = C.days[d] and C.days[d].loot and C.days[d].loot[id]
        if e then days[#days + 1] = { d = d, n = e.n or 1, src = e.src } end
    end
    rp:Tiles({ { a.n, L["Found"] }, { #days, L["Days"] } }, nil, L["Found {1} {1:time|times} on {2} {2:day|days}."])
    local mob = a.src and UI.MobByName(a.src)
    if mob then
        rp:Head(L["Bestiary"])
        rp:Link(a.src, nil, function() UI.Router.Go({ view = "bestiary", key = mob }) end, L["Click for the wanted poster."], UI.Icon("bestiary"))
    end
    rp:Head(L["Days"], tostring(#days))
    for i, e in ipairs(days) do
        if i > 12 then rp:Text(format(L["%d more"], #days - 12), "muted", "small") break end
        -- (without a source the line is the day itself: "Tag 1" over "Tag 1" said it twice; 8.12.)
        if e.src or e.n > 1 then
            rp:DayLink(e.d, nil, (e.n > 1 and ("x" .. e.n .. "  ") or "") .. (e.src or format(L["Day %d"], e.d)))
        else
            rp:DayLink(e.d)
        end
    end
end

local function treasureData(state)
    local list = UI.TreasureList()
    local worn = UI.WornNow()
    local chip, q = state.chip, state.q
    local out = {}
    if chip == "best" then
        -- the best find for every place on the doll: the highest quality, the latest of those
        local best = {}
        for _, a in ipairs(list) do
            if a.slot then
                local b = best[a.slot]
                if not b or a.q > b.q or (a.q == b.q and a.day > b.day) then best[a.slot] = a end
            end
        end
        for _, a in pairs(best) do out[#out + 1] = a end
    else
        for _, a in ipairs(list) do
            local qq = min(5, a.q)
            local ok = chip == "all" or (chip == "worn" and worn[a.id]) or tonumber(chip) == qq
            if ok then out[#out + 1] = a end
        end
    end
    local filtered = {}
    for _, a in ipairs(out) do
        a.worn = worn[a.id]
        if matches(q, WFD:ItemName(a.link), a.src, a.gname) then filtered[#filtered + 1] = a end
    end
    if state.sort == "new" then
        table.sort(filtered, function(a, b) return a.day > b.day end)
        return { { items = filtered } }
    elseif state.sort == "best" then
        table.sort(filtered, function(a, b)
            if a.q ~= b.q then return a.q > b.q end
            return a.day > b.day
        end)
        return { { items = filtered } }
    end
    -- by slot, in the order of the character sheet; the best of a slot first
    table.sort(filtered, function(a, b)
        if a.rank ~= b.rank then return a.rank < b.rank end
        if a.q ~= b.q then return a.q > b.q end
        return a.day < b.day
    end)
    local groups, by = {}, {}
    for _, a in ipairs(filtered) do
        local g = by[a.gkey]
        if not g then
            g = { title = a.gname, items = {} }
            by[a.gkey] = g
            groups[#groups + 1] = g
        end
        g.items[#g.items + 1] = a
    end
    for _, g in ipairs(groups) do g.right = tostring(#g.items) end
    return groups
end

UI.CollectionView({
    key = "treasures", label = "Treasures", group = "hunt",
    glance = { { sort = "best", one = "My best find" }, { sort = "new" } },
    glanceLine = function(a)
        local ink = UI.TreasureInk(min(5, a.q or 1)) or { 1, 1, 1 }
        return { name = "|cff" .. UI.Hex(ink) .. WFD:ItemName(a.link) .. "|r", icon = WFD:ItemIcon(a.link), link = a.link,
            sub = format(L["Day %d"], a.day or 1) .. (a.src and (", " .. a.src) or "") }
    end,
    chips = { { "all", "All" }, { "best", "Best per slot" }, { "worn", "Worn now" }, { "2", "Uncommon" }, { "3", "Rare" },
        { "4", "Epic" }, { "5", "Legendary" } },
    sorts = { { "slot", "By slot" }, { "best", "Best first" }, { "new", "Newest first" } },
    lead = function()
        local n = #UI.TreasureList()
        if n == 0 then return nil end
        return WFD:Count("%d {treasure has|treasures have} found {its|their} way into my bags.", n)
    end,
    summary = function()
        local counts, total = {}, 0
        for _, a in ipairs(UI.TreasureList()) do
            local q = min(5, a.q)
            counts[q] = (counts[q] or 0) + 1
            total = total + 1
        end
        local out = { { total, L["Treasures"] } }
        for q = 2, 5 do
            local ink = UI.TreasureInk(q)
            out[#out + 1] = { "|cff" .. UI.Hex(ink) .. (counts[q] or 0) .. "|r", UI.QualityName(q) }
        end
        return out
    end,
    data = treasureData,
    row = {
        h = 46,
        make = makeItemRow,
        fill = function(r, item)
            local a = item.entry
            local q = min(5, a.q)
            local fr = UI.TreasureFrame[q] or { 0.5, 0.5, 0.5, 1 }
            r.frame.bgKey, r.frame.borderKey = "inset", nil
            K.Repaint(r.frame)
            r.frame:SetBackdropBorderColor(fr[1], fr[2], fr[3], 1)
            r.icon:SetTexture(WFD:ItemIcon(a.link) or UI.Icon("loot"))
            r.worn:SetShown(a.worn and true or false)
            r.count:SetText(a.n > 1 and ("x" .. a.n) or "")
            local room = r:GetWidth() - 60 - r.count:GetStringWidth() - 24
            r.name:SetWidth(max(40, room))
            r.sub:SetWidth(max(40, room))
            local ink = UI.TreasureInk(q) or { 1, 1, 1 }
            r.name:SetText("|cff" .. UI.Hex(ink) .. WFD:ItemName(a.link) .. "|r")
            -- the whole line, else without the day, else only who dropped it (the report says all of it): "Day 1,
            -- Schädelhauer der Fel..." was cut at 150 %, layoutcheck 8.12.
            local day, src, worn = format(L["Day %d"], a.day), a.src, a.worn and L["worn right now"] or nil
            local function join(...)
                local parts = {}
                for i = 1, select("#", ...) do
                    local p = select(i, ...)
                    if p then parts[#parts + 1] = p end
                end
                return table.concat(parts, ", ")
            end
            local tries = { join(day, src, worn) }
            if src then
                tries[#tries + 1] = join(src, worn)
                tries[#tries + 1] = src
            end
            for _, t in ipairs(tries) do
                r.sub:SetText(t)
                local tw = (r.sub.GetUnboundedStringWidth and r.sub:GetUnboundedStringWidth()) or r.sub:GetStringWidth() or 0
                if tw <= max(40, room) then break end
            end
            r.link, r.day, r.id = a.link, a.day, a.id
        end,
    },
    detail = treasureReport,
    keyOf = function(a) return a.id end,
    -- (a treasure counts as new from the moment it was first found, as in the register)
    newAt = function(a)
        local t = WFD.C.rares and WFD.C.rares[a.id]
        return type(t) == "number" and t or nil
    end,
    empty = function()
        if #UI.TreasureList() == 0 then return { icon = UI.Icon("loot"), title = L["No treasures found yet."], hint = L["Every find of uncommon quality or better is kept here, with its day and who dropped it."] } end
        return L["Nothing matches this choice."]
    end,
})

------------------------------------------------------------------------
-- The book of honour
------------------------------------------------------------------------
UI.PART_VIEW.honour = "honour"

local LOCKED = { 0.46, 0.39, 0.30 }
local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"

local function makeHonourRow(parent)
    local r = K.Box(parent, nil, nil, "Button")
    r.ring = UI.Circle(r, 36, { 1, 1, 1, 1 }, "ARTWORK", 0)
    r.ring:SetPoint("TOPLEFT", 8, -8)
    r.icon = r:CreateTexture(nil, "ARTWORK", nil, 2)
    r.icon:SetSize(28, 28)
    r.icon:SetPoint("CENTER", r.ring, "CENTER")
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    UI.Round(r.icon, r)
    r.title = K.Button(r, L["Title"], "secondary", function(self) WFD:ToggleTitle(self.key) r.refresh() end)
    r.title.minH = 26
    r.show = K.Button(r, L["Showcase"], "secondary", function(self) WFD:ToggleShowcase(self.key) r.refresh() end)
    r.show.minH = 26
    r.show:SetPoint("RIGHT", -10, 0)
    r.title:SetPoint("RIGHT", r.show, "LEFT", -6, 0)
    r.name = K.Text(r, "strong", "ink")
    r.name:SetPoint("TOPLEFT", r.ring, "TOPRIGHT", 12, 0)
    r.name:SetWordWrap(false)
    r.desc = K.Text(r, "small", "soft")
    r.desc:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -3)
    -- (two lines for a long task in large writing: "Erlege Kreaturen von 6 verschiedenen ..." was cut, layoutcheck 8.12.)
    r.desc:SetWordWrap(true)
    if r.desc.SetMaxLines then r.desc:SetMaxLines(2) end
    r.value = K.Text(r, "small", "soft", "RIGHT")
    r.value:SetPoint("BOTTOMRIGHT", -12, 10)
    -- the bar below the description (hung on the foot of the sign it ran through the writing as soon as the writing
    -- grew taller than the sign)
    r.bar = K.Bar(r, 5)
    r.bar:SetPoint("TOPLEFT", r.desc, "BOTTOMLEFT", 0, -5)
    r.bar:SetPoint("RIGHT", r.value, "LEFT", -12, 0)
    -- the two choices show while the mouse is on the line; a chosen one stays (so the book is not full of them)
    function r:ShowChoices()
        local on = self:IsMouseOver()
        self.title:SetShown(self.earned and (on or self.isTitle) or false)
        self.show:SetShown(self.earned and (on or self.inCase) or false)
        -- the name gives way only to the choices that are shown (they show on the mouse, or when chosen)
        local choices = (self.title:IsShown() and self.title:GetWidth() + 6 or 0) + (self.show:IsShown() and self.show:GetWidth() + 20 or 0)
        local nw = max(40, self:GetWidth() - 66 - choices)
        self.name:SetWidth(nw)
        -- the name with its metal, else the name alone (the ring and the bar show the metal): "Naturkundler  Silber"
        -- was cut beside a chosen title at 150 %, layoutcheck 9.12.
        if self.full then
            self.name:SetText(self.full)
            local tw = (self.name.GetUnboundedStringWidth and self.name:GetUnboundedStringWidth()) or self.name:GetStringWidth() or 0
            if tw > nw - 1 and self.plain then self.name:SetText(self.plain) end
        end
        -- (and the description below it gives way to them too: it ran under "Title")
        self.desc:SetWidth(max(40, self:GetWidth() - 66 - 12 - choices))
    end
    r:SetScript("OnEnter", function(self)
        self:SetSurface("hover")
        self:ShowChoices()
        local lines = self.tipLines
        if lines then K.ShowTip(self, lines[1], { select(2, unpack(lines)) }, "ANCHOR_RIGHT") end
    end)
    r:SetScript("OnLeave", function(self) self:SetSurface(nil) self:ShowChoices() GameTooltip:Hide() end)
    r.title:HookScript("OnLeave", function() r:ShowChoices() end)
    r.show:HookScript("OnLeave", function() r:ShowChoices() end)
    return r
end

-- the lines of the tooltip without the old hints about clicks (the buttons say it now)
local function tipLines(e)
    local out = {}
    for _, l in ipairs(UI.HonourTip(e)) do
        if not (l == L["Click to give up this title."] or l == L["Click to make this my title."]
            or l == L["Right-click to take it out of the showcase."] or l == L["Right-click to put it in the showcase."]) then
            out[#out + 1] = l
        end
    end
    return out
end

local function honourData(state)
    local all = WFD:HonourState()
    local chip, q = state.chip, state.q
    local list = {}
    for _, e in ipairs(all) do
        local ok = chip == "all" or (chip == "earned" and e.tier > 0) or (chip == "progress" and e.next and not e.hidden)
            or (chip == "secret" and e.def.secret)
        if ok and matches(q, not e.hidden and L[e.def.name] or nil, not e.hidden and WFD:HonourText(e.def, e.next or e.def.tiers[e.n]) or nil) then
            list[#list + 1] = e
        end
    end
    if state.sort == "next" then
        local near = {}
        for _, e in ipairs(list) do
            if e.next and not e.hidden then
                e.frac = (e.value - e.prev) / max(1, e.next - e.prev)
                near[#near + 1] = e
            end
        end
        table.sort(near, function(a, b) return a.frac > b.frac end)
        return { { items = near } }
    end
    local out = {}
    for _, cat in ipairs(WFD.HONOUR_CATS) do
        local items, got, tot = {}, 0, 0
        for _, e in ipairs(list) do
            if e.def.cat == cat.key then
                items[#items + 1] = e
                got, tot = got + e.tier, tot + e.n
            end
        end
        if #items > 0 then out[#out + 1] = { title = L[cat.label], right = got .. " / " .. tot, frac = tot > 0 and got / tot or nil, items = items } end
    end
    return out
end

-- the moment each honour last reached a step, from the notes of the chronicle: built once and again only when
-- notes were added or another diary is open (the book asks for every honour on every refresh)
local honourLast, honourLastN, honourLastC
local function lastHonourAt(key)
    local C = WFD.C
    local events = C and C.events or {}
    if honourLastC ~= C or honourLastN ~= #events then
        honourLast, honourLastN, honourLastC = {}, #events, C
        for _, ev in ipairs(events) do
            if ev.k == "honour" and ev.honour and (ev.t or 0) > (honourLast[ev.honour] or 0) then honourLast[ev.honour] = ev.t end
        end
    end
    return honourLast[key]
end

UI.CollectionView({
    key = "honour", label = "Book of honour", group = "goals",
    glance = { { sort = "next", one = "Next tier soon" } },
    glanceLine = function(e)
        if e.hidden or not e.next then return end
        return { name = L[e.def.name], icon = UI.IconPath(e.def.icon), right = UI.HonourProgressText(e) }
    end,
    chips = { { "all", "All" }, { "earned", "Earned" }, { "progress", "In progress" }, { "secret", "Secret" } },
    sorts = { { "cat", "By category" }, { "next", "Closest to the next tier" } },
    lead = function()
        local _, s = WFD:HonourState()
        if (s.tiers or 0) == 0 then return nil end
        return WFD:Count("I have earned %d of %d tiers of honour.", s.tiers, s.totalTiers)
    end,
    summary = function()
        local _, s = WFD:HonourState()
        local out = { { s.points .. " / " .. s.maxPoints, L["Honour points"] }, { s.tiers .. " / " .. s.totalTiers, L["Tiers"] } }
        for i = 1, 5 do
            local m = WFD.METALS[i]
            out[#out + 1] = { "|cff" .. UI.Hex(UI.MetalInk(m.col)) .. (s.metals[i] or 0) .. "|r", L[m.name] }
        end
        return out
    end,
    data = honourData,
    row = {
        h = 64,
        make = function(parent)
            local r = makeHonourRow(parent)
            r.refresh = function() local v = UI.ViewInstance("honour") if v then v:Refresh(true) end end
            return r
        end,
        fill = function(r, item)
            local e = item.entry
            local h = e.def
            local earned = e.tier > 0
            local col = earned and WFD:MetalOf(e.tier, e.n).col or LOCKED
            r.ring:SetVertexColor(col[1], col[2], col[3], 1)
            r.icon:SetTexture(e.hidden and QUESTION or UI.IconPath(h.icon))
            r.icon:SetDesaturated(not earned)
            local isTitle = WFD.C and WFD.C.title == h.key
            local inCase = WFD:InShowcase(h.key)
            r.title.key, r.show.key = h.key, h.key
            -- in the book the two choices are tabs of the line (the chosen one underlined), elsewhere buttons
            local book = K.IsBook()
            r.title.style = book and (isTitle and "tabOn" or "tab") or (isTitle and "primary" or "secondary")
            r.show.style = book and (inCase and "tabOn" or "tab") or (inCase and "primary" or "secondary")
            K.Repaint(r.title)
            K.Repaint(r.show)
            r.earned, r.isTitle, r.inCase = earned, isTitle, inCase
            r:ShowChoices()
            local metal = earned and ("  |cff" .. UI.Hex(UI.MetalInk(WFD:MetalOf(e.tier, e.n).col)) .. L[WFD:MetalOf(e.tier, e.n).name] .. "|r") or ""
            local choices = r.title:GetWidth() + r.show:GetWidth() + 26
            r.plain = e.hidden and "???" or L[h.name]
            r.full = r.plain .. metal
            r.name:SetText(r.full)
            K.Recolor(r.name, earned and "ink" or "soft")
            r:ShowChoices()
            r.desc:SetText(e.hidden and L[h.secret] or WFD:HonourText(h, e.next or h.tiers[e.n]))
            r.value:SetText(e.hidden and "" or (e.next and UI.HonourProgressText(e) or L["Complete!"]))
            -- the figure right beside the stroke, on its height (it stood lower at the foot of the line: D7, 17.12.)
            r.value:ClearAllPoints()
            r.bar:ClearAllPoints()
            r.bar:SetPoint("TOPLEFT", r.desc, "BOTTOMLEFT", 0, -5)
            r.bar:SetPoint("RIGHT", r, "RIGHT", -(choices + 2 + r.value:GetStringWidth() + 12), 0)
            r.value:SetPoint("LEFT", r.bar, "RIGHT", 12, 2)
            K.Recolor(r.value, e.next and "soft" or "pos")
            r.bar:SetShown(not e.hidden)
            if not e.hidden then
                local frac = e.next and (e.value - e.prev) / max(1, e.next - e.prev) or 1
                r.bar:SetValue(frac)
                local m = e.next and WFD:MetalOf(e.tier + 1, e.n).col or WFD:MetalOf(e.n, e.n).col
                r.bar:SetFill(nil, m)
            end
            r.tipLines = tipLines(e)
        end,
    },
    -- an honour is new when a step of it was reached after the part was last read (the moment of its note)
    newAt = function(e) return lastHonourAt(e.def.key) end,
    keyOf = function(e) return e.def.key end,
    empty = function() return L["Nothing matches this choice."] end,
})
