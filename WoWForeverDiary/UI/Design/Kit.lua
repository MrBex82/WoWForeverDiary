-- The parts the travel desk is built from: text, surfaces, buttons, switches, choices, bars, a scrolling area and
-- dialogs. Every part paints itself from the tokens (Tokens.lua) and repaints when the style changes.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local floor, max, min, pi = math.floor, math.max, math.min, math.pi
local BT = BackdropTemplateMixin and "BackdropTemplate" or nil
local WHITE = UI.WHITE
local Tok = UI.Tok
local Skin = UI.Skin

local K = {}
UI.Kit = K

------------------------------------------------------------------------
-- Text and plain colour
------------------------------------------------------------------------
local function paintText(fs)
    local font, size = UI.TypeFont(fs.role)
    if fs:SetFont(font, size, "") == false then fs:SetFont(UI.FONT, size, "") end
    local r, g, b, a = Tok(fs.colorKey)
    fs:SetTextColor(r, g, b, a)
    -- light writing gets a soft shadow so it stands off the background; dark writing stays crisp
    if UI.IsBold() then
        UI.Embolden(fs)
    elseif 0.30 * r + 0.59 * g + 0.11 * b > 0.45 then
        fs:SetShadowColor(0, 0, 0, 0.6)
        fs:SetShadowOffset(1, -1)
    else
        fs:SetShadowOffset(0, 0)
    end
    if fs.onPaint then fs.onPaint(fs) end
end

-- role: display, title, heading, section, value, strong, body, small (UI.TYPE); key: a colour token
function K.Text(parent, role, key, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs.role, fs.colorKey = role or "body", key or "ink"
    fs:SetJustifyH(justify or "LEFT")
    UI.FollowBold(fs)
    Skin.Add(fs, paintText)
    return fs
end

-- a text changes its colour or its role (and keeps it through the next change of style)
function K.Recolor(fs, key, role)
    -- (a name lit up under the mouse stays lit; what it was given meanwhile is its colour after, K.HoverGold)
    if fs.goldOn and key and key ~= "gold" then fs.restKey, key = key, "gold" end
    fs.colorKey = key or fs.colorKey
    fs.role = role or fs.role
    paintText(fs)
end

-- A fine line (under a link, under the chosen word): never lower than one point of the screen. In a book made smaller
-- one unit is less than a point (0.85 at 85 %), and the line went where it fell between two of them ("See also" and
-- chosen words without their line, play test 22.12.). Set again when the book changes its size (K.ThinAll).
local thin = setmetatable({}, { __mode = "k" })
function K.Thin(tex, units)
    units = units or thin[tex] or 1
    thin[tex] = units
    local _, high = 0, 0
    if GetPhysicalScreenSize then _, high = GetPhysicalScreenSize() end
    local point = (high or 0) > 0 and (tex:GetEffectiveScale() or 1) * high / 768 or 1
    tex:SetHeight(point > 0 and point < 1 and units / point or units)
end
function K.ThinAll() for tex, units in pairs(thin) do K.Thin(tex, units) end end

function K.Fill(parent, key, layer, sub, mul)
    local t = parent:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0)
    t:SetTexture(WHITE)
    t.colorKey, t.mul = key, mul
    Skin.Add(t, function(tx) tx:SetVertexColor(Tok(tx.colorKey, tx.mul)) end)
    return t
end

function K.Repaint(obj)
    local paint = Skin.list[obj]
    if paint then paint(obj) end
end

-- a thin rule
function K.Rule(parent, key)
    local t = K.Fill(parent, key or "line", "ARTWORK", 1)
    t:SetHeight(1)
    return t
end

------------------------------------------------------------------------
-- Surfaces
------------------------------------------------------------------------
local function paintBox(f)
    if not f.SetBackdrop then return end
    if not f.hasBackdrop then
        f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1, insets = { left = 0, right = 0, top = 0, bottom = 0 } })
        f.hasBackdrop = true
    end
    if f.bgKey then f:SetBackdropColor(Tok(f.bgKey, f.bgMul)) else f:SetBackdropColor(0, 0, 0, 0) end
    if f.borderKey then f:SetBackdropBorderColor(Tok(f.borderKey)) else f:SetBackdropBorderColor(0, 0, 0, 0) end
end

-- a flat surface with a fine edge: bg and border are tokens (nil = none)
function K.Box(parent, bg, border, kind)
    local f = CreateFrame(kind or "Frame", nil, parent, BT)
    f.bgKey, f.borderKey = bg, border
    function f:SetSurface(b, e, mul)
        self.bgKey, self.borderKey, self.bgMul = b, e, mul
        paintBox(self)
    end
    Skin.Add(f, paintBox)
    return f
end

-- The chosen line of a list: a fine gold rule at its left edge, as the thumb index of the settings; under the
-- mouse a line only takes a light tint (K.HoverTint), so the chosen one and the one under the mouse never look alike
-- (Bedienung-Plan U2.4, 11.12.)
function K.ChosenMark(f, on)
    if on and not f.chosenMark then
        f.chosenMark = f:CreateTexture(nil, "OVERLAY", nil, 5)
        f.chosenMark:SetWidth(3)
        f.chosenMark:SetPoint("TOPLEFT", 0, -5)
        f.chosenMark:SetPoint("BOTTOMLEFT", 0, 5)
        f.chosenTint = f:CreateTexture(nil, "BACKGROUND", nil, 1)
        f.chosenTint:SetPoint("TOPLEFT", 0, -1)
        f.chosenTint:SetPoint("BOTTOMRIGHT", 0, 1)
    end
    if f.chosenMark then
        f.chosenMark:SetShown(on and true or false)
        f.chosenTint:SetShown(on and true or false)
        if on then
            f.chosenMark:SetColorTexture(Tok("gold"))
            f.chosenTint:SetColorTexture(Tok("gold", 0.10))
        end
    end
end
function K.HoverTint(f, on) f:SetSurface(on and "hover" or nil, nil, on and 0.5 or nil) end
-- What can be clicked shows it under the mouse: a line of a list or the contents lights its name in the gold of the
-- links (Bedienung-Plan U2.3, 11.12.; links themselves are gold all the time)
function K.HoverGold(fs, on)
    if not fs then return end
    -- (a name that is no text of the kit, as on the cards of an album: only its colour changes. Recolored it took the
    -- font and size of the reading text and stayed dark on the dark card in Parchment, 27.12.)
    if not fs.colorKey then
        if on and not fs.restCol then
            fs.restCol = { fs:GetTextColor() }
            fs:SetTextColor(UI.Tok("railGold"))
        elseif not on and fs.restCol then
            fs:SetTextColor(unpack(fs.restCol))
            fs.restCol = nil
        end
        return
    end
    if on and not fs.goldOn then
        fs.restKey = fs.colorKey
        -- (the gold of the links, not the light "title": that one lay too near the ink, 11.12.)
        K.Recolor(fs, "gold")
        fs.goldOn = true
    elseif not on and fs.goldOn then
        fs.goldOn = nil
        K.Recolor(fs, fs.restKey or "ink")
    end
end

-- a card on the desk: its own surface with a soft sheen, a fine gold edge and gold corner pieces
function K.Card(parent)
    local c = K.Box(parent, nil, "line")
    K.Material(c, "card")
    K.Corners(c, 5, 6)
    return c
end

------------------------------------------------------------------------
-- Small drawn signs: arrows, a cross, a tick, plus and minus (made of rotated bars, in every style)
------------------------------------------------------------------------
local R45 = pi / 4
local SHAPES = {
    -- { centre x, centre y, length, angle } in units of the size
    close = { { 0, 0, 0.78, R45 }, { 0, 0, 0.78, -R45 } },
    left = { { 0, 0.16, 0.46, R45 }, { 0, -0.16, 0.46, -R45 } },
    right = { { 0, 0.16, 0.46, -R45 }, { 0, -0.16, 0.46, R45 } },
    down = { { -0.16, 0, 0.46, -R45 }, { 0.16, 0, 0.46, R45 } },
    up = { { -0.16, 0, 0.46, R45 }, { 0.16, 0, 0.46, -R45 } },
    check = { { -0.22, -0.08, 0.36, -R45 }, { 0.12, 0.02, 0.62, R45 } },
    plus = { { 0, 0, 0.7, 0 }, { 0, 0, 0.7, pi / 2 } },
    minus = { { 0, 0, 0.7, 0 } },
    menu = { { 0, 0.24, 0.7, 0 }, { 0, 0, 0.7, 0 }, { 0, -0.24, 0.7, 0 } },
    -- a ribbon of a bookmark: two sides, the top, and the notch at its foot
    mark = { { -0.2, 0.06, 0.72, pi / 2 }, { 0.2, 0.06, 0.72, pi / 2 }, { 0, 0.42, 0.42, 0 },
        { -0.1, -0.36, 0.3, R45 }, { 0.1, -0.36, 0.3, -R45 } },
}

function K.Glyph(parent, shape, size, key)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(size, size)
    f.colorKey = key or "soft"
    f.bars = {}
    function f:SetShape(name)
        for _, b in ipairs(self.bars) do b:Hide() end
        for i, s in ipairs(SHAPES[name] or SHAPES.close) do
            local b = self.bars[i]
            if not b then
                b = self:CreateTexture(nil, "OVERLAY")
                b:SetTexture(WHITE)
                self.bars[i] = b
            end
            b:SetSize(max(2, s[3] * size), 2)
            b:ClearAllPoints()
            b:SetPoint("CENTER", self, "CENTER", s[1] * size, s[2] * size)
            if b.SetRotation then b:SetRotation(s[4]) end
            b:SetVertexColor(Tok(self.colorKey))
            b:Show()
        end
    end
    function f:SetColorKey(k)
        self.colorKey = k
        for _, b in ipairs(self.bars) do b:SetVertexColor(Tok(k)) end
    end
    f:SetShape(shape)
    Skin.Add(f, function(g) g:SetColorKey(g.colorKey) end)
    return f
end

------------------------------------------------------------------------
-- Tooltips: always the game's own, with a title and lines
------------------------------------------------------------------------
-- the owner of a tooltip: beside the book where the owner lies on its pages (UI.TipBeside), else as asked
-- The game's comparison with the gear worn (ShoppingTooltip1/2) stays away from tooltips out of the book, unless the
-- compare key (Shift) is held: with "always compare items" on it lay over the open page, and a find of long ago
-- compared with today's gear tells nothing (11.12.; the setting of the game itself is left as it is)
local tipInBook, compareHooked = false, false
local function hookCompare()
    if compareHooked then return end
    compareHooked = true
    local function keepAway(self)
        if tipInBook and not (IsModifiedClick and IsModifiedClick("COMPAREITEMS")) then self:Hide() end
    end
    for _, t in ipairs({ ShoppingTooltip1, ShoppingTooltip2 }) do
        if t and t.HookScript then t:HookScript("OnShow", keepAway) end
    end
    GameTooltip:HookScript("OnHide", function() tipInBook = false end)
end

function K.TipOwner(owner, anchor, x, y)
    hookCompare()
    if not (UI.TipBeside and UI.TipBeside(owner)) then
        GameTooltip:SetOwner(owner, anchor or "ANCHOR_BOTTOM", x, y)
    end
    tipInBook = UI.InBook and UI.InBook(owner) or false
end

function K.ShowTip(owner, title, lines, anchor)
    K.TipOwner(owner, anchor or "ANCHOR_BOTTOM")
    GameTooltip:SetText(title or "", 1, 0.86, 0.5)
    for _, l in ipairs(lines or {}) do
        if type(l) == "table" then
            GameTooltip:AddLine(l[1], l[2] or 0.9, l[3] or 0.9, l[4] or 0.9, true)
        else
            GameTooltip:AddLine(l, 0.9, 0.9, 0.9, true)
        end
    end
    GameTooltip:Show()
end

-- When one of the texts of a row is cut short (it ends in "..."), the whole row is shown as a tooltip: the first
-- text as its title, the others below. Returns true when a tooltip was shown.
function K.ShowFull(owner, anchor, ...)
    local texts, cut = {}, false
    for i = 1, select("#", ...) do
        local fs = select(i, ...)
        if fs and fs:IsShown() then
            local t = fs:GetText()
            if t and t ~= "" then
                texts[#texts + 1] = t
                if fs:IsTruncated() then cut = true end
            end
        end
    end
    if not cut then return false end
    K.ShowTip(owner, texts[1], { unpack(texts, 2) }, anchor)
    return true
end

-- frame shows a tooltip while the mouse is on it (title and lines may be functions)
function K.Tip(frame, title, lines, anchor)
    frame:HookScript("OnEnter", function(self)
        local t = type(title) == "function" and title() or title
        if not t then return end
        K.ShowTip(self, t, type(lines) == "function" and lines() or lines, anchor)
    end)
    frame:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

------------------------------------------------------------------------
-- Buttons
------------------------------------------------------------------------
-- A button is a word in ink with a line under it, never a box. The style says what it is for: "danger" destroys
-- something and is written in red; "tab" and "tabOn" are the words of a register, only the chosen one underlined;
-- every other one ("primary", "secondary", "ghost") is a link, always underlined (a link that looks like the writing
-- around it is not seen as one), the line darker under the mouse
local LINK = { text = "link", hoverText = "title", link = true }
local BUTTON = {
    danger = { text = "danger", hoverText = "title", link = true },
    tab = { text = "link", hoverText = "title" },
    tabOn = { text = "title" },
}

-- a pressed button: what it carries moves down by a pixel while the mouse button is held
local function nudge(region, on)
    if not region or (region.nudged and true or false) == on then return end
    region.nudged = on or nil
    local pts = {}
    for i = 1, region:GetNumPoints() do pts[i] = { region:GetPoint(i) } end
    region:ClearAllPoints()
    for _, p in ipairs(pts) do region:SetPoint(p[1], p[2], p[3], p[4] or 0, (p[5] or 0) + (on and -1 or 1)) end
end

-- the mouse button goes down and up on a button of the kit (paint repaints it)
local function pressable(b, paint, ...)
    local carried = { ... }
    local function set(self, on)
        on = on and self:IsEnabled() and true or nil
        if self.pressed == on then return end
        self.pressed = on
        for _, key in ipairs(carried) do nudge(self[key], on and true or false) end
        paint(self)
    end
    b:HookScript("OnMouseDown", function(self, button) if button == "LeftButton" then set(self, true) end end)
    b:HookScript("OnMouseUp", function(self) set(self, false) end)
    b:HookScript("OnHide", function(self) set(self, false) end)
    b:HookScript("OnDisable", function(self) set(self, false) end)
end

local function paintButton(b)
    local st = BUTTON[b.style] or LINK
    local on = b:IsEnabled()
    local hot = b.hover and on
    -- (one that cannot be used: only muted writing, without its line)
    b.label.colorKey = not on and "muted" or (hot and st.hoverText or st.text)
    paintText(b.label)
    if b.glyph then b.glyph:SetColorKey(b.label.colorKey) end
    b:SetAlpha(on and 1 or 0.8)
    -- (the one thing to do next on a page stands in a box, every other way is a word with its line)
    local boxed = b.style == "primary"
    if boxed then
        b.bgKey, b.bgMul = "gold", hot and 0.24 or 0.12
        b.borderKey = hot and "gold" or "edge"
        paintBox(b)
    elseif b.hasBackdrop then
        b.bgKey, b.borderKey = nil, nil
        paintBox(b)
    end
    if on and boxed then
        if b.under then b.under:Hide() end
    elseif on then
        -- the line under a tab: under the chosen one always, under another while the mouse is on it
        if not b.under then
            b.under = b:CreateTexture(nil, "ARTWORK", nil, 2)
            b.under:SetTexture(WHITE)
        end
        -- (strong contrast: thick lines)
        K.Thin(b.under, UI.THEME == "contrast" and 2 or 1)
        b.under:ClearAllPoints()
        b.under:SetPoint("TOPLEFT", b.label, "BOTTOMLEFT", 0, -3)
        b.under:SetPoint("TOPRIGHT", b.label, "BOTTOMRIGHT", 0, -3)
        local r, g, bl = Tok(st.link and st.text or b.style == "tabOn" and "title" or "link")
        b.under:SetVertexColor(r, g, bl, (st.link and not hot) and 0.45 or 0.9)
        b.under:SetShown(st.link or b.style == "tabOn" or hot or false)
    elseif b.under then
        b.under:Hide()
    end
    -- the width follows the label (it changes with the size of the writing and the language)
    -- (a word without a box needs little room, but one with an arrow keeps the room of a button for it)
    if not b.fixedW then
        b:SetWidth(floor(b.label:GetStringWidth() + (b.glyph and 46 or boxed and 28 or 14) + 0.5))
    end
    local _, size = UI.TypeFont("strong")
    b:SetHeight(max(b.minH or 30, size + 16))
end

function K.Button(parent, text, style, onClick, width)
    local b = CreateFrame("Button", nil, parent, BT)
    b.style = style or "secondary"
    b.fixedW = width
    if width then b:SetWidth(width) end
    b.label = b:CreateFontString(nil, "OVERLAY")
    b.label.role, b.label.colorKey = "strong", "ink"
    paintText(b.label)          -- a font first: the game refuses text on a string without one
    b.label:SetPoint("CENTER", 0, 0)
    b.label:SetText(text or "")
    b:SetScript("OnEnter", function(self) self.hover = true paintButton(self) end)
    b:SetScript("OnLeave", function(self) self.hover = nil paintButton(self) end)
    b:SetScript("OnEnable", paintButton)
    b:SetScript("OnDisable", paintButton)
    b:SetScript("OnClick", function(self, ...) if self.onClick then self.onClick(self, ...) end end)
    b.onClick = onClick
    function b:SetLabel(t)
        self.label:SetText(t or "")
        paintButton(self)
    end
    pressable(b, paintButton, "label", "glyph")
    -- a small arrow behind the label (a choice that opens a list; a link that leads on needs none, its line says it)
    function b:AddArrow(shape)
        self.glyph = K.Glyph(self, shape or "down", 12, "soft")
        self.glyph:SetPoint("RIGHT", -10, 0)
        self.label:ClearAllPoints()
        self.label:SetPoint("LEFT", 12, 0)
        self.label:SetPoint("RIGHT", -26, 0)
        self.label:SetJustifyH("LEFT")
        paintButton(self)
    end
    Skin.Add(b, paintButton)
    return b
end

-- a square button with a drawn sign (glyph = a shape of K.Glyph), an icon ("icon:<path>") or a letter ("text:?")
function K.IconButton(parent, glyph, tip, onClick, size)
    size = size or 30
    local b = CreateFrame("Button", nil, parent, BT)
    b:SetSize(size, size)
    b.bgKey, b.borderKey = "inset", "line"
    if glyph:find("^icon:") then
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetSize(size - 10, size - 10)
        b.icon:SetPoint("CENTER")
        b.icon:SetTexture(glyph:sub(6))
        b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    elseif glyph:find("^text:") then
        b.letter = K.Text(b, "heading", "soft", "CENTER")
        b.letter:SetPoint("CENTER", 0, 0)
        b.letter:SetText(glyph:sub(6))
    else
        b.glyph = K.Glyph(b, glyph, size * 0.5, "soft")
        b.glyph:SetPoint("CENTER")
    end
    local function paint(self)
        local on = self:IsEnabled()
        local hot = self.hover and on
        local down = self.pressed and on
        local lit = hot or down
        -- pressed: sunk into the desk with a gold edge; not usable: no surface, a muted sign
        self.bgKey = down and "inset" or (lit and "hover" or (self.flat and nil or (on and "inset" or nil)))
        self.borderKey = lit and "gold" or ((self.flat or not on) and nil or "line")
        paintBox(self)
        local k = not on and "muted" or (lit and "title" or "soft")
        if self.glyph then self.glyph:SetColorKey(k) end
        if self.letter then K.Recolor(self.letter, k) end
        if self.icon then self.icon:SetDesaturated(not on) end
        self:SetAlpha(on and 1 or 0.55)
    end
    b.Paint = paint
    function b:SetFlat(on) self.flat = on paint(self) end
    b:SetScript("OnEnter", function(self) self.hover = true paint(self) end)
    b:SetScript("OnLeave", function(self) self.hover = nil paint(self) end)
    b:SetScript("OnEnable", paint)
    b:SetScript("OnDisable", paint)
    b:SetScript("OnClick", function(self, ...) if onClick then onClick(self, ...) end end)
    pressable(b, paint, "glyph", "icon", "letter")
    if tip then K.Tip(b, tip[1], { unpack(tip, 2) }) end
    Skin.Add(b, paint)
    return b
end

------------------------------------------------------------------------
-- Switches and choices
------------------------------------------------------------------------
-- the slide of a switch: a track with round ends and a knob, to the right and gold while it is on
function K.Slide(parent)
    local b = CreateFrame("Frame", nil, parent)
    b:EnableMouse(false)
    b:SetSize(36, 18)
    b.l = UI.Circle(b, 18, { 1, 1, 1, 1 }, "ARTWORK", 0)
    b.l:SetPoint("LEFT")
    b.r = UI.Circle(b, 18, { 1, 1, 1, 1 }, "ARTWORK", 0)
    b.r:SetPoint("RIGHT")
    b.m = b:CreateTexture(nil, "ARTWORK", nil, 0)
    b.m:SetTexture(WHITE)
    b.m:SetPoint("TOPLEFT", 9, 0)
    b.m:SetPoint("BOTTOMRIGHT", -9, 0)
    b.knob = UI.Circle(b, 12, { 1, 1, 1, 1 }, "ARTWORK", 2)
    local function paint(s)
        local r, g, bl = Tok(s.on and "edge" or "muted")
        -- (opaque, or the round ends would show through the middle piece)
        local br, bg, bb = Tok("inset")
        local k = s.on and 1 or 0.35
        r, g, bl = br + (r - br) * k, bg + (g - bg) * k, bb + (bl - bb) * k
        for _, t in ipairs({ s.l, s.m, s.r }) do t:SetVertexColor(r, g, bl, 1) end
        s.knob:SetVertexColor(Tok(s.on and "title" or "muted"))
        s.knob:ClearAllPoints()
        s.knob:SetPoint("CENTER", s, s.on and "RIGHT" or "LEFT", s.on and -9 or 9, 0)
    end
    Skin.Add(b, paint)
    function b:SetOn(on)
        self.on = on and true or false
        paint(self)
    end
    return b
end

-- a switch with its label: get() and set(v) read and write the setting; hint is a line below
function K.Toggle(parent, label, get, set, hint)
    local row = CreateFrame("Button", nil, parent)
    row.label = K.Text(row, "body", "ink")
    row.label:SetPoint("TOPLEFT", 0, -4)
    row.label:SetText(label)
    if hint then
        row.hint = K.Text(row, "small", "muted")
        row.hint:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -3)
        row.hint:SetText(hint)
    end
    function row:Refresh()
        local on = get() and true or false
        -- the switch stands at the right end of its line
        if not self.slide then
            self.slide = K.Slide(self)
            self.slide:SetPoint("TOPRIGHT", -2, -3)
        end
        self.slide:SetOn(on)
    end
    -- the height of the row at width w (the texts get their width first, so long ones wrap before measuring)
    function row:Measure(w)
        w = w or self:GetWidth() or 300
        self:SetWidth(w)
        self.label:SetWidth(max(40, w - 52))
        if self.hint then self.hint:SetWidth(max(40, w - 52)) end
        local h = max(24, self.label:GetStringHeight() + 6)
        if self.hint then h = h + self.hint:GetStringHeight() + 3 end
        self:SetHeight(h)
        return h
    end
    row:SetScript("OnClick", function(self)
        set(not get())
        self:Refresh()
    end)
    Skin.Add(row, function(r) r:Refresh() end)
    return row
end

-- buttons side by side, one of them chosen: items = { { value, label }, ... }
function K.Segmented(parent, items, get, set)
    local f = CreateFrame("Frame", nil, parent)
    f.buttons = {}
    -- the buttons side by side in one row; where they would run over maxW (big writing, a narrow page, long words)
    -- they stand one below the other, each with a round mark before it, the chosen one filled: wrapped into a
    -- second row the first choice looked like the label of the others (Bedienung-Plan U2.6, 11.12.)
    local function radio(b)
        if b.radio then return b.radio end
        local r = CreateFrame("Frame", nil, f)
        r:SetSize(14, 14)
        r.ring = UI.Circle(r, 14, { 1, 1, 1, 1 }, "ARTWORK", 0)
        r.ring:SetPoint("CENTER")
        r.hole = UI.Circle(r, 10, { 1, 1, 1, 1 }, "ARTWORK", 1)
        r.hole:SetPoint("CENTER")
        r.dot = UI.Circle(r, 6, { 1, 1, 1, 1 }, "ARTWORK", 2)
        r.dot:SetPoint("CENTER")
        b.radio = r
        return r
    end
    function f:Refresh()
        local cur = get()
        local x, y, widest = 0, 0, 0
        local bh = self.buttons[1] and self.buttons[1]:GetHeight() or 30
        local total = 0
        for _, b in ipairs(self.buttons) do
            local on = b.value == cur
            b.style = on and "tabOn" or "tab"
            paintButton(b)
            total = total + b:GetWidth() - 1
        end
        local list = self.maxW and total + 1 > self.maxW
        for _, b in ipairs(self.buttons) do
            local on = b.value == cur
            b:ClearAllPoints()
            if list then
                local r = radio(b)
                local ir, ig, ib = UI.Tok(on and "gold" or "muted")
                r.ring:SetVertexColor(ir, ig, ib, 1)
                r.hole:SetVertexColor(UI.Tok("inset"))
                r.dot:SetVertexColor(UI.Tok("gold"))
                r.dot:SetShown(on)
                r:ClearAllPoints()
                r:SetPoint("LEFT", self, "TOPLEFT", 2, -y - bh / 2)
                r:Show()
                b:SetPoint("TOPLEFT", self, "TOPLEFT", 18, -y)
                widest = max(widest, 18 + b:GetWidth())
                y = y + bh + 2
            else
                if b.radio then b.radio:Hide() end
                b:SetPoint("TOPLEFT", self, "TOPLEFT", x, -y)
                x = x + b:GetWidth() - 1
                widest = max(widest, x + 1)
            end
        end
        self:SetSize(max(1, widest), list and max(bh, y - 2) or (y + bh))
    end
    function f:Measure(w)
        self.maxW = w
        self:Refresh()
        return self:GetHeight()
    end
    for i, it in ipairs(items) do
        local b = K.Button(f, it[2], "secondary", function()
            -- (a choice may lay the page out anew, as the size of the writing: a second click of the same
            -- double-click would land on another choice that moved under the mouse)
            if f.calmUntil and GetTime() < f.calmUntil then return end
            f.calmUntil = GetTime() + 0.4
            set(it[1])
            f:Refresh()
        end)
        b.value = it[1]
        f.buttons[i] = b
    end
    Skin.Add(f, function(s) s:Refresh() end)
    return f
end

-- minus, the value, plus
function K.Stepper(parent, get, set, lo, hi, step, fmt)
    local f = CreateFrame("Frame", nil, parent)
    f.minus = K.IconButton(f, "minus", nil, function() set(max(lo, get() - step)) f:Refresh() end)
    f.minus:SetPoint("LEFT", 0, 0)
    f.value = K.Text(f, "strong", "ink", "CENTER")
    f.value:SetPoint("LEFT", f.minus, "RIGHT", 4, 0)
    f.value:SetWidth(64)
    f.plus = K.IconButton(f, "plus", nil, function() set(min(hi, get() + step)) f:Refresh() end)
    f.plus:SetPoint("LEFT", f.value, "RIGHT", 4, 0)
    f:SetSize(30 + 4 + 64 + 4 + 30, 30)
    function f:Refresh()
        local v = get()
        -- (as wide as the writing needs it: "100%" was cut to "10..." at 200 %)
        local w = floor(64 * max(1, UI.FONT_SCALE or 1) + 0.5)
        self.value:SetWidth(w)
        self:SetWidth(30 + 4 + w + 4 + 30)
        self.value:SetText(fmt and fmt(v) or tostring(v))
        self.minus:SetEnabled(v > lo + 1e-6)
        self.plus:SetEnabled(v < hi - 1e-6)
    end
    f:Refresh()
    return f
end

------------------------------------------------------------------------
-- A choice from a list: a button that opens a small menu
------------------------------------------------------------------------
-- A frame that lies over everything (a list, the results of the search) closes when a mouse button goes down
-- anywhere else: not on the frame and not on what it belongs to (keep(): further frames that count as its own).
-- The click itself goes on to what lies there. Watched only while the frame is shown.
function K.CloseOnClickAway(frame, keep)
    local watch = CreateFrame("Frame", nil, frame)
    local wasDown = true          -- the click that opened the frame is still held
    watch:SetScript("OnShow", function() wasDown = true end)
    watch:SetScript("OnUpdate", function()
        local down = IsMouseButtonDown and (IsMouseButtonDown("LeftButton") or IsMouseButtonDown("RightButton"))
        if down and not wasDown then
            local inside = frame:IsMouseOver()
            for _, f in ipairs(keep and keep() or {}) do
                if f and f.IsShown and f:IsShown() and f:IsMouseOver() then inside = true end
            end
            if not inside then frame:Hide() end
        end
        wasDown = down
    end)
    -- (also on the game's own event of a click anywhere: a click shorter than one frame slipped past the watch above,
    -- 11.12.; the event is there in this client, checked in game)
    if C_EventUtils and C_EventUtils.IsEventValid and C_EventUtils.IsEventValid("GLOBAL_MOUSE_DOWN") then
        watch:RegisterEvent("GLOBAL_MOUSE_DOWN")
        watch:SetScript("OnEvent", function()
            if not frame:IsShown() or wasDown then return end
            local inside = frame:IsMouseOver()
            for _, f in ipairs(keep and keep() or {}) do
                if f and f.IsShown and f:IsShown() and f:IsMouseOver() then inside = true end
            end
            if not inside then frame:Hide() end
        end)
    end
    return frame
end

-- Escape closes what lies on top first. The game closes the frames named in UISpecialFrames all at once when
-- Escape reaches it (the mouse is not on the window, so the window does not take the key): while a layer (a list,
-- a question, the results of the search) is open, only the layer is named there, and the window again after it.
local HOLDER = "WoWForeverDiaryFrame"
local layers = {}
local function setSpecial(name, on)
    for i = #UISpecialFrames, 1, -1 do
        if UISpecialFrames[i] == name then table.remove(UISpecialFrames, i) end
    end
    if on then tinsert(UISpecialFrames, name) end
end
local function syncLayers()
    local any = false
    for f, name in pairs(layers) do
        setSpecial(name, f:IsShown())
        any = any or f:IsShown()
    end
    if _G[HOLDER] then setSpecial(HOLDER, not any) end
end
function K.EscapeLayer(frame, gname)
    _G[gname] = frame
    layers[frame] = gname
    -- a frame later: the game may be going through the list right now
    frame:HookScript("OnShow", function() C_Timer.After(0, syncLayers) end)
    frame:HookScript("OnHide", function() C_Timer.After(0, syncLayers) end)
    return frame
end

local menu
local function closeMenu()
    if menu and menu:IsShown() then menu:Hide() return true end
    return false
end
K.CloseMenu = closeMenu

local MENU_MAX = 320          -- the list is at most this high (before the size of the writing), then it scrolls

-- the rows of the list from menu.first on, as many as fit
local function placeMenuRows()
    local m = menu
    local n, rows = #m.items, m.visible
    m.first = max(1, min(m.first or 1, n - rows + 1))
    for i = 1, max(rows, #m.rows) do
        local r = m.rows[i]
        local it = m.items[m.first + i - 1]
        if i <= rows and it then
            r.value, r.chosen = it[1], it[1] == m.cur
            r.text:SetText(it[2])
            K.Recolor(r.text, r.chosen and "title" or "ink")
            K.ChosenMark(r, r.chosen)
            K.HoverTint(r, r:IsMouseOver())
            r:Show()
        elseif r then
            r:Hide()
        end
    end
    -- a thin bar on the right shows where in the list you are
    local more = n > rows
    m.thumb:SetShown(more)
    if more then
        local h = rows * m.rowH
        local th = max(16, h * rows / n)
        m.thumb:SetHeight(th)
        m.thumb:ClearAllPoints()
        m.thumb:SetPoint("TOPRIGHT", m, "TOPRIGHT", -2, -4 - (h - th) * (m.first - 1) / (n - rows))
    end
end

local function openMenu(owner, items, cur, onPick, side)
    if not menu then
        menu = K.Box(UIParent, "panel", "gold")
        menu:SetFrameStrata("FULLSCREEN_DIALOG")
        menu:SetClampedToScreen(true)
        menu:EnableMouse(true)
        menu:EnableMouseWheel(true)
        menu:SetScript("OnMouseWheel", function(self, delta)
            self.first = (self.first or 1) - delta * 3
            placeMenuRows()
        end)
        menu.thumb = K.Fill(menu, "gold", "OVERLAY", 2, 0.8)
        menu.thumb:SetWidth(3)
        menu.rows = {}
        K.CloseOnClickAway(menu, function() return { menu.owner } end)
        K.EscapeLayer(menu, "WoWForeverDiaryMenu")
        menu:Hide()
    end
    if menu:IsShown() and menu.owner == owner then menu:Hide() return end
    menu.owner, menu.items, menu.cur, menu.onPick = owner, items, cur, onPick
    menu:SetScale(owner:GetEffectiveScale() / UIParent:GetEffectiveScale())
    local w = max(owner:GetWidth(), side == "right" and floor(210 * max(1, UI.FONT_SCALE or 1)) or 160)
    -- wide enough for the longest choice (a small owner, as the minimap button, gave a list too narrow to read)
    if not menu.measure then
        menu.measure = K.Text(menu, "body", "ink")
        menu.measure:Hide()
    end
    for _, it in ipairs(items) do
        menu.measure:SetText(it[2] or "")
        w = max(w, min(floor(360 * max(1, UI.FONT_SCALE or 1)), math.ceil(menu.measure:GetStringWidth()) + 30))
    end
    -- a row is as high as the writing needs; the list as high as it may be, then it scrolls
    local _, size = UI.TypeFont("body")
    local rowH = max(26, floor(size + 13))
    local maxH = floor(MENU_MAX * max(1, UI.FONT_SCALE or 1))
    local visible = max(1, min(#items, floor((maxH - 8) / rowH)))
    menu.rowH, menu.visible = rowH, visible
    for i = 1, visible do
        local r = menu.rows[i]
        if not r then
            r = K.Box(menu, nil, nil, "Button")
            r.text = K.Text(r, "body", "ink")
            r.text:SetPoint("LEFT", 10, 0)
            r.text:SetPoint("RIGHT", -10, 0)
            r.text:SetWordWrap(false)
            r:SetScript("OnEnter", function(self)
                K.HoverTint(self, true)
                if self.text:IsTruncated() then K.ShowTip(self, self.text:GetText(), nil, "ANCHOR_RIGHT") end
            end)
            r:SetScript("OnLeave", function(self) K.HoverTint(self, false) GameTooltip:Hide() end)
            r:SetScript("OnClick", function(self)
                menu:Hide()
                if menu.onPick then menu.onPick(self.value) end
            end)
            menu.rows[i] = r
        end
        r:SetHeight(rowH)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", menu, "TOPLEFT", 4, -4 - (i - 1) * rowH)
        r:SetWidth(w - (#items > visible and 14 or 8))
    end
    -- the chosen entry is in sight when the list opens
    menu.first = 1
    for i, it in ipairs(items) do if it[1] == cur then menu.first = i - floor(visible / 2) end end
    placeMenuRows()
    menu:SetSize(w, visible * rowH + 8)
    menu:ClearAllPoints()
    if side == "right" then menu:SetPoint("TOPLEFT", owner, "TOPRIGHT", 4, 0) else menu:SetPoint("TOPLEFT", owner, "BOTTOMLEFT", 0, -2) end
    menu:Show()
end

-- a small menu of choices beside a frame: items = { { value, label } }, onPick(value); side = "right" opens it to
-- the right of the frame (else below)
K.Menu = openMenu

function K.Dropdown(parent, items, get, set, width)
    local b = K.Button(parent, "", "secondary", nil, width or 220)
    b:AddArrow("down")
    -- one line, as wide as the writing needs it (it grows with the size of the writing)
    b.label:SetWordWrap(false)
    b.baseW = width or 220
    -- and at least as wide as its longest choice with the arrow ("Am meisten gemeinsam" was cut in 190 points)
    Skin.Add(b, function(s)
        local need = 0
        if UI.MeasureWidth then
            local font, size = UI.TypeFont("strong")
            for _, it in ipairs(items) do need = max(need, UI.MeasureWidth(it[2] or "", size, font)) end
        end
        s.fixedW = max(floor(s.baseW * max(1, UI.FONT_SCALE or 1) + 0.5), floor(need + 12 + 26 + 4 + 0.5))
        s:SetWidth(s.fixedW)
    end)
    function b:Refresh()
        local cur = get()
        for _, it in ipairs(items) do if it[1] == cur then self:SetLabel(it[2]) end end
    end
    b.onClick = function(self)
        openMenu(self, items, get(), function(v)
            set(v)
            self:Refresh()
        end)
    end
    b:HookScript("OnHide", function() if menu and menu.owner == b then menu:Hide() end end)
    b.menuFrame = function() return menu end          -- for the load test
    b:Refresh()
    return b
end

------------------------------------------------------------------------
-- A progress bar: the fill is a token or a colour of its own
------------------------------------------------------------------------
-- (a filled bar in its track, wish of the new design; the frame keeps its height, so nothing around it moves)
function K.Bar(parent, h, key)
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(h or 6)
    local thick = max(4, min(6, h or 6))
    f.track = K.Fill(f, "muted", "ARTWORK", 0, 0.22)
    f.track:SetHeight(thick)
    f.track:SetPoint("LEFT")
    f.track:SetPoint("RIGHT")
    f.fill = f:CreateTexture(nil, "ARTWORK", nil, 1)
    f.fill:SetTexture(WHITE)
    f.fill:SetHeight(thick)
    f.fill:SetPoint("LEFT")
    f.key, f.frac = key or "gold", 0
    local function paint(s)
        if s.rgb then s.fill:SetVertexColor(s.rgb[1], s.rgb[2], s.rgb[3], 1)
        else s.fill:SetVertexColor(Tok(s.key)) end
        local w = s:GetWidth() or 0
        s.fill:SetWidth(max(0.01, w * s.frac))
        s.fill:SetShown(s.frac > 0)
    end
    function f:SetValue(frac)
        self.frac = max(0, min(1, frac or 0))
        paint(self)
    end
    -- key: a token, or rgb: a colour of its own ({ r, g, b })
    function f:SetFill(key, rgb)
        self.key, self.rgb = key or self.key, rgb
        paint(self)
    end
    f:SetScript("OnSizeChanged", paint)
    Skin.Add(f, paint)
    return f
end

------------------------------------------------------------------------
-- A heading inside a card: small capitals in the accent colour, a figure on the right
------------------------------------------------------------------------
function K.SectionHead(parent, text, right)
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(18)
    f.isHead = true          -- (a leafed page never ends right below it, see K.Scroll)
    -- as in the book: a small diamond, the words (capitals until 0.5.3), a gold line running out towards the figure
    f.dia = UI.Diamond(f, 6, { 1, 1, 1, 1 }, "ARTWORK", 1)
    f.dia:SetPoint("LEFT", 2, 0)
    f.text = K.Text(f, "section", "rubric")
    f.text:SetPoint("LEFT", 12, 0)
    f.right = K.Text(f, "small", "soft", "RIGHT")
    f.right:SetPoint("RIGHT", -8, 0)
    f.plate = K.Fill(f, "ink", "BACKGROUND", 1, 0.08)
    f.plate:SetPoint("TOPLEFT", f.right, "TOPLEFT", -8, 2)
    f.plate:SetPoint("BOTTOMRIGHT", f.right, "BOTTOMRIGHT", 8, -2)
    f.rule = f:CreateTexture(nil, "ARTWORK")
    f.rule:SetTexture(UI.WHITE)
    f.rule:SetHeight(1)
    local function paint(s)
        local r, g, b = UI.Tok("rubric")
        s.dia:SetVertexColor(r, g, b, 1)
        UI.Gradient(s.rule, "HORIZONTAL", { r, g, b, 0.55 }, { r, g, b, 0 })
    end
    function f:Set(t, r)
        self.text:SetText(t or "")
        self.right:SetText(r or "")
        self.plate:SetShown((r or "") ~= "")
        self.rule:ClearAllPoints()
        self.rule:SetPoint("LEFT", self.text, "RIGHT", 8, 0)
        if (r or "") ~= "" then
            self.rule:SetPoint("RIGHT", self.right, "LEFT", -16, 0)
        else
            self.rule:SetPoint("RIGHT", self, "RIGHT", 0, 0)
        end
    end
    UI.Skin.Add(f, paint)
    f:Set(text, right)
    return f
end

------------------------------------------------------------------------
-- A scrolling area: content is the frame to fill, SetContentHeight tells how tall it is.
-- On the folio an area is leafed through, not scrolled: the content is cut into pages as tall as the area, a page
-- ends between two things and never through one (sf.breaks: the places where a page may begin, as the owner knows
-- them; else the tops of what lies in the content), what would stand below that end is cut away, the mouse wheel
-- turns the page, and there is no scroll bar. K.Scroll(parent, true) still scrolls (a sheet being written on).
------------------------------------------------------------------------
local scrolls = setmetatable({}, { __mode = "k" })

local function pagesOf(sf)
    if sf.paged then return sf:NumPages() end
    return ((sf.contentH or 0) > (sf:GetHeight() or 0) + 1) and 2 or 1
end

-- the area the keys and the dog-ears turn: the innermost one under the mouse (mouse = true), else the one of most
-- pages (on equal pages the biggest) inside host
-- the leafed area on the right page under host (on two pages the right one shows the leaf before
-- the next spread); nil if none is shown
function K.RightScroll(host)
    local best, bestL
    for sf in pairs(scrolls) do
        if sf.paged and sf:IsVisible() and sf.content:IsShown() then
            local p = sf
            while p and p ~= host do p = p:GetParent() end
            local l = p and (sf:GetLeft() or 0)
            if l and (not best or l > bestL + 1) then best, bestL = sf, l end
        end
    end
    return best
end

function K.MainScroll(host, mouse)
    local best, bestN, area, under, underArea
    for sf in pairs(scrolls) do
        if sf:IsVisible() then
            local p = sf
            while p and p ~= host do p = p:GetParent() end
            local n = p and pagesOf(sf) or 1
            if n > 1 then
                local a = (sf:GetWidth() or 0) * (sf:GetHeight() or 0)
                if mouse ~= false and sf:IsMouseOver() and (not underArea or a < underArea) then under, underArea = sf, a end
                if not best or n > bestN or (n == bestN and a > area) then best, bestN, area = sf, n, a end
            end
        end
    end
    return under or best
end

-- the stretches (top, bottom, from the top of the content) of what lies in it: writing, pictures, boxes; a plain
-- frame counts by what is in it, a frame of its own scale as a whole
local function spansOf(content)
    local top = content:GetTop()
    local spans, heads = {}, {}
    if not top then return spans, heads end
    local function add(t, b) if t and b and t - b > 0.5 then spans[#spans + 1] = { top - t, top - b } end end
    local function walk(f, depth)
        for _, r in ipairs({ f:GetRegions() }) do
            if r:IsShown() and (r:GetAlpha() or 1) > 0.01 then add(r:GetTop(), r:GetBottom()) end
        end
        if depth > 8 then return end
        for _, c in ipairs({ f:GetChildren() }) do
            if c:IsShown() then
                local k = c:GetScale() or 1
                if c.isHead then
                    local t, b = c:GetTop(), c:GetBottom()
                    if t and b then heads[#heads + 1] = { top - t, top - b } end
                end
                if math.abs(k - 1) > 0.001 then
                    local t, b = c:GetTop(), c:GetBottom()
                    if t and b then add(t * k, b * k) end
                else
                    walk(c, depth + 1)
                end
            end
        end
    end
    walk(content, 0)
    return spans, heads
end

-- where a page may begin: at the top of a thing that nothing above it reaches across (something taller than a
-- page, a background, cannot stay whole on one page and holds no page back)
-- (and never right below a heading: what it heads goes along with it)
local function breaksOf(spans, H, heads)
    table.sort(spans, function(a, b) return a[1] < b[1] end)
    local function underHead(b)
        for _, h in ipairs(heads or {}) do
            if h[1] < b - 1 and b - h[2] <= 40 then return true end
        end
    end
    local list, reach, j = {}, -1e9, 1
    for _, s in ipairs(spans) do
        local b = s[1]
        while j <= #spans and spans[j][1] < b - 1 do
            local sp = spans[j]
            if sp[2] - sp[1] < H * 0.9 then reach = max(reach, sp[2]) end
            j = j + 1
        end
        if reach <= b + 1 and (#list == 0 or b - list[#list] > 1) and not underHead(b) then list[#list + 1] = b end
    end
    return list
end

K.BreaksOf = breaksOf          -- (for the load test)

-- the pages: { top, bottom } each, at most H tall, each ending where the next may begin
-- (reserve(top): room kept free at the top of a page that begins there, for the heading it goes on under)
-- (tail: what closes the content and may reach into the foot of the last page, the closing ornament of a report)
local function cutPages(breaks, total, H, reserve, tail)
    local pages, start = {}, 0
    while #pages < 500 do
        local room = H - ((reserve and start > 0) and reserve(start) or 0)
        if total - start <= room + 1 + (tail or 0) then
            pages[#pages + 1] = { start, max(start + 1, total) }
            break
        end
        local limit, best = start + room, nil
        for _, b in ipairs(breaks) do
            if b > limit + 0.5 then break end
            if b > start + 8 then best = b end
        end
        -- (one thing taller than the page: it is cut. So is a page that would end almost where it begins, when
        -- columns beside each other leave no common place to end it: better cut than a leaf left empty.)
        if not best or best < start + room * 0.25 then best = limit end
        pages[#pages + 1] = { start, best }
        start = best
    end
    -- a last leaf with no more than a line on it takes one more piece from the leaf before, where that one keeps
    -- most of its page (the diary ended on fol. 4 with one line, layoutcheck 9.12.)
    local n = #pages
    -- (the closing ornament at the end does not count as writing: one line and the ornament made 80 px)
    -- (also a leaf of one low piece with its margin below, a line in a card: 40 px missed it, while the audit counted
    -- its one line; Kleiderpuppe and settings at 120 %, layoutcheck 10.12.)
    local onePiece = false
    if n >= 2 then
        onePiece = true
        for _, b in ipairs(breaks) do
            if b > pages[n][1] + 1 and b < total - 1 then onePiece = false break end
        end
        onePiece = onePiece and pages[n][2] - (tail or 0) - pages[n][1] < 64
    end
    if n >= 2 and (pages[n][2] - (tail or 0) - pages[n][1] < 40 or onePiece) then
        local a, e = pages[n - 1][1], pages[n - 1][2]
        local room = H - ((reserve and a > 0) and reserve(a) or 0)
        local pick
        for _, b in ipairs(breaks) do
            if b >= a + room * 0.6 and b < e - 20 and total - b <= H - ((reserve and reserve(b)) or 0) + 1 + (tail or 0) then pick = b end
        end
        if pick then pages[n - 1][2], pages[n][1] = pick, pick end
    end
    return pages
end
K.CutPages = cutPages          -- (for the load test)

-- what is wrong with the leaves of an area (for /wfd layoutcheck and the load test): a leaf before the last one that
-- holds less than half the page, a heading with nothing under it at the foot of a leaf. Returns a list of texts.
function K.PageAudit(sf)
    local out = {}
    if not (sf and sf.paged and sf.Pages) then return out end
    local pages = sf:Pages()
    local H = (sf.slot and sf.slot:GetHeight()) or 0
    if H < 100 then return out end
    -- (an overview that must fit one leaf: a second one holds the few lines that were left over)
    if sf.onePage and #pages > 1 then
        out[#out + 1] = string.format("runs over onto fol. %d (%d px on %d px leaves)", #pages, floor(pages[#pages][2]), floor(H))
    end
    -- (a last leaf that holds no more than the closing ornament, with a "(continued)" head over it)
    if #pages > 1 and (sf.tail or 0) > 0 and pages[#pages][1] >= (sf.contentH or 0) - sf.tail - 4 then
        out[#out + 1] = string.format("fol. %d holds only the closing ornament", #pages)
    end
    -- (a leaf with nothing on it at all: by what lies on it where the game tells places, else a last leaf of no more
    -- than a margin; play test 5.12., fol. 2 of Start empty on both pages)
    local spans = (sf.content and #pages > 1 and not sf.virtual) and spansOf(sf.content) or {}
    -- (places are trusted only where something lies on the first leaf, as always in the game; the load test has none)
    local trusted = false
    for _, sp in ipairs(spans) do
        if sp[1] < pages[1][2] - 1 and sp[2] > pages[1][1] + 1 and sp[1] >= -1 then trusted = true break end
    end
    if not trusted then spans = {} end
    for p, pg in ipairs(pages) do
        if #pages > 1 then
            local any = false
            for _, sp in ipairs(spans) do
                if sp[1] < pg[2] - 1 and sp[2] > pg[1] + 1 then any = true break end
            end
            if (#spans > 0 and not any) or (#spans == 0 and p == #pages and pg[2] - pg[1] < 24) then
                out[#out + 1] = string.format("fol. %d is empty", p)
            end
            -- (a last leaf with no more than one line on it, as a single link: play test 6.12., Start fol. 2 with
            -- only "All tasks and own goals")
            if any and p == #pages then
                local lo, hi
                for _, sp in ipairs(spans) do
                    if sp[1] < pg[2] - 1 and sp[2] > pg[1] + 1 then
                        local a, b = max(sp[1], pg[1]), min(sp[2], pg[2])
                        lo, hi = min(lo or a, a), max(hi or b, b)
                    end
                end
                if lo and hi - lo < 36 then out[#out + 1] = string.format("fol. %d holds only one line", p) end
            end
        end
        -- (a leaf before the last one that holds less than 60 % of its height: what follows was kept off it; half a
        -- page left empty under a picture was missed at 50 %, 5.12.2026)
        if p < #pages and pg[2] - pg[1] < H * 0.6 then
            out[#out + 1] = string.format("fol. %d holds only %d of %d px", p, floor(pg[2] - pg[1]), floor(H))
        end
        -- (a view that fits its leaves, as Start: a last leaf with a mere scrap on it, the rest of the leaf empty, was
        -- not reported, as the last leaf of a list may be short; play test 5.12.)
        if sf.noShortTail and p == #pages and p > 1 and pg[2] - pg[1] < H * 0.4 then
            out[#out + 1] = string.format("the last leaf, fol. %d, holds only %d of %d px", p, floor(pg[2] - pg[1]), floor(H))
        end
        if p < #pages then
            for _, h in ipairs(sf.headSpans or {}) do
                if h[1] >= pg[1] and h[1] < pg[2] and pg[2] - h[2] < 12 then
                    out[#out + 1] = string.format("fol. %d ends under a heading", p)
                end
            end
            for _, y in ipairs(sf.headTops or {}) do
                if y >= pg[1] and y < pg[2] - 1 and pg[2] - y < 30 then out[#out + 1] = string.format("fol. %d ends under a heading (at %d, leaf ends %d)", p, floor(y), floor(pg[2])) end
            end
        end
    end
    return out
end

-- an area that is leafed through: what the views set on it (anchors, size) is set on a slot of the same place, the
-- area itself hangs from the top of that slot and is as tall as the page it shows
local function makePager(sf, parent)
    local slot = CreateFrame("Frame", nil, parent)
    sf.slot, sf.paged, sf.page = slot, true, 1
    local base = {}
    for _, m in ipairs({ "SetPoint", "ClearAllPoints", "SetAllPoints", "SetWidth", "SetHeight", "SetSize", "GetHeight" }) do
        base[m] = sf[m]
        sf[m] = function(_, ...) return slot[m](slot, ...) end
    end
    base.SetPoint(sf, "TOPLEFT", slot, "TOPLEFT", 0, 0)
    base.SetPoint(sf, "TOPRIGHT", slot, "TOPRIGHT", 0, 0)
    base.SetHeight(sf, 10)

    function sf:Pages()
        local H = slot:GetHeight() or 0
        -- (cut again when the leaf is no longer as tall as when it was cut: a size changed while hidden is not
        -- always told; play test 6.12., day 10 cut short with half a page left empty)
        if self.pageList and math.abs((self.cutH or H) - H) > 1 then self.pageList = nil end
        if self.pageList then return self.pageList end
        self.cutH = H
        local total = self.contentH or 0
        if H < 40 then
            self.pageList = { { 0, max(1, total) } }
        else
            local hidden = not self.content:IsShown()
            if hidden then self.content:Show() end
            local breaks = self.breaks
            -- (the headings found by a cut without places to break are stale once a report tells its own: they made
            -- K.PageAudit report "ends under a heading" in the diary, layoutcheck 9.12.)
            if breaks then self.headSpans = nil end
            if not breaks then
                local spans, heads = spansOf(self.content)
                self.headSpans = heads
                -- (nothing laid out yet, while the view is still hidden: cut again once it is shown)
                self.stale = #spans == 0 and total > H
                breaks = breaksOf(spans, H, heads)
            end
            self.pageList = cutPages(breaks, total, H, self.reserveAt, self.tail)
            if hidden then self.content:Hide() end
        end
        if self.onCut then self.onCut(self, self.pageList, H) end
        return self.pageList
    end
    function sf:NumPages() return #self:Pages() end
    -- blank: a page past the last shows nothing (the other page of a spread that goes on longer)
    function sf:PageTo(p, blank)
        local pages = self:Pages()
        local n = #pages
        local empty = blank and p > n or false
        p = max(1, min(n, floor(p or 1)))
        self.page, self.blank = p, empty
        local pg = pages[p]
        local H = slot:GetHeight() or 0
        -- (room kept free at the top for the heading the page goes on under, see sf.reserveAt)
        local off = (self.reserveAt and pg[1] > 0) and self.reserveAt(pg[1]) or 0
        if off ~= (self.pageOff or 0) then
            base.ClearAllPoints(self)
            base.SetPoint(self, "TOPLEFT", slot, "TOPLEFT", 0, -off)
            base.SetPoint(self, "TOPRIGHT", slot, "TOPRIGHT", 0, -off)
        end
        self.pageOff = off
        -- (a page with a next one ends where that one begins; the last one keeps the whole height of the area, so
        -- nothing is cut away when a view tells less height than it fills)
        local cutH = (p < n and H >= 40) and min(H - off, pg[2] - pg[1]) or (H - off)
        base.SetHeight(self, max(1, cutH))
        self.content:SetHeight(max(1, self.contentH or 0, pg[1] + cutH))
        if self.UpdateScrollChildRect then self:UpdateScrollChildRect() end
        self:SetVerticalScroll(pg[1])
        self.content:SetShown(not empty)
        if self.onScroll then self.onScroll(self) end
        if UI.PageTurned then UI.PageTurned(self) end
    end
    function sf:Turn(dir)
        local to = self.page + dir
        if to < 1 or to > self:NumPages() then return false end
        self:PageTo(to)
        return true
    end
    -- the page that holds y (from the top of the content)
    function sf:PageAt(y)
        for i, pg in ipairs(self:Pages()) do if y < pg[2] - 1 then return i end end
        return #self:Pages()
    end
    slot:SetScript("OnSizeChanged", function()
        sf.pageList = nil
        sf:PageTo(sf.page)
    end)
    sf:HookScript("OnShow", function(self)
        if self.stale then
            self.pageList, self.stale = nil, nil
            self:PageTo(self.page)
        end
    end)
end

function K.Scroll(parent, free)
    local sf = CreateFrame("ScrollFrame", nil, parent)
    scrolls[sf] = true
    local content = CreateFrame("Frame", nil, sf)
    content:SetSize(10, 10)
    sf:SetScrollChild(content)
    sf.content = content
    sf.bar = K.Fill(sf, "line", "OVERLAY", 0)
    sf.bar:SetWidth(3)
    sf.thumb = CreateFrame("Frame", nil, sf)
    sf.thumb:SetWidth(6)
    sf.thumb.tex = K.Fill(sf.thumb, "gold", "OVERLAY", 1, 0.8)
    sf.thumb.tex:SetAllPoints()
    sf.thumb:EnableMouse(true)
    sf.contentH = 0
    if not free then
        makePager(sf, parent)
        sf.bar:Hide()
        sf.thumb:Hide()
    end

    local function range() return max(0, sf.contentH - (sf:GetHeight() or 0)) end
    local function place()
        if sf.paged then return end
        local h = sf:GetHeight() or 0
        local r = range()
        local show = r > 1
        -- more below: the foot of the area fades into its surface, so the page does not end hard
        if sf.fade then sf.fade:SetShown(show and sf:GetVerticalScroll() < r - 2) end
        -- scrolled down: the top edge fades (at the top of the page nothing is above, the title stays whole)
        if sf.topFade then sf.topFade:SetShown(show and sf:GetVerticalScroll() > 2) end
        sf.bar:SetShown(show)
        sf.thumb:SetShown(show)
        if not show then return end
        sf.bar:ClearAllPoints()
        sf.bar:SetPoint("TOPRIGHT", sf, "TOPRIGHT", -2, -2)
        sf.bar:SetPoint("BOTTOMRIGHT", sf, "BOTTOMRIGHT", -2, 2)
        local th = max(24, h * h / sf.contentH)
        local y = (h - th) * (sf:GetVerticalScroll() / r)
        sf.thumb:SetHeight(th)
        sf.thumb:ClearAllPoints()
        sf.thumb:SetPoint("TOPRIGHT", sf, "TOPRIGHT", -0.5, -y)
    end
    function sf:ScrollTo(y)
        if self.paged then self:PageTo(self:PageAt(max(0, y or 0) + 1)) return end
        self:SetVerticalScroll(max(0, min(range(), y)))
        place()
        if self.onScroll then self.onScroll(self) end
    end
    -- key: the token of the surface below the area (its foot fades into it while there is more to scroll)
    -- (a leafed area ends between two things: nothing to fade)
    function sf:SetFade(key)
        if self.paged then return end
        if not self.fade then
            local holder = CreateFrame("Frame", nil, self)
            holder:SetAllPoints(self)
            holder:SetFrameLevel(content:GetFrameLevel() + 20)
            self.fade = holder:CreateTexture(nil, "OVERLAY")
            self.fade:SetTexture(WHITE)
            self.fade:SetPoint("BOTTOMLEFT", 0, 0)
            self.fade:SetPoint("BOTTOMRIGHT", -8, 0)
            self.fade:SetHeight(36)
            Skin.Add(self.fade, function(t)
                local r, g, b = Tok(t.colorKey)
                UI.Gradient(t, "VERTICAL", { r, g, b, 1 }, { r, g, b, 0 })
            end)
        end
        self.fade.colorKey = key or "card"
        K.Repaint(self.fade)
        place()
    end
    -- the same at the top edge: what scrolls away above fades into the paper instead of being cut
    function sf:SetTopFade(key)
        if self.paged then return end
        if not self.topFade then
            local holder = CreateFrame("Frame", nil, self)
            holder:SetAllPoints(self)
            holder:SetFrameLevel(content:GetFrameLevel() + 20)
            self.topFade = holder:CreateTexture(nil, "OVERLAY")
            self.topFade:SetTexture(WHITE)
            self.topFade:SetPoint("TOPLEFT", 0, 0)
            self.topFade:SetPoint("TOPRIGHT", -8, 0)
            self.topFade:SetHeight(20)
            Skin.Add(self.topFade, function(t)
                local r, g, b = Tok(t.colorKey)
                UI.Gradient(t, "VERTICAL", { r, g, b, 0 }, { r, g, b, 1 })
            end)
        end
        self.topFade.colorKey = key or "card"
        K.Repaint(self.topFade)
        place()
    end
    -- (a leafed area keeps the page it shows, or the last one when the content got shorter)
    function sf:SetContentHeight(h)
        self.contentH = h
        content:SetHeight(max(1, h))
        if self.UpdateScrollChildRect then self:UpdateScrollChildRect() end
        if self.paged then
            self.pageList = nil
            self:PageTo(self.page)
            return
        end
        self:ScrollTo(self:GetVerticalScroll())
    end
    sf:EnableMouseWheel(true)
    sf:SetScript("OnMouseWheel", function(self, delta)
        if IsControlKeyDown() and UI.StepScale then UI:StepScale(delta) return end
        local dir = delta > 0 and -1 or 1
        if self.paged then
            GameTooltip:Hide()          -- (what the mouse was on is turned away)
            -- an area that turns with its view (both pages of a report, the days of the diary), or that has only
            -- this page: the wheel turns the open book
            if self.turnsView or self:NumPages() <= 1 then
                if UI.TurnPage then UI.TurnPage(dir) end
            else
                self:Turn(dir)
            end
            return
        end
        self:ScrollTo(self:GetVerticalScroll() - delta * 48)
    end)
    sf:SetScript("OnSizeChanged", function(self, w)
        content:SetWidth(max(1, w or self:GetWidth() or 1))
        if self.paged then
            -- (the height of a leafed area is the page it shows; only a new width lays it out again)
            w = w or self:GetWidth() or 0
            if self.lastW and math.abs(w - self.lastW) < 0.5 then return end
            self.lastW = w
            self.pageList = nil
        else
            self:ScrollTo(self:GetVerticalScroll())
        end
        if self.onResize then self.onResize(self) end
    end)
    -- dragging the thumb
    sf.thumb:SetScript("OnMouseDown", function(self)
        local _, cy = GetCursorPosition()
        self.startY, self.startScroll = cy / self:GetEffectiveScale(), sf:GetVerticalScroll()
        self:SetScript("OnUpdate", function(t)
            local _, y = GetCursorPosition()
            local h = sf:GetHeight() or 1
            local per = range() / max(1, h - t:GetHeight())
            sf:ScrollTo(t.startScroll + (t.startY - y / t:GetEffectiveScale()) * per)
        end)
    end)
    sf.thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    return sf
end

------------------------------------------------------------------------
-- Dialogs: a question to confirm, or a value to type. One at a time, over the whole window.
------------------------------------------------------------------------
local dlg
local function buildDialog()
    local d = CreateFrame("Frame", nil, UIParent)
    d:SetFrameStrata("FULLSCREEN_DIALOG")
    d:EnableMouse(true)        -- the window below waits until the question is answered
    d.shade = K.Fill(d, "shade", "BACKGROUND", 0)
    d.shade:SetAllPoints()
    d.box = K.Box(d, "panel", "gold")
    d.box:SetWidth(380)
    d.box:SetPoint("CENTER")
    d.title = K.Text(d.box, "heading", "title")
    d.title:SetPoint("TOPLEFT", 18, -16)
    d.text = K.Text(d.box, "body", "ink")
    d.text:SetPoint("TOPLEFT", d.title, "BOTTOMLEFT", 0, -10)
    d.text:SetSpacing(2)
    d.input = K.Box(d.box, "inset", "line", "EditBox")
    d.input:SetHeight(30)
    d.input:SetAutoFocus(false)
    d.input:SetTextInsets(8, 8, 0, 0)
    d.input:SetFontObject(ChatFontNormal)
    Skin.Add(d.input, function(e)
        local font, size = UI.TypeFont("body")
        e:SetFont(font, size, "")
        e:SetTextColor(Tok("ink"))
    end)
    -- a longer text: several lines, Enter makes a new line
    -- (a field of several lines grows with its text in the game: it lies in a frame of fixed height that scrolls)
    d.area = K.Box(d.box, "inset", "line")
    d.area:EnableMouse(true)
    d.areaScroll = CreateFrame("ScrollFrame", nil, d.area)
    d.areaScroll:SetPoint("TOPLEFT", 8, -8)
    d.areaScroll:SetPoint("BOTTOMRIGHT", -8, 8)
    d.multi = CreateFrame("EditBox", nil, d.areaScroll)
    d.areaScroll:SetScrollChild(d.multi)
    d.multi:SetMultiLine(true)
    d.multi:SetAutoFocus(false)
    d.multi:SetFontObject(ChatFontNormal)
    d.area:SetScript("OnMouseDown", function() d.multi:SetFocus() end)
    d.areaScroll:EnableMouseWheel(true)
    d.areaScroll:SetScript("OnMouseWheel", function(sf, delta)
        local range = max(0, (d.multi:GetHeight() or 0) - (sf:GetHeight() or 0))
        sf:SetVerticalScroll(max(0, min(range, sf:GetVerticalScroll() - delta * 20)))
    end)
    -- the line being written stays in sight
    d.multi:SetScript("OnCursorChanged", function(_, _, y, _, ch)
        local sf = d.areaScroll
        local top, h = -y, sf:GetHeight() or 0
        local cur = sf:GetVerticalScroll()
        if top < cur then sf:SetVerticalScroll(top)
        elseif top + ch > cur + h then sf:SetVerticalScroll(top + ch - h) end
    end)
    Skin.Add(d.multi, function(e)
        local font, size = UI.TypeFont("body")
        e:SetFont(font, size, "")
        e:SetTextColor(Tok("ink"))
    end)
    d.multi:SetScript("OnEscapePressed", function() d:Hide() end)
    d.ok = K.Button(d.box, "", "primary")
    d.cancel = K.Button(d.box, L["Cancel"], "secondary", function() d:Hide() end)
    d.input:SetScript("OnEnterPressed", function() d.ok:Click() end)
    d.input:SetScript("OnEscapePressed", function() d:Hide() end)
    d:SetScript("OnHide", function(self)
        self.input:ClearFocus()
        self.multi:ClearFocus()
        if self.reloadBtn and not (InCombatLockdown and InCombatLockdown()) then self.reloadBtn:Hide() end
    end)
    K.EscapeLayer(d, "WoWForeverDiaryDialog")
    d:Hide()
    return d
end

-- Some game clients refuse ReloadUI() from an addon. A secure button of the game that runs "/reload" like a macro
-- is always allowed: it lies over the OK button of a dialog that reloads, and onOk runs just before it.
-- It is a frame of its own on UIParent and is placed by coordinates, not anchored: a secure button makes its parents
-- and the frame it is anchored to protected, and the dialog (shared by every question of the diary) could then no
-- longer be shown, hidden or moved during a fight. It is only shown out of a fight and hidden when a fight begins.
local function secureReload(d)
    if d.reloadBtn ~= nil then return d.reloadBtn end
    local ok, b = pcall(CreateFrame, "Button", nil, UIParent, "SecureActionButtonTemplate")
    if not (ok and b) then d.reloadBtn = false return false end
    b:SetAttribute("type", "macro")
    b:SetAttribute("macrotext", "/reload")
    b:RegisterForClicks("AnyUp", "AnyDown")
    b:SetFrameStrata("FULLSCREEN_DIALOG")
    b:SetFrameLevel(d:GetFrameLevel() + 60)
    b:Hide()
    b:SetScript("PreClick", function()
        local fn = d.preReload
        d.preReload = nil
        if fn then fn() end
    end)
    b:HookScript("OnEnter", function() d.ok.hover = true K.Repaint(d.ok) end)
    b:HookScript("OnLeave", function() d.ok.hover = nil K.Repaint(d.ok) end)
    d.reloadBtn = b
    return b
end

-- lays the secure button over a frame by the frame's place on the screen (out of a fight only)
local function cover(b, target)
    local l, bt, w, h = target:GetRect()
    if not (l and w and w > 0 and h > 0) then return false end
    local k = target:GetEffectiveScale() / UIParent:GetEffectiveScale()
    b:ClearAllPoints()
    b:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", l * k, bt * k)
    b:SetSize(w * k, h * k)
    return true
end

-- when a fight begins the secure button goes (the event comes just before the lockdown); afterwards it is
-- not shown again by itself: the OK of the dialog then tells to type /reload
WFD:On("PLAYER_REGEN_DISABLED", function()
    if dlg and dlg.reloadBtn then dlg.reloadBtn:Hide() end
end)

-- (check: a line to tick; onOk gets as its second value whether it is ticked)
-- opt = { title, text, ok, danger, onOk, check, input = { value, numeric, max, lines }, cancel, reload }
-- (input.lines: a text of several lines, that many lines high)
-- reload = true: OK reloads the interface (after onOk)
local function openDialog(opt)
    dlg = dlg or buildDialog()
    local d = dlg
    local owner = UI.holder and UI.holder:IsShown() and UI.holder or UIParent
    d:ClearAllPoints()
    d:SetAllPoints(owner)
    d:SetScale(owner == UIParent and 1 or owner:GetScale())
    d.title:SetText(opt.title or "")
    d.text:SetText(opt.text or "")
    d.text:SetShown(opt.text ~= nil and opt.text ~= "")
    d.ok.style = opt.danger and "danger" or "primary"
    d.ok:SetLabel(opt.ok or OKAY or "OK")
    d.cancel:SetLabel(opt.cancel or L["Cancel"])
    local multi = opt.input and opt.input.lines
    d.ok.onClick = function()
        local v = opt.input and (multi and d.multi or d.input):GetText()
        d:Hide()
        if opt.onOk then opt.onOk(v, opt.check ~= nil and d.check.box.done or false) end
    end
    local bw = multi and 460 or 380
    d.title:SetWidth(bw - 36)
    local y = 16 + d.title:GetStringHeight() + 10
    if d.text:IsShown() then
        d.text:SetWidth(bw - 36)
        y = y + d.text:GetStringHeight() + 14
    end
    d.input:ClearAllPoints()
    d.area:ClearAllPoints()
    d.area:Hide()
    if multi then
        local _, size = UI.TypeFont("body")
        local h = floor(multi * (size + 4) + 16)
        d.area:SetPoint("TOPLEFT", d.box, "TOPLEFT", 18, -y)
        d.area:SetPoint("RIGHT", d.box, "RIGHT", -18, 0)
        d.area:SetHeight(h)
        d.multi:SetWidth(460 - 36 - 16)
        d.multi:SetMaxLetters(opt.input.max or 2000)
        d.multi:SetText(opt.input.value or "")
        d.areaScroll:SetVerticalScroll(0)
        d.area:Show()
        d.input:Hide()
        y = y + h + 14
    elseif opt.input then
        d.input:SetPoint("TOPLEFT", d.box, "TOPLEFT", 18, -y)
        d.input:SetPoint("RIGHT", d.box, "RIGHT", -18, 0)
        d.input:SetNumeric(opt.input.numeric and true or false)
        d.input:SetMaxLetters(opt.input.max or 60)
        d.input:SetText(opt.input.value or "")
        d.input:Show()
        y = y + 30 + 14
    else
        d.input:Hide()
    end
    if opt.check and not d.check then
        local c = CreateFrame("Button", nil, d.box)
        c.box = K.CheckBox(c)
        c.box:SetPoint("TOPLEFT", 0, 0)
        c.label = K.Text(c, "body", "ink")
        c.label:SetPoint("TOPLEFT", 26, -1)
        c:SetScript("OnClick", function(self) self.box:SetDone(not self.box.done) end)
        d.check = c
    end
    if d.check then d.check:SetShown(opt.check ~= nil) end
    if opt.check then
        local c = d.check
        c.box:Fit(18)
        c.box:SetDone(false)
        c.label:SetWidth(bw - 36 - 26)
        c.label:SetText(opt.check)
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", d.box, "TOPLEFT", 18, -y)
        c:SetSize(bw - 36, max(20, c.label:GetStringHeight() + 2))
        y = y + c:GetHeight() + 14
    end
    d.ok:ClearAllPoints()
    d.ok:SetPoint("TOPRIGHT", d.box, "TOPRIGHT", -18, -y)
    d.cancel:ClearAllPoints()
    d.cancel:SetPoint("RIGHT", d.ok, "LEFT", -8, 0)
    d.box:SetHeight(y + d.ok:GetHeight() + 18)
    local fighting = InCombatLockdown and InCombatLockdown()
    local rb = not fighting and secureReload(d)
    if rb then rb:Hide() end
    if opt.reload then
        -- the plain OK (in a fight, an old client, or before the secure button lies over it): the player reloads
        -- by hand
        local onOk = opt.onOk
        d.ok.onClick = function()
            d:Hide()
            if onOk then onOk() end
            print("|cffffd100WoW Forever Diary:|r " .. L["Type /reload to finish."])
        end
        if rb then
            d.preReload = onOk
            -- a frame later, when the dialog has its place: the secure button over the OK
            C_Timer.After(0, function()
                if d:IsShown() and not (InCombatLockdown and InCombatLockdown()) and cover(rb, d.ok) then rb:Show() end
            end)
        end
    end
    d.box:SetWidth(multi and 460 or 380)
    d:Show()
    if multi then
        d.multi:SetFocus()
    elseif opt.input then
        d.input:SetFocus()
        d.input:HighlightText()
    end
end

-- a question with two answers; onOk runs on the first
function UI:Confirm(opt) openDialog(opt) end

-- the interface has to be reloaded to finish something: the player is asked, and the button reloads
function UI:AskReload(text)
    openDialog({ title = L["Reload the interface"], text = text, ok = L["Reload now"], reload = true })
end
-- a value to type; onOk(text) runs with what was typed
function UI:Ask(opt)
    opt.input = opt.input or {}
    openDialog(opt)
end
function K.CloseDialog()
    if dlg and dlg:IsShown() then dlg:Hide() return true end
    return false
end

------------------------------------------------------------------------
-- Materials: the leather of the binding, the dark leaf of the pages, gold leaf. Drawn once per style (the classic
-- styles use the book's own textures, Modern and Strong contrast stay flat) and swapped when the style changes.
------------------------------------------------------------------------
local CLASSIC = { codex = true, parchment = true }
local function tokenAt(key)
    local t = UI.T[key]
    return { t[1], t[2], t[3], t[4] or 1 }
end

local function leather(f, dark)
    local art = UI.TiledArt(f, UI.BINDING_ART, "BACKGROUND", 1)
    if not art then
        local g = UI.GradRect(f, "VERTICAL", { 0.08, 0.04, 0.02, 1 }, { 0.24, 0.13, 0.07, 1 }, "BACKGROUND", 1)
        g:SetAllPoints()
    end
    -- light from above, the lower part in shadow
    local shade = UI.GradRect(f, "VERTICAL", { 0, 0, 0, dark and 0.55 or 0.40 }, { 0, 0, 0, dark and 0.25 or 0 }, "BACKGROUND", 2)
    shade:SetAllPoints()
    UI.EdgeFade(f, "TOP", 30, { 1, 0.80, 0.55 }, 0.06, "BACKGROUND", 3)
end

-- kind: "cover" (the binding of the window: head, register and book all lie on it; the darker leather, so the
-- writing of the register keeps its contrast), "leather" (a rim), "dark" (small windows), "card"
function K.Material(f, kind)
    UI.Themed(f, function(fr)
        local classic = CLASSIC[UI.THEME or "codex"]
        if kind == "card" then
            -- a soft shadow below and to the right: the card lies on the desk
            for i, off in ipairs({ { 2, 3, 0.22 }, { 4, 6, 0.10 } }) do
                local sh = UI.Fill(fr, { 0, 0, 0 }, "BACKGROUND", -2 + i, off[3])
                sh:SetPoint("TOPLEFT", fr, "TOPLEFT", off[1], -off[2])
                sh:SetPoint("BOTTOMRIGHT", fr, "BOTTOMRIGHT", off[1], -off[2])
            end
            local base = UI.Fill(fr, tokenAt("card"), "BACKGROUND", 1)
            base:SetAllPoints()
            local sheen = UI.GradRect(fr, "VERTICAL", { 0, 0, 0, classic and 0.18 or 0.06 }, { 1, 0.92, 0.75, classic and 0.06 or 0.03 }, "BACKGROUND", 2)
            sheen:SetAllPoints()
            return
        end
        if not classic then
            local key = kind == "dark" and "panel" or "frame"
            local base = UI.Fill(fr, tokenAt(key), "BACKGROUND", 1)
            base:SetAllPoints()
            local g = UI.GradRect(fr, "VERTICAL", { 0, 0, 0, 0.10 }, { 1, 1, 1, 0.025 }, "BACKGROUND", 2)
            g:SetAllPoints()
            return
        end
        leather(fr, kind == "dark" or kind == "cover")
    end)
    return f
end

-- a line of gold leaf that fades out at both ends, with a small diamond in the middle (diamond = false: without)
function K.GoldRule(parent, diamond)
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(9)
    f.l = K.Fill(f, "gold", "ARTWORK", 0)
    f.r = K.Fill(f, "gold", "ARTWORK", 0)
    f.l:SetHeight(1)
    f.r:SetHeight(1)
    f.l:SetPoint("LEFT", f, "LEFT", 0, 0)
    f.l:SetPoint("RIGHT", f, "CENTER", diamond == false and 0 or -6, 0)
    f.r:SetPoint("LEFT", f, "CENTER", diamond == false and 0 or 6, 0)
    f.r:SetPoint("RIGHT", f, "RIGHT", 0, 0)
    local function fade(s)
        local r, g, b = UI.Tok("gold")
        UI.Gradient(s.l, "HORIZONTAL", { r, g, b, 0 }, { r, g, b, 0.75 })
        UI.Gradient(s.r, "HORIZONTAL", { r, g, b, 0.75 }, { r, g, b, 0 })
        if s.d then s.d:SetVertexColor(r, g, b, 1) end
    end
    if diamond ~= false then
        f.d = UI.Diamond(f, 6, { 1, 1, 1, 1 }, "ARTWORK", 1)
        f.d:SetPoint("CENTER")
    end
    UI.Skin.Add(f, fade)
    return f
end

-- The ornament under the title of a page, as in the old book (0.3.x): two lines of gold that fade towards the
-- ends, a diamond in the ink of the headings in the middle and a small one on either side. f:SetWidth sets its width.
function K.Divider(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(240, 9)
    f.l = f:CreateTexture(nil, "ARTWORK")
    f.l:SetTexture(UI.WHITE)
    f.l:SetHeight(1)
    f.l:SetPoint("LEFT", f, "LEFT", 0, 0)
    f.l:SetPoint("RIGHT", f, "CENTER", -14, 0)
    f.r = f:CreateTexture(nil, "ARTWORK")
    f.r:SetTexture(UI.WHITE)
    f.r:SetHeight(1)
    f.r:SetPoint("LEFT", f, "CENTER", 14, 0)
    f.r:SetPoint("RIGHT", f, "RIGHT", 0, 0)
    f.d = UI.Diamond(f, 7, { 1, 1, 1, 1 }, "ARTWORK", 2)
    f.d:SetPoint("CENTER")
    f.d1 = UI.Diamond(f, 3, { 1, 1, 1, 1 }, "ARTWORK", 2)
    f.d1:SetPoint("CENTER", f, "CENTER", -8, 0)
    f.d2 = UI.Diamond(f, 3, { 1, 1, 1, 1 }, "ARTWORK", 2)
    f.d2:SetPoint("CENTER", f, "CENTER", 8, 0)
    UI.Skin.Add(f, function(s)
        local r, g, b = UI.Tok("gold")
        UI.Gradient(s.l, "HORIZONTAL", { r, g, b, 0 }, { r, g, b, 0.85 })
        UI.Gradient(s.r, "HORIZONTAL", { r, g, b, 0.85 }, { r, g, b, 0 })
        s.d:SetVertexColor(UI.Tok("rubric"))
        s.d1:SetVertexColor(UI.Tok("muted"))
        s.d2:SetVertexColor(UI.Tok("muted"))
    end)
    return f
end

-- The gilt headpiece over the title of a page or a chapter (10.12.: the filigree of the cover carried onto the
-- pages; Media/foliant/headpiece, drawn in the upper 18 rows of 32). In Modern and Strong contrast it is a flat
-- piece in the accent. K.HEADPIECE_H: the room it takes, the gap below it included.
K.HEADPIECE_H = 18 + 4
function K.Headpiece(parent)
    local t = parent:CreateTexture(nil, "ARTWORK", nil, 1)
    t:SetTexture("Interface\\AddOns\\" .. ADDON .. "\\Media\\foliant\\headpiece")
    t:SetTexCoord(0, 1, 0, 18 / 32)
    t:SetSize(128, 18)
    UI.Skin.Add(t, function(s)
        local flatStyle = not CLASSIC[UI.THEME or "codex"]
        s:SetDesaturated(flatStyle)
        if flatStyle then s:SetVertexColor(UI.Tok("gold")) else s:SetVertexColor(1, 1, 1, 1) end
    end)
    return t
end

-- the colour of the title of a page: the ink of the headings in the styles of the book (gold on leather, red on
-- parchment), the colour of headings elsewhere
function K.PageTitleKey()
    return UI.THEME == "parchment" and "rubric" or "title"
end

-- An arrow in the corner at the foot of a page, as in the old book (the spell book's arrows of the game):
-- dir -1 back, 1 on; tip: the word for the tooltip.
-- The arrow grows with the writing (K.CornerArrowSize), or it looks lost beside big writing.
-- From entry to entry (a quest, a creature, a person, a day): two links in ink at the foot of the page, "< Previous"
-- left and "Next >" right of the leaf's number, clear of the dog's ears (34 px in the outer corners) and as far in
-- on both sides. One that leads nowhere stays, dimmed. (Book controls S2: they replace the yellow arrow buttons.)
K.CORNER_IN = 34 + 8
-- room kept free at each side of the running head of the right page: its leaf number ("Blatt 12 von 14", some 100 px
-- at the size of the writing, 28 from the edge) and a clear gap of 14 before it
function K.HeadClear() return floor(28 + 100 * UI.FK() + 14 + 0.5) end

function K.CornerArrowSize() return floor(18 * UI.FK() + 0.5) end          -- (the height of the line they take)
function K.PlaceCornerArrows(prev, prevPage, nxt, nextPage)
    if prev then
        prev:ClearAllPoints()
        prev:SetPoint("BOTTOMLEFT", prevPage, "BOTTOMLEFT", K.CORNER_IN, 6)
        -- (the way back after a link stands beside it)
        prevPage.cornerPrev, prev.backPage = prev, prevPage
        -- (and moves with it: the arrow may be shown, or grow with the writing, after it was placed; at 175 % the two
        -- stood in each other, layoutcheck 27.12.)
        if not prev.backHook then
            prev.backHook = true
            local function follow()
                local page = prev.backPage
                local sp = page.spread or page.PlaceBack and page
                if sp and page.cornerPrev == prev then sp:PlaceBack() end
            end
            prev:HookScript("OnShow", follow)
            prev:HookScript("OnHide", follow)
            prev:HookScript("OnSizeChanged", follow)
        end
        local sp = prevPage.spread or prevPage.PlaceBack and prevPage          -- (one sheet: placed on the book itself)
        if sp then sp:PlaceBack() end
    end
    if nxt then
        nxt:ClearAllPoints()
        nxt:SetPoint("BOTTOMRIGHT", nextPage, "BOTTOMRIGHT", -K.CORNER_IN, 6)
    end
end
-- The controls of the views (the links from entry to entry at the foot of a page): each view says which are its
-- own by making them here, and the shell takes all of them away on every change of place (K.HideControls); the
-- view that is opened shows again what belongs to it, so nothing of the place before stays standing
K.CONTROLS = setmetatable({}, { __mode = "k" })
function K.Control(b)
    K.CONTROLS[b] = true
    return b
end
function K.HideControls()
    for b in pairs(K.CONTROLS) do b:Hide() end
end

function K.CornerArrow(parent, dir, tip, onClick)
    local b = K.Control(CreateFrame("Button", nil, parent))
    b:SetFrameLevel(parent:GetFrameLevel() + 20)
    b.dir = dir
    b.text = K.Text(b, "small", "ink", dir < 0 and "LEFT" or "RIGHT")
    b.text:SetWordWrap(false)
    b.text:SetPoint(dir < 0 and "LEFT" or "RIGHT")
    b.label = tip
    local function paint(self)
        local on = self:IsEnabled()
        K.Recolor(self.text, (not on) and "muted" or (self.hover and "rubric" or "ink"))
        self:SetAlpha(on and 1 or 0.45)
        local t = self.label or ""
        self.text:SetText(dir < 0 and ("\194\171 " .. t) or (t .. " \194\187"))          -- (guillemets)
        self:SetSize((self.text:GetStringWidth() or 40) + 4, max(16, (self.text:GetStringHeight() or 12) + 4))
    end
    b.Paint = paint
    local setEnabled = b.SetEnabled
    function b:SetEnabled(on) setEnabled(self, on) paint(self) end
    function b:SetLabel(t) self.label = t paint(self) end
    b:SetScript("OnEnter", function(self) self.hover = true paint(self) end)
    b:SetScript("OnLeave", function(self) self.hover = nil paint(self) end)
    b:SetScript("OnClick", function() onClick() end)
    UI.Skin.Add(b, paint)
    paint(b)
    return b
end

-- The head of a page that is not a report: the title large and centred, an optional line in capitals below it,
-- then the ornament. h:Place(x, y, w, title, sub) puts it at x, y (y counted down from the top of the parent)
-- across the width w and gives back the y where the page goes on.
function K.PageHead(parent)
    local h = { title = K.Text(parent, "display", "title", "CENTER"), sub = K.Text(parent, "small", "muted", "CENTER") }
    h.div = K.Divider(parent)
    h.orn = K.Headpiece(parent)
    function h:Place(x, y, w, title, sub)
        w = max(60, w)
        self.orn:ClearAllPoints()
        self.orn:SetPoint("TOP", parent, "TOPLEFT", x + w / 2, -y)
        self.orn:Show()
        y = y + K.HEADPIECE_H
        K.Recolor(self.title, K.PageTitleKey(), "display")
        self.title:SetWidth(w)
        self.title:SetText(title or "")
        self.title:ClearAllPoints()
        self.title:SetPoint("TOP", parent, "TOPLEFT", x + w / 2, -y)
        self.title:Show()
        y = y + self.title:GetStringHeight() + 6
        self.sub:SetShown(sub ~= nil and sub ~= "")
        if self.sub:IsShown() then
            self.sub:SetWidth(w)
            self.sub:SetText(sub)
            self.sub:ClearAllPoints()
            self.sub:SetPoint("TOP", parent, "TOPLEFT", x + w / 2, -y)
            y = y + self.sub:GetStringHeight() + 6
        end
        self.div:SetWidth(min(240, w))
        self.div:ClearAllPoints()
        self.div:SetPoint("TOP", parent, "TOPLEFT", x + w / 2, -y - 2)
        self.div:Show()
        return y + 9 + 16
    end
    function h:SetShown(on)
        self.title:SetShown(on)
        self.orn:SetShown(on)
        self.sub:SetShown(on and (self.sub:GetText() or "") ~= "")
        self.div:SetShown(on)
    end
    return h
end

-- small gold diamonds in the four corners of a frame (the old book's corner pieces)
function K.Corners(f, size, inset)
    size, inset = size or 6, inset or 5
    f.corners = {}
    for _, pt in ipairs({ { "TOPLEFT", 1, -1 }, { "TOPRIGHT", -1, -1 }, { "BOTTOMLEFT", 1, 1 }, { "BOTTOMRIGHT", -1, 1 } }) do
        local d = UI.Diamond(f, size, { 1, 1, 1, 1 }, "OVERLAY", 3)
        d:SetPoint("CENTER", f, pt[1], pt[2] * inset, pt[3] * inset)
        f.corners[#f.corners + 1] = d
    end
    UI.Skin.Add(f, function(s)
        local classic = CLASSIC[UI.THEME or "codex"]
        for _, d in ipairs(s.corners) do
            d:SetVertexColor(UI.Tok("gold", 0.85))
            d:SetShown(classic)
        end
    end)
    return f
end

------------------------------------------------------------------------
-- A floating window beside the game, in the style of the travel desk: the panel of the style with a gold edge,
-- a title that can be dragged, a close button. Its place is kept (WFD.S.floatPos[name]); Escape closes it.
-- f.body is the frame to fill (below the title).
------------------------------------------------------------------------
function K.Floating(name, w, h, title)
    local gname = "WoWForeverDiary" .. name
    local f = K.Box(UIParent, "panel", "gold")
    _G[gname] = f
    tinsert(UISpecialFrames, gname)
    f:SetSize(w, h)
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    K.Material(f, "dark")
    K.Corners(f)
    -- a soft shadow below and to the right
    local sh = UI.Fill(f, { 0, 0, 0 }, "BACKGROUND", -8, 0.35)
    sh:SetPoint("TOPLEFT", 4, -6)
    sh:SetPoint("BOTTOMRIGHT", 4, -6)
    f.title = K.Text(f, "heading", "railTitle")
    f.title:SetPoint("TOPLEFT", 16, -14)
    f.title:SetPoint("RIGHT", f, "RIGHT", -46, 0)
    f.title:SetWordWrap(false)
    f.title:SetText(title or "")
    f.close = K.IconButton(f, "close", nil, function() f:Hide() end, 26)
    f.close:SetFlat(true)
    f.close:SetPoint("TOPRIGHT", -10, -9)
    f.rule = K.GoldRule(f, false)
    f.rule:SetPoint("TOPLEFT", 12, -42)
    f.rule:SetPoint("TOPRIGHT", -12, -42)
    f.body = CreateFrame("Frame", nil, f)
    f.body:SetPoint("TOPLEFT", 16, -54)
    f.body:SetPoint("BOTTOMRIGHT", -16, 14)
    -- dragged by its title
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(s) s:StartMoving() end)
    f:SetScript("OnDragStop", function(s)
        s:StopMovingOrSizing()
        local p, _, rp, x, y = s:GetPoint(1)
        if WFD.S and p then
            WFD.S.floatPos = WFD.S.floatPos or {}
            WFD.S.floatPos[name] = { p, rp, x, y }
        end
    end)
    function f:Place(dx, dy)
        local p = WFD.S and WFD.S.floatPos and WFD.S.floatPos[name]
        self:ClearAllPoints()
        if p then self:SetPoint(p[1], UIParent, p[2], p[3], p[4])
        else self:SetPoint("CENTER", UIParent, "CENTER", dx or 0, dy or 0) end
    end
    f:Place()
    f:Hide()
    return f
end

------------------------------------------------------------------------
-- An empty place: a sign, what belongs here, how it fills, and where useful a button to start
-- (f:Set(icon, title, hint, label, onClick); f:Measure(w) lays it out and gives its height)
------------------------------------------------------------------------
function K.Empty(parent)
    local f = CreateFrame("Frame", nil, parent)
    f.ring = UI.Circle(f, 72, { 1, 1, 1, 1 }, "ARTWORK", 0)
    f.ring:SetPoint("TOP", 0, 0)
    f.icon = f:CreateTexture(nil, "ARTWORK", nil, 2)
    f.icon:SetSize(60, 60)
    f.icon:SetPoint("CENTER", f.ring, "CENTER")
    f.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    UI.Round(f.icon, f)
    f.title = K.Text(f, "heading", "title", "CENTER")
    f.hint = K.Text(f, "body", "soft", "CENTER")
    f.hint:SetSpacing(3)
    f.button = K.Button(f, "", "primary")
    -- (a second way, to what goes on today)
    f.second = K.Button(f, L["To the page of today"], "ghost", function() UI.Router.Go({ view = "start" }) end)
    UI.Skin.Add(f, function(s) s.ring:SetVertexColor(UI.Tok("gold", 0.55)) end)
    function f:Set(icon, title, hint, label, onClick)
        self.icon:SetTexture(icon or UI.Icon("journal"))
        self.title:SetText(title or "")
        self.title:SetShown(title ~= nil and title ~= "")
        self.hint:SetText(hint or "")
        self.button:SetShown(label ~= nil and onClick ~= nil)
        self.second:SetShown(self.button:IsShown())
        if label then self.button:SetLabel(label) self.button.onClick = function() onClick() end end
    end
    function f:Measure(w)
        w = max(120, min(w, 480))
        self:SetWidth(w)
        local y = 72 + 12
        if self.title:IsShown() then
            self.title:SetWidth(w)
            self.title:ClearAllPoints()
            self.title:SetPoint("TOP", self, "TOP", 0, -y)
            y = y + self.title:GetStringHeight() + 8
        end
        self.hint:SetWidth(w)
        self.hint:ClearAllPoints()
        self.hint:SetPoint("TOP", self, "TOP", 0, -y)
        y = y + self.hint:GetStringHeight() + 14
        if self.button:IsShown() then
            self.button:ClearAllPoints()
            self.button:SetPoint("TOP", self, "TOP", 0, -y)
            y = y + self.button:GetHeight() + 8
            self.second:ClearAllPoints()
            self.second:SetPoint("TOP", self, "TOP", 0, -y)
            y = y + self.second:GetHeight()
        end
        self:SetHeight(y)
        return y
    end
    return f
end

-- an edit field in the style of the desk (one line)
-- a line of writing set smaller until it fits w, not below lo: the first guess by the ratio of the widths, then a
-- point less while it is still too wide (writing does not shrink in exact proportion: "Gewässer und Angelzeug" was
-- 145 px in 142 after one guess, layoutcheck 9.12.)
function K.ShrinkTo(fs, font, size, flags, lo, w, tw)
    local s = max(lo, floor(size * w / max(1, tw)))
    fs:SetFont(font, s, flags or "")
    local function width() return (fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth()) or fs:GetStringWidth() or 0 end
    while s > lo and width() > w - 1 do
        s = s - 1
        fs:SetFont(font, s, flags or "")
    end
    return width() <= w - 1
end

function K.Edit(parent, w)
    local e = CreateFrame("EditBox", nil, parent)
    e:SetSize(w or 200, 30)
    e:SetAutoFocus(false)
    e:SetTextInsets(4, 4, 0, 0)
    e:SetFontObject(ChatFontNormal)
    -- a line to write on, as in a printed form: no box, a rule of ink under the writing that turns to the accent
    -- while one writes (Einheit-Plan step 4)
    e.rule = e:CreateTexture(nil, "ARTWORK")
    e.rule:SetTexture(UI.WHITE)
    e.rule:SetHeight(1)
    e.rule:SetPoint("BOTTOMLEFT", 2, 3)
    e.rule:SetPoint("BOTTOMRIGHT", -2, 3)
    local function frame(s)
        local focus = s:HasFocus()
        local r, g, b = Tok(focus and "gold" or "soft")
        s.rule:SetVertexColor(r, g, b, focus and 0.9 or 0.6)
        s.rule:SetHeight(focus and 2 or 1)
    end
    Skin.Add(e, function(s)
        local font, size = UI.TypeFont("body")
        s:SetFont(font, size, "")
        s:SetTextColor(Tok("ink"))
        frame(s)
    end)
    e:SetScript("OnEditFocusGained", frame)
    e:SetScript("OnEditFocusLost", frame)
    return e
end

-- The open book of a view: the two pages of the folio (UI/Shell) lie under it, so it draws no paper of its own, only
-- what is written on the pages: the running heads, the folio at the foot, the stains of the parchment. b.left and
-- b.right are the two pages; b:Lay(split) puts the fold split points from the left (nil: one page, b.right is the
-- whole sheet). In the folio the fold is always in the middle (K.TwoPages, K.Fold).
function K.Spread(parent)
    local b = CreateFrame("Frame", nil, parent)
    b.left = CreateFrame("Frame", nil, b)
    b.right = CreateFrame("Frame", nil, b)
    b.left.spread, b.right.spread = b, b
    -- (the shadow of the fold is on the pages of the folio; this one only marks the place, for the layout check)
    b.fold = CreateFrame("Frame", nil, b)
    b.fold.Place = function() end
    b.fold:Hide()
    -- the running heads at the top of the pages (left: the parts of the open book, see b:SetNav, or the name of a place
    -- outside the seven books; right: the book, or what is open)
    b.heads = {}
    for i = 1, 2 do
        local t = K.Text(b, "small", "gold", "CENTER")
        t:SetWordWrap(false)
        b.heads[i] = t
    end
    -- one sheet: over an open entry the head is the way back to the list
    b.headBtn = CreateFrame("Button", nil, b)
    b.headBtn:SetFrameLevel(b:GetFrameLevel() + 32)
    b.headBtn:SetScript("OnClick", function()
        local go = not b.split and b.sheetBack and b.headList and b.headList()
        if go then GameTooltip:Hide() go() end
    end)
    b.headBtn:SetScript("OnEnter", function()
        if not b.split and b.sheetBack then K.Recolor(b.heads[1], "title") end
    end)
    b.headBtn:SetScript("OnLeave", function() K.Recolor(b.heads[1], "gold") GameTooltip:Hide() end)
    -- the running head of the part leads back to its list (b.headList: a function that gives the way there, or
    -- nil while the list is already in sight)
    b.headBtn2 = CreateFrame("Button", nil, b)
    b.headBtn2:SetFrameLevel(b:GetFrameLevel() + 32)
    b.headBtn2:SetScript("OnClick", function()
        local go = b.headList and b.headList()
        if go then GameTooltip:Hide() go() end
    end)
    b.headBtn2:SetScript("OnEnter", function(self)
        local go, name = nil, nil
        if b.headList then go, name = b.headList() end
        if go then
            K.Recolor(b.heads[2], "title")
            K.ShowTip(self, L["Back to the list"], name and { name } or nil, "ANCHOR_BOTTOM")
        end
    end)
    b.headBtn2:SetScript("OnLeave", function() K.Recolor(b.heads[2], "gold") GameTooltip:Hide() end)
    -- shorts: shorter forms of the right head, tried in turn where the whole one does not fit
    function b:SetHeads(l, r, list, shorts)
        self.headL, self.headR, self.headList, self.headShorts = l, r, list, shorts
        self:PlaceHeads()
        if self.PaintWear then self:PaintWear() end
    end
    -- The line of neighbours (0.5.3): the parts of the open book as words over the left page, the open one underlined;
    -- below them the filters of a family of parts (UI.NavRows). Where a line is full the words go on in the next one,
    -- and the page below begins that much lower (b:Room).
    b.nav, b.navWords = nil, {}
    b.navRule = K.Fill(b, "line", "ARTWORK", 0)
    b.navRule:SetHeight(1)
    b.navRule:Hide()
    local function navWord(i)
        local w = b.navWords[i]
        if w then return w end
        w = CreateFrame("Button", nil, b)
        w:SetFrameLevel(b:GetFrameLevel() + 32)
        w.fs = K.Text(w, "nav", "soft")
        w.fs:SetPoint("LEFT", 0, 0)
        -- something new in this part: the same small diamond as at the tab, no figure
        w.newDia = UI.Diamond(w, 5, { 1, 1, 1, 1 }, "OVERLAY", 2)
        w.newDia:SetPoint("CENTER", w.fs, "TOPRIGHT", 5, -4)
        w.fs:SetWordWrap(false)
        w.line = w:CreateTexture(nil, "ARTWORK")
        w.line:SetTexture(UI.WHITE)
        w.line:SetPoint("TOPLEFT", w.fs, "BOTTOMLEFT", 0, -1)
        w.line:SetPoint("TOPRIGHT", w.fs, "BOTTOMRIGHT", 0, -1)
        w.line:SetHeight(1)
        function w:Paint(hover)
            local on = self.item and self.item.on
            K.Recolor(self.fs, (on or hover) and "title" or self.filter and "gold" or "soft")
            K.Thin(self.line)
            self.line:SetShown(on and true or false)
            local r, g, bl = UI.Tok("gold")
            self.line:SetVertexColor(r, g, bl, 1)
            self.newDia:SetVertexColor(r, g, bl, 1)
            self.newDia:SetShown(self.item ~= nil and not on and (self.item.new or 0) > 0)
        end
        w:SetScript("OnEnter", function(self)
            self:Paint(true)
            if self.newDia:IsShown() then K.ShowTip(self, self.item.label, { string.format(L["%d new since I last read"], self.item.new) }) end
        end)
        w:SetScript("OnLeave", function(self) self:Paint(false) GameTooltip:Hide() end)
        w:SetScript("OnClick", function(self)
            if self.item then UI.Router.Go(self.item.route, self.item.opts or { nav = true }) end
        end)
        UI.Skin.Add(w, function() w:Paint(false) end)
        b.navWords[i] = w
        return w
    end
    function b:SetNav(rows)
        self.nav = rows
        self:PlaceNav()
    end
    -- lays the words out and tells how much room they take at the head of the page
    function b:PlaceNav()
        local n, base = 0, K.HeadRoom()
        local room = base
        if self.nav then
            local k = UI.FK()
            local _, size = UI.TypeFont("nav")
            local rowH = floor(size + 7.5)
            local W = self:GetWidth() or 0
            if W < 60 and self.navW then W = self.navW end
            self.navW = W
            -- (one sheet: clear of "Leaf 1 of 3" at the right)
            local right = K.TwoPages() and K.Fold(W) - 20 or W - K.HeadClear()
            local gap, y = floor(13 * k + 0.5), 7
            for ri, row in ipairs(self.nav) do
                local x = 20
                for _, item in ipairs(row) do
                    n = n + 1
                    local w = navWord(n)
                    w.item, w.filter = item, ri > 1
                    w.fs:SetText(item.label)
                    local tw = math.ceil(w.fs:GetStringWidth() or 0)
                    if x > 20 and x + tw > right then x, y = 20, y + rowH end
                    w:SetSize(max(1, tw), rowH)
                    -- (on a whole unit: in the middle of its line the word could end on half a point of the screen, and
                    -- the line under it, one point high, was not drawn at all; 150 %, measured 27.12.)
                    w.fs:ClearAllPoints()
                    w.fs:SetPoint("TOPLEFT", 0, -max(0, floor((rowH - (w.fs:GetStringHeight() or 0)) / 2)))
                    w:ClearAllPoints()
                    w:SetPoint("TOPLEFT", self, "TOPLEFT", x, -y)
                    w:Paint(false)
                    -- (room for the diamond of something new, so that it does not lean on the next word)
                    x = x + tw + gap + (w.newDia:IsShown() and 6 or 0)
                end
                y = y + rowH
            end
            room = max(base, y + 5)
            self.navRule:ClearAllPoints()
            self.navRule:SetPoint("TOPLEFT", self, "TOPLEFT", 20, -(room - 3))
            self.navRule:SetWidth(max(1, right - 20))
            K.Thin(self.navRule)
        end
        self.navN, self.navRoom = n, room
        self:ShowNav()
        return room
    end
    -- (one sheet: an open entry has the way back to its list in the place of the words)
    function b:ShowNav()
        local on = self.nav ~= nil and not (not self.split and self.sheetBack)
        for i, w in ipairs(self.navWords) do w:SetShown(on and i <= (self.navN or 0)) end
        self.navRule:SetShown(on)
    end
    -- the room of the running heads on this book
    function b:Room() return self:PlaceNav() end

    -- The way back after a link, at the foot of the left page: "Back: Today" (go, name; nil: none)
    b.back = CreateFrame("Button", nil, b)
    b.back:SetFrameLevel(b:GetFrameLevel() + 34)
    b.back.fs = K.Text(b.back, "small", "gold")
    b.back.fs:SetPoint("BOTTOMLEFT", 0, 2)          -- (on a whole unit, or its line may be lost, see PlaceNav)
    b.back.fs:SetWordWrap(false)
    b.back.line = b.back:CreateTexture(nil, "ARTWORK")
    b.back.line:SetTexture(UI.WHITE)
    b.back.line:SetHeight(1)
    b.back.line:SetPoint("TOPLEFT", b.back.fs, "BOTTOMLEFT", 0, -1)
    b.back.line:SetPoint("TOPRIGHT", b.back.fs, "BOTTOMRIGHT", 0, -1)
    function b.back:Paint(hover)
        K.Recolor(self.fs, hover and "title" or "gold")
        K.Thin(self.line)
        local r, g, bl = UI.Tok("gold")
        self.line:SetVertexColor(r, g, bl, hover and 0.9 or 0.45)
    end
    b.back:SetScript("OnEnter", function(self) self:Paint(true) end)
    b.back:SetScript("OnLeave", function(self) self:Paint(false) end)
    b.back:SetScript("OnClick", function(self) if self.go then self.go() end end)
    b.back:Hide()
    UI.Skin.Add(b.back, function() b.back:Paint(false) end)
    function b:SetBack(go, name)
        self.back.go, self.back.name = go, name
        self:PlaceBack()
    end
    function b:PlaceBack()
        local o = self.back
        -- (one sheet: over an open entry stand the arrows to the entries beside it, and its head leads back)
        local on = o.go ~= nil and not (not self.split and self.sheetBack)
        o:SetShown(on)
        if on then
            -- (in the middle of the left page, between the dog's ear or the arrow in the corner and the fold; on one
            -- sheet between the corner and the number of the leaf in the middle)
            local W = self.split or self:GetWidth() or 400
            local prev = (self.split and self.left or self.right).cornerPrev
            if not self.split and not (prev and prev:IsShown()) then prev = self.cornerPrev end
            local x1 = prev and prev:IsShown() and K.CORNER_IN + (prev:GetWidth() or 0) + 8 or K.CORNER_IN
            local x2 = W - K.CORNER_IN
            if not self.split then
                local t = self.orn[2].text
                local tw = t:IsShown() and (t.GetUnboundedStringWidth and t:GetUnboundedStringWidth() or t:GetStringWidth()) or 0
                x2 = W / 2 - max(24, tw / 2) - 8
            end
            local room = max(0, x2 - x1)
            o.fs:SetWidth(0)
            o.fs:SetText(string.format(L["Back: %s"], o.name or ""))
            -- (no room for the name: "Back" alone; big writing on one sheet, play test 22.12.)
            if (o.fs:GetStringWidth() or 0) > room then o.fs:SetText(L["Back"]) end
            local w = math.ceil(o.fs:GetStringWidth() or 0)
            if w > room then o:Hide() end
            local mid = self.split and W / 2 or W / 4 + 10
            o:ClearAllPoints()
            o:SetPoint("BOTTOM", self, "BOTTOMLEFT", max(x1 + w / 2, min(mid, x2 - w / 2)), 4)
            o:SetSize(max(1, w), max(16, math.ceil(o.fs:GetStringHeight() or 0) + 4))
            o:Paint(false)
        end
        if self.PaintOrn then self:PaintOrn() end
    end

    -- a head that still does not fit is set a little smaller (down to four fifths), before it would be cut
    local function fitHead(h, w, plain)
        local shrink = function(fs, font, size, flags, lo, tw)
            K.ShrinkTo(fs, font, size, flags, lo, w, tw)
        end
        local font, size = UI.TypeFont("small")
        local _, _, flags = h:GetFont()
        h:SetFont(font, size, flags or "")
        local tw = (h.GetUnboundedStringWidth and h:GetUnboundedStringWidth()) or h:GetStringWidth() or 0
        if tw > w and tw > 0 then shrink(h, font, size, flags, floor(size * 0.8), tw) end
        -- still too wide at 80 %: smaller still, rather than cut on a small page (layoutcheck 8.12.)
        if plain and tw * 0.8 > w then
            h:SetFont(font, size, flags or "")
            h:SetText(plain)
            tw = (h.GetUnboundedStringWidth and h:GetUnboundedStringWidth()) or h:GetStringWidth() or 0
            if tw > w and tw > 0 then shrink(h, font, size, flags, floor(size * 0.6), tw) end
        end
    end
    function b:PlaceHeads()
        local l, r = self.headL, self.headR
        local h1, h2 = self.heads[1], self.heads[2]
        h1:ClearAllPoints()
        h2:ClearAllPoints()
        if self.split then
            h1:SetPoint("TOP", self.left, "TOP", 0, -11)
            h1:SetWidth(max(40, self.split - 40))
            h2:SetPoint("TOP", self.right, "TOP", 0, -11)
            -- (centred on the page and clear of "fol. 12 b" at its right on both sides: play test 6.12.)
            local hw = max(40, (self:GetWidth() or 400) - self.split - 2 * K.HeadClear())
            h2:SetWidth(hw)
            -- the left head whole, else without "Liber V" before it, so a long name is not cut (8.12.:
            -- "Gewässer und Angelze...")
            h1:SetText(l or "")
            local lw1 = (h1.GetUnboundedStringWidth and h1:GetUnboundedStringWidth()) or h1:GetStringWidth() or 0
            local rest = l and l:match("^.-  %-  (.+)$")
            local plain1 = l
            if rest and lw1 > max(40, self.split - 40) then h1:SetText(rest) plain1 = rest end
            -- the whole head, else the first shorter form that fits, else the shortest (cut)
            local tries = { r }
            for _, t in ipairs(self.headShorts or {}) do tries[#tries + 1] = t end
            local plain2
            for i, t in ipairs(tries) do
                h2:SetText(t or "")
                plain2 = t
                local tw = (h2.GetUnboundedStringWidth and h2:GetUnboundedStringWidth()) or h2:GetStringWidth() or 0
                if tw <= hw or i == #tries then break end
            end
            -- a head too long for the middle of the page takes the room from the left margin up to the folio, so a
            -- long name is set smaller less or not at all ("Marschen von Dustwallow" at 150 %, layoutcheck 9.12.)
            local tw2 = (h2.GetUnboundedStringWidth and h2:GetUnboundedStringWidth()) or h2:GetStringWidth() or 0
            local wide = max(40, (self:GetWidth() or 400) - self.split - K.HeadClear() - 40)
            if tw2 > hw and wide > hw then
                h2:ClearAllPoints()
                h2:SetPoint("TOPLEFT", self.right, "TOPLEFT", 40, -11)
                h2:SetWidth(wide)
                hw = wide
            end
            fitHead(h1, max(40, self.split - 40), plain1)
            h1:SetShown(self.nav == nil)
            self.sheetBack = false
            fitHead(h2, hw, plain2)
            h2:Show()
        else
            local W = self:GetWidth() or 400
            h1:SetPoint("TOP", self, "TOP", 0, -11)
            local both = (l and r and l ~= r) and (l .. "  -  " .. r) or (r or l)
            -- (one sheet: an open entry covers its list, the head is the way back to it)
            self.sheetBack = self.headList and self.headList() ~= nil or false
            if self.sheetBack then both = "\194\171 " .. L["Back to the list"] end
            -- (clear of "Leaf 1 of 3" at its right: in the middle where it fits so, else moved to the left, else only
            -- the part without its book)
            local function wide(t)
                h1:SetText(t or "")
                return (h1.GetUnboundedStringWidth and h1:GetUnboundedStringWidth()) or h1:GetStringWidth() or 0
            end
            local mid, left = max(40, W - 2 * K.HeadClear()), max(40, W - K.HeadClear() - 40)
            if wide(both) > left and r then both = r end
            local hw = mid
            if wide(both) > mid then
                hw = left
                h1:ClearAllPoints()
                h1:SetPoint("TOPLEFT", self, "TOPLEFT", 40, -11)
            end
            h1:SetWidth(hw)
            fitHead(h1, hw, both)
            h1:SetShown(self.nav == nil or self.sheetBack)
            h2:Hide()
        end
        self.headBtn:ClearAllPoints()
        self.headBtn:SetPoint("CENTER", h1, "CENTER")
        self.headBtn:SetSize(max(1, h1:GetStringWidth() + 8), max(1, h1:GetStringHeight() + 8))
        self.headBtn:SetShown(not self.split and self.sheetBack or false)
        self:ShowNav()
        self:PlaceBack()
        self.headBtn2:ClearAllPoints()
        self.headBtn2:SetPoint("CENTER", h2, "CENTER")
        self.headBtn2:SetSize(max(1, h2:GetStringWidth() + 8), max(1, h2:GetStringHeight() + 8))
        self.headBtn2:SetShown(self.split ~= nil and self.headList ~= nil)
    end
    -- a fine line over the foot of each page: below it stand the ways on and the number of the leaf
    for _, side in ipairs({ b.left, b.right }) do
        local t = K.Fill(side, "line", "ARTWORK", 0, 0.6)
        K.Thin(t)
        t:SetPoint("BOTTOMLEFT", 20, K.PAGE_FOOT)
        t:SetPoint("BOTTOMRIGHT", -20, K.PAGE_FOOT)
    end
    -- at the foot of each page a small flourish, as printed books have
    b.orn = {}
    for i, side in ipairs({ b.left, b.right }) do
        local o = CreateFrame("Frame", nil, b)
        o:SetSize(40, 7)
        o:SetPoint("BOTTOM", side, "BOTTOM", 0, 9)
        o:SetFrameLevel(b:GetFrameLevel() + 1)
        o.dia = UI.Diamond(o, 5, { 1, 1, 1, 1 }, "ARTWORK", 1)
        o.dia:SetPoint("CENTER")
        o.l = o:CreateTexture(nil, "ARTWORK")
        o.l:SetTexture(UI.WHITE)
        o.l:SetSize(14, 1)
        o.l:SetPoint("RIGHT", o.dia, "LEFT", -3, 0)
        o.r = o:CreateTexture(nil, "ARTWORK")
        o.r:SetTexture(UI.WHITE)
        o.r:SetSize(14, 1)
        o.r:SetPoint("LEFT", o.dia, "RIGHT", 3, 0)
        o.text = K.Text(o, "small", "link", "CENTER")
        o.text:SetPoint("CENTER", 0, 1)
        b.orn[i] = o
    end
    -- The worn look of the parchment, as in the old book: stains of a hard life (blood, sweat, tears) near the
    -- edges of the pages, under the writing and faint, so the writing stays clear. Which stains and where follows
    -- from the running heads, so a page looks the same every time it opens and two parts look different.
    b.stains = {}
    local function hashOf(text)
        local h = 7
        for i = 1, #text do h = (h * 31 + text:byte(i)) % 2147483647 end
        return h
    end
    local function rnd(seed, n)
        local x = math.sin(seed * 0.0001 + n * 12.9898) * 43758.5453
        return x - floor(x)
    end
    function b:PaintWear()
        local n = 0
        if UI.THEME == "parchment" and UI.STAINS_ART then
            local seed = hashOf((self.headL or "") .. "|" .. (self.headR or ""))
            -- (the sizes from the book itself: the pages are anchored and may not know theirs yet)
            local W, H = self:GetWidth() or 0, self:GetHeight() or 0
            local pages = self.split and { { self.left, self.split }, { self.right, W - self.split } } or { { self.right, W } }
            for pi, pg in ipairs(pages) do
                local page, pw, ph = pg[1], pg[2], H
                for k = 1, 3 do
                    local base = pi * 10 + k
                    -- about every second page carries a stain of each kind
                    if pw > 120 and ph > 160 and rnd(seed, base) < 0.45 then
                        n = n + 1
                        local t = self.stains[n]
                        if not t then
                            t = self:CreateTexture(nil, "BACKGROUND", nil, 4)
                            t:SetTexture(UI.STAINS_ART)
                            self.stains[n] = t
                        end
                        -- the cell: 1 blood (one of two), 2 sweat, 3 tears
                        local cx, cy
                        if k == 1 then cx, cy = (rnd(seed, base + 1) < 0.5) and 0 or 1, 0
                        elseif k == 2 then cx, cy = 0, 1
                        else cx, cy = 1, 1 end
                        -- (the tears are small rings in their picture: drawn larger, or they are only dots)
                        -- (blood smaller: a red splash under the red ink of a heading or a tab disturbs the reading)
                        local size = (k == 3) and (150 + 40 * rnd(seed, base + 2)) or (k == 1) and (60 + 25 * rnd(seed, base + 2))
                            or (80 + 40 * rnd(seed, base + 2))
                        -- near an edge: the outer side, the foot or the head; the middle stays free
                        local zone = floor(rnd(seed, base + 3) * 3)
                        local outerLeft = (pi == 1 and self.split) and true or false
                        local x, y
                        if zone == 0 then
                            x = outerLeft and (24 + 20 * rnd(seed, base + 4)) or (pw - 24 - 20 * rnd(seed, base + 4))
                            y = 60 + (ph - 120) * rnd(seed, base + 5)
                        else
                            x = (rnd(seed, base + 4) < 0.5) and (40 + 60 * rnd(seed, base + 5)) or (pw - 40 - 60 * rnd(seed, base + 5))
                            y = (zone == 1) and (ph - 30 - 20 * rnd(seed, base + 6)) or (30 + 16 * rnd(seed, base + 6))
                        end
                        -- the visible stain reaches about this part of its size from the middle (tears a little
                        -- more): the middle moves in so that no stain lies beyond the edge of the page
                        local reach = size * ((k == 3) and 0.38 or 0.30)
                        x = max(12 + reach, min(pw - 12 - reach, x))
                        y = max(12 + reach, min(ph - 12 - reach, y))
                        local u0, v0 = cx * 0.5, cy * 0.5
                        local mx, my = rnd(seed, base + 7) < 0.5, rnd(seed, base + 8) < 0.5
                        t:SetTexCoord(mx and u0 + 0.5 or u0, mx and u0 or u0 + 0.5, my and v0 + 0.5 or v0, my and v0 or v0 + 0.5)
                        t:SetSize(size, size)
                        -- (the pictures are faint by nature and the paper here is lighter than in the old book:
                        -- stronger than there, sweat and tears a little darker, or they vanish on the light paper)
                        if k == 1 then t:SetVertexColor(1, 1, 1, 1) else t:SetVertexColor(0.62, 0.50, 0.36, 1) end
                        t:SetAlpha((k == 1) and 0.55 or 0.8)
                        t:ClearAllPoints()
                        t:SetPoint("CENTER", page, "TOPLEFT", x, -y)
                        t:Show()
                    end
                end
            end
        end
        UI.HideRest(self.stains, n)
    end
    b:HookScript("OnSizeChanged", function(s) s:PaintWear() end)
    UI.Skin.Add(b.stains, function() b:PaintWear() end)

    -- the flourish only in the styles of the book; the folio (a place in the part) in every style, in the styles of
    -- the book between tildes as the numbers of the old book ("~ 12 of 46 ~"), without the flourish
    function b:PaintOrn()
        for i, o in ipairs(self.orn) do
            local has = o.raw ~= nil and o.raw ~= ""
            K.Recolor(o.text, nil, o.classic and "folio" or "small")
            o.text:SetText(has and (o.classic and ("~ " .. o.raw .. " ~") or o.raw) or "")
            o.text:SetShown(has)
            o:SetShown(o.want ~= false and (o.classic or has) and true or false)
            o.l:SetShown(o.classic and not has or false)
            o.r:SetShown(o.classic and not has or false)
            o.dia:SetShown(o.classic and not has or false)
            -- (the way back after a link takes the foot of the left page)
            if i == 1 and self.back and self.back:IsShown() and self.split then o:Hide() end
        end
    end
    function b:SetFolio(l, r)
        self.orn[1].raw = l or nil
        self.orn[2].raw = r or nil
        self:PaintOrn()
        -- (on one sheet the way back stands beside the number)
        if self.back and self.back:IsShown() then self:PlaceBack() end
    end
    UI.Skin.Add(b.orn[1], function()
        local classic = CLASSIC[UI.THEME or "codex"]
        local r, g, bb = UI.Tok("rubric")
        for _, o in ipairs(b.orn) do
            o.dia:SetVertexColor(r, g, bb, 0.7)
            UI.Gradient(o.l, "HORIZONTAL", { r, g, bb, 0 }, { r, g, bb, 0.6 })
            UI.Gradient(o.r, "HORIZONTAL", { r, g, bb, 0.6 }, { r, g, bb, 0 })
            o.classic = classic
        end
        b:PaintOrn()
    end)
    function b:Lay(split)
        self.split = split
        if self.PlaceHost then self:PlaceHost() end
        self.left:ClearAllPoints()
        self.right:ClearAllPoints()
        if split then
            self.left:SetPoint("TOPLEFT")
            self.left:SetPoint("BOTTOMRIGHT", self, "BOTTOMLEFT", split, 0)
            self.right:SetPoint("TOPLEFT", self, "TOPLEFT", split, 0)
            self.right:SetPoint("BOTTOMRIGHT")
            self.left:Show()
            self.orn[1].want = true
            self:PaintOrn()
            self:PlaceHeads()
        else
            self.right:SetAllPoints(self)
            self.left:Hide()
            self.orn[1].want = false
            self:PaintOrn()
            self.fold:Hide()
            if self.PlaceHeads then self:PlaceHeads() end
        end
        if self.PaintWear then self:PaintWear() end
        -- (the pages under the view lose or get back their fold)
        if UI.SetSheet and self:IsVisible() then UI.SetSheet(split == nil) end
    end
    b:Lay(nil)
    return b
end

-- A view inside the open book: the book covers the two pages of the folio (outer), and everything of the view goes
-- into host, the book without the room of the running heads and the folio. K.BOOK_W and K.BookH() are what host is
-- smaller than outer; K.HeadRoom() and K.PAGE_FOOT the room at the top and the foot of a page.
K.PAGE_FOOT = 26
-- (host keeps away from the fore-edge of the right page, so a scroll bar there stays on the page, clear of the tabs)
K.BOOK_W = 16
-- the folio always lies open on two pages of the same size: a view with a list and a report, or two columns, puts
-- the fold in the middle of the room it has (W wide)
-- (from 175 % on a page would hold few words to a line: the book becomes one broad sheet without a fold, 0.5.1 phase 4)
K.SHEET_FROM = 1.75
function K.TwoPages() return (UI.FONT_SCALE or 1) < K.SHEET_FROM end
-- (the big running head of a sheet reaches further down: the first line of a later leaf stuck to it)
function K.HeadRoom() return K.TwoPages() and 30 or 44 end
function K.BookH() return K.HeadRoom() + K.PAGE_FOOT end
function K.Fold(W) return UI.FOLIO and UI.FOLIO.pw or floor(W / 2) end
-- the two columns of a view that writes both pages itself. Returns the width of a column, the left edge of the second
-- one, and whether they stand below each other (one sheet)
function K.Columns(book, W)
    if K.TwoPages() then
        local half = K.Fold(W)
        book:Lay(half)
        return min(half, W - half) - 40, half + 20, false
    end
    book:Lay(nil)
    return W - 40, 20, true
end
-- a view whose left side chooses what its right side shows keeps both in sight on one sheet too: a narrower left side,
-- more room for what is read. Returns where the right side begins.
function K.Sides(book, W, share)
    if K.TwoPages() then
        local half = K.Fold(W)
        book:Lay(half)
        return half
    end
    book:Lay(nil)
    return floor(W * (share or 0.36))
end
function K.BookHost(outer)
    local book = K.Spread(outer)
    book:SetAllPoints(outer)
    local host = CreateFrame("Frame", nil, book)
    host:SetPoint("BOTTOMRIGHT", book, "BOTTOMRIGHT", -K.BOOK_W, K.PAGE_FOOT)
    function book:PlaceHost()
        local room = self:Room()
        if self.headRoom == room then return end
        self.headRoom = room
        host:SetPoint("TOPLEFT", book, "TOPLEFT", 0, -room)
    end
    book:PlaceHost()
    outer.book = book          -- (the shell writes the running heads on it)
    return book, host
end

-- A ring to tick (a task, a first step): drawn from smooth round shapes, so its edge stays clean however the window
-- is scaled (a square of thin lines falls between the pixels); filled and ticked when done. It grows with the
-- writing; b:Beside(fs, x) puts it at the left of the first line of fs.
function K.CheckBox(parent)
    local b = CreateFrame("Frame", nil, parent)
    b:EnableMouse(false)
    b.ring = UI.Circle(b, 15, { 1, 1, 1, 1 }, "ARTWORK", 0)
    b.ring:SetPoint("CENTER")
    b.hole = UI.Circle(b, 11, { 1, 1, 1, 1 }, "ARTWORK", 1)
    b.hole:SetPoint("CENTER")
    b.tick = K.Glyph(b, "check", 10, "onGold")
    b.tick:SetPoint("CENTER", 0, 0)
    b.tick:SetFrameLevel(b:GetFrameLevel() + 2)
    local function paint(s)
        local done = s.done
        local r, g, bb = UI.Tok(done and "pos" or "muted")
        s.ring:SetVertexColor(r, g, bb, done and 1 or 0.9)
        local hr, hg, hb = UI.Tok("inset")
        s.hole:SetVertexColor(hr, hg, hb, 1)
        s.hole:SetShown(not done)
        s.tick:SetShown(done and true or false)
    end
    UI.Skin.Add(b, paint)
    function b:SetDone(done)
        self.done = done and true or false
        paint(self)
    end
    function b:Fit(size)
        self:SetSize(size, size)
        self.ring:SetSize(size, size)
        local th = max(2, floor(size * 0.13 + 0.5))
        self.hole:SetSize(size - 2 * th, size - 2 * th)
        self.tick:SetSize(size - 5, size - 5)
    end
    b:Fit(16)
    -- the size follows the writing; the ring stands in the middle of the first line of fs, x points from the left
    function b:Beside(fs, x)
        local size = floor(16 * UI.FK() + 0.5)
        self:Fit(size)
        local _, fsize = fs:GetFont()
        local line = (fsize or 12) * 1.15
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", fs:GetParent(), "TOPLEFT", x or 0, -floor(max(0, (line - size) / 2) + 0.5))
        return size
    end
    return b
end

-- The state of a task, written in ink: an open one has a small diamond, as a line of a list, a done one a tick.
-- No ring: in the book a ring is a switch one ticks (Bedienung-Plan U2.1, 11.12.); a task is ticked by the game.
-- The same calls as K.CheckBox (SetDone, Fit, Beside), so a row can take either.
function K.StatusMark(parent)
    local b = CreateFrame("Frame", nil, parent)
    b:EnableMouse(false)
    b.dia = UI.Diamond(b, 6, { 1, 1, 1, 1 }, "ARTWORK", 1)
    b.dia:SetPoint("CENTER")
    b.tick = K.Glyph(b, "check", 12, "pos")
    b.tick:SetPoint("CENTER", 0, 0)
    local function paint(s)
        s.dia:SetVertexColor(UI.Tok("muted"))
        s.dia:SetShown(not s.done)
        s.tick:SetShown(s.done and true or false)
    end
    UI.Skin.Add(b, paint)
    function b:SetDone(done)
        self.done = done and true or false
        paint(self)
    end
    function b:Fit(size)
        self:SetSize(size, size)
        local d = max(5, floor(size * 0.4 + 0.5))
        self.dia:SetSize(d, d)
        self.tick:SetSize(size - 3, size - 3)
    end
    b:Fit(16)
    function b:Beside(fs, x)
        local size = floor(16 * UI.FK() + 0.5)
        self:Fit(size)
        local _, fsize = fs:GetFont()
        local line = (fsize or 12) * 1.15
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", fs:GetParent(), "TOPLEFT", x or 0, -floor(max(0, (line - size) / 2) + 0.5))
        return size
    end
    return b
end
