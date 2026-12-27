-- The world on the travel desk: one map for the whole journey instead of the atlas, the maps of the regions, the
-- gatherer's map and the hunting grounds. A continent shows every step and the regions explored; a region shows
-- the layers you choose (route, kill sites, people, graves, resting places, finds, creatures). Beside the map:
-- the regions of the continent, or the chronicle of the region shown.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local R = UI.Router
local floor, max, min, format = math.floor, math.max, math.min, string.format
local unpack = unpack

local PAD = 16
local OTHER = "other"          -- the "continent" of the places that lie on none (dungeons, cities of their own)

-- the parts of the old book that are layers of this map now
UI.PART_VIEW.atlas = "world"
UI.PART_VIEW.maps = "world"
UI.PART_VIEW.gathering = { view = "world", layer = "finds" }
UI.PART_VIEW.huntgrounds = { view = "world", layer = "hunt" }
UI.VIEW_PLACE.world = { "world", "atlas" }
UI.PART_LABEL.atlas = "World map"

-- (labels are keys, translated when shown:
-- L["Route"] L["Kill sites"] L["People"] L["Graves"] L["Resting places"] L["Finds"] L["Creatures"])
local LAYERS = {
    { key = "route", label = "Route", col = { 0.62, 0.10, 0.06 }, on = true },
    { key = "kills", label = "Kill sites", col = { 0.30, 0.42, 0.86 }, on = true },
    { key = "people", label = "People", col = { 0.85, 0.60, 0.14 }, on = true },
    { key = "graves", label = "Graves", col = { 0.62, 0.06, 0.04 }, on = true },
    { key = "rests", label = "Resting places", col = { 1, 0.55, 0.15 }, on = false },
    { key = "finds", label = "Finds", col = { 0.36, 0.72, 0.30 }, on = false },
    { key = "hunt", label = "Creatures", col = { 0.97, 0.95, 0.90 }, on = false },
}

-- pin colours of the creatures: inks apart from each other on the sepia map (bright beads glared, play test 8.12.)
local PIN_COL = {
    normal = { 0.30, 0.25, 0.20, 1 }, elite = { 0.66, 0.46, 0.10, 1 },
    rare = { 0.18, 0.32, 0.56, 1 }, boss = { 0.56, 0.12, 0.08, 1 },
}
local SIGHTED_COL = { 0.22, 0.13, 0.06, 1 }

local function layerOn(key)
    local S = WFD.S
    local saved = S and S.worldLayers and S.worldLayers[key]
    if saved ~= nil then return saved end
    for _, l in ipairs(LAYERS) do if l.key == key then return l.on end end
    return false
end
local function setLayer(key, on)
    local S = WFD.S
    if not S then return end
    S.worldLayers = S.worldLayers or {}
    S.worldLayers[key] = on
end

------------------------------------------------------------------------
-- What the diary knows about the regions
------------------------------------------------------------------------
-- time, kills and the first day per map, from the footsteps
local function regionStats()
    local C = WFD.C
    local t = {}
    for d, day in pairs(C.days or {}) do
        for mapID, p in pairs(day.path or {}) do
            local e = t[mapID] or { id = mapID, sec = 0, kills = 0, first = d }
            t[mapID] = e
            e.sec = e.sec + WFD:SumCells(p) * 2
            if d < e.first then e.first = d end
        end
        for mapID, kc in pairs(day.kcells or {}) do
            local e = t[mapID] or { id = mapID, sec = 0, kills = 0, first = d }
            t[mapID] = e
            e.kills = e.kills + WFD:SumCells(kc)
            if d < e.first then e.first = d end
        end
    end
    return t
end

local function mapType(id)
    local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(id)
    return info and info.mapType
end

-- the continents with their regions, and the places on none of them
local function worldState()
    local conts = WFD:AtlasState()
    local stats = regionStats()
    local contOf = {}
    for _, e in ipairs(conts) do
        for _, z in ipairs(e.zones) do contOf[z.id] = e.id end
    end
    local other = { id = OTHER, name = L["Other places"], zones = {}, visited = 0, total = 0, secs = 0 }
    for id, s in pairs(stats) do
        local mt = mapType(id)
        if not contOf[id] and not (mt and mt <= 2) then
            other.zones[#other.zones + 1] = { id = id, name = WFD:MapName(id), visited = true, day = s.first, secs = s.sec }
            other.secs = other.secs + s.sec
        end
    end
    table.sort(other.zones, function(a, b) return (a.day or 0) < (b.day or 0) end)
    other.visited, other.total = #other.zones, #other.zones
    for _, z in ipairs(other.zones) do contOf[z.id] = OTHER end
    return conts, other, stats, contOf
end

-- the continent (map ID) a map lies on, by walking up its parents
local function continentOf(id, contOf)
    if contOf[id] then return contOf[id] end
    local seen = 0
    while id and seen < 8 do
        seen = seen + 1
        local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(id)
        if not info then return nil end
        if info.mapType == 2 then return id end
        id = info.parentMapID
    end
end

local function hereMap()
    local ok, here = pcall(function() return C_Map.GetBestMapForUnit("player") end)
    return ok and here or nil
end

-- the chronicle of a region in figures
local function chronicle(id, stat)
    local C = WFD.C
    local name = WFD:MapName(id)
    local z = C.zones and C.zones[name]
    local deaths, quests, people, rests = 0, 0, 0, 0
    for _, r in ipairs(C.rests or {}) do if r.map == id then rests = rests + 1 end end
    for _, d in pairs(C.days or {}) do
        for _, pos in ipairs(d.dpos or {}) do if pos[1] == id then deaths = deaths + 1 end end
    end
    for _, q in pairs(C.quests or {}) do if q.done and q.zone == name then quests = quests + 1 end end
    for _, n in pairs(C.npcs or {}) do if n.map == id and not n.obj then people = people + 1 end end
    local mobs = {}
    for mid, m in pairs(C.mobs or {}) do
        if m.zone == name and (m.kills or 0) > 0 then mobs[#mobs + 1] = { id = mid, m = m } end
    end
    table.sort(mobs, function(a, b) return a.m.kills > b.m.kills end)
    -- every place of the region: the ones found first, then the ones still to find
    local subs, found = WFD:ZonePlaces(name, id)
    local finds, kinds = {}, {}
    for _, s in ipairs(C.gather and C.gather[id] or {}) do
        kinds[s.k] = (kinds[s.k] or 0) + 1
        if s.item then finds[s.item] = (finds[s.item] or 0) + 1 end
    end
    local top = {}
    for item, n in pairs(finds) do top[#top + 1] = { name = item, n = n } end
    table.sort(top, function(a, b) return a.n > b.n end)
    return {
        name = name, stat = stat, visits = z and z.visits, deaths = deaths, quests = quests, people = people,
        rests = rests, mobs = mobs, subs = subs, found = found, kinds = kinds, finds = top,
    }
end

local function kindOf(key)
    for _, k in ipairs(WFD.GATHER_KINDS or {}) do if k.key == key then return k end end
end
local function kindName(k) return WFD:SpellName(k.spell) or L[k.label] end

-- the finds of a region as marks of ink: finds of one kind close together are one mark, the more the bigger
-- (play test 8.12.: Loch Modan showed some 150 single beads of every colour; the map looked like a sheet of
-- sprinkles). Colours of ink that sit on the sepia map; the tooltip names what was found and how often.
local FIND_INK = {
    herb = { 0.17, 0.32, 0.12, 1 }, ore = { 0.24, 0.22, 0.20, 1 },
    skin = { 0.44, 0.19, 0.08, 1 }, fish = { 0.13, 0.24, 0.40, 1 },
}
local FIND_GRID = 16          -- cells across the map (and as many as fit down it at 3 : 2)
local function findMarks(spots)
    local cells, order = {}, {}
    for _, s in ipairs(spots) do
        local k = s and s.x and s.y and kindOf(s.k)
        if k then
            local key = k.key .. ":" .. floor(s.x * FIND_GRID) .. ":" .. floor(s.y * FIND_GRID * 2 / 3)
            local e = cells[key]
            if not e then
                e = { k = k, n = 0, sx = 0, sy = 0, items = {}, d1 = s.day, d2 = s.day }
                cells[key] = e
                order[#order + 1] = e
            end
            e.n, e.sx, e.sy = e.n + 1, e.sx + s.x, e.sy + s.y
            local item = s.item or kindName(k)
            e.items[item] = (e.items[item] or 0) + 1
            if s.day then
                e.d1 = e.d1 and min(e.d1, s.day) or s.day
                e.d2 = e.d2 and max(e.d2, s.day) or s.day
            end
        end
    end
    -- small marks first, the big ones on top
    table.sort(order, function(a, b) return a.n < b.n end)
    local points = {}
    for _, e in ipairs(order) do
        local list = {}
        for name, n in pairs(e.items) do list[#list + 1] = { name, n } end
        table.sort(list, function(a, b) return a[2] > b[2] end)
        local info = { kindName(e.k) .. "  " .. e.n .. "x" }
        for i = 1, min(4, #list) do info[#info + 1] = list[i][1] .. "  " .. list[i][2] .. "x" end
        if e.d1 then
            info[#info + 1] = (e.d1 == e.d2) and format(L["Day %d"], e.d1) or format(L["Days %d-%d"], e.d1, e.d2)
        end
        local size = min(15, floor(5 + 2.4 * math.sqrt(e.n - 1) + 0.5))
        points[#points + 1] = { e.sx / e.n, e.sy / e.n, FIND_INK[e.k.key] or e.k.col, info, false, nil, size }
    end
    return points
end

------------------------------------------------------------------------
-- The view
------------------------------------------------------------------------
UI:RegisterView({
    key = "world",
    build = function(outer)
        -- the open book: the map on the left page, the report of the continent or the region on the right page
        local book, host = K.BookHost(outer)
        local v = { mode = "cont", book = book }

        -- fol. 1 is the plate of an atlas: the map over both pages, the fold running through it; the report of the
        -- continent or the region follows from fol. 2 on, over both pages (idea 1 of the play-through, 8.12.)
        v.plate = CreateFrame("Frame", nil, host)
        v.plate:SetAllPoints(host)
        -- the bar above the map
        v.bar = CreateFrame("Frame", nil, v.plate)
        v.contItems = {}
        -- words written on the page instead of gold buttons (play test 8.12.: "viel zu gross, sehen schrecklich aus"):
        -- a word that is on is in gold ink with a fine rule under it, one that is off is faded
        local function inkWord(parent, text, onClick)
            local b = CreateFrame("Button", nil, parent)
            b:SetHeight(20)
            b.label = UI.Text(b, 12, UI.c.inkSoft, "LEFT", UI.FONT)
            b.label:SetPoint("LEFT", 0, 0)
            b.label:SetText(text)
            b.rule = b:CreateTexture(nil, "ARTWORK")
            b.rule:SetTexture(UI.WHITE)
            b.rule:SetHeight(1)
            b.rule:SetPoint("TOPLEFT", b.label, "BOTTOMLEFT", 0, -2)
            b.rule:SetPoint("TOPRIGHT", b.label, "BOTTOMRIGHT", 0, -2)
            b.rule:Hide()
            b:SetScript("OnClick", onClick)
            b:SetScript("OnEnter", function(self) self.label:SetTextColor(unpack(UI.c.cream)) end)
            b:SetScript("OnLeave", function(self) if self.Paint then self:Paint() end end)
            function b:SetLabel(t) self.label:SetText(t) self:Fit() end
            function b:Fit() self:SetWidth(floor(self.label:GetStringWidth() + (self.indent or 0) + 0.5)) end
            return b
        end
        v.up = inkWord(v.bar, "", function()
            R.Go({ view = "world", cont = v.contID })
        end)
        -- (the way back: a drawn arrow before the name, "< Eastern Kingdoms")
        v.up.indent = 16
        v.up.glyph = K.Glyph(v.up, "left", 11, "soft")
        v.up.glyph:SetPoint("LEFT", 0, 0)
        v.up.label:ClearAllPoints()
        v.up.label:SetPoint("LEFT", 16, 0)
        function v.up:Paint() self.label:SetTextColor(unpack(UI.c.inkSoft)) end
        -- the continents as words too, the one shown in gold (a box with a list looked like a form, play test 8.12.)
        v.contWords = {}
        function v:ContWord(i)
            local b = self.contWords[i]
            if not b then
                b = inkWord(self.bar, "", function(w) R.Go({ view = "world", cont = w.cid }) end)
                function b:Paint()
                    local on = self.cid == v.contID
                    self.label:SetTextColor(unpack(on and UI.c.redInk or UI.c.inkSoft))
                    self.label:SetAlpha(on and 1 or 0.75)
                    self.rule:SetVertexColor(UI.c.redInk[1], UI.c.redInk[2], UI.c.redInk[3], 0.6)
                    self.rule:SetShown(on)
                end
                self.contWords[i] = b
            end
            return b
        end
        v.replay = inkWord(v.bar, L["My journey, day by day"], function()
            if v.map then v.map:StartReplay() end
        end)
        v.replay.indent = 16
        v.replay.glyph = K.Glyph(v.replay, "right", 11, "soft")
        v.replay.glyph:SetPoint("LEFT", 0, 0)
        v.replay.label:ClearAllPoints()
        v.replay.label:SetPoint("LEFT", 16, 0)
        function v.replay:Paint() self.label:SetTextColor(unpack(UI.c.inkSoft)) end
        v.replay:Paint()
        v.replay:Fit()
        K.Tip(v.replay, L["My journey, day by day"], { L["Day by day, from the first step to today."] })
        v.chips = {}
        for _, l in ipairs(LAYERS) do
            local b = inkWord(v.bar, L[l.label], function(self)
                setLayer(self.layer, not layerOn(self.layer))
                v:PaintChips()
                v:DrawMap()
            end)
            b.layer, b.indent = l.key, 12
            b.dot = UI.Circle(b, 6, { l.col[1], l.col[2], l.col[3], 1 }, "OVERLAY", 2)
            b.dot:SetPoint("LEFT", 1, 0)
            -- (a small plate under each layer: they are switches, not links)
            b.plate = K.Fill(b, "gold", "BACKGROUND", 0, 0.14)
            b.plate:SetPoint("TOPLEFT", -6, 1)
            b.plate:SetPoint("BOTTOMRIGHT", 6, -1)
            b.label:ClearAllPoints()
            b.label:SetPoint("LEFT", 12, 0)
            function b:Paint()
                local on = layerOn(self.layer)
                self.label:SetTextColor(unpack(on and UI.c.redInk or UI.c.inkFaint))
                self.label:SetAlpha(on and 1 or 0.6)
                -- (through the tone, not SetAlpha: that takes the place of the tone's own alpha, and the plate stood in full gold)
                self.plate.mul = on and 0.16 or 0.05
                self.plate:SetVertexColor(UI.Tok("gold", self.plate.mul))
                self.dot:SetAlpha(on and 0.9 or 0.3)
            end
            v.chips[#v.chips + 1] = b
        end

        -- the map printed on the plate: a thin dark rule around it, no mat
        v.mount = CreateFrame("Frame", nil, v.plate)
        v.mount.acrossFold = true          -- (the map runs over the fold: see UI/LayoutCheck.lua)
        local mbg = UI.Fill(v.mount, { 0.20, 0.13, 0.07 }, "BACKGROUND", 0, 1)
        mbg:SetAllPoints()
        v.map = UI.MapSketch(v.mount, 600, 400)
        v.map:SetPoint("CENTER")
        v.map:SetFrameLevel(v.mount:GetFrameLevel() + 2)
        -- the fold through the plate: a shadow on either side of the middle, a crease in it
        v.fold = CreateFrame("Frame", nil, v.mount)
        v.fold:SetAllPoints(v.map)
        v.fold:SetFrameLevel(v.map:GetFrameLevel() + 8)
        local FC = { 0.10, 0.06, 0.02 }
        v.foldL = UI.GradRect(v.fold, "HORIZONTAL", { FC[1], FC[2], FC[3], 0 }, { FC[1], FC[2], FC[3], 0.5 }, "OVERLAY", 1)
        v.foldL:SetPoint("TOPRIGHT", v.map, "TOP", 0, 0)
        v.foldL:SetPoint("BOTTOMRIGHT", v.map, "BOTTOM", 0, 0)
        v.foldL:SetWidth(22)
        v.foldR = UI.GradRect(v.fold, "HORIZONTAL", { FC[1], FC[2], FC[3], 0.5 }, { FC[1], FC[2], FC[3], 0 }, "OVERLAY", 1)
        v.foldR:SetPoint("TOPLEFT", v.map, "TOP", 0, 0)
        v.foldR:SetPoint("BOTTOMLEFT", v.map, "BOTTOM", 0, 0)
        v.foldR:SetWidth(14)
        v.crease = UI.Fill(v.fold, { FC[1], FC[2], FC[3] }, "OVERLAY", 2, 0.55)
        v.crease:SetPoint("TOP", v.map, "TOP", 0, 0)
        v.crease:SetPoint("BOTTOM", v.map, "BOTTOM", 0, 0)
        v.crease:SetWidth(1)
        v.hint = K.Text(v.plate, "small", "muted", "RIGHT")
        v.hint:SetText(L["Mouse wheel: zoom, drag: move, right click: reset"])
        v.legend = CreateFrame("Frame", nil, v.plate)
        v.legend:SetHeight(16)
        v.legend.items = {}
        -- (L["Route"] L["Flights"] L["Explored"] L["Not yet explored"])
        -- each sign on a small round of paper, as it stands on the map (the ink would vanish on the dark page)
        for i, it in ipairs({ { "Route", { 0.40, 0.12, 0.06 }, true }, { "Flights", { 0.40, 0.12, 0.06 }, true, 0.4, 6 },
            { "Explored", { 0.40, 0.28, 0.12 } }, { "Not yet explored", { 0.30, 0.22, 0.14 } } }) do
            local e = {}
            e.bg = UI.Circle(v.legend, 14, { 0.86, 0.78, 0.62, 1 }, "ARTWORK", 0)
            e.dot = it[3] and UI.Diamond(v.legend, it[5] or 8, { it[2][1], it[2][2], it[2][3], it[4] or 1 }, "ARTWORK", 1)
                or UI.Circle(v.legend, 10, { it[2][1], it[2][2], it[2][3], 1 }, "ARTWORK", 1)
            e.text = K.Text(v.legend, "small", "soft")
            e.text:SetText(L[it[1]])
            v.legend.items[i] = e
        end

        -- from fol. 2 on: the report of the continent or the region, written on both pages and flowing from the
        -- left one to the right one (as a day of the diary)
        v.side = CreateFrame("Frame", nil, host)
        v.report = K.Report(v.side)
        v.report:SetAllPoints(v.side)
        v.report.fill = function() v:FillSide() end
        v.report.scroll.turnsView = true
        v.sideL = CreateFrame("Frame", nil, host)
        v.reportL = K.Report(v.sideL)
        v.reportL:SetAllPoints(v.sideL)
        v.reportL.fill = function() v:FillSide() end
        v.reportL.scroll.turnsView = true

        -- the leaves: fol. 1 the plate, then the pages of the report two by two
        function v:NumSpreads()
            local n = self.report.scroll:NumPages()
            return 1 + (K.TwoPages() and math.ceil(n / 2) or n)
        end
        function v:ShowSpread(k)
            k = max(1, min(self:NumSpreads(), k or 1))
            self.spread = k
            local plate = k == 1
            self.plate:SetShown(plate)
            self.side:SetShown(not plate)
            local two = K.TwoPages()
            self.sideL:SetShown(not plate and two)
            if not plate and not two then
                self.report.scroll:PageTo(k - 1)
            elseif not plate then
                self.reportL.scroll:PageTo(2 * k - 3)
                self.report.scroll:PageTo(2 * k - 2, true)
            end
        end
        function v:Turn(dir)
            local to = (self.spread or 1) + dir
            if to >= 1 and to <= self:NumSpreads() then
                self:ShowSpread(to)
                UI:RefreshFolio()
            end
        end
        function v:FolioAt(k) return tostring(k) end
        function v:Folio() return self:FolioAt(self.spread or 1) end
        function v:Folios() return self:NumSpreads() end

        ------------------------------------------------------------------------
        -- choosing what to show
        ------------------------------------------------------------------------
        function v:Load(route)
            local conts, other, stats, contOf = worldState()
            self.conts, self.other, self.stats, self.contOf = conts, other, stats, contOf
            -- the map asked for by a layer of the old book: where that layer has most
            local map = route.map
            if route.layer then
                setLayer(route.layer, true)
                if not map then map = self:BestFor(route.layer) end
            end
            local cont = route.cont
            -- nothing asked for: the region I stand in (wish 8.12.: the map opens where I am); a part of a region,
            -- a cave or a dungeon leads up to its region
            if not map and not cont and not route.layer then
                local id, seen = hereMap(), 0
                while id and seen < 8 do
                    seen = seen + 1
                    local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(id)
                    if not info or info.mapType == nil or info.mapType <= 2 then id = nil break end
                    if info.mapType == 3 then break end
                    id = info.parentMapID
                end
                map = id
            end
            if map then cont = continentOf(map, contOf) or cont end
            if not cont then
                local here = hereMap()
                cont = here and continentOf(here, contOf)
            end
            if not cont then
                local best
                for _, e in ipairs(conts) do if not best or e.secs > best.secs then best = e end end
                cont = best and best.id or (#other.zones > 0 and OTHER) or nil
            end
            self.contID, self.mapID = cont, map
            self.spread = 1
            self.mode = map and "zone" or "cont"
            -- the list of continents for the choice above the map
            wipe(self.contItems)
            for _, e in ipairs(conts) do self.contItems[#self.contItems + 1] = { e.id, e.name } end
            if #other.zones > 0 then self.contItems[#self.contItems + 1] = { OTHER, L["Other places"] } end
            for i, it in ipairs(self.contItems) do
                local b = self:ContWord(i)
                b.cid = it[1]
                b:SetLabel(it[2])
                b:Paint()
            end
            for i = #self.contItems + 1, #self.contWords do self.contWords[i]:Hide() end
        end

        function v:Continent(id)
            if id == OTHER then return self.other end
            for _, e in ipairs(self.conts or {}) do if e.id == id then return e end end
        end

        -- the region where a layer has the most to show
        function v:BestFor(layer)
            local C = WFD.C
            if layer == "finds" then
                local _, maps = WFD:GatherSummary()
                return maps[1] and maps[1].id
            elseif layer == "hunt" then
                local per = {}
                for _, m in pairs(C.mobs or {}) do
                    if m.map then per[m.map] = (per[m.map] or 0) + (m.kills or 0) end
                end
                local here = hereMap()
                if here and (per[here] or 0) > 0 then return here end
                local best, most = nil, 0
                for map, n in pairs(per) do if n > most then best, most = map, n end end
                return best
            end
        end

        function v:PaintChips()
            for _, b in ipairs(self.chips) do
                b:Paint()
                b:Fit()
            end
        end

        ------------------------------------------------------------------------
        -- drawing the map
        ------------------------------------------------------------------------
        function v:DrawMap()
            local m = self.map
            if self.mode == "zone" and self.mapID then
                local id = self.mapID
                local legend = m:Draw(id, {
                    route = layerOn("route"), kills = layerOn("kills"), people = layerOn("people"),
                    graves = layerOn("graves"), rests = layerOn("rests"),
                    onPerson = function(key) R.Go({ view = "people", key = key }) end,
                    onDay = function(day) local go = UI.DayGo(day) if go then go() end end,
                }) or {}
                self.legendList = legend
                local C = WFD.C
                if layerOn("finds") then
                    m:AddPoints(findMarks(C.gather and C.gather[id] or {}))
                end
                if layerOn("hunt") then
                    local points = {}
                    for mid, mob in pairs(C.mobs or {}) do
                        if mob.map == id and mob.x then
                            points[#points + 1] = { mob.x, mob.y, PIN_COL[UI.RarityOf(mob)] or PIN_COL.normal,
                                { mob.name or "?", WFD:Count("Slain %d times", mob.kills or 0), L["Click for the wanted poster."] },
                                false, function() R.Go({ view = "bestiary", key = mid }) end, 6 }
                        end
                    end
                    for _, s in pairs(C.sighted or {}) do
                        if s.m == id and s.x then
                            points[#points + 1] = { s.x, s.y, SIGHTED_COL, { s.n or "?", L["Sighted, not yet slain"],
                                L["Click to set a marker on the map."] }, true, function() WFD:SetMapMarker(s.m, s.x, s.y, s.n) end }
                        end
                    end
                    m:AddPoints(points)
                end
                -- where you stand, when you are in this region
                local px, py, facing
                if hereMap() == id then
                    local ok, pos = pcall(C_Map.GetPlayerMapPosition, id, "player")
                    if ok and pos then px, py = pos:GetXY() end
                    facing = GetPlayerFacing and GetPlayerFacing()
                end
                m:SetPlayer(px, py, facing)
                m:ApplyZoom()
                return
            end
            self.legendList = nil
            local e = self:Continent(self.contID)
            if not e or self.contID == OTHER then
                m:DrawPoints(0, {})
                m:SetPlayer(nil)
                return
            end
            local zones = {}
            for _, z in ipairs(e.zones) do
                local info
                if z.visited then
                    info = { z.name, format(L["Day %d"], z.day or 1) .. ", " .. format(L["%s spent here"], WFD:DurationText(z.secs)) }
                else
                    info = { z.name, L["Not yet explored"] }
                end
                info[#info + 1] = L["Click for the map of this region."]
                local zid = z.id
                zones[#zones + 1] = { id = zid, name = z.name, visited = z.visited, info = info,
                    onClick = function() R.Go({ view = "world", cont = e.id, map = zid }) end }
            end
            m:DrawContinent(e.id, zones)
            m.playButton:Hide()         -- the bar above the map has the button
            local px, py
            local ok, pos = pcall(C_Map.GetPlayerMapPosition, e.id, "player")
            if ok and pos then px, py = pos:GetXY() end
            m:SetPlayer(px, py, GetPlayerFacing and GetPlayerFacing())
        end

        ------------------------------------------------------------------------
        -- the column: the regions of a continent, or the chronicle of a region
        ------------------------------------------------------------------------
        function v:FillSide()
            for _, rp in ipairs({ self.report, self.reportL }) do
                rp:Begin()
                if self.mode == "zone" and self.mapID then
                    self:FillRegion(rp)
                else
                    self:FillContinent(rp)
                end
                rp:End()
            end
            self:ShowSpread(self.spread or 1)
        end

        function v:FillRegion(rp)
            local ch = chronicle(self.mapID, self.stats[self.mapID])
            local st = ch.stat
            rp:Title(ch.name)
            rp:Text(st and (format(L["Day %d"], st.first) .. ", " .. format(L["%s spent here"], WFD:DurationText(st.sec)))
                or L["Not yet explored"], "soft", "small", 12)
            -- explored to the last place: the wax seal beside the words, with the day the last place came
            local whole, lastT = WFD:ZoneSealed(ch.name, self.mapID)
            if whole then
                local text = lastT and format(L["Explored to the last place: the last of the %d places came on day %d."], whole, WFD:DayIndex(lastT))
                    or format(L["Explored to the last of %d places."], whole)
                rp:Piece("waxseal", 46, function(p)
                    local f = CreateFrame("Frame", nil, p)
                    f.seal = UI.WaxSeal(f, 40)
                    f.seal:SetPoint("LEFT", 2, 0)
                    f.text = K.Text(f, "body", "ink")
                    f.text:SetPoint("LEFT", f.seal, "RIGHT", 12, 0)
                    f.text:SetJustifyH("LEFT")
                    return f
                end, function(f, w)
                    f.text:SetWidth(w - 60)
                    f.text:SetText(text)
                    return f.text:GetStringHeight() + 6
                end)
            end
            -- the region in eight figures; a figure with something behind it opens the list of it, filtered by the region
            local q = (ch.name or ""):lower()
            local function list(view, extra)
                return function()
                    local route = { view = view, q = q }
                    for k, x in pairs(extra or {}) do route[k] = x end
                    R.Go(route)
                end
            end
            if st then
                rp:Cards({ { st.kills or 0, L["Kills"], (st.kills or 0) > 0 and list("bestiary", { sort = "zone" }) or nil },
                    { ch.quests or 0, L["Quests"], (ch.quests or 0) > 0 and list("quests") or nil },
                    { ch.visits or 1, L["Visits"] } })
            end
            rp:Tiles({
                { st and WFD:DurationText(st.sec) or "-", L["Time spent"] },
                { ch.visits or (st and 1 or 0), L["Visits"] },
                { st and st.kills or 0, L["Kills"], (st and (st.kills or 0) > 0) and list("bestiary", { sort = "zone" }) or nil },
                { ch.quests, L["Quests"], (ch.quests or 0) > 0 and list("quests") or nil },
                { st and format(L["Day %d"], st.first) or "-", L["First visit"], st and UI.DayGo(st.first) },
                { ch.people, L["Acquaintances here"], (ch.people or 0) > 0 and list("people", { sort = "zone" }) or nil },
                { ch.rests, L["Times rested here"] },
                { ch.deaths, L["Deaths here"], ch.deaths > 0 and list("fates") or nil, ch.deaths > 0 and "neg" or nil },
            }, st and L["{2} {2:visit|visits} since {5}, {1} in all. Here {3} {3:kill|kills}, {4} {4:quest|quests}, {6} {6:acquaintance|acquaintances}, {7} {7:rest|rests} and {8} {8:death|deaths}."] or nil)

            -- the numbered places on the map
            local legend = self.legendList or {}
            if #legend > 0 then
                rp:Head(L["Places of note"], tostring(#legend))
                local C = WFD.C
                for _, it in ipairs(legend) do
                    if it.kind == "npc" then
                        local npc = C.npcs[it.key]
                        local roles = {}
                        for role in pairs(npc and npc.roles or {}) do
                            if role ~= "talk" then roles[#roles + 1] = WFD:RoleName(role) end
                        end
                        table.sort(roles)
                        local key = it.key
                        rp:Line({ name = it.name, num = it.num, col = { 0.80, 0.55, 0.12 },
                            sub = roles[1] or WFD:Count("Spoken to %d times", npc and npc.talks or 0),
                            go = function() R.Go({ view = "people", key = key }) end,
                            tip = { it.name, L["Click for the portrait."] } })
                    else
                        local go = UI.DayGo(it.day)
                        rp:Line({ name = L["Grave"] .. ", " .. format(L["Day %d"], it.day or 0), num = it.num,
                            col = { 0.55, 0.04, 0.04 }, nameKey = "neg",
                            sub = it.by and format(L["Killed by %s"], it.by) or L["I died here"], go = go,
                            tip = go and { L["I died here"], L["Click to read this day."] } or nil })
                    end
                end
                rp:Gap(10)
            end

            -- the most hunted creatures
            rp:Head(L["Most hunted here"], tostring(#ch.mobs))
            if #ch.mobs == 0 then rp:Text(L["Nothing slain here yet."], "muted", "body") end
            local most = ch.mobs[1] and ch.mobs[1].m.kills or 1
            for i = 1, min(6, #ch.mobs) do
                local mob = ch.mobs[i]
                local id = mob.id
                rp:Line({ name = mob.m.name or "?", num = i, col = { 0.62, 0.10, 0.06 }, right = mob.m.kills .. "x",
                    frac = mob.m.kills / max(1, most),
                    go = function() R.Go({ view = "bestiary", key = id }) end,
                    tip = { mob.m.name or "?", WFD:Count("Slain %d times", mob.m.kills), L["Click for the wanted poster."] } })
            end
            rp:Gap(10)

            -- what grew here
            if next(ch.kinds) then
                local parts = {}
                for _, k in ipairs(WFD.GATHER_KINDS or {}) do
                    if ch.kinds[k.key] then parts[#parts + 1] = kindName(k) .. ": " .. ch.kinds[k.key] end
                end
                rp:Head(L["Gatherer's map"])
                rp:Text(table.concat(parts, ", "), "soft", "body")
                for i = 1, min(5, #ch.finds) do
                    local f = ch.finds[i]
                    rp:Line({ name = f.name, right = f.n .. "x", col = { 0.36, 0.72, 0.30 }, num = i })
                end
                rp:Gap(10)
            end

            -- places: the ones found, then the ones still to find in grey (the game's list of places and what other
            -- characters of the account found here)
            rp:Head(L["Places discovered"], #ch.subs > ch.found and (ch.found .. " / " .. #ch.subs) or tostring(ch.found))
            if ch.found == 0 then rp:Text(L["No places discovered here yet."], "muted", "body") end
            -- a place found leads to the day it was found
            for i = 1, ch.found do
                local it = ch.subs[i]
                local day = type(it.t) == "number" and WFD:DayIndex(it.t) or nil
                if day then rp:DayLink(day, nil, it.name) else rp:Bullets({ it.name }) end
            end
            for i = ch.found + 1, #ch.subs do
                local it = ch.subs[i]
                rp:Line({ name = it.name, nameKey = "muted",
                    tip = { it.name, L["Not yet discovered"],
                        it.who and format(L["%s already found this place."], it.who) or nil } })
            end
        end

        function v:FillContinent(rp)
            local e = self:Continent(self.contID)
            if not e then
                rp:Title(L["World map"])
                rp:Empty(UI.Icon("atlas"), L["No travels recorded yet."], nil, UI.EmptyStep("atlas"))
                return
            end
            rp:Title(e.name)
            if e.id ~= OTHER then
                rp:Text(format(L["%d of %d regions explored"], e.visited, e.total), "soft", "small", 8)
                local frac = e.visited / max(1, e.total)
                rp:Progress(frac, floor(frac * 100 + 0.5) .. "%")
            else
                rp:Text(L["Dungeons, cities and other places of their own"], "soft", "small", 12)
            end
            rp:Head(e.id == OTHER and L["Other places"] or L["Where I have been"])
            for _, z in ipairs(e.zones) do
                local zid = z.id
                -- a land explored to the last place carries the wax seal instead of the tick
                local whole = z.visited and WFD:ZoneSealed(z.name, zid)
                rp:Line({
                    name = z.name, nameKey = z.visited and "ink" or "muted",
                    sub = z.visited and (format(L["Day %d"], z.day or 1) .. ", " .. WFD:DurationText(z.secs)) or L["Not yet explored"],
                    col = z.visited and { 0.90, 0.66, 0.16 } or nil, mark = (z.visited and not whole) and "check" or nil, markKey = "white",
                    seal = whole and true or nil,
                    go = function() R.Go({ view = "world", cont = e.id, map = zid }) end,
                    tip = whole and { z.name, format(L["Explored to the last of %d places."], whole), L["Click for the map of this region."] }
                        or { z.name, L["Click for the map of this region."] },
                })
            end
        end

        ------------------------------------------------------------------------
        -- the layout
        ------------------------------------------------------------------------
        function v:Arrange()
            local W, H = self.w or host:GetWidth() or 0, self.fullH and self.fullH - book:Room() - K.PAGE_FOOT or host:GetHeight() or 0
            if W <= 0 or H <= 0 then return end
            local fold, two = K.Fold(W), K.TwoPages()
            book:Lay(two and fold or nil)
            self.fold:SetShown(two)          -- (the shadow of the fold on the map)
            -- the pages of the report (fol. 2 on): one column on each page, as far from the fold on both
            self.sideL:ClearAllPoints()
            self.sideL:SetPoint("TOPLEFT", host, "TOPLEFT", 12, -12)
            self.sideL:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 12, 12)
            self.sideL:SetWidth(fold - 30)
            self.side:ClearAllPoints()
            self.side:SetPoint("TOPRIGHT", host, "TOPRIGHT", -12, -12)
            self.side:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", -12, 12)
            self.side:SetWidth(two and (W - fold - 30) or (W - 24))

            -- the bar: on the left page the continent, the way up, the replay; on the right page the layers
            -- (nothing is written across the fold; lines break where the page ends)
            local zone = self.mode == "zone"
            self.up:SetShown(zone and self.contID ~= nil)
            if zone then
                local e = self:Continent(self.contID)
                self.up:SetLabel(e and e.name or L["World map"])
            end
            self.replay:SetShown(not zone and self.contID ~= nil and self.contID ~= OTHER)
            local x0, x1, x, y, rowH, low = PAD, (two and fold or W) - PAD, PAD, -12, 0, 0
            local function put(f, gap)
                local fw, fh = f:GetWidth(), f:GetHeight()
                if x > x0 and x + fw > x1 then x, y, rowH = x0, y - rowH - 8, 0 end
                f:ClearAllPoints()
                f:SetPoint("TOPLEFT", self.bar, "TOPLEFT", x, y)
                x = x + fw + (gap or 8)
                rowH = max(rowH, fh)
                low = max(low, -y + rowH)
            end
            -- in a region the way back names the continent: the choice of continents would name it twice (play test 8.12.)
            for i, b in ipairs(self.contWords) do
                b:SetShown(not zone and i <= #self.contItems)
                if b:IsShown() then b:Paint() put(b, 16) end
            end
            -- the replay on a line of its own below the continents
            if self.replay:IsShown() and x > x0 then x, y, rowH = x0, y - rowH - 6, 0 end
            if self.up:IsShown() then put(self.up) end
            if self.replay:IsShown() then put(self.replay) end
            for _, b in ipairs(self.chips) do b:SetShown(zone) end
            if zone then
                self:PaintChips()
                -- (one sheet: the layers go on in the line of the way up)
                if two then x0, x1, x, y, rowH = fold + PAD, W - PAD, fold + PAD, -12, 0 end
                for _, b in ipairs(self.chips) do put(b, 16) end
            end
            local barH = low + 10
            self.bar:ClearAllPoints()
            self.bar:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
            self.bar:SetSize(W, barH)

            -- the map: as large as fits, in the proportions of the game's maps, its middle on the fold
            local footH = two and 24 or floor(24 * UI.FK())
            local half = min(fold, W - fold) - PAD
            local mw, mh
            -- (twice: where the hint below the map takes two lines, the map gives way to it; it hung over the edge at
            -- 150 %, layoutcheck 27.12.)
            for _ = 1, 2 do
                local aw, ah = 2 * half, H - barH - footH - 8
                mw, mh = aw, floor(aw / 1.5)
                if mh > ah then mh = ah mw = floor(ah * 1.5) end
                mw, mh = max(200, mw), max(140, mh)
                self.hint:SetWidth(max(60, (two or not zone) and mw / 2 - 12 or mw))
                footH = max(footH, math.ceil(self.hint:GetStringHeight() or 0) + 6)
            end
            local MAT = 2
            self.mount:ClearAllPoints()
            self.mount:SetPoint("TOP", host, "TOPLEFT", fold, -barH)
            self.mount:SetSize(mw + MAT * 2, mh + MAT * 2)
            local resized = self.map:Resize(mw, mh)

            -- under the map: the key on a continent on the left page, the hint about the mouse on the right one
            self.legend:SetShown(not zone)
            self.hint:ClearAllPoints()
            self.hint:SetPoint("TOPRIGHT", self.mount, "BOTTOMRIGHT", 0, -6)
            if not zone then
                local lx = 0
                for _, e in ipairs(self.legend.items) do
                    e.bg:ClearAllPoints()
                    e.bg:SetPoint("CENTER", self.legend, "LEFT", lx + 8, 0)
                    e.dot:ClearAllPoints()
                    e.dot:SetPoint("CENTER", e.bg, "CENTER")
                    e.text:ClearAllPoints()
                    e.text:SetPoint("LEFT", self.legend, "LEFT", lx + 19, 0)
                    lx = lx + 19 + e.text:GetStringWidth() + 16
                end
                self.legend:SetWidth(lx)
                self.legend:ClearAllPoints()
                self.legend:SetPoint("TOPLEFT", self.mount, "BOTTOMLEFT", 0, -6)
            end
            return resized
        end

        -- after the size changed: the map is drawn again once the size has settled
        function v:QueueDraw()
            self.token = (self.token or 0) + 1
            local t = self.token
            C_Timer.After(0.15, function()
                if t ~= self.token or not host:IsVisible() then return end
                self:DrawMap()
                self:FillSide()
            end)
        end

        function v:Layout(w, h)
            self.w, self.fullH = w - K.BOOK_W, h          -- inside the book
            if not self.loaded then return end
            if self:Arrange() then self:QueueDraw() else self:FillSide() end
        end

        function v:Show(route)
            local ok, err = pcall(self.Load, self, route)
            if not ok then WFD:Error("world", err) end
            self.loaded = true
            self:Arrange()
            ok, err = pcall(self.DrawMap, self)
            if not ok then WFD:Error("world map", err) end
            ok, err = pcall(self.FillSide, self)
            if not ok then WFD:Error("world side", err) end
        end

        function v:Hide()
            if self.map and self.map:IsReplaying() then self.map:StopReplay(true) end
        end

        UI.OnRestyle(function()
            if host:IsVisible() and v.loaded then
                v:Arrange()
                v:FillSide()
            end
        end)

        function v:Head()
            local g = UI.NAV_GROUP.world
            local title = L["World map"]
            if self.mode == "zone" and self.mapID then title = WFD:MapName(self.mapID)
            else
                local e = self:Continent(self.contID)
                if e then title = e.name end
            end
            return title, L[g.label], UI.GroupRoute(g)
        end
        return v
    end,
})

-- the region of a map ID on the world map (a card, a toast or the search lead there)
function UI:ShowMapOf(mapID)
    self:OpenShell({ view = "world", map = mapID })
end
