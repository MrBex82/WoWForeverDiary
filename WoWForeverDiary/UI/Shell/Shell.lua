-- The book: a folio of an old library, bound in leather. Two pages of the same size (5 : 7) lie open with the fold
-- between them, and the view that is open writes on them (the left half on the left page, the right half on the right
-- page). On the fore-edge the thumb tabs (Liber I to VII, the register, the settings), at the foot the ribbons (red:
-- the bookmarks, gold: today), at the lower outer corners the dog-ears that turn a leaf, on the binding the arrows back
-- and forward and the clasp that closes the book. The book is scaled as a whole (its corner, Ctrl + mouse wheel): it
-- never changes its shape.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local R = UI.Router
local floor, max, min, format = math.floor, math.max, math.min, string.format

-- a page is 460 x 644 (5 : 7), the binding 22 wide around the open pages
local PW, PH, BRD = 460, 644, 22
local BW, BH = 2 * PW + 2 * BRD, PH + 2 * BRD
UI.FOLIO = { pw = PW, ph = PH, border = BRD, w = BW, h = BH }
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\foliant\\"
local TAB_W, TAB_H, TAB_STEP = 46, 38, 42
-- the leather of the tabs, after the binding (10.12.: blue or red tabs on a faction binding, not brown)
local TAB_LEATHER = { leder = { 0.36, 0.25, 0.16 }, allianz = { 0.16, 0.22, 0.36 }, horde = { 0.36, 0.13, 0.10 } }

local S          -- the frames of the book
local views = {}

------------------------------------------------------------------------
-- Size
------------------------------------------------------------------------
-- the biggest scale at which the whole book, with its tabs and ribbons, fits on the screen
function UI.MaxBookScale()
    local w, h = UIParent:GetWidth() or 1600, UIParent:GetHeight() or 900
    -- (room for a tab with its name slid out on the right, U3.1)
    return max(0.6, min(1.4, w / (BW + 70 + 2 * ((S and S.tabNameW or 60) + 14)), h / (BH + 110)))
end

-- the book has one size (kept for the layout check, which set the smallest window before)
function UI.MinShellSize() return BW, BH end

-- the holder is the size of the cover while the cover shows, the size of the open book otherwise
function UI:SetHolderMode(mode)
    local h = self.holder
    if mode == "shell" then
        self.inShell = true
        h:SetSize(BW, BH)
        local top = UI.MaxBookScale()
        if h:GetScale() > top + 0.001 then h:SetScale(top) end
        if S then S.frame:Show() end
    else
        self.inShell = false
        h:SetSize(UI.CoverSize())
        if S then S.frame:Hide() end
    end
end

------------------------------------------------------------------------
-- The binding and the paper
------------------------------------------------------------------------
-- the leather: leather and gold, or the leather of the character's faction (WFD.S.binding = "faction")
-- (10.12.: gilt on every binding, as on the cover)
local METAL = { leder = { 0.90, 0.68, 0.30 }, allianz = { 0.92, 0.76, 0.40 }, horde = { 0.88, 0.60, 0.28 } }
function UI.BindingKind()
    -- (Modern and strong contrast dye the leather themselves: there the faction leather would only turn muddy)
    if WFD.S.binding == "faction" and UI.THEME ~= "modern" and UI.THEME ~= "contrast" then
        local f = UnitFactionGroup and UnitFactionGroup("player")
        if f == "Alliance" then return "allianz" elseif f == "Horde" then return "horde" end
    end
    return "leder"
end
-- light pages in the style Parchment, dark pages in the others
local function lightPages() return UI.THEME == "parchment" end
-- Modern and Strong contrast are the same book in other materials (Einheit-Plan, step 2): flat paper without the
-- grain of the old leaves, the leather of the binding greyed and dyed, the edges of the leaves and the tabs to match.
-- Modern: a slate book, calm and blue-grey. Strong contrast: black paper, a black binding, the leaves edged in gold.
-- page: the paper, edge: the shading towards the edges (shade: how strong), leather: the dye of the binding,
-- leaves: the dye of the edges of the leaves (gold: a flat line in the accent instead), tab: the leather of the tabs,
-- dog: the dog's ears (else the paper)
local FLAT = {
    modern = { page = { 0.118, 0.130, 0.152 }, edge = { 0.02, 0.03, 0.05 }, shade = 0.55,
        leather = { 0.40, 0.47, 0.58 }, leaves = { 0.55, 0.62, 0.72 }, tab = { 0.20, 0.25, 0.32 } },
    contrast = { page = { 0.015, 0.015, 0.015 }, edge = { 0, 0, 0 }, shade = 0.25,
        leather = { 0.22, 0.22, 0.22 }, gold = true, tab = { 0.13, 0.13, 0.13 }, dog = { 0.30, 0.30, 0.30 } },
}
local function flat() return FLAT[UI.THEME or "codex"] end
local PAGE_COL = { dark = { 0.205, 0.150, 0.105 }, light = { 0.925, 0.875, 0.755 } }
local EDGE_COL = { dark = { 0.075, 0.050, 0.032 }, light = { 0.50, 0.37, 0.20 } }

local function tex(parent, layer, sub)
    local t = parent:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0)
    t:SetTexture(UI.WHITE)
    return t
end

-- the shading of a page: darker towards its edges, deep at the fold
local function shadePage(p, side)
    local light, fl = lightPages(), flat()
    local e = fl and fl.edge or EDGE_COL[light and "light" or "dark"]
    local a = fl and fl.shade or (light and 0.55 or 1)
    local function col(alpha) return { e[1], e[2], e[3], alpha * a } end
    local inner, outer = (side == "left") and p.right or p.left, (side == "left") and p.left or p.right
    if side == "left" then
        UI.Gradient(p.left, "HORIZONTAL", col(0.40), col(0))
        UI.Gradient(p.right, "HORIZONTAL", col(0), col(0.75))
    else
        UI.Gradient(p.left, "HORIZONTAL", col(0.70), col(0))
        UI.Gradient(p.right, "HORIZONTAL", col(0), col(0.40))
    end
    UI.Gradient(p.top, "VERTICAL", col(0), col(0.30))
    UI.Gradient(p.bottom, "VERTICAL", col(0.34), col(0))
    p.crease:SetVertexColor(0, 0, 0, light and 0.35 or 0.6)
    -- (one broad sheet, large writing: no fold between the pages)
    local sheet = S and S.sheet or false
    p.crease:SetShown(side == "left" and not sheet)
    inner:SetShown(not sheet)
    inner:SetWidth(48)
    outer:SetWidth(28)
end

local function newPage(parent, side)
    local p = CreateFrame("Frame", nil, parent)
    p:SetSize(PW, PH)
    p.paper = p:CreateTexture(nil, "BACKGROUND", nil, 0)
    p.paper:SetAllPoints()
    p.left, p.right, p.top, p.bottom = tex(p, "BORDER", 1), tex(p, "BORDER", 1), tex(p, "BORDER", 0), tex(p, "BORDER", 0)
    p.left:SetPoint("TOPLEFT")
    p.left:SetPoint("BOTTOMLEFT")
    p.right:SetPoint("TOPRIGHT")
    p.right:SetPoint("BOTTOMRIGHT")
    p.top:SetPoint("TOPLEFT")
    p.top:SetPoint("TOPRIGHT")
    p.top:SetHeight(22)
    p.bottom:SetPoint("BOTTOMLEFT")
    p.bottom:SetPoint("BOTTOMRIGHT")
    p.bottom:SetHeight(24)
    p.crease = tex(p, "BORDER", 2)
    p.crease:SetWidth(1)
    p.crease:SetPoint("TOPRIGHT")
    p.crease:SetPoint("BOTTOMRIGHT")
    p.side = side
    return p
end

local setLeaves          -- (below, where the places of the book are known)

local function paintBook()
    if not S then return end
    local kind = UI.BindingKind()
    local fl = flat()
    S.leather:SetTexture(MEDIA .. "binding_" .. kind, "REPEAT", "REPEAT")
    S.leather:SetTexCoord(0, BW / 256, 0, BH / 256)
    S.leather:SetDesaturated(fl and true or false)
    if fl then S.leather:SetVertexColor(fl.leather[1], fl.leather[2], fl.leather[3], 1) else S.leather:SetVertexColor(1, 1, 1, 1) end
    for _, e in ipairs(S.leaves) do
        if fl and fl.gold then
            e:SetTexture(UI.WHITE)
            e:SetTexCoord(0, 1, 0, 1)
            e:SetDesaturated(false)
            e:SetVertexColor(UI.Tok("gold"))
            e:SetWidth(3)
        else
            e:SetTexture(MEDIA .. "edge", "REPEAT", "REPEAT")
            e:SetTexCoord(0, 1, 0, (PH - 4) / 256)
            e:SetDesaturated(fl and true or false)
            -- (on the leather the edges in the tone of old paper, not a bright bar beside the gilding: 10.12.)
            local d = fl and fl.leaves or { 0.80, 0.72, 0.58 }
            e:SetVertexColor(d[1], d[2], d[3], 1)
        end
    end
    setLeaves()
    local light = lightPages()
    local art = MEDIA .. (light and "page_light" or "page_dark")
    for i, p in ipairs({ S.pageL, S.pageR }) do
        if fl then
            p.paper:SetTexture(UI.WHITE)
            p.paper:SetTexCoord(0, 1, 0, 1)
            p.paper:SetVertexColor(fl.page[1], fl.page[2], fl.page[3], 1)
        else
            p.paper:SetTexture(art, "REPEAT", "REPEAT")
            p.paper:SetVertexColor(1, 1, 1, 1)
            -- (the right page further on in the pattern, so the two pages are not alike)
            local u, v = (i - 1) * 0.37, (i - 1) * 0.21
            if S.sheet then u, v = (i - 1) * PW / 512, 0 end          -- (one sheet: the pattern goes on)
            p.paper:SetTexCoord(u, u + PW / 512, v, v + PH / 512)
        end
        shadePage(p, p.side)
    end
    -- (dog: the dog's ears, where the paper itself is too dark to show them)
    local pc = fl and (fl.dog or fl.page) or PAGE_COL[light and "light" or "dark"]
    for _, d in ipairs({ S.dogL, S.dogR }) do
        -- (lighter than the page, so the corner reads as one to turn: Bedienung-Plan U3.2, before 1.25 / 1.45)
        local k = d.hover and 1.75 or 1.5
        d.art:SetVertexColor(min(1, pc[1] * k), min(1, pc[2] * k), min(1, pc[3] * k), 1)
    end
    local m = METAL[kind]
    UI.Gradient(S.close.metal, "VERTICAL", { m[1] * 0.45, m[2] * 0.45, m[3] * 0.45, 1 },
        { min(1, m[1] * 1.15), min(1, m[2] * 1.15), min(1, m[3] * 1.15), 1 })
    S.close.rivet:SetVertexColor(m[1] * 0.35, m[2] * 0.35, m[3] * 0.35, 1)
    -- the gilding of the binding (as on the cover); Modern has no gold
    for _, t in ipairs(S.gilt) do t:SetShown(UI.THEME ~= "modern") end
    if UI.RefreshTabs then UI:RefreshTabs() end
end

-- the open pages as one broad sheet (on) or as two with the fold between them: told by the book of the view (Lay)
function UI.SetSheet(on)
    on = on and true or false
    if not S or (S.sheet or false) == on then return end
    S.sheet = on
    paintBook()
end

------------------------------------------------------------------------
-- The thumb tabs: Liber I to VII (the groups of the register), the register (search) and the settings
------------------------------------------------------------------------
-- the seven books of the book, each one or more groups of the register (UI.NAV)
local LIBRI = {
    { roman = "I", icon = "journal", groups = { "start", "diary" }, col = "diary" },          -- (the notebook has a tab of its own)
    { roman = "II", icon = "album", groups = { "goals" } },
    { roman = "III", icon = "time", groups = { "chronicle" } },
    { roman = "IV", icon = "atlas", groups = { "world" } },
    { roman = "V", icon = "beast", groups = { "hunt" } },
    { roman = "VI", icon = "people", groups = { "people" } },
    { roman = "VII", icon = "capsule", groups = { "keep" } },
}
UI.LIBRI = LIBRI
local LIBER_OF = {}
for i, lb in ipairs(LIBRI) do
    lb.index = i
    for _, g in ipairs(lb.groups) do LIBER_OF[g] = i end
end

-- "Liber V" and the names of its groups ("Hunt and loot")
function UI.LiberName(lb) return "Liber " .. lb.roman end
function UI.LiberLabel(lb)
    local names = {}
    -- (Liber I holds today and the diary: it is named by the diary)
    for _, g in ipairs(lb.groups) do
        if #lb.groups == 1 or not UI.NAV_GROUP[g].route then names[#names + 1] = L[UI.NAV_GROUP[g].label] end
    end
    return table.concat(names, ", ")
end

-- the group and the part that are open (from the route)
local function openPlace()
    local cur = R.cur
    if not cur then return "start" end
    if cur.view == "start" then return "start" end
    local place = UI.VIEW_PLACE and UI.VIEW_PLACE[cur.view]
    if place then return place[1], place[2] end
    return nil
end

-- the edges of the leaves show where in the book one reads (Foliant, extra point 1): at the front the left edge is
-- thin and the right one thick, towards the back the other way round (Liber I to VII, then the settings)
local function bookPlace()
    local cur = R.cur
    local view = cur and cur.view
    if not view or view == "contents" or view == "vorsatz" then return 0.03 end
    if view == "settings" or view == "help" then return 0.97 end
    if view == "notebook" then return 0.92 end
    local group = openPlace()
    local i = group and LIBER_OF[group]
    if not i then return 0.5 end
    return (i - 0.5) / (#LIBRI + 1)
end
setLeaves = function()
    if not (S and S.leaves) then return end
    local fl = flat()
    if fl and fl.gold then return end
    local p = bookPlace()
    -- (the leaves drawn one pixel each, as many as the edge is wide: the whole texture pressed into a few pixels ran
    -- into one bright bar, play test 10.12.)
    for i, w in ipairs({ 2 + floor(8 * p + 0.5), 2 + floor(8 * (1 - p) + 0.5) }) do
        local e = S.leaves[i]
        e:SetWidth(w)
        e:SetTexCoord(i == 1 and 1 - w / 16 or 0, i == 1 and 1 or w / 16, 0, (PH - 4) / 256)
    end
end

-- where a Liber opens the first time: Start for the first, the first part of its group for the others
local function liberRoute(lb)
    local g = UI.NAV_GROUP[lb.groups[1]]
    return UI.GroupRoute(g)
end

-- the parts of a Liber for its menu: { key, label } and the routes
local function liberItems(lb)
    local counts = UI.NewCounts and UI.NewCounts() or {}
    local items, go = {}, {}
    local function add(key, label, route, n)
        items[#items + 1] = { key, label .. ((n or 0) > 0 and ("  +" .. n) or "") }
        go[key] = route
    end
    for _, gk in ipairs(lb.groups) do
        local g = UI.NAV_GROUP[gk]
        local parts = UI.PartsOf(g)
        -- a group of its own view (Start, the notebook) is one line
        if g.route or #parts == 0 then
            add("@" .. gk, L[g.label], UI.GroupRoute(g))
        else
            for _, key in ipairs(parts) do add(key, UI.PartLabel(key), UI.PartRoute(key), counts[key]) end
        end
    end
    return items, go
end

local function openMenu(owner, items, go, cur)
    if #items == 0 then return end
    -- (the tooltip of the tab would stay over the top of the menu, 11.12.)
    GameTooltip:Hide()
    K.Menu(owner, items, cur, function(key)
        local to = go[key]
        if type(to) == "function" then to() elseif to then R.Go(to, { nav = true }) end
    end, "right")
end

local function newTab(i)
    local b = CreateFrame("Button", nil, S.frame)
    b:SetSize(TAB_W, TAB_H)
    b:SetFrameLevel(S.frame:GetFrameLevel() + 3)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")          -- (the right button: the menu of the parts)
    b.shadow = b:CreateTexture(nil, "BACKGROUND")
    b.shadow:SetTexture(MEDIA .. "tab")
    b.shadow:SetTexCoord(0, 48 / 64, 0, 40 / 64)
    b.shadow:SetPoint("TOPLEFT", 2, -2)
    b.shadow:SetPoint("BOTTOMRIGHT", 2, -2)
    b.shadow:SetVertexColor(0, 0, 0, 0.55)
    -- (in two pieces: the leather that grows wider while the tab slides out with its name, and the rounded end with
    -- its stitching, which keeps its shape)
    b.art = b:CreateTexture(nil, "ARTWORK")
    b.art:SetTexture(MEDIA .. "tab")
    b.art:SetTexCoord(0, 20 / 64, 0, 40 / 64)
    b.art:SetPoint("TOPLEFT")
    b.art:SetPoint("BOTTOMRIGHT", -26, 0)
    b.cap = b:CreateTexture(nil, "ARTWORK")
    b.cap:SetTexture(MEDIA .. "tab")
    b.cap:SetTexCoord(22 / 64, 48 / 64, 0, 40 / 64)
    b.cap:SetPoint("TOPRIGHT")
    b.cap:SetPoint("BOTTOMRIGHT")
    b.cap:SetWidth(26)
    b.text = b:CreateFontString(nil, "OVERLAY")
    b.text:SetPoint("CENTER", 5, 0)
    b.hangsOut = true          -- out of the book on purpose (the layout check does not count it over the edge)
    b:SetScript("OnEnter", function(self)
        self.hover = true
        self:Paint()
        if self.tip then K.ShowTip(self, self.tip(), self.tipLines and self.tipLines(), "ANCHOR_RIGHT") end
    end)
    b:SetScript("OnLeave", function(self) self.hover = nil self:Paint() GameTooltip:Hide() end)
    function b:Paint()
        -- aged leather: the colour of the group greyed and mixed with the brown of the binding
        local c = self.col or { 0.30, 0.21, 0.14 }
        local grey = (c[1] + c[2] + c[3]) / 3
        local k = self.active and 1.6 or (self.hover and 1.4 or 1.2)
        local fl = flat()
        local base = fl and fl.tab or TAB_LEATHER[UI.BindingKind()] or TAB_LEATHER.leder
        -- (in the flat styles the tab keeps less of its colour: a hint of the group on slate or black)
        local own = fl and 0.20 or 0.15          -- (one leather for all of them, the open one gilt: the new design)
        local m = {}
        for i = 1, 3 do m[i] = min(1, ((c[i] * 0.55 + grey * 0.45) * own + base[i] * (1 - own)) * k) end
        if self.active then
            m = { 0.98, 0.76, 0.38 }          -- (gilt, the same on every binding)
        end
        self.art:SetVertexColor(m[1], m[2], m[3], 1)
        self.cap:SetVertexColor(m[1], m[2], m[3], 1)
        -- a tab shows its picture only; the short name slides out beside it only while the tab is
        -- hovered or active, measured with its own name width plus 14 (Bedienung-Plan U3.1; play
        -- test 11.12.: the names always shown made the edge too wide)
        -- (the new design showed every name; the player wants them to slide out again, 27.12.)
        local showName = self.name and (self.hover or self.active)
        local out = showName and ((self.name:GetStringWidth() or 0) + 14) or 0
        if self.name then
            if showName then self.name:Show() else self.name:Hide() end
        end
        self:SetWidth(TAB_W + (self.active and 7 or 0) + out)
        local f = (self.active or self.hover) and 0.97 or 0.80
        self.text:SetTextColor(f, f * 0.90, f * 0.70, 1)
        if self.name then
            if self.active then self.name:SetTextColor(0.10, 0.07, 0.04, 1) else self.name:SetTextColor(f, f * 0.90, f * 0.70, 1) end
        end
        -- how much is new in the book, on a small red seal at the corner of the tab
        if self.count then
            local n = self.newN or 0
            local on = n > 0
            self.count:SetShown(on)
            self.seal:SetShown(on)
            if on then self.count:SetText(n > 99 and "99+" or tostring(n)) self.seal:SetWidth(max(14, (self.count:GetStringWidth() or 0) + 6)) end
        end
        if self.icon then self.icon:SetVertexColor(f, f * 0.90, f * 0.70, 1) end
    end
    S.tabs[i] = b
    return b
end

local function placeTab(b, y)
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", S.frame, "TOPLEFT", BW - BRD + 1, -y)
end

-- the short names of the seven books, shown on their tabs under the mouse (looked up when the tabs are built: the
-- language is known then)
local TAB_NAME = {
    function() return L["Diary"] end, function() return L["Goals"] end, function() return L["Chronicle"] end,
    function() return L["World"] end, function() return L["Hunt"] end, function() return L["People"] end,
    function() return L["Keepsakes"] end,
}

-- the name that slides out of a tab under the mouse (Bedienung-Plan U3.1: the tabs with a symbol as well as the books,
-- wish 11.12.); the symbol keeps its place at the left while the tab grows
local function tabName(b, text)
    if b.icon then
        b.icon:ClearAllPoints()
        b.icon:SetPoint("CENTER", b, "LEFT", TAB_W / 2 + 5, 0)
    end
    b.name = b:CreateFontString(nil, "OVERLAY")
    b.name:SetFont(UI.FONT, 12, "")
    b.name:SetText(text)
    b.name:SetPoint("LEFT", b, "LEFT", TAB_W - 6, 0)
    S.tabNameW = max(S.tabNameW or 0, b.name:GetStringWidth() or 0)
    b.name:Hide()
end

local function buildTabs()
    S.tabs = {}
    -- the contents first, above the seven books, set off from them by a little gap (S.contentsTab, built at the end
    -- so the tabs of the books keep their numbers)
    local y = BRD + 30 + TAB_STEP + 10
    for i, lb in ipairs(LIBRI) do
        local b = newTab(i)
        b.liber = lb
        b.col = UI.GROUP_COLOURS[lb.col or lb.groups[1]]
        -- (a picture instead of the numeral, 27.12.: "IV" said nothing to a new reader; the numeral stays in the tooltip,
        -- in the head of the page and in the contents)
        b.icon = b:CreateTexture(nil, "OVERLAY")
        b.icon:SetSize(22, 22)
        b.icon:SetPoint("CENTER", b, "LEFT", TAB_W / 2, 0)          -- (clear of the name that slides out)
        b.icon:SetTexture(UI.Icon(lb.icon))
        b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        b.name = b:CreateFontString(nil, "OVERLAY")
        b.name:SetFont(UI.FONT, 12, "")
        b.name:SetText(TAB_NAME[i]())
        b.name:SetPoint("LEFT", b, "LEFT", TAB_W - 6, 0)
        S.tabNameW = max(S.tabNameW or 0, b.name:GetStringWidth() or 0)
        b.seal = b:CreateTexture(nil, "OVERLAY", nil, 1)
        b.seal:SetTexture(UI.WHITE)
        b.seal:SetVertexColor(0.70, 0.24, 0.15, 1)
        b.seal:SetSize(14, 14)
        b.seal:SetPoint("TOPRIGHT", b, "TOPRIGHT", 1, 3)
        b.count = b:CreateFontString(nil, "OVERLAY", nil, 2)
        b.count:SetFont(UI.FONT, 10, "")
        b.count:SetTextColor(1, 1, 1, 1)
        b.count:SetPoint("CENTER", b.seal, "CENTER", 0, 0)
        placeTab(b, y)
        y = y + TAB_STEP
        b.tip = function() return UI.LiberName(lb) end
        b.tipLines = function()
            local lines = { { UI.LiberLabel(lb), 0.95, 0.82, 0.5 } }
            local counts = UI.NewCounts and UI.NewCounts() or {}
            local new = 0
            for _, g in ipairs(lb.groups) do
                for _, p in ipairs(UI.PartsOf(UI.NAV_GROUP[g])) do new = new + (counts[p] or 0) end
            end
            if new > 0 then lines[#lines + 1] = { format(L["%d new since I last read"], new), 1, 0.6, 0.45 } end
            -- where the click leads: the part the book was left open at (Bedienung-Plan U3.3)
            local kept = UI.liberPlace[i]
            if kept and kept.part then
                lines[#lines + 1] = { format(L["Click: back to %s"], UI.PartLabel(kept.part)), 0.6, 0.6, 0.6 }
                lines[#lines + 1] = { L["Right-click: all its parts"], 0.6, 0.6, 0.6 }
            else
                lines[#lines + 1] = { L["Click to open. Right-click: its parts."], 0.6, 0.6, 0.6 }
            end
            return lines
        end
        b:SetScript("OnClick", function(self, button)
            -- the right button: its parts to choose from
            if button == "RightButton" then
                local _, part = openPlace()
                local items, go = liberItems(lb)
                openMenu(self, items, go, part or ("@" .. (openPlace() or "")))
                return
            end
            -- (the book that lies open: the open part at its beginning, without the entry or the filter)
            if self.active then
                local group, part = openPlace()
                R.Go(part and UI.PartRoute(part) or UI.GroupRoute(UI.NAV_GROUP[group]), { nav = true })
                return
            end
            -- (each book opens where it was left: the part and the leaf, see UI.liberPlace)
            local kept = UI.liberPlace[i]
            if kept then
                R.Go(kept.route, { nav = true })
                local v = R.cur and views[R.cur.view]
                if v and v.ShowSpread and kept.spread and kept.spread > 1 then
                    v:ShowSpread(math.min(kept.spread, v.NumSpreads and v:NumSpreads() or kept.spread))
                else
                    local sf = v and not v.Turn and v.host and K.MainScroll(v.host, false)
                    if sf and kept.page and kept.page > 1 then sf:PageTo(kept.page) end
                end
                UI:RefreshFolio()
            else
                R.Go(liberRoute(lb), { nav = true })
            end
        end)
    end
    y = y + 18
    -- the register: the search of the whole diary (Ctrl + F)
    local reg = newTab(#LIBRI + 1)
    reg.icon = reg:CreateTexture(nil, "OVERLAY")
    reg.icon:SetSize(16, 16)
    reg.icon:SetPoint("CENTER", 5, 0)
    reg.icon:SetTexture(UI.Icon("search"))
    reg.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    tabName(reg, L["Search"])
    placeTab(reg, y)
    y = y + TAB_STEP
    reg.tip = function() return L["Search the diary"] end
    reg.tipLines = function() return { L["Ctrl + F"] } end
    reg:SetScript("OnClick", function()
        if S.search:IsShown() and S.search:HasFocus() then
            S.search:ClearFocus()
            UI:CloseSearch()
        else
            UI:FocusSearch()
        end
    end)
    S.register = reg
    -- the settings, and the help behind them
    local gear = newTab(#LIBRI + 2)
    gear.icon = gear:CreateTexture(nil, "OVERLAY")
    gear.icon:SetSize(16, 16)
    gear.icon:SetPoint("CENTER", 5, 0)
    gear.icon:SetTexture(UI.Icon("settings"))
    gear.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    tabName(gear, L["Settings"])
    placeTab(gear, y)
    gear.tip = function() return L["Settings"] .. ", " .. L["Help"] end
    gear.tipLines = function() return { L["Keys, mouse and commands"], { L["Click to open. Right-click: its parts."], 0.6, 0.6, 0.6 } } end
    gear:SetScript("OnClick", function(self, button)
        if button == "RightButton" or self.active then
            local cur = R.cur and R.cur.view
            openMenu(self, { { "settings", L["Settings"] }, { "help", L["Help"] } },
                { settings = { view = "settings" }, help = { view = "help" } }, cur)
            return
        end
        R.Go({ view = "settings" }, { nav = true })
    end)
    S.gear = gear
    -- the notebook of the whole account, with the quill (play test 6.12.: hidden in Liber I it was hard to find)
    y = y + TAB_STEP
    local quill = newTab(#LIBRI + 3)
    quill.icon = quill:CreateTexture(nil, "OVERLAY")
    quill.icon:SetSize(16, 16)
    quill.icon:SetPoint("CENTER", 5, 0)
    quill.icon:SetTexture(UI.Icon("quill"))
    quill.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    tabName(quill, L["Notebook"])
    placeTab(quill, y)
    quill.tip = function() return L["Notebook"] end
    quill.tipLines = function() return { L["Pages of my own, for all my characters"] } end
    quill:SetScript("OnClick", function() R.Go({ view = "notebook" }, { nav = true }) end)
    S.quill = quill
    -- the contents, with a scroll, at the top (wish of the player, 6.12.: the spread behind the title page was only
    -- reached by leafing or the reading ribbon)
    local toc = newTab(#LIBRI + 4)
    toc.icon = toc:CreateTexture(nil, "OVERLAY")
    toc.icon:SetSize(16, 16)
    toc.icon:SetPoint("CENTER", 5, 0)
    toc.icon:SetTexture(UI.Icon("quests"))          -- (a scroll: the book is the picture of the diary)
    toc.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    tabName(toc, L["Contents"])
    placeTab(toc, BRD + 30)
    toc.tip = function() return L["Contents"] end
    toc.tipLines = function() return { L["The seven books and their parts, with their leaves"] } end
    toc:SetScript("OnClick", function() R.Go({ view = "contents" }, { nav = true }) end)
    S.contentsTab = toc
end

-- the tabs show which book lies open
function UI:RefreshTabs()
    if not S or not S.tabs then return end
    local group = openPlace()
    local open = group and LIBER_OF[group]
    local view = R.cur and R.cur.view
    local counts = UI.NewCounts and UI.NewCounts() or {}
    for i, b in ipairs(S.tabs) do
        if b.liber then
            b.active = (i == open)
            b.newN = 0
            for _, g in ipairs(b.liber.groups) do
                for _, p in ipairs(UI.PartsOf(UI.NAV_GROUP[g])) do b.newN = b.newN + (counts[p] or 0) end
            end
        elseif b == S.gear then
            b.active = (view == "settings" or view == "help")
        elseif b == S.quill then
            b.active = (view == "notebook")
        elseif b == S.contentsTab then
            b.active = (view == "contents")
        elseif b == S.register then
            b.active = S.search and S.search:IsShown() or false
        end
        b:Paint()
    end
end

------------------------------------------------------------------------
-- The ribbons: red for the bookmarks, gold for today
------------------------------------------------------------------------
local function markable(cur)
    return cur and cur.view ~= "settings" and cur.view ~= "help" and (cur.view ~= "diary" or cur.day ~= nil) and true or false
end

local function newRibbon(x, len, col)
    local b = CreateFrame("Button", nil, S.frame)
    b:SetSize(18, len)
    b:SetPoint("TOP", S.frame, "BOTTOMLEFT", x, 2)
    b:SetFrameLevel(S.frame:GetFrameLevel() + 1)
    b.art = b:CreateTexture(nil, "ARTWORK")
    b.art:SetTexture(MEDIA .. "ribbon")
    b.art:SetTexCoord(0, 20 / 32, 0, 100 / 128)
    b.art:SetAllPoints()
    -- the shadow it casts on the desk, and where it comes out of the block of leaves a little darker, as silk that
    -- lies under the pages (Einheit-Plan step 4)
    b.shadow = b:CreateTexture(nil, "BACKGROUND")
    b.shadow:SetTexture(MEDIA .. "ribbon")
    b.shadow:SetTexCoord(0, 20 / 32, 0, 100 / 128)
    b.shadow:SetVertexColor(0, 0, 0, 0.45)
    b.shadow:SetPoint("TOPLEFT", 2, -1)
    b.shadow:SetPoint("BOTTOMRIGHT", 3, -3)
    b.root = UI.GradRect(b, "VERTICAL", { 0, 0, 0, 0 }, { 0, 0, 0, 0.45 }, "ARTWORK", 1)
    b.root:SetPoint("TOPLEFT")
    b.root:SetPoint("TOPRIGHT")
    b.root:SetHeight(8)
    b.col, b.len = col, len
    b:SetScript("OnEnter", function(self)
        self.hover = true
        self:Paint()
        if self.tip then K.ShowTip(self, self.tip(), self.tipLines and self.tipLines(), self.anchor or "ANCHOR_BOTTOM") end
    end)
    b:SetScript("OnLeave", function(self) self.hover = nil self:Paint() GameTooltip:Hide() end)
    function b:Paint()
        local k = self.hover and 1.25 or 1
        local c = self.col
        self.art:SetVertexColor(min(1, c[1] * k), min(1, c[2] * k), min(1, c[3] * k), 1)
        self:SetHeight(self.len + (self.active and 12 or 0) + (self.hover and 4 or 0))
    end
    b:Paint()
    return b
end

local function buildRibbons()
    -- the red one: the bookmarks to go to, and the one of this place to set or take away
    S.mark = newRibbon(BRD + PW + 20, 56, { 0.66, 0.15, 0.10 })
    S.mark.tip = function() return L["Bookmarks"] end
    S.mark.tipLines = function()
        local n = #(UI.MarkList and UI.MarkList() or {})
        local lines = {}
        if markable(R.cur) then
            lines[1] = UI.MarkOf(R.cur) and L["Remove the bookmark"] or L["Set a bookmark"]
        end
        if n > 0 then lines[#lines + 1] = format("%d", n) .. " " .. L["Bookmarks"] end
        return lines
    end
    S.mark:SetScript("OnClick", function(self)
        local items, go = {}, {}
        local cur = R.cur
        if markable(cur) then
            local has = UI.MarkOf(cur) ~= nil
            items[1] = { "@here", has and L["Remove the bookmark"] or L["Set a bookmark"] }
            go["@here"] = function() UI.ToggleMarkAt(R.cur) end
        end
        for _, m in ipairs(UI.MarkList and UI.MarkList() or {}) do
            items[#items + 1] = { m.i, m.title }
            go[m.i] = m.go
        end
        openMenu(self, items, go, nil)
    end)
    -- the gold one: today
    S.today = newRibbon(BRD + PW + 40, 46, { 0.80, 0.60, 0.20 })
    S.today.tip = function() return L["Today"] end
    S.today:SetScript("OnClick", function() R.Go({ view = "diary", day = WFD:NumDays() }, { nav = true }) end)
    -- the reading ribbon at the head of the book: back to the list of the part, else to the place before
    -- (longer and wider than the others, with a larger place to click: a stub of it was hard to hit, play test 6.12.)
    S.reading = newRibbon(BRD + PW - 28, 56, { 0.20, 0.34, 0.52 })
    S.reading:SetWidth(24)
    S.reading:SetHitRectInsets(-8, -8, -6, 0)
    S.reading:ClearAllPoints()
    S.reading:SetPoint("BOTTOM", S.frame, "TOPLEFT", BRD + PW - 28, -2)
    S.reading.art:SetTexCoord(0, 20 / 32, 100 / 128, 0)
    S.reading.shadow:SetTexCoord(0, 20 / 32, 100 / 128, 0)
    -- (it comes out of the block at its foot, the head of the book)
    S.reading.root:ClearAllPoints()
    S.reading.root:SetPoint("BOTTOMLEFT")
    S.reading.root:SetPoint("BOTTOMRIGHT")
    UI.Gradient(S.reading.root, "VERTICAL", { 0, 0, 0, 0.45 }, { 0, 0, 0, 0 })
    S.reading.anchor = "ANCHOR_TOP"
    S.reading.tip = function()
        local go, name, list = UI.BackTarget()
        if not go then return L["Back"] end
        if list then return L["Back to the list"] end
        return name and format(L["Back to %s"], name) or L["Back"]
    end
    S.reading.tipLines = function()
        local go, name, list = UI.BackTarget()
        return go and list and name and { name } or nil
    end
    S.reading:SetScript("OnClick", function()
        local go = UI.BackTarget()
        if go then GameTooltip:Hide() go() end
    end)
end

------------------------------------------------------------------------
-- The cover swings open (0.4.7, the user's choice 17.12.: only when the book opens): the board lies over the right
-- page and turns at the spine, narrower and darker until the first page lies free. The game draws only in the plane:
-- the turn is the board squeezed towards the spine, with a shade that deepens
------------------------------------------------------------------------
local FLAP_TIME = 0.5
local function buildFlap()
    local f = CreateFrame("Frame", nil, S.frame)
    f:SetFrameLevel(S.frame:GetFrameLevel() + 40)
    f:SetPoint("TOPLEFT", S.frame, "TOPLEFT", BRD + PW, 0)
    f:SetPoint("BOTTOMLEFT", S.frame, "BOTTOMLEFT", BRD + PW, 0)
    f.art = f:CreateTexture(nil, "ARTWORK")
    f.art:SetAllPoints()
    f.shade = f:CreateTexture(nil, "OVERLAY")
    f.shade:SetAllPoints()
    f.shade:SetColorTexture(0, 0, 0, 1)
    -- the shadow the board casts on the page beside it, as wide as the board still stands up
    f.cast = UI.GradRect(f, "HORIZONTAL", { 0, 0, 0, 0 }, { 0, 0, 0, 0.5 }, "BACKGROUND")
    f:Hide()
    f:SetScript("OnUpdate", function(self, el)
        self.t = self.t + el
        local k = math.min(1, self.t / FLAP_TIME)
        local e = k < 0.5 and 2 * k * k or 1 - (-2 * k + 2) ^ 2 / 2      -- slow at the start and at the end
        local w = (PW + BRD) * (1 - e)
        if w < 1 then self:Hide() return end
        self:SetWidth(w)
        self.shade:SetAlpha(0.7 * e)
        self.cast:SetAlpha(1 - e)
    end)
    f:SetScript("OnHide", function(self) self.cast:Hide() end)
    S.flap = f
end

local function swingCover()
    if not S.flap then buildFlap() end
    local f = S.flap
    local kind = UI.BindingKind()
    if not f.art:SetTexture("Interface\\AddOns\\" .. ADDON .. "\\Media\\foliant\\cover_" .. (kind or "leder")) then return end
    -- (the board of the painting, right of its spine)
    f.art:SetTexCoord(40 / 512, 506 / 512, 0, 644 / 1024)
    f.t = 0
    f:SetWidth(PW + BRD)
    f.shade:SetAlpha(0)
    f.cast:ClearAllPoints()
    f.cast:SetPoint("TOPRIGHT", S.frame, "TOPLEFT", BRD + PW, -BRD)
    f.cast:SetPoint("BOTTOMRIGHT", S.frame, "BOTTOMLEFT", BRD + PW, BRD)
    f.cast:SetWidth(40)
    f.cast:SetAlpha(1)
    f.cast:Show()
    f:Show()
end

-- the name of a place to go back to: the part, the day of the diary
local function placeName(route)
    if not route then return nil end
    if route.view == "diary" and route.day then return L["Diary"] .. ", " .. format(L["Day %d"], route.day) end
    if route.view == "start" then return L["Today"] end
    local v = views[route.view]
    if v and v.Head then
        local title = v:Head(route)
        if title then return (title:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
    end
    local place = UI.VIEW_PLACE and UI.VIEW_PLACE[route.view]
    if place and place[2] then return UI.PartLabel(place[2]) end
    return nil
end

-- the reading ribbon pales while there is no way back (also called by a view that opens or closes an entry)
function UI.PaintBack()
    if S and S.reading then S.reading:SetAlpha(UI.BackTarget() and 1 or 0.45) end
end

-- the place a link led here from: the way back and its name, nil after a tab, a neighbour or a leaf turned
function UI.LinkedFrom()
    local cur = R.cur
    if not (cur and cur.linked and R.CanBack()) then return nil end
    local name = placeName(R.back[#R.back])
    if name then return R.Back, name end
end

-- where the reading ribbon leads: the list of the part while an entry is open in it (the view knows), else the place a
-- link led here from, else the contents; elsewhere the place before. Gives the way, its name and whether it is the list
-- (play test 6.12.: in the list of a part it did nothing)
function UI.BackTarget()
    local cur = R.cur
    local v = cur and views[cur.view]
    if v and v.BackTarget and v.host and v.host:IsShown() then
        local go, name = v:BackTarget()
        if go then return go, name, true end
    end
    local go, name = UI.LinkedFrom()
    if go then return go, name, false end
    if cur and openPlace() and views.contents and cur.view ~= "contents" then
        return function() R.Go({ view = "contents" }, { nav = true }) end, L["Contents"], false
    end
    if R.CanBack() then
        return R.Back, placeName(R.back[#R.back]) or L["Back"], false
    end
end

-- a bookmark set or taken away: the ribbon and the foot of the diary follow
function UI:OnMarksChanged()
    self:RefreshHead()
    local d = views.diary
    if d and d.host:IsShown() and d.PaintFoot then d:PaintFoot() end
end

------------------------------------------------------------------------
-- Turning: the dog-ears at the lower outer corners, the arrows back and forward on the binding
------------------------------------------------------------------------
-- a leaf of the open view: the next day of the diary, the next entry beside a list, else what is in sight scrolls on
-- turning a leaf: a view that leafs itself (the days of the diary, both pages of a report), else the leafed area
-- of most pages in it (the list of a part), else the next card beside the list
-- The order of the whole book, as it is read: Liber I to VII, in each the groups, in each the parts (Start > Days >
-- Quest book > ... > Liber II). At the end of a part the dog's ear
-- turns on into the next place; turning back at the beginning of a part leads to the last leaf of the place before.
local function readingOrder()
    local out = {}
    for _, lb in ipairs(LIBRI) do
        for _, gk in ipairs(lb.groups) do
            local g = UI.NAV_GROUP[gk]
            if g then
                if g.route then
                    out[#out + 1] = { route = g.route, group = gk }
                else
                    for _, p in ipairs(UI.PartsOf(g)) do
                        out[#out + 1] = { route = UI.PartRoute(p), group = gk, part = p }
                    end
                end
            end
        end
    end
    return out
end

-- the place next to the open one in the order of the book (dir 1: after, -1: before), or nil
local function neighbourPlace(dir)
    local cur = R.cur
    if not cur then return nil end
    local order = readingOrder()
    local at
    for i, pl in ipairs(order) do
        local r = pl.route
        if r.view == cur.view then at = i break end
    end
    return at and order[at + dir] or nil
end

-- the name of a place in the order of the book, as the dog's ear says it ("Days, fol. 1")
local function neighbourName(pl, dir)
    local name
    if pl.part then name = UI.PartLabel(pl.part)
    else
        local g = UI.NAV_GROUP[pl.group]
        name = g and L[g.label] or "?"
    end
    if dir > 0 then return name end
    -- back: the last leaf of that place, where it is known (the last day of the diary; a view laid out once that
    -- counts its leaves), else its name alone
    local view = pl.route.view
    if view == "diary" then
        local dv = views.diary
        local days = dv and dv.Days and dv:Days()
        local last = days and days[#days] or (WFD.NumDays and WFD:NumDays())
        return name
    end
    local v = views[view]
    local sf = v and v.scroll
    if sf and sf.paged and sf.NumPages and (sf.contentH or 0) > 0 then return name end
    return name
end

-- opens a place of the book: going on at its first leaf, going back at its last
local function enterPlace(pl, dir)
    local route = {}
    for k, val in pairs(pl.route) do route[k] = val end
    if route.view == "diary" then
        local dv = views.diary
        local days = dv and dv.Days and dv:Days() or nil
        route.day = dir > 0 and ((days and days[1]) or 1) or ((days and days[#days]) or WFD:NumDays())
        if dv then dv.fromBehind = dir < 0 end
        R.Go(route, { dir = dir, nav = true })
        if dv then dv.fromBehind = nil end
        return
    end
    R.Go(route, { dir = dir, nav = true })
    if dir > 0 then return end
    local v = views[route.view]
    if not (v and v.host and v.host:IsShown()) then return end
    if v.NumSpreads and v.ShowSpread then
        v:ShowSpread(v:NumSpreads())
    else
        local sf = K.MainScroll(v.host, false)
        if sf and sf.paged then sf:PageTo(sf:NumPages()) end
    end
    UI:RefreshFolio()
end

-- what is in sight of a view (to tell whether a turn did anything)
local function sightOf(v)
    local sf = K.MainScroll(v.host, false)
    local ls = v.list and v.list.sf
    return table.concat({ tostring(R.cur), tostring(v.spread), tostring(sf), tostring(sf and sf.page),
        tostring(ls and ls.page), tostring(v.selected), tostring(v.day) }, "|")
end

-- turning a leaf: a view that leafs itself (the days of the diary, both pages of a report), else the leafed area
-- of most pages in it (the list of a part), else the next card beside the list; where nothing more turns in the
-- view, the book goes on into the next place (behind the last leaf of the last book lies the colophon, before the
-- first leaf of Start the endpaper with the title page)
local function turnPage(dir)
    local v = R.cur and views[R.cur.view]
    if not (v and v.host:IsShown()) then return end
    GameTooltip:Hide()
    K.CloseMenu()
    local view, before = R.cur.view, sightOf(v)
    if v.Turn then
        v:Turn(dir)
    else
        local sf = K.MainScroll(v.host, false)
        if not (sf and sf.paged and sf:Turn(dir)) then
            if v.Step and v.selected ~= nil and v.detail and v.detail:IsShown() then v:Step(dir) end
        end
    end
    if R.cur.view ~= view or sightOf(v) ~= before then return end
    if dir > 0 and UI.AtBookEnd and UI.AtBookEnd(view) then R.Go({ view = "kolophon" }, { nav = true }) return end
    -- (the contents lie between the title page and Start)
    if dir < 0 and view == "start" then R.Go({ view = "contents" }, { nav = true }) return end
    if view == "contents" then R.Go({ view = dir > 0 and "start" or "vorsatz" }, { nav = true }) return end
    -- before the endpaper lies the cover: turning back from it closes the book to its binding (8.12.: the cover was
    -- only seen after a login)
    if dir < 0 and view == "vorsatz" then GameTooltip:Hide() K.CloseMenu() UI:Show() return end
    local pl = neighbourPlace(dir)
    if pl then enterPlace(pl, dir) end
end
UI.TurnPage = turnPage

-- the number of the leaf at the head of the right page ("fol. 3"): each part counts its own leaves, the diary
-- counts its days (v:Folio)
local function folioOf()
    local v = R.cur and views[R.cur.view]
    if not (v and v.host and v.host:IsShown()) then return nil end
    -- (with the number of leaves where a view counts them, v:Folios: "Leaf 2 of 3", Bedienung-Plan U3.2)
    if v.Folio then return v:Folio(), v.Folios and v:Folios() end
    local sf = K.MainScroll(v.host, false)
    return tostring(sf and sf.paged and sf.page or 1), sf and sf.paged and sf:NumPages() or 1
end
-- a tooltip of something on the pages stands beside the book, at the height of what it tells about: right of the
-- book and its thumb tabs, else left of it where the screen has no room on the right; it covers neither page (play
-- test 6.12.: the tip of a keepsake on the right page lay over the text of the left one). Returns false for what is
-- not on the pages, or where the screen has room on neither side: the tooltip then keeps its own place.
local TIP_ROOM = 240
-- true when owner lies on the pages of the open book
function UI.InBook(owner)
    if not (S and S.content and S.content:IsVisible() and owner) then return false end
    local p = owner
    for _ = 1, 40 do
        if not p then break end
        if p == S.content then return true end
        p = p.GetParent and p:GetParent()
    end
    return false
end

function UI.TipBeside(owner)
    if not UI.InBook(owner) then return false end
    local f = S.frame
    local left, right, top = f:GetLeft(), f:GetRight(), owner:GetTop()
    if not (left and right and top) then return false end
    for _, t in ipairs(S.tabs or {}) do
        if t:IsShown() and t:GetRight() then right = max(right, t:GetRight()) end
    end
    -- (in the measure of the screen: the book is scaled as a whole)
    local ue = UIParent:GetEffectiveScale()
    local fe, oe = f:GetEffectiveScale() / ue, owner:GetEffectiveScale() / ue
    left, right, top = left * fe, right * fe, top * oe
    local screenW = UIParent:GetWidth() or 0
    local where
    if screenW - right >= TIP_ROOM then where = "right" elseif left >= TIP_ROOM then where = "left" else return false end
    GameTooltip:SetOwner(owner, "ANCHOR_NONE")
    GameTooltip:ClearAllPoints()
    local k = ue / GameTooltip:GetEffectiveScale()
    if where == "right" then
        GameTooltip:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", (right + 6) * k, top * k)
    else
        GameTooltip:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", (left - 6) * k, top * k)
    end
    return true
end

-- the place each book was left at, by book (I to VII): the route and the leaf (only for this session)
UI.liberPlace = UI.liberPlace or {}
local function keepLiberPlace()
    local cur = R.cur
    local g, part
    if cur then g, part = openPlace() end
    local li = g and LIBER_OF[g]
    if not li then return end
    local route = {}
    -- (a filter is for the moment: left with one, a part comes back with everything in it, 0.5.3)
    local filtered = cur.chip ~= nil or cur.q ~= nil
    for k, val in pairs(cur) do
        if type(val) ~= "table" and type(val) ~= "function" and k ~= "chip" and k ~= "q" and k ~= "linked" then route[k] = val end
    end
    local v = views[cur.view]
    local sf = v and v.host and v.host:IsShown() and K.MainScroll(v.host, false)
    UI.liberPlace[li] = { route = route, part = part, page = not filtered and sf and sf.page or 1,
        spread = not filtered and v and v.ShowSpread and v.spread or nil }
end

function UI:RefreshFolio()
    if not (S and S.folio) then return end
    keepLiberPlace()
    local n, of = folioOf()
    -- a part of several leaves says where one is in it ("Leaf 2 of 3"); one of a single leaf needs no number (the
    -- diary too: no Latin "fol. 12 b" any more, play test 17.12.)
    n = (of and tonumber(n) and of > 1) and format(L["Leaf %d of %d"], tonumber(n), of) or nil
    S.folio:SetText(n or "")
    S.folio:SetShown(n ~= nil and not S.search:IsShown())
    setLeaves()
end
-- a leafed area turned its page (also when its content was written anew)
function UI.PageTurned()
    if S and S.folio and not S.folioQueued then
        S.folioQueued = true
        C_Timer.After(0, function()
            S.folioQueued = nil
            UI:RefreshFolio()
        end)
    end
end

-- where a dog's ear leads ("fol. 9 c", "Day 10"): the leaf of the same part it turns to, nil when it leaves the part
local function turnTarget(dir)
    local v = R.cur and views[R.cur.view]
    if not (v and v.host and v.host:IsShown()) then return nil end
    if v.NumSpreads and v.spread then
        local k = v.spread + dir
        if k >= 1 and k <= v:NumSpreads() then
            return dir > 0 and L["Next"] or L["Previous"]
        end
        if R.cur.view == "diary" and v.day then
            local d = v.day + dir
            if d >= 1 and d <= WFD:NumDays() then return format(L["Day %d"], d) end
        end
        return nil
    end
    local sf = K.MainScroll(v.host, false)
    if sf and sf.paged and sf.page then
        local p = sf.page + dir
        if p >= 1 and p <= sf:NumPages() then return dir > 0 and L["Next"] or L["Previous"] end
    end
    return nil
end
-- what the dog's ear names: the leaf in the view, else the place it turns into
UI.TurnTarget = function(dir)
    local t = turnTarget(dir)
    if t then return t end
    local v = R.cur and views[R.cur.view]
    -- (beside a card the ear goes on from card to card: no other place to name while there are more)
    if v and v.selected ~= nil and v.detail and v.detail:IsShown() and v.order then
        local at
        for i, k in ipairs(v.order) do if k == v.selected then at = i break end end
        if at and v.order[at + dir] ~= nil then return nil end
    end
    local view = R.cur and R.cur.view
    if dir > 0 and UI.AtBookEnd and UI.AtBookEnd(view) then return nil end
    if dir < 0 and view == "start" then return L["Contents"] end
    if view == "contents" then return dir > 0 and L["Today"] or nil end
    local pl = neighbourPlace(dir)
    return pl and neighbourName(pl, dir) or nil
end

-- the one line of a dog's ear: where it leads, with the guillemet on the side it turns to
function UI.DogearTip(dir)
    local to = UI.TurnTarget(dir) or (dir > 0 and L["Next"] or L["Previous"])
    return dir < 0 and ("\194\171 " .. to) or (to .. " \194\187")
end

local function newDogear(page, dir)
    local b = CreateFrame("Button", nil, S.frame)
    b:SetSize(34, 34)
    b:SetFrameLevel(S.content:GetFrameLevel() + 40)
    b:RegisterForClicks("LeftButtonUp")          -- (only the left button turns: play test 6.12.)
    b.art = b:CreateTexture(nil, "ARTWORK")
    b.art:SetTexture(MEDIA .. "dogear")
    b.art:SetAllPoints()
    -- the mouse finds the corner from a little before it, towards the page (U3.2: 34 px were hard to hit)
    b:SetHitRectInsets(dir > 0 and -10 or 0, dir < 0 and -10 or 0, -10, 0)
    if dir > 0 then
        b:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)
        b.art:SetTexCoord(24 / 64, 1, 24 / 64, 1)
    else
        b:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 0, 0)
        b.art:SetTexCoord(1, 24 / 64, 24 / 64, 1)
    end
    b:SetScript("OnClick", function() turnPage(dir) end)
    -- (on the mouse the corner lifts a little and says in one line where it leads: "< fol. 9 c", "Days, fol. 1 >")
    b:SetScript("OnEnter", function(self)
        self.hover = true
        self:SetSize(40, 40)
        paintBook()
        K.ShowTip(self, UI.DogearTip(dir), nil, "ANCHOR_BOTTOM")
    end)
    b:SetScript("OnLeave", function(self) self.hover = nil self:SetSize(34, 34) paintBook() GameTooltip:Hide() end)
    return b
end

------------------------------------------------------------------------
-- The running heads and the state of the binding
------------------------------------------------------------------------
function UI:RefreshHead()
    if not S then return end
    local cur = R.cur
    local v = cur and views[cur.view]
    local title, path, shorts, _
    if v and v.Head then title, path, _, shorts = v:Head(cur) end
    -- the running heads of the open book: over the left page the parts of the book (UI.NavRows, laid out in ShowRoute),
    -- over the right one the name of the book, or what is open where that says more (a day, a map)
    local book = v and v.host and v.host.book
    if book and book.SetHeads then
        local clean = function(t) return t and (t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) or nil end
        local group, part = openPlace()
        local lb = group and LIBER_OF[group] and LIBRI[LIBER_OF[group]]
        local left, right = clean(path), clean(title)
        local whole          -- (the head without the part before it, where the page has no room for both)
        if lb then
            -- (the way to this place: the book, its part, the entry; "Liber V" said nothing to a new reader)
            left = UI.LiberLabel(lb)
            local label = part and UI.PartLabel(part)
            if label and right == label then right = left .. "  \226\128\186  " .. label
            elseif label and right and not v.BackTarget then
                whole, right = right, label .. "  \226\128\186  " .. right
            end
        end
        local list = v.BackTarget and function()
            local go, name = v:BackTarget()
            return go, name
        end or nil
        local short = { whole }
        for _, t in ipairs(shorts or {}) do short[#short + 1] = clean(t) end
        book:SetHeads(left, right, list, short)
        -- (the way back after a link, at the foot of the page)
        book:SetBack(UI.LinkedFrom())
        -- while the line of the search lies at the head of the right page, its running head gives way
        if book.heads and book.heads[2] then book.heads[2]:SetAlpha(S.search:IsShown() and 0 or 1) end
    end
    self:RefreshFolio()
    -- the red ribbon hangs further out when this place has a bookmark
    S.mark.active = markable(cur) and UI.MarkOf and UI.MarkOf(cur) ~= nil or false
    S.mark:Paint()
    S.today.active = cur and cur.view == "diary" and cur.day == WFD:NumDays() or false
    S.today:Paint()
    -- the reading ribbon pales while there is no way back
    UI.PaintBack()
end

------------------------------------------------------------------------
-- The search: a line to write in at the head of the right page, opened by the register (Ctrl + F)
------------------------------------------------------------------------
local CHIPS = { { nil, "All" }, { "part", "Parts" }, { "day", "Diary" }, { "person", "Acquaintance" }, { "creature", "Bestiary" },
    { "place", "Maps" }, { "quest", "Quest" }, { "treasure", "Treasures" }, { "catch", "Angler's log" }, { "honour", "Honour" } }
local MAX_ROWS = 10
local paintChips, paintQuick          -- below

local function closeResults()
    if S and S.results:IsShown() then S.results:Hide() return true end
    return false
end

-- the hit Enter opens, the only one that is lit (none: Enter opens the register)
local function chooseRow(i)
    local res = S.results
    local n = 0
    for _, r in ipairs(res.rows) do if r:IsShown() then n = n + 1 end end
    res.sel = i and n > 0 and (((i - 1) % n) + 1) or nil
    for k, r in ipairs(res.rows) do r:SetSurface(k == res.sel and "hover" or nil) end
end

-- a line between the groups of the results: the kind of what follows
local function groupHead(i)
    local res = S.results
    local fs = res.heads[i]
    if not fs then
        fs = K.Text(res, "section", "gold")
        res.heads[i] = fs
    end
    return fs
end

local function showResults()
    local res = S.results
    local text = S.search:GetText() or ""
    -- filters for days (z:, lv:, d:) search the days only: the chip of the diary is chosen while they are typed,
    -- and the chip chosen before comes back when they are gone
    local hits, q, filtered = UI.Search.Find(text, res.kind)
    if filtered and res.kind ~= "day" then
        res.before, res.kind = res.kind or false, "day"
    elseif not filtered and res.before ~= nil then
        res.kind, res.before = res.before or nil, nil
        hits, q = UI.Search.Find(text, res.kind)
    end
    -- (nothing written yet: the field opens with the kinds and the filters for days, which nobody found before they
    -- had already searched)
    local typed = #text >= 2 or #hits > 0
    if not typed and not S.search:HasFocus() then res:Hide() return end
    if typed and WFD.S then WFD.S.searched = true end
    res:Show()
    res.moved = nil
    paintChips()
    local y = res.chipsBottom or -44
    -- with all kinds, the results come in groups, each below a line with its kind
    local grouped = res.kind == nil
    local lastKind, hi = nil, 0
    for i = 1, MAX_ROWS do
        local row = res.rows[i]
        local h = hits[i]
        if h then
            local e = h.e
            if grouped and e.kind ~= lastKind then
                lastKind, hi = e.kind, hi + 1
                local head = groupHead(hi)
                head:SetText(UI.Search.KindLabel(e.kind))
                head:ClearAllPoints()
                head:SetPoint("TOPLEFT", res, "TOPLEFT", 14, y - (hi > 1 and 6 or 0))
                head:Show()
                y = y - (hi > 1 and 6 or 0) - head:GetStringHeight() - 4
            end
            row.kind:SetShown(not grouped)
            row.icon:SetTexture(e.icon)
            if e.kind == "day" and q == "" then
                row.text:SetText("|cffe8c26a" .. e.text .. "|r  " .. (e.zone or "") .. (e.level and (", " .. format(L["Level %d"], e.level)) or ""))
            elseif e.kind == "day" then
                row.text:SetText("|cffe8c26a" .. e.text .. "|r  " .. UI.Search.Mark(UI.Search.Snippet(e.full, e.hay, q), q))
            else
                row.text:SetText(UI.Search.Mark(e.text, q))
            end
            row.kind:SetText(UI.Search.KindLabel(e.kind))
            row.go = e.go
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", res, "TOPLEFT", 6, y)
            row:SetPoint("RIGHT", res, "RIGHT", -6, 0)
            row:Show()
            y = y - 28
        else
            row:Hide()
        end
    end
    UI.HideRest(res.heads, hi)
    -- nothing found: what to try instead, and when other kinds have it, a button that searches them all
    res.none:SetShown(typed and #hits == 0)
    res.widen:Hide()
    if typed and #hits == 0 then
        local all = (res.kind and not filtered) and #UI.Search.Find(text, nil) or 0
        if all > 0 then
            res.none:SetText(format(L["Nothing found under %s."], UI.Search.KindLabel(res.kind)))
            res.widen:SetLabel(format(L["Search everywhere (%d)"], all))
        else
            res.none:SetText(filtered and L["No day fits these filters."]
                or L["Nothing found. Try a shorter word, or a name the way the diary writes it."])
        end
        res.none:ClearAllPoints()
        res.none:SetPoint("TOPLEFT", res, "TOPLEFT", 14, y - 4)
        y = y - 4 - res.none:GetStringHeight() - 8
        if all > 0 then
            res.widen:ClearAllPoints()
            res.widen:SetPoint("TOPLEFT", res, "TOPLEFT", 10, y)
            res.widen:Show()
            y = y - res.widen:GetHeight() - 4
        end
    end
    -- every hit on a double page of its own, the register (U3.4), also when the list shows them all (the sentence of
    -- a day is read there); a single hit needs none, Enter opens it ("All 1 hits", play test 22.12.)
    res.more:Hide()
    res.all:SetShown(#hits > 1)
    if #hits > 1 then
        res.all:SetLabel(format(L["All %d hits in the register"], #hits))
        res.all:ClearAllPoints()
        res.all:SetPoint("TOPLEFT", res, "TOPLEFT", 10, y - 4)
        y = y - 4 - res.all:GetHeight() - 2
    end
    y = paintQuick(y - 8, text) + 8
    res.hint:ClearAllPoints()
    res.hint:SetPoint("TOPLEFT", res, "TOPLEFT", 14, y - 8)
    res:SetHeight(-y + 8 + res.hint:GetStringHeight() + 12)
    -- (the first hit was lit although Enter opened the register: only a hit chosen with the keys is lit now, or the
    -- only one there is)
    res.moved = #hits == 1 or nil
    chooseRow(#hits == 1 and 1 or nil)
end

local function openRow(row)
    if not row or not row.go then return end
    local go = row.go
    closeResults()
    S.search:ClearFocus()
    go()
end

-- the chips in as many rows as they need; the results begin below them
paintChips = function()
    local res = S.results
    local x, y, rowH = 8, -8, 0
    for _, ch in ipairs(res.chips) do
        -- (the kinds are tabs of writing, as the chips above a list; 8.12.)
        ch.style = ch.kind == res.kind and "tabOn" or "tab"
        K.Repaint(ch)
        local w, h = ch:GetWidth(), ch:GetHeight()
        if x > 8 and x + w > res:GetWidth() - 8 then
            x, y = 8, y - rowH - 4
        end
        ch:ClearAllPoints()
        ch:SetPoint("TOPLEFT", res, "TOPLEFT", x, y)
        x = x + w + 4
        rowH = max(rowH, h)
    end
    res.chipsBottom = y - rowH - 8
end

-- The filters for days as words to click, so nobody has to know how they are written: each one writes itself into the
-- field and takes itself out again. strip: what it replaces there (a region takes the place of another region).
local QUICK = {
    { strip = { "%f[%w]d:%d+%s*" }, token = function() return "d:7", format(L["Last %d days"], 7) end },
    { strip = { "%f[%w]d:%d+%s*" }, token = function() return "d:30", format(L["Last %d days"], 30) end },
    { strip = { '%f[%w]z:"[^"]*"%s*', "%f[%w]z:%S+%s*" }, token = function()
        local zone = WFD.zoneName
        if zone and zone ~= "" and not zone:find('"', 1, true) then return 'z:"' .. zone .. '"', zone end
    end },
    { strip = { "%f[%w]lv:%d+%-?%d*%s*" }, token = function()
        local lvl = UnitLevel("player")
        if lvl and lvl > 0 then return "lv:" .. lvl, format(L["Level %d"], lvl) end
    end },
}
local function isSet(text, token) return (" " .. text .. " "):find(" " .. token .. " ", 1, true) ~= nil end

local function toggleQuick(def)
    local box = S.search
    local text, token = box:GetText() or "", def.token()
    if not token then return end
    local on = isSet(text, token)
    for _, p in ipairs(def.strip) do text = text:gsub(p, "") end
    text = strtrim(text)
    if not on then text = text == "" and token or (text .. " " .. token) end
    box:SetText(text)
    box:SetFocus()
    showResults()
end

-- the row of them below the hits, in as many lines as it needs; gives where the next thing begins
paintQuick = function(y, text)
    local res = S.results
    res.quickHead:ClearAllPoints()
    res.quickHead:SetPoint("TOPLEFT", res, "TOPLEFT", 14, y - 6)
    local x, rowH = 14 + (res.quickHead:GetStringWidth() or 0) + 8, 0
    for i, def in ipairs(QUICK) do
        local b = res.quick[i]
        local token, label = def.token()
        b:SetShown(token ~= nil)
        if token then
            b:SetLabel(label)
            b.style = isSet(text, token) and "tabOn" or "tab"
            K.Repaint(b)
            local w, h = b:GetWidth(), b:GetHeight()
            if x > 8 and x + w > res:GetWidth() - 8 then x, y = 8, y - max(rowH, h) - 2 end
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", res, "TOPLEFT", x, y)
            x = x + w + 4
            rowH = max(rowH, h)
        end
    end
    return y - rowH
end

local function buildSearch(top)
    local box = K.Box(top, "inset", "line", "EditBox")
    box:SetSize(PW - 64, 30)
    box:SetAutoFocus(false)
    box:SetTextInsets(28, 8, 0, 0)
    box:SetFontObject(ChatFontNormal)
    UI.Skin.Add(box, function(e)
        local font, size = UI.TypeFont("body")
        e:SetFont(font, size, "")
        e:SetTextColor(UI.Tok("ink"))
    end)
    local icon = box:CreateTexture(nil, "OVERLAY")
    icon:SetSize(16, 16)
    icon:SetPoint("LEFT", 7, 0)
    icon:SetTexture(UI.Icon("search"))
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    box.hint = K.Text(box, "body", "muted")
    box.hint:SetPoint("LEFT", 28, 0)
    box.hint:SetPoint("RIGHT", -8, 0)
    box.hint:SetWordWrap(false)
    box.hint:SetText(L["Search the diary"] .. "  (" .. L["Ctrl + F"] .. ")")
    -- the field is a line to write on, not a box (8.12.: the search lay as a box over the head)
    box.under = box:CreateTexture(nil, "ARTWORK")
    K.Thin(box.under)
    box.under:SetPoint("BOTTOMLEFT", 0, 1)
    box.under:SetPoint("BOTTOMRIGHT", 0, 1)
    function box:Paint(focus)
        local r, g, b = UI.Tok(focus and "gold" or "muted")
        self.under:SetColorTexture(r, g, b, focus and 0.9 or 0.6)
    end
    box:Paint(false)
    UI.Skin.Add(box, function(e) e:Paint(e:HasFocus()) end)
    -- the keys also in a tooltip: in a narrow field the hint keeps only its words (see layout)
    K.Tip(box, L["Search the diary"], { L["Ctrl + F"] })
    box:SetScript("OnEditFocusGained", function(s)
        s.hint:Hide()
        s:Paint(true)
        -- back in the field with words in it: the results are there again
        if not S.results:IsShown() then showResults() end
    end)
    box:SetScript("OnEditFocusLost", function(s)
        s.hint:SetShown((s:GetText() or "") == "")
        s:Paint(false)
        -- nothing written: the line goes away, and the kinds and filters below it
        if (s:GetText() or "") == "" then UI:CloseSearch() end
    end)
    box:SetScript("OnTextChanged", function(s)
        s.hint:SetShown((s:GetText() or "") == "" and not s:HasFocus())
        showResults()
    end)
    box:SetScript("OnEscapePressed", function(s)
        -- one Esc empties and closes the search; the book stays open
        closeResults()
        s:SetText("")
        s:ClearFocus()
        UI:CloseSearch()
    end)
    box:SetScript("OnEnterPressed", function()
        local res = S.results
        -- (Enter opens the register, U3.4; a hit chosen with the arrow keys or Tab opens itself)
        if res:IsShown() and res.sel and res.moved then openRow(res.rows[res.sel])
        elseif res:IsShown() and res.all:IsShown() then res.all:Click() end
    end)
    box:SetScript("OnTabPressed", function()
        if S.results:IsShown() then S.results.moved = true chooseRow((S.results.sel or 0) + 1) end
    end)
    if box.SetAltArrowKeyMode then box:SetAltArrowKeyMode(false) end
    box:SetScript("OnArrowPressed", function(_, key)
        local res = S.results
        if not res:IsShown() then return end
        res.moved = true
        if key == "DOWN" then chooseRow((res.sel or 0) + 1) elseif key == "UP" then chooseRow((res.sel or 1) - 1) end
    end)

    -- the results below the field, over everything else
    local res = K.Box(UIParent, "panel", "gold")
    res:SetFrameStrata("DIALOG")
    res:SetWidth(460) -- (set again with the writing when it opens)
    res:EnableMouse(true)
    res.chips = {}
    for _, ch in ipairs(CHIPS) do
        local b = K.Button(res, L[ch[2]], "secondary", function(self)
            res.kind, res.before = self.kind, nil
            paintChips()
            showResults()
            box:SetFocus()
        end)
        b.kind = ch[1]
        b.minH = 26
        res.chips[#res.chips + 1] = b
    end
    res.rows = {}
    for i = 1, MAX_ROWS do
        local row = K.Box(res, nil, nil, "Button")
        row:SetHeight(26)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(18, 18)
        row.icon:SetPoint("LEFT", 6, 0)
        row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        row.kind = K.Text(row, "small", "muted", "RIGHT")
        row.kind:SetPoint("RIGHT", -8, 0)
        row.text = K.Text(row, "body", "ink")
        row.text:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
        row.text:SetPoint("RIGHT", row.kind, "LEFT", -8, 0)
        row.text:SetWordWrap(false)
        row.text.mayCut = true          -- (the tooltip of the result shows it whole)
        -- (under the mouse a hit is lit for the click; Enter follows it only once the keys have chosen one)
        row:SetScript("OnEnter", function(self)
            if res.moved then chooseRow(i) else self:SetSurface("hover") end
            K.ShowFull(self, "ANCHOR_RIGHT", self.text)
        end)
        row:SetScript("OnLeave", function(self)
            if res.sel ~= i then self:SetSurface(nil) end
            GameTooltip:Hide()
        end)
        row:SetScript("OnClick", function(self) openRow(self) end)
        res.rows[i] = row
    end
    res.heads = {}
    res.none = K.Text(res, "body", "soft")
    res.none:SetWidth(460 - 28)
    res.widen = K.Button(res, "", "ghost", function()
        res.kind, res.before = nil, nil
        showResults()
        box:SetFocus()
    end)
    res.widen.minH = 26
    res.more = K.Text(res, "small", "soft")
    res.all = K.Button(res, "", "link", function()
        local from = R.cur
        if from and from.view == "register" then from = from.from end
        local text, kind = box:GetText() or "", res.kind
        closeResults()
        box:ClearFocus()
        UI:CloseSearch()
        R.Go({ view = "register", q = text, kind = kind, from = from })
    end)
    res.all.minH = 24
    res.quickHead = K.Text(res, "small", "soft")
    res.quickHead:SetText(L["Only days:"])
    res.quick = {}
    for i, def in ipairs(QUICK) do
        local b = K.Button(res, "", "tab", function() toggleQuick(def) end)
        b.minH = 26
        res.quick[i] = b
    end
    res.hint = K.Text(res, "small", "muted")
    res.hint:SetWidth(460 - 28)
    res.hint:SetText(L["Narrow down the days: z:region  lv:20-30  d:30 (the last 30 days)"])
    -- (the tab of the search closes it itself)
    K.CloseOnClickAway(res, function() return { box, S.register } end)
    -- closed with nothing written: the field goes with it
    res:HookScript("OnHide", function()
        if (box:GetText() or "") == "" and box:HasFocus() then box:ClearFocus() end
    end)
    K.EscapeLayer(res, "WoWForeverDiarySearch")
    res:Hide()
    res:SetScript("OnShow", function(self)
        self:SetScale(box:GetEffectiveScale() / UIParent:GetEffectiveScale())
        local rw = floor(460 * UI.FK() + 0.5)
        self:SetWidth(rw)
        self.none:SetWidth(rw - 28)
        self.hint:SetWidth(rw - 28)
        self:ClearAllPoints()
        self:SetPoint("TOPRIGHT", box, "BOTTOMRIGHT", 0, -4)
        paintChips()
    end)
    S.results = res
    return box
end


function UI:FocusSearch()
    if not S or not self.inShell then return end
    S.search:Show()
    S.search:SetFocus()
    S.search:HighlightText()
    showResults()
    self:RefreshTabs()
    self:RefreshHead()
end

-- the line goes away again when nothing is written in it
function UI:CloseSearch()
    if not S then return end
    closeResults()
    if (S.search:GetText() or "") == "" or not S.search:HasFocus() then
        S.search:ClearFocus()
        S.search:SetText("")
        S.search:Hide()
    end
    self:RefreshTabs()
    self:RefreshHead()
end

------------------------------------------------------------------------
-- Building the book
------------------------------------------------------------------------
-- the room of the views: both pages, from the outer edge of the left one to the outer edge of the right one
local function contentSize() return 2 * PW, PH end

local function layout()
    if not S then return end
    UI:RefreshTabs()
    local cur = R.cur and views[R.cur.view]
    if cur and cur.Layout then cur:Layout(contentSize()) end
end
UI.LayoutShell = layout

function UI:BuildShell()
    if S then return end
    local h = self.holder
    S = {}
    UI.shell = S
    local f = CreateFrame("Frame", nil, h)
    f:SetAllPoints(h)
    f:SetFrameLevel(h:GetFrameLevel())
    f:EnableMouse(true)
    S.frame = f

    -- the binding: its shadow on the desk, the leather, a dark rim
    local shadow = f:CreateTexture(nil, "BACKGROUND", nil, -8)
    shadow:SetTexture(UI.WHITE)
    shadow:SetVertexColor(0, 0, 0, 0.45)
    shadow:SetPoint("TOPLEFT", 5, -9)
    shadow:SetPoint("BOTTOMRIGHT", 9, -13)
    S.leather = f:CreateTexture(nil, "BACKGROUND", nil, -6)
    S.leather:SetAllPoints()
    for i, w in ipairs({ 2, 6 }) do
        local a = (i == 1) and 0.55 or 0.22
        for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
            local t = tex(f, "BACKGROUND", -5 + i)
            t:SetVertexColor(0, 0, 0, a)
            local inset = (i == 1) and 0 or 2
            if side == "TOP" or side == "BOTTOM" then
                t:SetHeight(w - inset)
                t:SetPoint(side .. "LEFT", inset, side == "TOP" and -inset or inset)
                t:SetPoint(side .. "RIGHT", -inset, side == "TOP" and -inset or inset)
            else
                t:SetWidth(w - inset)
                t:SetPoint("TOP" .. side, side == "LEFT" and inset or -inset, -inset)
                t:SetPoint("BOTTOM" .. side, side == "LEFT" and inset or -inset, inset)
            end
        end
    end
    -- the gilding of the cover carried onto the binding (10.12.): a gold fillet round the book, a fleuron in each
    -- corner, a crest at the head and the foot over the fold (Media/foliant/fleuron, crest; the pages lie over them)
    S.gilt = {}
    for i, col in ipairs({ { 0, 0, 0, 0.45 }, { 0.90, 0.70, 0.34, 0.95 } }) do
        local d = (i == 1) and 1 or 0          -- (the shadow a pixel further right and lower)
        local IN = 5
        for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
            local t = tex(f, "BACKGROUND", -1 + i)
            t:SetVertexColor(col[1], col[2], col[3], col[4])
            local a, b = (side == "TOP" or side == "LEFT") and "TOPLEFT" or "BOTTOMRIGHT", nil
            if side == "TOP" then b = "TOPRIGHT" elseif side == "BOTTOM" then a, b = "BOTTOMLEFT", "BOTTOMRIGHT"
            elseif side == "LEFT" then b = "BOTTOMLEFT" else a, b = "TOPRIGHT", "BOTTOMRIGHT" end
            local function at(p)
                local x = (p:find("LEFT") and IN or -IN) + d
                local y = (p:find("TOP") and -IN or IN) - d
                t:SetPoint(p, x, y)
            end
            at(a)
            at(b)
            if side == "TOP" or side == "BOTTOM" then t:SetHeight(1) else t:SetWidth(1) end
            S.gilt[#S.gilt + 1] = t
        end
    end
    -- (the arm down the side ends at the corner of the page, see tools/gen_foliant.lua)
    for _, c in ipairs({ { "TOPLEFT", 0, 1, 0, 1 }, { "TOPRIGHT", 1, 0, 0, 1 }, { "BOTTOMLEFT", 0, 1, 1, 0 },
                         { "BOTTOMRIGHT", 1, 0, 1, 0 } }) do
        local t = f:CreateTexture(nil, "BACKGROUND", nil, 2)
        t:SetTexture(MEDIA .. "fleuron")
        t:SetTexCoord(c[2], c[3], c[4], c[5])
        t:SetSize(64, 64)
        t:SetPoint(c[1])
        S.gilt[#S.gilt + 1] = t
    end
    for _, top in ipairs({ true, false }) do
        local t = f:CreateTexture(nil, "BACKGROUND", nil, 2)
        t:SetTexture(MEDIA .. "crest")
        t:SetSize(128, 24)
        if top then
            t:SetTexCoord(0, 1, 0, 24 / 32)
            t:SetPoint("TOP", f, "TOP", 0, 1)
        else
            t:SetTexCoord(0, 1, 24 / 32, 0)
            t:SetPoint("BOTTOM", f, "BOTTOM", 0, -1)
        end
        S.gilt[#S.gilt + 1] = t
    end

    -- the edges of the leaves at both outer sides of the pages, and the shadow of the page block on the leather
    S.leaves = {}
    for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local e = f:CreateTexture(nil, "BORDER", nil, 1)
        S.leaves[#S.leaves + 1] = e
        e:SetTexture(MEDIA .. "edge", "REPEAT", "REPEAT")
        e:SetTexCoord(0, 1, 0, (PH - 4) / 256)
        e:SetWidth(6)
        if side == "LEFT" then
            e:SetPoint("TOPRIGHT", f, "TOPLEFT", BRD, -BRD - 3)
            e:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", BRD, BRD - 1)
        else
            e:SetPoint("TOPLEFT", f, "TOPRIGHT", -BRD, -BRD - 3)
            e:SetPoint("BOTTOMLEFT", f, "BOTTOMRIGHT", -BRD, BRD - 1)
        end
    end
    local block = tex(f, "BORDER", 0)
    block:SetVertexColor(0, 0, 0, 0.5)
    block:SetPoint("TOPLEFT", f, "TOPLEFT", BRD - 7, -BRD + 2)
    block:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -BRD + 7, BRD - 4)

    -- the two pages (they take the mouse, so a click on the paper does not move the book)
    local paper = CreateFrame("Frame", nil, f)
    paper:SetPoint("TOPLEFT", BRD, -BRD)
    paper:SetSize(2 * PW, PH)
    paper:SetFrameLevel(f:GetFrameLevel() + 2)
    paper:EnableMouse(true)
    S.paper = paper
    S.pageL = newPage(paper, "left")
    S.pageL:SetPoint("TOPLEFT")
    S.pageR = newPage(paper, "right")
    S.pageR:SetPoint("TOPRIGHT")

    -- the room of the views, over both pages
    local content = CreateFrame("Frame", nil, f)
    content:SetPoint("TOPLEFT", BRD, -BRD)
    content:SetSize(2 * PW, PH)
    content:SetFrameLevel(f:GetFrameLevel() + 4)
    if content.SetClipsChildren then content:SetClipsChildren(true) end
    S.content = content

    buildTabs()
    buildRibbons()
    S.dogL = newDogear(S.pageL, -1)
    S.dogR = newDogear(S.pageR, 1)

    -- the clasp at the upper corner closes the book
    local close = CreateFrame("Button", nil, f)
    close:SetSize(30, 16)
    close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, -3)
    close:SetFrameLevel(f:GetFrameLevel() + 6)
    close.rim = tex(close, "BACKGROUND")
    close.rim:SetVertexColor(0, 0, 0, 0.7)
    close.rim:SetPoint("TOPLEFT", -1, 1)
    close.rim:SetPoint("BOTTOMRIGHT", 1, -2)
    close.metal = tex(close, "ARTWORK")
    close.metal:SetAllPoints()
    close.rivet = UI.Circle(close, 5, { 1, 1, 1 }, "OVERLAY", 1)
    close.rivet:SetPoint("CENTER")
    close.glow = tex(close, "OVERLAY", 2)
    close.glow:SetAllPoints()
    close.glow:SetVertexColor(1, 0.95, 0.8, 0.18)
    close.glow:Hide()
    close:SetScript("OnClick", function()
        UI.BookSound("PUT_DOWN_SMALL_CHAIN", 1212)
        UI:CloseBook()
    end)
    S.clasp = close
    close:SetScript("OnEnter", function(self)
        self.glow:Show()
        K.ShowTip(self, CLOSE or L["Close"], nil, "ANCHOR_TOP")
    end)
    close:SetScript("OnLeave", function(self) self.glow:Hide() GameTooltip:Hide() end)
    S.close = close

    -- the number of the leaf, in the outer corner of the head of the right page
    local fol = CreateFrame("Frame", nil, f)
    fol:SetAllPoints(paper)
    fol:SetFrameLevel(content:GetFrameLevel() + 45)
    S.folio = K.Text(fol, "small", "link", "RIGHT")
    S.folio:SetWordWrap(false)
    S.folio:SetPoint("TOPRIGHT", S.pageR, "TOPRIGHT", -28, -11)

    -- the search, over the head of the right page while it is open
    S.search = buildSearch(f)
    S.search:SetFrameLevel(content:GetFrameLevel() + 50)
    S.search:SetPoint("TOPRIGHT", S.pageR, "TOPRIGHT", -24, -6)
    S.search:Hide()

    -- moving the book by its binding
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function() if not WFD.S.locked then h:StartMoving() end end)
    f:SetScript("OnDragStop", function()
        h:StopMovingOrSizing()
        if UI.SavePosition then UI:SavePosition() end
    end)

    -- the corner of the binding: dragged, the whole book grows or shrinks (it keeps its shape)
    local grip = CreateFrame("Button", nil, f)
    grip:SetSize(18, 18)
    grip:SetPoint("BOTTOMRIGHT", -2, 2)
    grip:SetFrameLevel(f:GetFrameLevel() + 6)
    for i, len in ipairs({ 12, 7 }) do
        local t = K.Fill(grip, "railGold", "OVERLAY", 0)
        t:SetSize(len, 2)
        t:SetPoint("CENTER", grip, "CENTER", 2 + i * 1.5, -2 + i * 1.5)
        if t.SetRotation then t:SetRotation(math.pi / 4) end
    end
    grip:SetScript("OnMouseDown", function(self)
        if WFD.S.locked then return end
        -- the upper left corner stays where it is while the book grows
        local s = h:GetScale()
        local l, t = (h:GetLeft() or 0) * s, (h:GetTop() or 0) * s
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", l / s, t / s)
        S.sizing = true
        self:SetScript("OnUpdate", function()
            local us = UIParent:GetEffectiveScale()
            local cx, cy = GetCursorPosition()
            cx, cy = cx / us, cy / us
            local k = ((cx - l) / BW + (t - cy) / BH) / 2
            k = max(0.6, min(UI.MaxBookScale(), floor(k * 100 + 0.5) / 100))
            if math.abs(k - h:GetScale()) > 0.001 then
                h:SetScale(k)
                h:ClearAllPoints()
                h:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", l / k, t / k)
            end
        end)
    end)
    grip:SetScript("OnMouseUp", function(self)
        self:SetScript("OnUpdate", nil)
        if not S.sizing then return end
        S.sizing = nil
        WFD.S.scale = floor(h:GetScale() * 100 + 0.5) / 100
        if UI.SavePosition then UI:SavePosition() end
        UI.ClearCaches()
        layout()
        local cur = R.cur and views[R.cur.view]
        if cur and cur.Settled then cur:Settled() end
    end)
    K.Tip(grip, L["Drag to change the size of the window."], { L["Ctrl + mouse wheel changes the size of everything."] })

    -- Ctrl + mouse wheel anywhere on the book scales it
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function(_, delta) if IsControlKeyDown() and UI.StepScale then UI:StepScale(delta) end end)
    paper:EnableMouseWheel(true)
    -- (the wheel on the paper turns the leaf)
    paper:SetScript("OnMouseWheel", function(_, delta)
        if IsControlKeyDown() and UI.StepScale then UI:StepScale(delta) return end
        turnPage(delta > 0 and -1 or 1)
    end)

    -- keep the book up to date while playing: when the diary changed and the mouse is not on it
    local acc = 0
    local redraw = WFD.Prof("open page redrawn", function()
        if UI.storyCache then UI.storyCache[WFD:NumDays()] = nil end
        local v = R.cur and views[R.cur.view]
        if v and v.Refresh and not v.still then v:Refresh(true) end      -- true: keep the place the reader scrolled to
        UI:RefreshTabs()
    end)
    f:SetScript("OnUpdate", function(_, dt)
        acc = acc + dt
        if acc < 10 then return end
        acc = 0
        if not WFD.dirty or h:IsMouseOver() then return end
        WFD.dirty = false
        redraw()
    end)

    f:Hide()
    paintBook()
    UI.OnRestyle(function()
        paintBook()
        layout()
        UI:RefreshHead()
    end)
    -- what was open when the book closed is where it opens again
    h:HookScript("OnHide", function()
        UI:KeepPlace()
        closeResults()
        K.CloseMenu()
        K.CloseDialog()
    end)
end
------------------------------------------------------------------------
-- Showing a route
------------------------------------------------------------------------
local function viewFor(key)
    local v = views[key]
    if v then return v end
    local def = UI.Views[key]
    if not def then return nil end
    local host = CreateFrame("Frame", nil, S.content)
    host:SetAllPoints(S.content)
    v = def.build(host)
    v.host = host
    v.still = def.still
    views[key] = v
    return v
end

-- Turning a leaf: a page in the colour of the paper lifts from one side of the fold and lays itself down on the
-- other (0.36 s), with a shadow at its edge; forward it goes from right to left, back from left to right.
-- Off with "Turn the leaves visibly".
local TURN = 0.36
local function turnLeaf(dir, view)
    if WFD.S.turnAnim == false or not (S and S.content:IsVisible()) then return end
    local c = S.content
    if not S.leaf then
        local f = CreateFrame("Frame", nil, c)
        f:SetFrameLevel(c:GetFrameLevel() + 80)
        f.paper = f:CreateTexture(nil, "ARTWORK", nil, 1)
        f.paper:SetTexture(UI.WHITE)
        f.paper:SetAllPoints()
        f.shade = f:CreateTexture(nil, "ARTWORK", nil, 2)
        f.shade:SetTexture(UI.WHITE)
        f.shade:SetWidth(18)
        f.shade:SetPoint("TOP")
        f.shade:SetPoint("BOTTOM")
        f:SetScript("OnUpdate", function(self, dt)
            self.t = self.t + dt
            local p = min(1, self.t / TURN)
            -- first half: the leaf rises and narrows towards the fold; second half: it opens on the other side
            local w, side
            if p < 0.5 then side = self.from else side = -self.from end
            local half = side > 0 and self.halfR or self.halfL
            w = max(1, half * ((p < 0.5) and (1 - p * 2) or (p * 2 - 1)))
            self:ClearAllPoints()
            local at, mid = self.at, self.mid
            if side > 0 then
                self:SetPoint("TOPLEFT", at, "TOPLEFT", mid, self.top)
                self:SetPoint("BOTTOMLEFT", at, "BOTTOMLEFT", mid, self.bottom)
            else
                self:SetPoint("TOPRIGHT", at, "TOPLEFT", mid, self.top)
                self:SetPoint("BOTTOMRIGHT", at, "BOTTOMLEFT", mid, self.bottom)
            end
            self:SetWidth(w)
            self.shade:ClearAllPoints()
            self.shade:SetPoint("TOP")
            self.shade:SetPoint("BOTTOM")
            if side > 0 then self.shade:SetPoint("RIGHT") else self.shade:SetPoint("LEFT") end
            local a = 0.30 * (1 - math.abs(p - 0.5) * 2) + 0.08
            if side > 0 then
                UI.Gradient(self.shade, "HORIZONTAL", { 0, 0, 0, 0 }, { 0, 0, 0, a })
            else
                UI.Gradient(self.shade, "HORIZONTAL", { 0, 0, 0, a }, { 0, 0, 0, 0 })
            end
            self:SetAlpha(p < 0.85 and 1 or (1 - (p - 0.85) / 0.15))
            if p >= 1 then self:Hide() end
        end)
        S.leaf = f
    end
    local f = S.leaf
    local r, g, b = UI.Tok("card")
    -- (the paper a little lighter than the page, so the turning leaf stands out from it)
    f.paper:SetVertexColor(min(1, r * 1.08 + 0.02), min(1, g * 1.08 + 0.02), min(1, b * 1.08 + 0.02), 1)
    -- at the fold of the open book of the view; a view of one page turns at the middle of the desk
    local book = view and view.book
    if book and book.split and book:IsVisible() then
        f.at, f.mid, f.top, f.bottom = book, book.split, 0, 0
        f.halfL, f.halfR = book.split, max(40, book:GetWidth() - book.split)
    else
        local half = max(40, c:GetWidth() / 2 - 16)
        f.at, f.mid, f.top, f.bottom = c, c:GetWidth() / 2, -8, 14
        f.halfL, f.halfR = half, half
    end
    f.from = (dir or 1) >= 0 and 1 or -1
    f.t = 0
    f:Show()
    UI.BookSound("IG_ABILITY_PAGE_TURN", 836)
end

function UI:ShowRoute(route)
    if not S then return end
    -- a leaf turns over when another page of the book opens (not when the same one is laid out anew)
    local before = self.shownRoute
    self.shownRoute = route
    local turn = before and before ~= route and (before.view ~= route.view or before.day ~= route.day
        or before.section ~= route.section)
    local v = viewFor(route.view)
    if not v then return end
    for key, other in pairs(views) do
        if other ~= v and other.host:IsShown() then
            other.host:Hide()
            if other.Hide then other:Hide() end
        end
    end
    closeResults()
    K.CloseMenu()
    if S.search:IsShown() and not S.search:HasFocus() then UI:CloseSearch() end
    GameTooltip:Hide()
    v.host:Show()
    -- the parts of the open book over its left page (before the size: their lines take room from the page)
    if v.host.book and v.host.book.SetNav then
        local group, part = openPlace()
        local li = group and LIBER_OF[group]
        -- (a place outside the seven books may have words of its own: the sections of the settings)
        v.host.book:SetNav(li and UI.NavRows(LIBRI[li].groups, group, part) or v.NavRows and v:NavRows(route) or nil)
    end
    -- the size first, the arranging once: every view arranges itself when it is shown (Show -> Refresh -> Arrange),
    -- so the Arrange inside Layout is left out here
    if v.Layout then
        local own = rawget(v, "Arrange")
        v.Arrange = function() end
        local ok, err = pcall(v.Layout, v, contentSize())
        v.Arrange = own
        if not ok then WFD:Error("layout " .. tostring(route.view), err) end
    end
    if turn then turnLeaf(R.dir, v) end
    -- the part on the desk: what is new since it was last looked at is marked while it is shown (EnterPart, before
    -- the view fills), and its count of news goes
    local place = UI.VIEW_PLACE and UI.VIEW_PLACE[route.view]
    if UI.EnterPart then UI.EnterPart(place and place[2]) end
    -- the controls of the place before go; the view shows its own again as it fills
    K.HideControls()
    -- (a view without a book of its own, the endpapers, always lies on two pages)
    if not (v.book or (v.host and v.host.book)) then UI.SetSheet(false) end
    v:Show(route)
    if place and UI.PartSeen then UI.PartSeen(place[2]) end
    self:RefreshTabs()
    self:RefreshHead()
    if place then UI.PartHint(place[2]) end
end

-- once per part, the first time it is opened, a short note at the foot says what is not to be seen on it
-- (Bedienung-Plan U3.5): only what the part really does. Kept for the whole account (WFD.S.hints).
local function HINT_DAY() return L["Right-click a line to read its day."] end
local PART_HINT = {
    milestones = HINT_DAY, firsts = HINT_DAY, deeds = HINT_DAY, stories = HINT_DAY, landmarks = HINT_DAY, companions = HINT_DAY,
    stable = HINT_DAY, quests = HINT_DAY, treasures = HINT_DAY,
}
function UI.PartHint(part)
    local text = part and PART_HINT[part]
    local St = WFD.S
    if not text or not St or WFD.demo then return end
    St.hints = St.hints or {}
    if St.hints[part] then return end
    St.hints[part] = true
    UI:Notice(text())
end

------------------------------------------------------------------------
-- A short note at the foot of the pages (4 seconds, longer while the mouse is on it), with a button to undo
-- (fn, label: what the button does and says; without fn no button). Outside the window: in the chat.
------------------------------------------------------------------------
function UI:Notice(text, fn, label)
    if not (S and self.inShell and self.holder and self.holder:IsShown()) then
        print("|cffffd100WoW Forever Diary:|r " .. text)
        return
    end
    local n = S.notice
    if not n then
        n = K.Box(S.content, "panel", "gold")
        n:SetFrameStrata("DIALOG")
        n:EnableMouse(true)
        n.text = K.Text(n, "body", "ink")
        n.text.overlay = true            -- (a notice lies over the page for a moment: the layout check lets it)
        n.text:SetPoint("LEFT", 14, 0)
        n.act = K.Button(n, "", "ghost")
        n.act.minH = 26
        n.act:SetPoint("RIGHT", -8, 0)
        n:SetScript("OnUpdate", function(self, dt)
            if self:IsMouseOver() then return end
            self.left = (self.left or 0) - dt
            if self.left <= 0 then self:Hide() end
        end)
        S.notice = n
    end
    n.text:SetText(text)
    n.act:SetShown(fn ~= nil)
    if fn then
        n.act:SetLabel(label or L["Undo"])
        n.act.onClick = function() n:Hide() fn() end
    end
    local cw = contentSize()
    local w = max(200, min(cw - 32, 560))
    n.text:SetWidth(w - 28 - (fn and (n.act:GetWidth() + 12) or 0))
    n:SetSize(w, max(40, n.text:GetStringHeight() + 20))
    n:ClearAllPoints()
    n:SetPoint("BOTTOM", S.content, "BOTTOM", 0, 16)
    n.left = 4
    n:Show()
end

-- the view object of a key, once it was built (for the load test)
function UI.ViewInstance(key) return views[key] end

function UI:ShellCloseLayer()
    return closeResults()
end

------------------------------------------------------------------------
-- The place where the window was left: the route and the way back, kept through closing and through /reload
-- (WFD.C.lastPlace; not in the demo). Only plain values are kept, and only routes to views that exist.
------------------------------------------------------------------------
local function plainRoute(r)
    r = type(r) == "table" and UI.LiveRoute(r) or r
    if type(r) ~= "table" or not (r.view and UI.Views[r.view]) then return nil end
    local out = {}
    for k, v in pairs(r) do
        local t = type(v)
        if type(k) == "string" and (t == "string" or t == "number" or t == "boolean") then out[k] = v end
    end
    return out
end

function UI:KeepPlace()
    local cur = plainRoute(R.Resume())
    if not cur then return end
    local back = {}
    for _, r in ipairs(R.back) do back[#back + 1] = plainRoute(r) end
    self.lastPlace = { route = cur, back = back }
    if WFD.C and not WFD.demo then WFD.C.lastPlace = self.lastPlace end
end

-- where a fresh window opens (route: asked for), with the way back laid out
local function resumePlace(self, route)
    local saved = self.lastPlace or (WFD.C and not WFD.demo and WFD.C.lastPlace)
    local last = saved and plainRoute(saved.route)
    if saved then
        for _, r in ipairs(saved.back or {}) do
            local ok = plainRoute(r)
            if ok then R.back[#R.back + 1] = ok end
        end
    end
    -- Start / the last place / at the first opening after logging in Start, then the last place
    local mode = WFD.S.openAt or "auto"
    local toLast = last and not route and (mode == "last" or (mode == "auto" and self.lastPlace ~= nil))
    if toLast then return last end
    -- somewhere else first: Back leads to where the window was left
    if last then R.back[#R.back + 1] = last end
    while #R.back > 40 do table.remove(R.back, 1) end
    return route or { view = "start" }
end

------------------------------------------------------------------------
-- Opening and closing
------------------------------------------------------------------------
-- route: where to open (nil = where the window was left, or Start)
function UI:OpenShell(route)
    self:Build()
    self:BuildShell()
    local fresh = not (self.holder:IsShown() and self.inShell)
    if fresh then
        local C = WFD.C
        if C and not C.seenAt then C.seenAt = time() end
        self.openedOnce = true
        GameTooltip:Hide()
        self.cover:Hide()
        self:SetHolderMode("shell")
        self.holder:Show()
        UI.BookSound("IG_SPELLBOOK_OPEN", 829)
        WFD.dirty = false
        if self.storyCache then self.storyCache[WFD:NumDays()] = nil end
        R.Reset()
        R.cur = nil
        layout()
        local asked = route
        route = resumePlace(self, route)
        -- the first time after an update: what is new; Back leads to where the window would have opened
        if UI.NewsDue and UI.NewsDue(asked) then
            R.back[#R.back + 1] = route
            route = { view = "news" }
        end
        swingCover()
    end
    R.Go(route or { view = "start" })
end

function UI:OpenStart() self:OpenShell({ view = "start" }) end

-- the settings, from the minimap button
function UI:OpenSettings() self:OpenShell({ view = "settings" }) end

local show0 = UI.Show
function UI:Show()
    self:Build()
    self:BuildShell()
    self:SetHolderMode("cover")
    show0(self)
end

-- the cover shows first: in the demo, else by the setting (never / once ever / at the first opening of a session)
function UI:WantsCover()
    if WFD.demo then return true end
    local mode = WFD.S.coverMode or "once"
    if mode == "always" then return true end
    if self.openedOnce then return false end
    if mode == "session" then return true end
    if mode == "once" and not WFD.S.coverSeen then
        WFD.S.coverSeen = true
        return true
    end
    return false
end

-- the clasp closes the book: the window goes away (the user's choice, 5.12.2026: closing is not a way to the
-- cover). The cover shows only when the book is opened, as Settings > The cover says; the endpaper and the title
-- page are reached by the thumb tabs and the ribbon.
function UI:CloseBook()
    if self.holder and self.holder:IsShown() and self.inShell then self:KeepPlace() end
    if self.holder and self.holder:IsShown() then UI.BookSound("IG_SPELLBOOK_CLOSE", 830) end
    GameTooltip:Hide()
    K.CloseMenu()
    self:Hide()
end

-- a fight closes the book (Settings: on unless switched off); afterwards it opens again where it was
WFD:On("PLAYER_REGEN_DISABLED", function()
    if WFD.S.combatClose == false or not (UI.holder and UI.holder:IsShown() and UI.inShell) then return end
    UI:KeepPlace()
    UI.closedForFight = UI.lastPlace and UI.lastPlace.route or { view = "start" }
    UI:Hide()
end)
WFD:On("PLAYER_REGEN_ENABLED", function()
    local route = UI.closedForFight
    if not route then return end
    UI.closedForFight = nil
    if UI.holder and UI.holder:IsShown() then return end
    UI:OpenShell(route)
end)

function UI:Toggle()
    self:Build()
    if self.holder:IsShown() then
        self:Hide()
    elseif self:WantsCover() then
        self:Show()
    else
        self:OpenShell()
    end
end

function UI:OnDataSwitched()
    -- (the search kept the diary before for up to half a minute, the demo or one's own)
    if UI.Search then UI.Search.Forget() end
    if not S or not self.inShell then return end
    self.storyCache = {}
    local v = R.cur and views[R.cur.view]
    if v and v.Refresh then v:Refresh() end
    self:RefreshTabs()
    self:RefreshHead()
end
