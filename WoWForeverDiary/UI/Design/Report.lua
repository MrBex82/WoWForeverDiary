-- A report: a scrolling column written from the top down - a title, figures in tiles, headings, lines with a
-- badge, places with a diamond, item icons, a painting. The chronicle of a region beside the world map and the
-- report of a dungeon run are written with it. Every piece is taken from a stock and handed back on the next
-- Begin(), so a report can be written again as often as needed (a new size, a new choice).
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local floor, max, min, ceil, format = math.floor, math.max, math.min, math.ceil, string.format

local PAD = 16

-- a reusable set of frames: Take() hands out the next one, Done() hides the rest
local function stock(make)
    local s = { list = {}, n = 0 }
    function s:Take(parent)
        self.n = self.n + 1
        return UI.Take(self.list, self.n, function() return make(parent) end)
    end
    function s:Done()
        UI.HideRest(self.list, self.n)
    end
    return s
end

-- the red wax of the seal of an explored land, and the compass rose pressed into it (0.4.7, the user's choice 17.12.)
UI.WAX_RED = { 0.55, 0.13, 0.09 }
UI.ROSE = "Interface\\AddOns\\" .. ADDON .. "\\Media\\foliant\\rose"
-- a wax seal of the size s: a darker rim, the wax, the rose (pressed in a little lighter), a shadow on the paper;
-- red unless another colour of the wax and of the rose is given
function UI.WaxSeal(parent, s, wax, press)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(s, s)
    local w = wax or UI.WAX_RED
    press = press or { 1, 0.78, 0.66, 0.85 }
    f.shadow = UI.Circle(f, s, { 0, 0, 0, 0.45 }, "BORDER", 0)
    f.shadow:SetPoint("CENTER", 2, -2)
    f.rim = UI.Circle(f, s, { w[1] * 0.6, w[2] * 0.6, w[3] * 0.6, 1 }, "ARTWORK", 0)
    f.rim:SetPoint("CENTER")
    f.wax = UI.Circle(f, floor(s * 0.8), { w[1], w[2], w[3], 1 }, "ARTWORK", 1)
    f.wax:SetPoint("CENTER")
    f.rose = f:CreateTexture(nil, "ARTWORK", nil, 2)
    f.rose:SetTexture(UI.ROSE)
    f.rose:SetSize(floor(s * 1.5), floor(s * 1.5))
    f.rose:SetPoint("CENTER")
    f.rose:SetDesaturated(true)
    f.rose:SetVertexColor(press[1], press[2], press[3], press[4] or 1)
    return f
end

-- one line: a badge (a coloured disc with a number or a mark, or an icon), a name, a line below, a figure right
local function makeLine(parent)
    local r = CreateFrame("Button", nil, parent)
    r.hl = K.Fill(r, "hover", "BACKGROUND", 1, 0.5)          -- (a light tint, as K.HoverTint)
    r.hl:SetAllPoints()
    r.hl:Hide()
    r.disc = UI.Circle(r, 20, { 1, 1, 1, 1 }, "ARTWORK", 1)
    r.disc:SetPoint("TOPLEFT", 4, -6)
    r.icon = r:CreateTexture(nil, "ARTWORK", nil, 2)
    r.icon:SetSize(18, 18)
    r.icon:SetPoint("CENTER", r.disc, "CENTER")
    -- (an icon sits in a square frame of the line's colour, not on the round disc: the square on the circle showed
    -- the disc at its sides and looked cut off, play test 11.12.)
    r.iframe = r:CreateTexture(nil, "ARTWORK", nil, 1)
    r.iframe:SetColorTexture(1, 1, 1, 1)
    r.iframe:SetSize(20, 20)
    r.iframe:SetPoint("CENTER", r.disc, "CENTER")
    -- (a line with nothing to show in its disc: in the book a small diamond in the ink of the headings, not an
    -- empty grey disc, 8.12.)
    r.dia = UI.Diamond(r, 6, { 1, 1, 1, 1 }, "ARTWORK", 2)
    r.dia:SetPoint("CENTER", r.disc, "CENTER")
    r.num = K.Text(r, "small", "white", "CENTER")
    r.num:SetPoint("CENTER", r.disc, "CENTER", 0, 0)
    r.mark = K.Glyph(r, "check", 12, "pos")
    r.mark:SetPoint("CENTER", r.disc, "CENTER")
    -- the wax seal of a land explored to the last place: the disc in red wax, the compass rose pressed into it
    r.rose = r:CreateTexture(nil, "ARTWORK", nil, 3)
    r.rose:SetTexture(UI.ROSE)
    r.rose:SetSize(30, 30)
    r.rose:SetPoint("CENTER", r.disc, "CENTER")
    r.rose:SetDesaturated(true)
    r.rose:SetVertexColor(1, 0.78, 0.66, 0.9)
    r.right = K.Text(r, "small", "soft", "RIGHT")
    r.right:SetPoint("TOPRIGHT", -6, -7)
    r.name = K.Text(r, "body", "ink")
    r.name:SetPoint("TOPLEFT", 32, -6)
    r.name:SetWordWrap(false)
    r.sub = K.Text(r, "small", "muted")
    r.sub:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -2)
    -- (shortened with "...", the tooltip of the line shows them whole)
    r.name.mayCut, r.sub.mayCut, r.right.mayCut = true, true, true
    r.bar = K.Bar(r, 4)
    r.dots = K.Text(r, "small", "muted")
    r.dots:SetWordWrap(false)
    r.dots:SetText(string.rep(" .", 80))
    r.dots.mayCut = true          -- (filler, cut where the figure begins; see UI/LayoutCheck.lua)
    -- (a register line: the numeral of its book hanging in the margin, a red dot behind a name with something new)
    r.lead = K.Text(r, "section", "link", "LEFT")
    r.lead:SetWordWrap(false)
    r.newDot = UI.Circle(r, 6, { 1, 1, 1, 1 }, "ARTWORK", 2)
    -- (a link: the words in the gold of the links with a line under them, as every link of the book; no round
    -- button with an arrow, Bedienung-Plan U2.5, 11.12.)
    r.under = r:CreateTexture(nil, "ARTWORK")
    r.under:SetTexture(UI.WHITE)
    K.Thin(r.under)
    r.under:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -1)
    r.under:Hide()
    function r:PaintLink(hot)
        if not self.asLink then return end
        K.Recolor(self.name, hot and "title" or "link")
        local cr, cg, cb = UI.Tok(hot and "title" or "link")
        self.under:SetVertexColor(cr, cg, cb, hot and 0.9 or 0.45)
    end
    r:SetScript("OnEnter", function(self)
        if self.go and not self.asLink then self.hl:Show() K.HoverGold(self.name, true) end
        self:PaintLink(true)
        if self.link then
            UI.Kit.TipOwner(self, "ANCHOR_LEFT")
            pcall(GameTooltip.SetHyperlink, GameTooltip, self.link)
            GameTooltip:Show()
        elseif self.tip then
            local lines = {}
            for i = 2, #self.tip do lines[#lines + 1] = self.tip[i] end
            K.ShowTip(self, self.tip[1], lines, "ANCHOR_LEFT")
        else
            K.ShowFull(self, "ANCHOR_LEFT", self.name, self.sub, self.right)
        end
    end)
    r:SetScript("OnLeave", function(self) self.hl:Hide() K.HoverGold(self.name, false) self:PaintLink(false) GameTooltip:Hide() end)
    r:SetScript("OnClick", function(self) if self.go then self.go() end end)
    -- o = { name, sub, right, col, num, mark, markKey, icon, coords, frac, barCol, nameKey, subKey, wrap, go, tip, link }
    function r:Set(o, w)
        self:SetWidth(w)
        local col = o.col or { 0.5, 0.4, 0.3 }
        self.disc:SetVertexColor(col[1], col[2], col[3], (o.col or o.icon) and 1 or 0.35)
        -- indent: a line below another (the days of a chapter); bare: no disc, only the writing
        local ind = o.indent or 0
        self.disc:ClearAllPoints()
        self.disc:SetPoint("TOPLEFT", 4 + ind, -6)
        local plain = not (o.col or o.icon or o.num or o.mark)
        self.disc:SetShown(not o.bare and not plain and not o.icon)
        self.iframe:SetShown(not o.bare and o.icon ~= nil)
        if o.icon then self.iframe:SetVertexColor(col[1], col[2], col[3], o.col and 1 or 0.6) end
        self.dia:SetShown(not o.bare and plain)
        if plain then self.dia:SetVertexColor(UI.Tok("rubric")) end
        self.name:ClearAllPoints()
        -- (tight: a line of a register, as the contents, as tall as its writing; the disc and the room for it go)
        -- (snug: closer still, for large writing on a page that has to hold it all)
        self.name:SetPoint("TOPLEFT", (o.tight and 8 or 32) + ind, o.snug and -2 or o.tight and -3 or -6)
        -- lead: a numeral hanging left of the name, in the margin of indent (Liber "V" in the contents)
        self.lead:SetShown(o.lead ~= nil)
        if o.lead then
            K.Recolor(self.lead, o.nameKey or "link", "section")
            self.lead:SetText(o.lead)
            self.lead:ClearAllPoints()
            self.lead:SetPoint("BOTTOMLEFT", self.name, "BOTTOMLEFT", -ind, 0)
        end
        self.icon:SetShown(o.icon ~= nil)
        if o.icon then
            self.icon:SetTexture(o.icon)
            if o.coords then self.icon:SetTexCoord(o.coords[1], o.coords[2], o.coords[3], o.coords[4])
            else self.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
        end
        self.num:SetText(o.num and tostring(o.num) or "")
        self.rose:SetShown(o.seal and true or false)
        if o.seal then self.disc:SetVertexColor(UI.WAX_RED[1], UI.WAX_RED[2], UI.WAX_RED[3], 1) end
        self.mark:SetShown(o.mark ~= nil)
        if o.mark then self.mark:SetShape(o.mark) self.mark:SetColorKey(o.markKey or "pos") end
        self.right:SetText(o.right or "")
        local room = max(40, w - 32 - ind - (o.right and (self.right:GetStringWidth() + 12) or 6))
        self.name:SetWordWrap(o.wrap and true or false)
        self.name:SetWidth(room)
        self.sub:SetWidth(max(40, w - 38 - ind))
        self.sub:SetWordWrap(o.wrap and true or false)
        self.name:SetText(o.name or "?")
        K.Recolor(self.name, o.nameKey or "ink")
        self.sub:SetText(o.sub or "")
        K.Recolor(self.sub, o.subKey or "muted")
        self.sub:SetShown(o.sub ~= nil)
        self.go, self.tip, self.link = o.go, o.tip, o.link
        self.asLink = o.asLink and true or nil
        self.under:SetShown(self.asLink and true or false)
        if self.asLink then
            self.under:SetWidth(max(1, math.min(self.name:GetStringWidth() or 0, room)))
            self:PaintLink(false)
        end
        self.newDot:SetShown(o.new and true or false)
        if o.new then
            self.newDot:SetVertexColor(0.82, 0.29, 0.19)
            self.newDot:ClearAllPoints()
            self.newDot:SetPoint("LEFT", self.name, "LEFT", math.min(self.name:GetStringWidth() or 0, room) + 7, 0)
        end
        -- dots lead from a one line name to the figure on the right, as in an index
        local nameW = math.min(self.name:GetStringWidth() or 0, room)
        local dots = o.dots ~= false and (o.right or "") ~= "" and not o.wrap and nameW > 0
        self.dots:SetShown(dots)
        self.right:ClearAllPoints()
        if dots then
            -- the dots and the figure stand on the line of the name (both anchored to its foot: a second anchor at
            -- the middle of the figure pulled the figure above the dots, "Tag 4" in the landmarks, 8.12.)
            local left = (o.tight and 8 or 32) + ind
            local rw = self.right:GetStringWidth() or 0
            self.right:SetPoint("BOTTOMRIGHT", self.name, "BOTTOMLEFT", w - 6 - left, 0)
            self.dots:ClearAllPoints()
            self.dots:SetPoint("BOTTOMLEFT", self.name, "BOTTOMLEFT", nameW + 6, 1)
            self.dots:SetPoint("BOTTOMRIGHT", self.name, "BOTTOMLEFT", w - 6 - left - rw - 6, 1)
        else
            self.right:SetPoint("TOPRIGHT", -6, -7)
        end
        local h = 6 + self.name:GetStringHeight() + (o.sub and (2 + self.sub:GetStringHeight()) or 0)
        self.bar:SetShown(o.frac ~= nil)
        if o.frac then
            self.bar:ClearAllPoints()
            self.bar:SetPoint("TOPLEFT", self, "TOPLEFT", 32, -(h + 4))
            self.bar:SetWidth(max(20, w - 38))
            self.bar:SetValue(o.frac)
            self.bar:SetFill(nil, o.barCol or col)
            h = h + 8
        end
        if o.tight then h = max(18, o.snug and h - 2 or h) else h = max(32, h + 7) end
        self:SetHeight(h)
        return h
    end
    return r
end

-- the words of a sentence that agree with its figures: {k:one|many} (three forms where the language has them) becomes
-- the form for figure k of list; {k} stays for the figure itself (see rp:Say)
local function sayPlurals(template, list)
    local function num(k)
        local it = list[k]
        if not it then return 0 end
        return it.n or tonumber((tostring(it[1]):gsub("[^%d]", ""))) or 0
    end
    return (template:gsub("{(%d+):([^}]*)}", function(k, all)
        local forms = {}
        for w in (all .. "|"):gmatch("([^|]*)|") do forms[#forms + 1] = w end
        local n = num(tonumber(k))
        local plural = WFD.loc and WFD.loc.plural
        local i = (#forms >= 3 and plural) and plural(n) or (n == 1 and 1 or #forms)
        return forms[i] or forms[#forms]
    end))
end
-- the sentence as one string, the figures in gold (a line of a header, where nothing is clicked)
function UI.SayText(template, list)
    local r, g, b = UI.Tok("gold")
    local hex = format("|cff%02x%02x%02x", floor(r * 255 + 0.5), floor(g * 255 + 0.5), floor(b * 255 + 0.5))
    return (sayPlurals(template, list):gsub("{(%d+)}", function(k)
        local it = list[tonumber(k)]
        return it and (hex .. tostring(it[1]) .. "|r") or ""
    end))
end

-- a figure with the words after it, written as a part of a sentence (a click leads on, when it can)
local function makeFigure(parent)
    local t = CreateFrame("Button", nil, parent)
    t.value = K.Text(t, "strong", "ink")
    t.label = K.Text(t, "small", "muted")
    t:SetScript("OnEnter", function(self) if self.go then K.Recolor(self.label, "ink") end end)
    t:SetScript("OnLeave", function(self) K.Recolor(self.label, "soft") end)
    t:SetScript("OnClick", function(self) if self.go then self.go() end end)
    return t
end

-- an item, a crest or a portrait as a small framed icon
local function makeIcon(parent)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(32, 32)
    b.rim = b:CreateTexture(nil, "ARTWORK", nil, 0)
    b.rim:SetTexture(UI.WHITE)
    b.rim:SetAllPoints()
    b.tex = b:CreateTexture(nil, "ARTWORK", nil, 1)
    b.tex:SetPoint("TOPLEFT", 2, -2)
    b.tex:SetPoint("BOTTOMRIGHT", -2, 2)
    b.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b:SetScript("OnEnter", function(self)
        UI.Kit.TipOwner(self, "ANCHOR_LEFT")
        if self.link then pcall(GameTooltip.SetHyperlink, GameTooltip, self.link)
        elseif self.tip then GameTooltip:SetText(self.tip, 1, 0.86, 0.5) end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnClick", function(self)
        if self.link and IsModifiedClick and IsModifiedClick("CHATLINK") and ChatEdit_InsertLink then ChatEdit_InsertLink(self.link) end
    end)
    return b
end

-- a pressed find on a slip of paper (F6): a herb pressed flat in sepia under a strip of tape across its stem, or a
-- first find pasted in as a small picture with tape at two corners; its name below in ink
local PRESS_W, PRESS_H = 100, 118
-- (the slip is pasted paper: the same old cream and dark ink in every style, as the bookplate)
-- (the tape lighter than the slip and with a thin shadow, or on the cream paper it is not seen: play test 5.12.)
local SLIP, SLIP_INK, TAPE = { 0.86, 0.79, 0.63 }, { 0.23, 0.14, 0.07 }, { 0.98, 0.94, 0.80, 0.90 }
local TAPE_SHADOW = { 0.30, 0.19, 0.07, 0.45 }
local function makePressed(parent)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(PRESS_W, PRESS_H)
    b.shadow = b:CreateTexture(nil, "BACKGROUND", nil, 0)
    b.shadow:SetColorTexture(0, 0, 0, 0.28)
    b.shadow:SetPoint("TOPLEFT", 3, -4)
    b.shadow:SetPoint("BOTTOMRIGHT", 3, -4)
    b.paper = b:CreateTexture(nil, "BACKGROUND", nil, 1)
    b.paper:SetAllPoints()
    if b.paper:SetTexture("Interface\\AddOns\\" .. ADDON .. "\\Media\\foliant\\page_light", "REPEAT", "REPEAT") == false then
        b.paper:SetColorTexture(SLIP[1], SLIP[2], SLIP[3], 1)
    else
        b.paper:SetVertexColor(SLIP[1], SLIP[2], SLIP[3], 1)
    end
    -- yellowed towards its edges, as old paper is
    if UI.EdgeFade then
        for _, e in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do UI.EdgeFade(b, e, 12, { 0.45, 0.30, 0.12 }, 0.30, "BACKGROUND", 2) end
    end
    b.rim = b:CreateTexture(nil, "ARTWORK", nil, 0)
    b.rim:SetTexture(UI.WHITE)
    b.rim:SetSize(62, 62)
    b.rim:SetPoint("TOP", 0, -14)
    b.tex = b:CreateTexture(nil, "ARTWORK", nil, 1)
    b.tex:SetSize(58, 58)
    b.tex:SetPoint("CENTER", b.rim, "CENTER")
    -- the strips as on a painted memory (UI.Painting): the white texture tinted, on a layer of their own above the
    -- picture (a rotated colour texture is not drawn in this client)
    b.tapeLayer = CreateFrame("Frame", nil, b)
    b.tapeLayer:SetAllPoints(b)
    b.tapeLayer:SetFrameLevel(b:GetFrameLevel() + 8)
    b.tape, b.tapeShadow = {}, {}
    for i = 1, 2 do
        local sh = b.tapeLayer:CreateTexture(nil, "OVERLAY", nil, 2)
        sh:SetTexture(UI.WHITE)
        sh:SetVertexColor(TAPE_SHADOW[1], TAPE_SHADOW[2], TAPE_SHADOW[3], TAPE_SHADOW[4])
        local t = b.tapeLayer:CreateTexture(nil, "OVERLAY", nil, 3)
        t:SetTexture(UI.WHITE)
        t:SetVertexColor(TAPE[1], TAPE[2], TAPE[3], TAPE[4])
        t:SetSize(34, 11)
        t.shadow = sh
        b.tape[i], b.tapeShadow[i] = t, sh
    end
    -- the shadow follows its strip: one pixel lower and a little larger, turned as it is
    local function fitShadow(t)
        local sh = t.shadow
        sh:ClearAllPoints()
        sh:SetPoint("CENTER", t, "CENTER", 1, -1)
        sh:SetSize((t:GetWidth() or 34) + 2, (t:GetHeight() or 11) + 2)
        if sh.SetRotation and t.rot then sh:SetRotation(t.rot) end
        sh:SetShown(t:IsShown())
    end
    b.name = UI.Text(b, 10, { SLIP_INK[1], SLIP_INK[2], SLIP_INK[3], 1 }, "CENTER", UI.FONT, false)
    b.name:SetShadowOffset(0, 0)
    b.name:SetPoint("TOP", b.rim, "BOTTOM", 0, -6)
    b.name:SetWidth(PRESS_W - 10)
    b.name:SetJustifyV("TOP")
    if b.name.SetMaxLines then b.name:SetMaxLines(2) end
    b:SetScript("OnEnter", function(self)
        UI.Kit.TipOwner(self, "ANCHOR_RIGHT")
        if self.link then pcall(GameTooltip.SetHyperlink, GameTooltip, self.link)
        else GameTooltip:SetText(self.tip or "", 1, 0.86, 0.5) end
        if self.note then GameTooltip:AddLine(self.note, 0.7, 0.7, 0.7) end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- it = { icon, name, herb = true (pressed) or col = the colour of its quality, link, note }
    function b:Set(it)
        self.link, self.tip, self.note = it.link, it.name, it.note
        self.paper:SetTexCoord(0.3, 0.3 + PRESS_W / 512, 0.1, 0.1 + PRESS_H / 512)
        self.tex:SetTexture(it.icon)
        -- the name in two lines at most: smaller rather than cut inside a word (the tooltip has it whole)
        local font = UI.FONT
        local size = UI.FS and UI.FS(10) or 10
        local least = max(7, size - 3)
        self.name:SetFont(font, size, "")
        self.name:SetText(it.name or "")
        local function widest()
            local most = 0
            for word in (it.name or ""):gmatch("%S+") do
                self.name:SetText(word)
                most = max(most, self.name:GetStringWidth() or 0)
            end
            self.name:SetText(it.name or "")
            return most
        end
        while size > least and widest() > PRESS_W - 12 do
            size = size - 1
            self.name:SetFont(font, size, "")
        end
        local t1, t2 = self.tape[1], self.tape[2]
        t1:ClearAllPoints() t2:ClearAllPoints()
        if it.herb then
            -- pressed: no frame, the colours gone brown, flat and a little faded; one strip over the stem
            self.rim:Hide()
            self.tex:SetTexCoord(0.10, 0.90, 0.10, 0.90)
            self.tex:SetDesaturated(true)
            self.tex:SetVertexColor(0.70, 0.52, 0.28, 0.9)
            t1:SetPoint("CENTER", self.rim, "BOTTOM", 0, 8)
            t1.rot = 0.12
            if t1.SetRotation then t1:SetRotation(0.12) end
            t1:SetSize(38, 11)
            t2:Hide()
        else
            -- pasted in: a small picture with a border in the colour of its quality, held by two strips at its
            -- upper corners
            local c = it.col or { 0.55, 0.50, 0.42 }
            self.rim:Show()
            self.rim:SetVertexColor(c[1], c[2], c[3], 1)
            self.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            self.tex:SetDesaturated(false)
            self.tex:SetVertexColor(1, 1, 1, 1)
            -- (inside the corners of the picture, as on a painted memory: 7 in, 6 down, turned 0.62)
            t1:SetPoint("CENTER", self.rim, "TOPLEFT", 6, -5)
            t2:SetPoint("CENTER", self.rim, "TOPRIGHT", -6, -5)
            t1:SetSize(34, 11) t2:SetSize(34, 11)
            t1.rot, t2.rot = 0.62, -0.62
            if t1.SetRotation then t1:SetRotation(0.62) t2:SetRotation(-0.62) end
            t2:Show()
        end
        t1:Show()
        fitShadow(t1) fitShadow(t2)
    end
    return b
end

-- a word longer than the width w makes the writing of fs smaller, down to least times its size, rather than being
-- cut: the writing may break between words, never inside one
local function fitWords(t, text, w, least)
    local font, size, flags = t:GetFont()
    if not (font and size) then return end
    local function widest()
        local most = 0
        for word in (text or ""):gmatch("%S+") do
            t:SetText(word)
            most = max(most, (t.GetUnboundedStringWidth and t:GetUnboundedStringWidth()) or t:GetStringWidth() or 0)
        end
        return most
    end
    local floorSize = floor(size * least)
    while size > floorSize and widest() > w - 2 do
        size = size - 1
        t:SetFont(font, size, flags or "")
    end
end

function K.Report(parent)
    local rp = CreateFrame("Frame", nil, parent)
    rp.scroll = K.Scroll(rp)
    rp.scroll:SetPoint("TOPLEFT", 4, -4)
    rp.scroll:SetPoint("BOTTOMRIGHT", -4, 4)
    local area = rp.scroll.content
    rp.area = area
    local st = {
        title = stock(function(p) return K.Text(p, "title", "title") end),
        text = stock(function(p) return K.Text(p, "small", "soft") end),
        head = stock(function(p) return K.SectionHead(p, "") end),
        line = stock(makeLine),
        figure = stock(makeFigure),
        card = stock(function(p)
            local t = K.Box(p, "inset", "line", "Button")
            t.v = K.Text(t, "value", "gold", "CENTER")
            t.l = K.Text(t, "small", "soft", "CENTER")
            t.v:SetWordWrap(false)
            t.l:SetWordWrap(true)          -- (a caption of several words may take a second line)
            t:SetScript("OnEnter", function(self) if self.go then self:SetSurface("inset", "gold") end end)
            t:SetScript("OnLeave", function(self) self:SetSurface("inset", "line") end)
            t:SetScript("OnClick", function(self) if self.go then self.go() end end)
            return t
        end),
        icon = stock(makeIcon),
        pressed = stock(makePressed),
        bar = stock(function(p) return K.Bar(p, 6) end),
        bullet = stock(function(p)
            local f = CreateFrame("Frame", nil, p)
            f.dia = UI.Diamond(f, 5, { 1, 1, 1, 1 }, "ARTWORK", 1)
            f.dia:SetPoint("TOPLEFT", 2, -6)
            f.text = K.Text(f, "body", "ink")
            f.text:SetPoint("TOPLEFT", 14, 0)
            UI.Skin.Add(f, function(s) s.dia:SetVertexColor(UI.Tok("gold")) end)
            return f
        end),
        empty = stock(function(p) return K.Empty(p) end),
        chip = stock(function(p)
            local b = CreateFrame("Button", nil, p)
            b.text = K.Text(b, "small", "ink")
            b.text:SetPoint("CENTER", 0, 0)
            -- (a chip is a word in the margin: no box, under the mouse the ink of one that leads somewhere darkens)
            b:SetScript("OnEnter", function(s)
                if s.go then K.Recolor(s.text, "title") end
                if s.tip then K.ShowTip(s, s.tip[1], { select(2, unpack(s.tip)) }) end
            end)
            b:SetScript("OnLeave", function(s)
                K.Recolor(s.text, s.ink)
                GameTooltip:Hide()
            end)
            b:SetScript("OnClick", function(s) if s.go then s.go() end end)
            return b
        end),
        cap = stock(function(p)
            local t = K.Text(p, "display", "gold")
            t:SetShadowColor(0, 0, 0, 0.6)
            t:SetShadowOffset(1, -1)
            return t
        end),
        para = stock(function(p) return K.Text(p, "body", "ink") end),
        -- the frame of an initial (Media/foliant/initial: double rule, a flourish at each corner), in the red of
        -- the rubrics; the reading version keeps the letter plain
        capRule = stock(function(p)
            local f = CreateFrame("Frame", nil, p)
            f.l = {}
            for i = 1, 8 do f.l[i] = K.Fill(f, "red", "ARTWORK", 2) end
            function f:Frame(fr, size)
                self:ClearAllPoints()
                self:SetAllPoints(fr)
                self:Show()
                for k, inset in ipairs({ 0, 4 }) do
                    local th = k == 1 and 2 or 1
                    local a, b, c, d = self.l[k * 4 - 3], self.l[k * 4 - 2], self.l[k * 4 - 1], self.l[k * 4]
                    for _, t in ipairs({ a, b, c, d }) do t:ClearAllPoints() end
                    a:SetPoint("TOPLEFT", inset, -inset) a:SetPoint("TOPRIGHT", -inset, -inset) a:SetHeight(th)
                    b:SetPoint("BOTTOMLEFT", inset, inset) b:SetPoint("BOTTOMRIGHT", -inset, inset) b:SetHeight(th)
                    c:SetPoint("TOPLEFT", inset, -inset) c:SetPoint("BOTTOMLEFT", inset, inset) c:SetWidth(th)
                    d:SetPoint("TOPRIGHT", -inset, -inset) d:SetPoint("BOTTOMRIGHT", -inset, inset) d:SetWidth(th)
                end
            end
            return f
        end),
        capFrame = stock(function(p)
            local t = p:CreateTexture(nil, "ARTWORK", nil, 1)
            t:SetTexture("Interface\\AddOns\\" .. ADDON .. "\\Media\\foliant\\initial")
            UI.Skin.Add(t, function(tx) tx:SetVertexColor(UI.Tok("rubric")) end)
            return t
        end),
        divider = stock(function(p) return K.Divider(p) end),
        headpiece = stock(function(p) return K.Headpiece(p) end),
        bar2 = stock(function(p) return K.Fill(p, "gold", "ARTWORK", 1, 0.5) end),
        bprimary = stock(function(p) return K.Button(p, "", "primary") end),
        bghost = stock(function(p) return K.Button(p, "", "ghost") end),
        -- a wax seal in the colour of the faction, the crest pressed into it (Foliant, extra point 4)
        seal = stock(function(p)
            local f = CreateFrame("Frame", nil, p)
            f:SetSize(46, 46)
            f.shadow = UI.Circle(f, 46, { 0, 0, 0, 0.45 }, "BORDER", 0)
            f.shadow:SetPoint("CENTER", 2, -2)
            f.rim = UI.Circle(f, 46, { 1, 1, 1, 1 }, "ARTWORK", 0)
            f.rim:SetPoint("CENTER")
            f.wax = UI.Circle(f, 36, { 1, 1, 1, 1 }, "ARTWORK", 1)
            f.wax:SetPoint("CENTER")
            f.crest = f:CreateTexture(nil, "ARTWORK", nil, 2)
            f.crest:SetSize(48, 48)          -- (the logo of the timer has a wide empty margin)
            f.crest:SetPoint("CENTER")
            f.crest:SetDesaturated(true)
            return f
        end),
        flourish = stock(function(p)
            local f = CreateFrame("Frame", nil, p)
            f:SetSize(40, 12)
            f.d = {}
            for i = -1, 1 do
                local d = UI.Diamond(f, i == 0 and 7 or 4, { 1, 1, 1, 1 }, "ARTWORK", 1)
                d:SetPoint("CENTER", f, "CENTER", i * 14, 0)
                f.d[#f.d + 1] = d
            end
            UI.Skin.Add(f, function(s)
                for i, d in ipairs(s.d) do d:SetVertexColor(UI.Tok(i == 2 and "gold" or "muted")) end
            end)
            return f
        end),
    }
    local pictures = {}

    local function place(f, h)
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", area, "TOPLEFT", PAD, -rp.y)
        rp.y = rp.y + h
    end

    -- the places where a page of the report may begin (between two pieces, never inside one; not inside the head
    -- of the page, and not right after a heading: it stays with what it heads)
    local function mark(self, y)
        if self.head ~= "done" then return end
        -- (a heading takes along what follows it until some 64 px of it stand below: two lines, or one
        -- picture; not the piece after a picture)
        if self.keepUntil then
            if (y or self.y) < self.keepUntil then return end
            self.keepUntil = nil
        end
        self.marks[#self.marks + 1] = (y or self.y) - 2
    end
    rp.Mark = mark

    function rp:Width()
        local w = self.scroll:GetWidth()
        if not w or w < 60 then w = (self:GetWidth() or 0) - 8 end
        if not w or w < 60 then w = 300 end
        return w - 2 * PAD - 4          -- room for the scroll bar
    end

    -- (the width first: asking for it can make the game lay the window out at once, and a report that is
    -- written while it lays out would be written twice)
    function rp:Begin()
        self.busy = true
        local w = self:Width()
        for _, s in pairs(st) do s.n = 0 end
        for _, p in pairs(pictures) do p:Hide() end
        if self.modelBox then self.modelBox:Hide() end
        if self.inscription then self.inscription:Hide() end
        for _, f in pairs(self.pieces or {}) do f:Hide() end
        self.y = PAD
        self.w = w
        self.marks, self.keepUntil, self.sections, self.headList = {}, nil, {}, {}
        self.flourishAt, self.flourishEnd = nil, nil
        -- the head of the page, as in the old book: what stands first (a small word above, the title, one line
        -- below it) is centred, and the ornament closes it before the first other thing (see flushHead)
        self.head, self.headKicker = "open", nil
        return self.w
    end

    -- the ornament under the head of the page; anything written before a title ends the head without one
    local function flushHead(self)
        local h = self.head
        -- a small word above that got no title stays in line with what follows
        if h == "open" and self.headKicker then self.headKicker:SetJustifyH("LEFT") end
        self.headKicker = nil
        if h == "title" or h == "sub" then
            local d = st.divider:Take(area)
            d:SetWidth(math.min(240, self.w))
            d:ClearAllPoints()
            d:SetPoint("TOP", area, "TOPLEFT", PAD + self.w / 2, -self.y - 2)
            self.y = self.y + 9 + 16
        end
        self.head = "done"
    end

    -- role: "title" (the default) or "display" (the big letters of a day or a chapter)
    -- The first title of a report is the title of its page: large, centred, in the ink of the headings.
    -- (plain: no headpiece, where the page needs its room: the contents, play test 10.12.)
    function rp:Title(text, role, key, plain)
        local page = self.head == "open"
        if not page then flushHead(self) end
        -- the gilt headpiece over the title of the page and over a chapter (10.12.); a chapter stands centred under it
        local chapter = page or role == "display"
        if chapter and not plain then
            local o = st.headpiece:Take(area)
            o:ClearAllPoints()
            o:SetPoint("TOP", area, "TOPLEFT", PAD + self.w / 2, -self.y)
            o:Show()
            self.y = self.y + K.HEADPIECE_H
        end
        local t = st.title:Take(area)
        if page then
            K.Recolor(t, key or K.PageTitleKey(), "display")
            t:SetJustifyH("CENTER")
            self.head = "title"
            self.headKicker = nil
        else
            K.Recolor(t, key or "title", role or "title")
            t:SetJustifyH(chapter and "CENTER" or "LEFT")
        end
        t:SetWidth(self.w)
        -- a word longer than the page (a long name in big writing) makes the title smaller, down to six tenths
        fitWords(t, text, self.w, 0.6)
        t:SetText(text or "")
        place(t, t:GetStringHeight() + (page and 8 or 4))
        return t
    end

    -- a line of writing; role and key as for K.Text
    function rp:Text(text, key, role, gap)
        -- the one line right under the title of the page stands centred below it
        local sub = self.head == "title"
        if sub then self.head = "sub" else flushHead(self) end
        local t = st.text:Take(area)
        t:SetJustifyH(sub and "CENTER" or "LEFT")
        t.role = role or "small"
        K.Recolor(t, key or "soft", role or "small")
        t:SetWidth(self.w)
        -- (and a word longer than the page, a file name, makes the line a little smaller)
        fitWords(t, text, self.w, 0.75)
        t:SetText(text or "")
        place(t, t:GetStringHeight() + (gap or 8))
        return t
    end

    -- a bar with the figure beside it
    function rp:Progress(frac, text)
        local b = st.bar:Take(area)
        local t = st.text:Take(area)
        K.Recolor(t, "ink", "strong")
        t:SetWidth(0)
        t:SetText(text or "")
        local tw = t:GetStringWidth()
        b:SetWidth(max(20, self.w - tw - 10))
        b:SetValue(frac or 0)
        t:ClearAllPoints()
        t:SetPoint("TOPRIGHT", area, "TOPLEFT", PAD + self.w, -self.y + 4)
        place(b, K.TwoPages() and 20 or max(20, ceil(t:GetStringHeight()) + 2))
    end

    function rp:Head(text, right)
        self.y = self.y + 4
        local hd = st.head:Take(area)
        hd:Set(text, right)
        hd:SetWidth(self.w)
        -- (big writing: where the words would run into the figure they are set smaller; "Von meinen Charakteren
        -- gefangen" beside its number at 150 %, layoutcheck 22.12. and 27.12.)
        K.Recolor(hd.text, "rubric", "section")
        if (right or "") ~= "" then
            local room = self.w - 12 - hd.right:GetStringWidth() - 8 - 14
            local tw = hd.text:GetStringWidth() or 0
            if tw > room - 1 then
                local font, size = UI.TypeFont("section")
                local _, _, flags = hd.text:GetFont()
                K.ShrinkTo(hd.text, font, size, flags, floor(size * 0.65), room, tw)
            end
        end
        place(hd, 28)
    end

    function rp:Line(o)
        local r = st.line:Take(area)
        local h = r:Set(o, self.w + 8)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", area, "TOPLEFT", PAD - 4, -self.y)
        self.y = self.y + h
        return r
    end

    -- two short lines side by side (o as for Line); where one is too long for half the page, one below the other
    function rp:Pair(a, b)
        local w = self.w + 8
        local half = math.floor(w / 2)
        local top, ra, rb = self.y, st.line:Take(area), st.line:Take(area)
        local h = math.max(ra:Set(a, half), rb:Set(b, half))
        local function fits(r, o)
            local nw = (r.name.GetUnboundedStringWidth and r.name:GetUnboundedStringWidth()) or r.name:GetStringWidth() or 0
            return nw + 32 + (o.indent or 0) + 6 <= half
        end
        ra:ClearAllPoints()
        rb:ClearAllPoints()
        ra:SetPoint("TOPLEFT", area, "TOPLEFT", PAD - 4, -top)
        if fits(ra, a) and fits(rb, b) then
            rb:SetPoint("TOPLEFT", area, "TOPLEFT", PAD - 4 + half, -top)
            self.y = top + h
        else
            local ha = ra:Set(a, w)
            local hb = rb:Set(b, w)
            rb:SetPoint("TOPLEFT", area, "TOPLEFT", PAD - 4, -(top + ha))
            self.y = top + ha + hb
        end
        return ra, rb
    end

    -- The figures are written as a line of the text, not set in boxes (idea 3, 8.12.: grids of tiles
    -- looked like a form): "12 days, 34.5 kilometres, 210 kills and 17 quests." The figure in its colour, the
    -- caption in soft ink, a line breaks only between two figures; a figure that leads on brightens under the mouse.
    local function proseTiles(self, list)
        local n = #list
        local x, rowH = 0, 0
        for i, it in ipairs(list) do
            local t = st.figure:Take(area)
            t.value:SetText(tostring(it[1]))
            K.Recolor(t.value, it[4] or "gold", "strong")
            local sep = (i == n) and "." or ((i == n - 1) and (WFD.loc and WFD.loc.listAnd or " and ") or ",")
            t.label:SetText((it[2] and it[2] ~= "" and (" " .. it[2]) or "") .. sep)
            K.Recolor(t.label, "soft", "small")
            t.value:SetWidth(0)
            t.label:SetWidth(0)
            t.value:ClearAllPoints()
            t.value:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 0, 2)
            t.label:ClearAllPoints()
            t.label:SetPoint("BOTTOMLEFT", t.value, "BOTTOMRIGHT", 0, 1)
            t.go = it[3]
            local vw = (t.value.GetUnboundedStringWidth and t.value:GetUnboundedStringWidth()) or t.value:GetStringWidth()
            local lw = (t.label.GetUnboundedStringWidth and t.label:GetUnboundedStringWidth()) or t.label:GetStringWidth()
            local w = ceil(vw + lw + 1)
            local h = ceil(t.value:GetStringHeight() + 4)
            if x > 0 and x + 6 + w > self.w then
                self.y = self.y + rowH + 2
                mark(self)
                x, rowH = 0, 0
            end
            if w > self.w then
                -- a caption longer than the line: it wraps beside its figure
                t.label:SetWidth(max(40, self.w - vw - 2))
                w = self.w
                h = max(h, ceil(t.label:GetStringHeight() + 4))
            end
            t:SetSize(w, h)
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", area, "TOPLEFT", PAD + (x > 0 and x + 6 or 0), -self.y)
            x = (x > 0 and x + 6 or 0) + w
            rowH = max(rowH, h)
        end
        self.y = self.y + rowH + 10
        mark(self)
    end

    -- A sentence with the figures in it (idea 3, 8.12.: the captions of the tiles did not read as a sentence):
    -- template = a translated text where {k} stands for the k-th figure of list (in gold, a click leads on as in the
    -- tile) and {k:one|many} (or three forms where the language has them) is the word that agrees with figure k.
    -- A line breaks only between words.
    function rp:Say(template, list)
        local text = sayPlurals(template, list)
        -- words: plain ones, and a figure with what is written right after it ("12," "Tag 4.")
        local tokens = {}
        for chunk in text:gmatch("%S+") do
            local pos, first = 1, true
            while pos <= #chunk do
                local a, b, k = chunk:find("{(%d+)}", pos)
                if not a then
                    tokens[#tokens + 1] = { text = chunk:sub(pos), glue = not first }
                    break
                end
                if a > pos then
                    tokens[#tokens + 1] = { text = chunk:sub(pos, a - 1), glue = not first }
                    first = false
                end
                local c = chunk:find("{%d+}", b + 1)
                tokens[#tokens + 1] = { fig = list[tonumber(k)], text = chunk:sub(b + 1, (c or #chunk + 1) - 1), glue = not first }
                first = false
                pos = c or (#chunk + 1)
            end
        end
        if not self.measureSpace then
            self.measureSpace = K.Text(area, "body", "soft")
            self.measureSpace:Hide()
        end
        self.measureSpace:SetText("a a")
        local aa = self.measureSpace:GetStringWidth()
        self.measureSpace:SetText("aa")
        local space = max(3, aa - self.measureSpace:GetStringWidth())
        local x, rowH = 0, 0
        for _, tk in ipairs(tokens) do
            local t = st.figure:Take(area)
            local it = tk.fig
            local fig = it and tostring(it[1]) or ""
            -- (a figure ending in a full stop, "2 hrs 03 min.", takes no second one)
            if fig:sub(-1) == "." and (tk.text or ""):sub(1, 1) == "." then tk.text = tk.text:sub(2) end
            t.value:SetText(fig)
            K.Recolor(t.value, it and (it[4] or "gold") or "gold", "body")
            t.label:SetText(tk.text or "")
            K.Recolor(t.label, "soft", "body")
            t.value:SetWidth(0)
            t.label:SetWidth(0)
            t.value:ClearAllPoints()
            t.value:SetPoint("TOPLEFT", t, "TOPLEFT", 0, -2)
            t.go = it and it[3] or nil
            local vw = it and ((t.value.GetUnboundedStringWidth and t.value:GetUnboundedStringWidth()) or t.value:GetStringWidth()) or 0
            -- (put by the measured width of the figure: beside its right edge a gap opened, "Tag 4 ,", play test 8.12.)
            t.label:ClearAllPoints()
            t.label:SetPoint("TOPLEFT", t, "TOPLEFT", vw, -2)
            local lw = (t.label.GetUnboundedStringWidth and t.label:GetUnboundedStringWidth()) or t.label:GetStringWidth()
            local w = ceil(vw + lw)
            local h = ceil(max(t.value:GetStringHeight(), t.label:GetStringHeight()) + 4)
            local gap = (x > 0 and not tk.glue) and space or 0
            if x > 0 and not tk.glue and x + gap + w > self.w then
                self.y = self.y + rowH
                mark(self)
                x, rowH, gap = 0, 0, 0
            end
            t:SetSize(max(1, w), h)
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", area, "TOPLEFT", PAD + x + gap, -self.y)
            x = x + gap + w
            rowH = max(rowH, h)
        end
        self.y = self.y + rowH + 10
        mark(self)
    end

    -- figures: { { value, caption, go, key, n = number for the words that agree with it } }; say = a sentence for them
    -- (see rp:Say), without one they stand in a row, each with its caption
    -- (two to four figures of an entry stand on cards beside each other, wish of the new design 27.12.; where one of
    -- them is too long for its card, all of them are written as before)
    function rp:Cards(list)
        local n = #list
        if n < 2 or n > 4 then return false end
        local cw, high = floor((self.w - 8 * (n - 1)) / n), 0
        local function width(fs) return (fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth()) or fs:GetStringWidth() or 0 end
        local cards, fits = {}, true
        for i, it in ipairs(list) do
            local t = st.card:Take(area)
            cards[i] = t
            t.go = it[3]
            t:SetSurface("inset", "line")
            t.v:SetWidth(0)
            t.l:SetWidth(0)
            t.v:SetText(tostring(it[1]))
            K.Recolor(t.v, it[4] or "gold", "value")
            K.Recolor(t.l, "soft", "small")
            for word in tostring(it[2] or ""):gmatch("%S+") do
                t.l:SetText(word)
                if width(t.l) > cw - 10 then fits = false end
            end
            t.l:SetText("X")
            local line = t.l:GetStringHeight() or 12
            t.l:SetText(it[2] or "")
            t.l:SetWidth(cw - 8)
            if width(t.v) > cw - 10 or (t.l:GetStringHeight() or 0) > line * 2.5 then fits = false end
            high = max(high, ceil(t.v:GetStringHeight() + t.l:GetStringHeight() + 15))
        end
        if not fits then
            for _, t in ipairs(cards) do t:Hide() end
            return false
        end
        for i, t in ipairs(cards) do
            t:SetSize(cw, high)
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", area, "TOPLEFT", PAD + (i - 1) * (cw + 8), -self.y)
            t.v:ClearAllPoints()
            t.v:SetPoint("TOP", t, "TOP", 0, -6)
            t.l:ClearAllPoints()
            t.l:SetPoint("TOP", t.v, "BOTTOM", 0, -2)
        end
        self.y = self.y + high + 12
        mark(self)
        return true
    end

    function rp:Tiles(list, say)
        if self:Cards(list) then return end
        if say then return self:Say(say, list) end
        if #list > 0 then proseTiles(self, list) end
    end

    -- places and names, one per line with a small diamond
    function rp:Bullets(list)
        for i, text in ipairs(list) do
            -- (a page may begin between two points: a long list of honours left the rest of the right page empty
            -- and stood whole on fol. 2, layoutcheck 9.12.)
            if i > 1 then mark(self) end
            local f = st.bullet:Take(area)
            f.text:SetWidth(self.w - 14)
            f.text:SetText(text)
            local h = max(18, f.text:GetStringHeight() + 4)
            f:SetSize(self.w, h)
            place(f, h)
        end
    end

    -- small framed icons in rows: { { icon, col, link, tip } }
    function rp:Icons(list)
        local size, gap = 32, 6
        local per = max(1, floor((self.w + gap) / (size + gap)))
        for i, it in ipairs(list) do
            local b = st.icon:Take(area)
            local col = it[2] or { 0.5, 0.4, 0.3 }
            b.rim:SetVertexColor(col[1], col[2], col[3], 1)
            b.tex:SetTexture(it[1])
            b.link, b.tip = it[3], it[4]
            local c, r = (i - 1) % per, floor((i - 1) / per)
            -- (a page may begin between two rows: many finds need not wait for the next page as a whole)
            if c == 0 and r > 0 then mark(self, self.y + r * (size + gap)) end
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", area, "TOPLEFT", PAD + c * (size + gap), -(self.y + r * (size + gap)))
        end
        if #list > 0 then self.y = self.y + (floor((#list - 1) / per) + 1) * (size + gap) + 4 end
    end

    -- pressed finds and pasted pictures in a row, as many as the page is wide (see makePressed)
    function rp:Pressed(list)
        local gap = 14
        local per = max(1, floor((self.w + gap) / (PRESS_W + gap)))
        for i, it in ipairs(list) do
            local b = st.pressed:Take(area)
            b:Set(it)
            local c, r = (i - 1) % per, floor((i - 1) / per)
            if c == 0 and r > 0 then mark(self, self.y + r * (PRESS_H + gap)) end
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", area, "TOPLEFT", PAD + 4 + c * (PRESS_W + gap), -(self.y + r * (PRESS_H + gap)))
            b:Show()
        end
        if #list > 0 then self.y = self.y + (floor((#list - 1) / per) + 1) * (PRESS_H + gap) + 6 end
    end

    -- a painting of a moment (UI.Painting is built for one height: one per height, the width follows the page)
    -- (bare: no plaque with the moment's words, where the title above already says them: D2)
    function rp:Picture(ev, h, bare)
        local w = floor(self.w)
        h = h or 120
        local p = pictures[h]
        if not p then
            p = UI.Painting(area, w, h)
            pictures[h] = p
        end
        if p:GetWidth() ~= w then p:SetPaintWidth(w) end
        p:SetFrameLevel(area:GetFrameLevel() + 2)
        p:Show()
        p:Paint(ev)
        if p.plaque then p.plaque:SetShown(not bare) end
        place(p, h + 10)
    end

    -- the 3D portrait of a creature or a person (npcId; nil: "no portrait", and why below it), as wide as the report
    function rp:Model(npcId, h, why)
        h = h or 170
        if not self.modelBox then self.modelBox = UI.ModelBox(area, 200, h) end
        local m = self.modelBox
        -- (one broad sheet: taller, and no wider than the camera shows a whole creature)
        local w, y0 = floor(self.w), self.y
        if not K.TwoPages() then
            h = floor(h * 1.35)
            w = min(w, floor(h * 2.2))
        end
        m:SetSize(w, h)
        m.why:SetWidth(max(60, w - 40))
        m:SetFrameLevel(area:GetFrameLevel() + 2)
        m:Show()
        m:Show3D(npcId, why)
        place(m, h + 10)
        if w < floor(self.w) then
            m:ClearAllPoints()
            m:SetPoint("TOP", area, "TOPLEFT", PAD + self.w / 2, -y0)
        end
        self.modelShown = true
    end

    -- a drawing of the part's own, as wide as the report and h high (the shelf of the library): made once by
    -- make(parent) under key, then draw(frame, width) each time the report is written
    function rp:Piece(key, h, make, draw)
        flushHead(self)
        self.pieces = self.pieces or {}
        local f = self.pieces[key]
        if not f then
            f = make(area)
            self.pieces[key] = f
        end
        f:SetSize(floor(self.w), h)
        f:SetFrameLevel(area:GetFrameLevel() + 2)
        f:Show()
        -- (draw may give back the height it needs, at least h: a long title on two lines, rundgang 11.12.)
        local need = draw(f, floor(self.w))
        if type(need) == "number" and need > h then h = ceil(need) f:SetHeight(h) end
        place(f, h + 10)
        return f
    end

    -- one line to write on, centred (the inscription in memoriam): text now, onChange(text) as one writes
    function rp:Inscription(text, onChange, hint, maxLetters)
        flushHead(self)
        local e = self.inscription
        if not e then
            e = K.Edit(area, 200)
            e:SetJustifyH("CENTER")
            e.hint = K.Text(e, "body", "muted", "CENTER")
            e.hint:SetPoint("CENTER", 0, 1)
            local function showHint(s) s.hint:SetShown((s:GetText() or "") == "" and not s:HasFocus()) end
            e:HookScript("OnEditFocusGained", showHint)
            e:HookScript("OnEditFocusLost", showHint)
            e:SetScript("OnEscapePressed", function(s) s:ClearFocus() end)
            e:SetScript("OnEnterPressed", function(s) s:ClearFocus() end)
            e:SetScript("OnTextChanged", function(s, user)
                showHint(s)
                if user and s.onChange then s.onChange(s:GetText()) end
            end)
            e.showHint = showHint
            self.inscription = e
        end
        e.onChange = onChange
        e:SetMaxLetters(maxLetters or 120)
        e:SetSize(floor(self.w), 30)
        e:SetFrameLevel(area:GetFrameLevel() + 2)
        if not e:HasFocus() then e:SetText(text or "") end
        e.hint:SetText(hint or "")
        e.showHint(e)
        e:Show()
        place(e, 38)
        return e
    end

    function rp:Gap(n) self.y = self.y + (n or 12) end

    ------------------------------------------------------------------------
    -- Pieces for reading (the diary and the chronicle)
    ------------------------------------------------------------------------
    -- a small line in capitals above a title ("CHAPTER III")
    function rp:Kicker(text, key)
        -- above the title of the page it is centred (as "CHAPTER III" in the old book)
        local head = self.head == "open"
        if not head then flushHead(self) end
        local t = st.text:Take(area)
        t:SetJustifyH(head and "CENTER" or "LEFT")
        if head then self.headKicker = t end
        K.Recolor(t, key or "gold", "section")
        t:SetWidth(self.w)
        t:SetText(UI.Upper(text or ""))
        place(t, t:GetStringHeight() + 6)
        return t
    end

    -- words in a row that breaks where the room ends: { { text, key, tip, go } } (go: where a click leads)
    function rp:Chips(list)
        -- right under the title of the page they stand centred, row by row
        local centred = self.head == "title"
        if centred then self.head = "sub" else flushHead(self) end
        local x, rowH = 0, 0
        local row = {}
        local function centre()
            if centred and #row > 0 then
                local shift = math.floor((self.w - x + 14) / 2)
                for _, b in ipairs(row) do
                    b:ClearAllPoints()
                    b:SetPoint("TOPLEFT", area, "TOPLEFT", b.atX + math.max(0, shift), b.atY)
                end
            end
            row = {}
        end
        for _, it in ipairs(list) do
            local b = st.chip:Take(area)
            b.text:SetText(it[1])
            b.ink = it[2] or "link"
            K.Recolor(b.text, b.ink, "small")
            local bw, bh = b.text:GetStringWidth() + 4, b.text:GetStringHeight() + 4
            b:SetSize(bw, bh)
            if x > 0 and x + bw > self.w then
                centre()
                x, self.y, rowH = 0, self.y + rowH + 6, 0
            end
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", area, "TOPLEFT", PAD + x, -self.y)
            b.atX, b.atY = PAD + x, -self.y
            b.tip, b.go = it[3], it[4]
            row[#row + 1] = b
            x = x + bw + 14
            rowH = max(rowH, bh)
        end
        centre()
        if #list > 0 then self.y = self.y + rowH + 12 end
    end

    local pieces
    -- the words of a text: by spaces, or by characters for languages written without them
    local function words(text)
        local list = {}
        local sep = (WFD.loc and WFD.loc.sentenceSep == "") and "" or " "
        local pat = sep == "" and "[%z\1-\127\194-\244][\128-\191]*" or "%S+"
        for w in text:gmatch(pat) do list[#list + 1] = w end
        return list, sep
    end
    local measure = K.Text(rp, "body", "ink")
    measure:Hide()

    -- the text in pieces of two lines each, as the game breaks its lines (a word that would begin the third line
    -- begins the next piece); a short text, or one with colours or links in it, stays whole
    function pieces(text, width, spacing)
        if text == "" or text:find("|[cHT]") then return { text } end
        measure:SetSpacing(spacing)
        measure:SetWidth(width)
        measure:SetText("Ag")
        local lineH = measure:GetStringHeight()
        measure:SetText(text)
        if lineH <= 0 or measure:GetStringHeight() <= lineH * 4 + spacing * 3 + 1 then return { text } end
        local limit = lineH * 2 + spacing + 1
        local out = {}
        -- (a line break in the text begins a new piece anyway)
        for line in (text .. "\n"):gmatch("(.-)\n") do
            local list, sep = words(line)
            local cur = {}
            for _, w in ipairs(list) do
                cur[#cur + 1] = w
                measure:SetText(table.concat(cur, sep))
                if #cur > 1 and measure:GetStringHeight() > limit then
                    cur[#cur] = nil
                    out[#out + 1] = table.concat(cur, sep)
                    cur = { w }
                end
            end
            out[#out + 1] = table.concat(cur, sep)
        end
        return out
    end

    -- from here on the names in the paragraphs are links (links: UI.Search.NameLinks()), until rp:LinkNames(nil)
    function rp:LinkNames(links)
        self.linkNames = links
        if not links then return end
        self.links = links
        if self.linksOn then return end
        self.linksOn = true
        area:SetHyperlinksEnabled(true)
        local function number(link) return tonumber((link or ""):match("^addon:WoWForeverDiary:name:(%d+)")) end
        area:SetScript("OnHyperlinkClick", function(_, link)
            local n = number(link)
            GameTooltip:Hide()
            if n and self.links then self.links:Go(n) end
        end)
        area:SetScript("OnHyperlinkEnter", function(_, link)
            local n = number(link)
            local name = n and self.links and self.links.labels[n]
            if not name then return end
            -- (at the mouse: the text as a whole is its owner, beside the book it would stand far from the name)
            K.TipOwner(area, "ANCHOR_CURSOR")
            GameTooltip:SetOwner(area, "ANCHOR_CURSOR")
            GameTooltip:SetText(name, 1, 0.86, 0.5)
            GameTooltip:AddLine(L["Click to open."], 0.5, 0.8, 1, true)
            GameTooltip:Show()
        end)
        area:SetScript("OnHyperlinkLeave", function() GameTooltip:Hide() end)
    end
    -- gives the function that writes the links into the pieces of a text, one after the other (a name may go on in the
    -- next piece: both ends lead there)
    local function linker(links, text)
        if not links or not text or text == "" then return function(part) return part end end
        text = text:gsub("\n", " ")
        local spans, at = links:Find(text), 1
        if #spans == 0 then return function(part) return part end end
        local r, g, b = UI.Tok("link")
        local col = format("|cff%02x%02x%02x", floor(r * 255 + 0.5), floor(g * 255 + 0.5), floor(b * 255 + 0.5))
        return function(part)
            local s, e = text:find(part, at, true)
            if not s or part == "" then return part end
            at = e + 1
            local out, from = "", s
            for _, sp in ipairs(spans) do
                local x, y = max(sp[1], s), min(sp[2], e)
                if x <= y then
                    out = out .. text:sub(from, x - 1) .. col .. "|Haddon:WoWForeverDiary:name:" .. sp[3] .. "|h" .. text:sub(x, y) .. "|h|r"
                    from = y + 1
                end
            end
            return out .. text:sub(from, e)
        end
    end

    -- a paragraph of reading text; cap = true: an illuminated initial, the first two lines beside it
    function rp:Paragraph(text, key, cap, bar)
        local spacing = UI.LineGap()
        local dress = linker(self.linkNames, text)
        if cap then
            local list, sep = words(text)
            local letter = list[1] and list[1]:match("^[%z\1-\127\194-\244][\128-\191]*")
            if letter and (#letter > 1 or letter:find("%w")) then
                -- the initial reaches over three lines, as in old prints: a large letter in red inside the frame of
                -- Media/foliant/initial (the reading version: the letter alone, in the colour of the writing)
                local LINES = 4
                measure:SetSpacing(spacing)
                measure:SetWidth(self.w)
                measure:SetText("Ag")
                local lineH = measure:GetStringHeight()
                local framed = UI.THEME ~= "contrast"
                local box = floor(lineH * LINES + spacing * (LINES - 1) + 4)
                local c = st.cap:Take(area)
                K.Recolor(c, framed and "red" or key or "ink", "display")
                c:SetFont(UI.PlainHeads() and UI.FONT or UI.HEAD, max(20, floor(box * (framed and 0.72 or 0.8))), "")
                c:SetText(letter)
                local capW = (framed and box or c:GetStringWidth()) + 8
                local inner = self.w - capW
                measure:SetWidth(inner)
                local limit = lineH * LINES + spacing * (LINES - 1) + 2
                local first = { list[1]:sub(#letter + 1) }
                local n = 1
                for k = 2, #list do
                    first[#first + 1] = list[k]
                    measure:SetText(table.concat(first, sep))
                    if measure:GetStringHeight() > limit then first[#first] = nil break end
                    n = k
                end
                c:ClearAllPoints()
                if framed then
                    local fr = st.capFrame:Take(area)
                    fr:SetSize(box, box)
                    fr:ClearAllPoints()
                    fr:SetPoint("TOPLEFT", area, "TOPLEFT", PAD, -self.y + 1)
                    fr:Show()
                    -- (drawn small, the fine lines of the picture blur away: a double rule of real lines carries it)
                    local rl = st.capRule:Take(area)
                    rl:Frame(fr, box)
                    c:SetPoint("CENTER", fr, "CENTER", 0, 0)
                else
                    c:SetPoint("TOPLEFT", area, "TOPLEFT", PAD - 1, -self.y + 2)
                end
                local t = st.para:Take(area)
                K.Recolor(t, key or "ink", "body")
                t:SetSpacing(spacing)
                t:SetWidth(inner)
                t:SetText(dress((table.concat(first, sep):gsub("^ ", ""))))
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", area, "TOPLEFT", PAD + capW, -self.y)
                local capH = max(framed and box or (c:GetStringHeight() - 4), t:GetStringHeight())
                -- (for /wfd pages: what the initial measured)
                UI.lastInitial = { lineH = lineH, box = box, font = select(2, c:GetFont()), beside = t:GetStringHeight(),
                    frameH = framed and st.capFrame.list[st.capFrame.n] and st.capFrame.list[st.capFrame.n]:GetHeight() or 0 }
                if n >= #list then
                    self.y = self.y + capH + 10
                    return
                end
                self.y = self.y + max(t:GetStringHeight(), framed and box or 0, lineH * LINES + spacing * (LINES - 1)) + spacing
                text = table.concat(list, sep, n + 1)
            end
        end
        -- (a long paragraph is set in pieces of two lines: a page may end between its lines)
        local width = bar and (self.w - 12) or self.w
        local list = pieces(text or "", width, spacing)
        local t
        for i, part in ipairs(list) do
            if i > 1 then mark(self) end
            t = st.para:Take(area)
            K.Recolor(t, key or "ink", "body")
            t:SetSpacing(spacing)
            t:SetWidth(width)
            t:SetText(dress(part))
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", area, "TOPLEFT", PAD + (bar and 12 or 0), -self.y)
            local h = t:GetStringHeight()
            if bar then
                local b = st.bar2:Take(area)
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", area, "TOPLEFT", PAD, -self.y)
                b:SetSize(2, h)
            end
            self.y = self.y + h + (i < #list and spacing or 10)
        end
        return t
    end

    -- a button in the flow of the report
    function rp:Button(label, onClick, style)
        local b = st[style == "primary" and "bprimary" or "bghost"]:Take(area)
        b.style = (style == "primary" or style == "danger") and style or "ghost"          -- (used again: set each time)
        b:SetLabel(label)
        b.onClick = function() onClick() end
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", area, "TOPLEFT", PAD - (style == "primary" and 0 or 8), -self.y)
        self.y = self.y + b:GetHeight() + 8
        return b
    end

    -- a line that leads somewhere: name, a line below, where to go (go), what the click does (hint, a whole
    -- sentence). The same look in every report, so a link is always recognised.
    function rp:Link(name, sub, go, hint, icon)
        if not go then
            return self:Line({ name = name, sub = sub, icon = icon })
        end
        return self:Line({ name = name, sub = sub, icon = icon, bare = not icon, asLink = true, go = go,
            tip = hint and { name, { hint, 0.5, 0.8, 1 } } or nil })
    end

    -- the day a thing happened, as a link to that page of the diary
    function rp:DayLink(day, t, label)
        if not day then return end
        local go = UI.DayGo(day)
        local when = format(L["Day %d"], day) .. (t and (", " .. date(WFD.loc.date, t)) or "")
        if label then return self:Link(label, when, go, go and L["Click to read this day."]) end
        return self:Link(when, nil, go, go and L["Click to read this day."])
    end

    -- the head of an entry in a collection (Bedienung-Plan D1): where, at which level, on which day and when, in
    -- one line; under it the sentence of that day's story that names the entry, only where there is one (never one
    -- made up). o: { zone, t, day, level, terms = { words the sentence must hold } }
    function rp:EntryHead(o)
        local day = o.day or (o.t and WFD:DayIndex(o.t))
        local parts = {}
        if o.zone and o.zone ~= "" then parts[#parts + 1] = o.zone end
        local level = not o.noLevel and (o.level or (o.t and WFD.LevelAt and WFD:LevelAt(o.t)))
        if level and level > 0 then parts[#parts + 1] = format(L["Level %d"], level) end
        if day then parts[#parts + 1] = format(L["Day %d"], day) end
        if o.t then parts[#parts + 1] = date(WFD.loc.date, o.t) .. ", " .. date("%H:%M", o.t) end
        if #parts > 0 then self:Text(table.concat(parts, ", "), "muted", "small") end
        local said = day and UI.DaySentence(day, o.terms)
        if said then
            self:Gap(4)
            self:Text(L["From the diary"], "soft", "small")
            self:Text(WFD:Quote(said), "ink", "body")
        end
    end

    -- the way to the day itself, under an entry
    function rp:OpenDay(day)
        local go = day and UI.DayGo(day)
        if not go then return end
        return self:Link(format(L["Open day %d"], day), nil, go, L["Click to read this day."])
    end

    -- a few small diamonds in the middle: the end of an entry
    -- an empty place in the middle: a sign, what belongs here, how it fills, a button to start (see K.Empty)
    function rp:Empty(icon, title, hint, label, onClick)
        local f = st.empty:Take(area)
        f:Set(icon, title, hint, label, onClick)
        local h = f:Measure(self.w)
        f:ClearAllPoints()
        f:SetPoint("TOP", area, "TOPLEFT", PAD + self.w / 2, -self.y - 12)
        self.y = self.y + h + 24
        return f
    end

    function rp:Flourish()
        -- the flourish that ends the head of a page is its ornament
        if self.head == "title" or self.head == "sub" then flushHead(self) return end
        self.head = "done"
        local f = st.flourish:Take(area)
        f:ClearAllPoints()
        f:SetPoint("TOP", area, "TOPLEFT", PAD + self.w / 2, -self.y)
        f:Show()
        self.lastFlourish = f
        -- (where it closes the report it is no content of its own: see End)
        self.flourishAt = self.y
        self.y = self.y + 28
        self.flourishEnd = self.y
    end

    -- the end of a closed chapter: a seal instead of the flourish (it closes the report as the flourish does)
    local WAX = { Alliance = { 0.17, 0.27, 0.52 }, Horde = { 0.52, 0.11, 0.09 } }
    -- (it stands where the flourish stands and takes its place only when it fits whole on the last leaf: let into
    -- the foot it was cut in half, as content it took the last line onto a leaf of its own, play test 9.12.)
    function rp:Seal()
        local y = self.y
        -- (a flourish that only ends a head is no flourish of its own: then none from an earlier report is taken)
        self.lastFlourish = nil
        self:Flourish()
        local fl = self.lastFlourish
        local f = st.seal:Take(area)
        f:Hide()
        local w = WAX[UnitFactionGroup and UnitFactionGroup("player") or ""] or { 0.50, 0.12, 0.10 }
        f.rim:SetVertexColor(w[1] * 0.6, w[2] * 0.6, w[3] * 0.6, 1)
        f.wax:SetVertexColor(w[1], w[2], w[3], 1)
        local tex, coord = UI.FactionCrest()
        f.crest:SetTexture(tex)
        f.crest:SetTexCoord(unpack(coord))
        -- (the crest raised in the wax: lighter than the wax, it was lost as a dark blot, play test 9.12.)
        f.crest:SetVertexColor(math.min(1, w[1] * 2.6 + 0.25), math.min(1, w[2] * 2.6 + 0.25), math.min(1, w[3] * 2.6 + 0.25), 1)
        f:ClearAllPoints()
        f:SetPoint("TOP", area, "TOPLEFT", PAD + self.w / 2, -(y - 2))
        self.seal = { f = f, fl = fl, bottom = y + 46 }
    end

    function rp:End()
        for _, s in pairs(st) do s:Done() end
        local list, last = {}, -1e9
        table.sort(self.marks)
        -- the closing ornament and the margin after it are no content: no leaf begins before it, and it may reach
        -- into the foot of the last leaf (else a leaf of its own held only it and a "(continued)" head; play test
        -- 6.12., day 10)
        local tail = 0
        if self.flourishAt and self.flourishEnd == self.y then
            tail = self.y + PAD - self.flourishAt
            local keep = {}
            for _, y in ipairs(self.marks) do if y < self.flourishAt - 3 then keep[#keep + 1] = y end end
            self.marks = keep
        end
        self.flourishAt, self.flourishEnd = nil, nil
        -- a short section (a heading and about four lines) stays together on one page
        local secs = self.sections
        local function inShort(y)
            for i, top in ipairs(secs) do
                local bottom = secs[i + 1] or self.y
                -- (a mark stands 2 px above the piece it comes before: the one right before the next heading is the
                -- end of this section, not inside it; taken for inside, the breaks between short sections went and
                -- reward, days and people of a quest had to go to the next leaf together, play test 5.12.)
                if y > top + 1 and y < bottom - 4 and bottom - top <= 130 then return true end
            end
        end
        -- (and never a leaf that would end less than 30 px under the top of a heading, whatever kept the mark: the
        -- diary ended fol. 2 under "Tasks of the day" in some styles and sizes, layoutcheck 8.12. and 9.12.)
        local function underHead(y)
            for _, top in ipairs(secs) do
                if top < y - 1 and y - top < 30 then return true end
            end
        end
        for _, y in ipairs(self.marks) do
            if y - last > 1 and not inShort(y) and not underHead(y) then list[#list + 1] = y last = y end
        end
        self.scroll.breaks = list
        self.scroll.headTops = self.sections          -- (where headings begin, for K.PageAudit)
        self.scroll.contHeads = self.headList
        self.scroll.tail = tail
        -- the seal shows once the leaves are cut, if it fits whole on the last one
        local seal = self.seal
        self.seal = nil
        self.scroll.onCut = seal and function(sf, pages, H)
            local last = pages[#pages]
            local fits = last and seal.bottom - last[1] <= H
            seal.f:SetShown(fits and true or false)
            if seal.fl then seal.fl:SetShown(not fits) end
        end or nil
        self.scroll:SetContentHeight(self.y + PAD)
        self.busy = false
    end

    -- everything else ends the head of the page first (with its ornament under a title)
    for _, name in ipairs({ "Progress", "Head", "Line", "Pair", "Cards", "Tiles", "Bullets", "Icons", "Pressed", "Picture", "Model", "Paragraph",
        "Button", "Link", "DayLink", "Empty", "End" }) do
        local fn = rp[name]
        if fn then rp[name] = function(self, ...) flushHead(self) return fn(self, ...) end end
    end
    -- a page may begin before each piece (one piece may write others: only the outer one counts); a heading or
    -- a small title stays with what follows it
    local depth = 0
    for _, name in ipairs({ "Title", "Kicker", "Text", "Chips", "Progress", "Head", "Line", "Pair", "Tiles", "Bullets", "Icons",
        "Pressed", "Picture", "Model", "Paragraph", "Button", "Link", "DayLink", "Empty", "Flourish" }) do
        local fn = rp[name]
        local heads = name == "Head" or name == "Title" or name == "Kicker"
        rp[name] = function(self, ...)
            -- (heads: a line that heads what follows, the name of a book in the contents)
            local heads = heads or (name == "Line" and (...).heads)
            depth = depth + 1
            if depth == 1 then
                mark(self)
                if heads and self.head == "done" then self.sections[#self.sections + 1] = self.y end
                -- (a heading of a section: repeated as "... (continued)" at the head of a leaf that begins inside it)
                if name == "Head" then self.headList[#self.headList + 1] = { y = self.y, text = (...) } end
                if name == "Title" or name == "Kicker" then self.headList[#self.headList + 1] = { y = self.y } end
            end
            local ok, a, b = pcall(fn, self, ...)
            depth = depth - 1
            if not ok then error(a, 0) end
            -- (a heading takes the two pieces after it along to the next page: never alone at the foot of a page;
            -- 64 px, two lines of a list also under a short note: with 40 the keys of the help ended a leaf with
            -- heading, note and one line, 17.12.)
            if depth == 0 and heads and self.head == "done" then self.keepUntil = self.y + 64 end
            return a, b
        end
    end

    -- a leaf that begins inside a section carries its heading again, "Kept as keepsakes (continued)"
    local CONT = 24
    local function headAt(sf, y)
        local h
        for _, e in ipairs(sf.contHeads or {}) do
            if e.y < y - 1 then h = e
            else
                -- (a leaf that begins right before a heading begins that section: nothing is continued)
                if e.y <= y + 8 then return nil end
                break
            end
        end
        return h and h.text and h or nil
    end
    rp.scroll.reserveAt = function(y) return headAt(rp.scroll, y) and CONT or 0 end
    local prevScroll = rp.scroll.onScroll
    rp.scroll.onScroll = function(sf)
        if prevScroll then prevScroll(sf) end
        local h = (sf.pageOff or 0) > 0 and sf:IsShown() and not sf.blank and headAt(sf, sf:GetVerticalScroll() or 0)
        if not h then
            if sf.contHead then sf.contHead:Hide() end
            return
        end
        if not sf.contHead then sf.contHead = K.Text(sf.slot, "heading", "title") end
        local c = sf.contHead
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", sf.slot, "TOPLEFT", PAD, -2)
        c:SetPoint("RIGHT", sf.slot, "RIGHT", -PAD, 0)
        c:SetWordWrap(false)
        c:SetText(tostring(h.text) .. " " .. L["(continued)"])
        c:Show()
    end
    rp.scroll:HookScript("OnHide", function(sf) if sf.contHead then sf.contHead:Hide() end end)

    -- the report is written again when its width changes (fill: the function that writes it)
    rp.scroll.onResize = function()
        if rp.fill and rp:IsShown() and not rp.busy then
            local w = rp:Width()
            if not rp.w or math.abs(w - rp.w) > 1 then rp.fill() end
        end
    end
    return rp
end

------------------------------------------------------------------------
-- A view that is a report on the open book (records, the level timeline, the year book). With def.spread it is
-- written over both pages: fill writes the left page first, rp:Turn() goes on on the right one. When the book is too
-- narrow for two pages, both stand one below the other on one page, an ornament between them.
-- def = { key, label (English key), group, part, spread, fill = function(report, view) }
------------------------------------------------------------------------
function UI.ReportView(def)
    UI.PART_VIEW[def.part or def.key] = def.key
    UI.VIEW_PLACE[def.key] = { def.group, def.part or def.key }
    UI.PART_LABEL[def.part or def.key] = def.label
    UI:RegisterView({
        key = def.key,
        build = function(outer)
            local book, host = K.BookHost(outer)
            local v = { book = book }
            v.pages = { K.Report(host), K.Report(host) }
            -- the pen the view writes with: it writes on the page being written (v.cur)
            local pen = setmetatable({}, { __index = function(_, k)
                local fn = v.cur and v.cur[k]
                if type(fn) ~= "function" then return fn end
                return function(_, ...) return fn(v.cur, ...) end
            end })
            -- the right page begins: on the open book the other page, on one page an ornament between the two
            -- (flow: one page of the two runs over its leaf; then the report runs as one text over both pages, left
            -- fol. n, right n + 1, as the diary does, and the right part begins after an ornament: the left page alone
            -- went on on the next spread before, a scrap on it and the right page empty, 6.12.2026)
            rawset(pen, "Turn", function()
                if v.two and not v.flow then v.cur = v.pages[2] else v.cur:Flourish() end
            end)
            local function write(page)
                v.cur = page
                page:Begin()
                local ok, err = pcall(def.fill, pen, v)
                if not ok then WFD:Error("view " .. def.key, err) end
            end
            function v:Fill()
                local two = self.two
                self.flow = nil
                self.pages[1]:Begin()
                if two then self.pages[2]:Begin() end
                self.cur = self.pages[1]
                local ok, err = pcall(def.fill, pen, self)
                if not ok then WFD:Error("view " .. def.key, err) end
                self.pages[1]:End()
                if two then self.pages[2]:End() end
                if two and (self.pages[1].scroll:NumPages() > 1 or self.pages[2].scroll:NumPages() > 1) then
                    -- (the same text on both pages, each showing its leaves of it)
                    self.flow = true
                    write(self.pages[1])
                    self.pages[1]:End()
                    write(self.pages[2])
                    self.pages[2]:End()
                end
                self:ShowSpread(self.spread or 1)
            end
            for _, p in ipairs(v.pages) do
                p.fill = function() v:Fill() end
                p.scroll.turnsView = true          -- (the wheel turns both pages together)
            end
            -- leafing: a part too long for its page goes on on the same page of the next spread; the other page
            -- stays empty there when it has nothing more
            function v:NumSpreads()
                local n = self.pages[1].scroll:NumPages()
                if self.flow then return math.ceil(n / 2) end
                if self.two then n = max(n, self.pages[2].scroll:NumPages()) end
                return n
            end
            function v:ShowSpread(k)
                k = max(1, min(self:NumSpreads(), k or 1))
                self.spread = k
                if self.flow then
                    self.pages[1].scroll:PageTo(2 * k - 1)
                    self.pages[2].scroll:PageTo(2 * k, true)
                    return
                end
                self.pages[1].scroll:PageTo(k, true)
                if self.two then self.pages[2].scroll:PageTo(k, true) end
            end
            -- the next spread; past the last one the next record, where the part has one (def.step)
            function v:Turn(dir)
                local to = (self.spread or 1) + dir
                if to >= 1 and to <= self:NumSpreads() then self:ShowSpread(to) return true end
                if def.step and def.step[4](self, dir) then def.step[3](self, dir) return true end
                return false
            end
            function v:Folio() return tostring(self.spread or 1) end
            function v:Folios() return self:NumSpreads() end
            -- (the whole text, for the load test: the leaves of the left page, or of both in flow)
            function v:Leaves() return self.pages[1].scroll:NumPages() end
            -- def.step = { before label, after label, function(view, dir), function(view, dir) -> possible }: in the
            -- styles of the book an arrow at the foot of each page, as in the old book
            if def.step then
                v.cprev = K.CornerArrow(book, -1, L[def.step[1]], function() def.step[3](v, -1) end)
                v.cnext = K.CornerArrow(book, 1, L[def.step[2]], function() def.step[3](v, 1) end)
            end
            function v:PlaceArrows()
                if not self.cprev then return end
                K.PlaceCornerArrows(self.cprev, self.two and book.left or book, self.cnext, self.two and book.right or book)
                -- (a link that leads nowhere stays, dimmed, as everywhere in the book)
                self.cprev:Show()
                self.cnext:Show()
                self.cprev:SetEnabled(def.step[4](self, -1) and true or false)
                self.cnext:SetEnabled(def.step[4](self, 1) and true or false)
            end
            function v:Arrange()
                local W = host:GetWidth() or 0
                if W <= 0 then W = self.w or 0 end
                if W <= 0 then return end
                local two = K.TwoPages()
                local turned = two ~= self.two
                self.two = two
                local P1, P2 = self.pages[1], self.pages[2]
                P1:ClearAllPoints()
                P2:ClearAllPoints()
                if two then
                    local half = K.Fold(W)
                    book:Lay(half)
                    P1:SetPoint("TOPLEFT", host, "TOPLEFT", 12, 0)
                    P1:SetPoint("BOTTOMRIGHT", host, "BOTTOMLEFT", half - 12, 0)
                    P2:SetPoint("TOPLEFT", host, "TOPLEFT", half + 12, 0)
                    P2:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", -12, 0)
                    P2:Show()
                else
                    book:Lay(nil)
                    P1:SetPoint("TOPLEFT", host, "TOPLEFT", 12, 0)
                    P1:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", -12, 0)
                    P2:Hide()
                end
                -- one page or two: the report is written again for the other form
                if turned and self.shown then self:Fill() end
                self:PlaceArrows()
            end
            function v:Refresh() self:Arrange() self:Fill() end
            function v:Show(route)
                self.route = route
                self.shown = true
                self.spread = 1
                self:Refresh()
            end
            function v:Layout(w, h) self.w = w - K.BOOK_W self:Arrange() end
            UI.OnRestyle(function() if host:IsShown() then v:Refresh() end end)
            function v:Head()
                local g = UI.NAV_GROUP[def.group]
                return L[def.label], g and L[g.label], g and UI.GroupRoute(g)
            end
            return v
        end,
    })
end

-- the sentence of a day's story that holds one of the terms (as written: names keep their case), or nil
-- (the entry head of the collections; the story names bosses, rares, finds, places and levels by themselves)
function UI.DaySentence(day, terms)
    if not day or not terms or not WFD.C or not WFD.C.days or not WFD.C.days[day] then return nil end
    local story = UI.storyCache and UI.storyCache[day]
    if not story then
        local ok, s = pcall(WFD.Narrate, WFD, day)
        story = ok and s or nil
    end
    if type(story) ~= "string" or story == "" then return nil end
    story = story:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("\n+", " ")
    -- the ends of sentences marked with \1: a stop followed by a space ("0.5 km" is no end), and the full stops of
    -- the East Asian languages, which need no space after them (review 11.12.)
    story = story:gsub("([%.!%?])%s+", "%1\1"):gsub("。", "。\1"):gsub("！", "！\1"):gsub("？", "？\1")
    for sentence in (story .. "\1"):gmatch("([^\1]+)\1") do
        sentence = sentence:gsub("^%s+", "")
        for _, term in ipairs(terms) do
            local i, j
            if type(term) == "string" and #term >= 3 then i, j = sentence:find(term, 1, true) end
            -- (a number ends there: "Stufe 1" is not found in "Stufe 10")
            if i and not (term:find("%d$") and sentence:sub(j + 1, j + 1):find("%d")) then
                if #sentence > 240 then return nil end
                return sentence
            end
        end
    end
    return nil
end
