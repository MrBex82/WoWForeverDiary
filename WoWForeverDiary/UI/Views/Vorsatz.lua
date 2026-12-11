-- The endpaper: the first spread behind the cover. Left the marbled paper with the bookplate (Ex libris: the crest,
-- the name), right the title page (the name, the portrait, the day it was begun, the saying of the day,
-- the way to the contents). Turning on leads to Start.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local R = UI.Router
local floor, max, min, format = math.floor, math.max, math.min, string.format

local MARBLE = "Interface\\AddOns\\" .. ADDON .. "\\Media\\foliant\\marble"

-- a saying for every day: about roads, adventure and keeping a diary (written for this book)
WFD.SAYINGS = {
    "Whoever wanders, gathers stories.",
    "Every road starts at your own door.",
    "A full pack is light when the heart is lighter.",
    "Maps show the way, but only feet know it.",
    "The longest journey is the one you never write down.",
    "Ink fades slower than memory.",
    "A good campfire turns strangers into companions.",
    "The mountain does not care how tired you are. Just keep going.",
    "Today's detour is tomorrow's best story.",
    "Gold comes and goes, the story stays.",
    "Count the days by friends, not by miles.",
    "Even the smallest kobold guards a candle for someone.",
    "Resting is part of the road.",
    "Fear is a map with too many blank spots.",
    "Every scar has a page in this book.",
    "Look back now and then. The view is part of the journey.",
    "The wise traveller asks the innkeeper first.",
    "Rain on the road, sunshine in the story.",
    "Whoever never falls never learns to get up.",
    "A quest half done is still a step forward.",
    "The horizon travels with you, which is why it never gets dull.",
    "Write it down, or it never happened.",
    "Old boots know more than new maps.",
    "Courage is being afraid and saddling up anyway.",
    "Tomorrow the road will still be there. Tonight the fire is warm.",
    "A traveller's purse is light, a traveller's diary is heavy.",
    "The best places are on no map.",
    "Every hero once did not know the way.",
    "Share your bread, and the road shares its secrets.",
    "The story is not over while a page is still blank.",
}

-- the same saying all day long, a different one tomorrow
function WFD:SayingOfTheDay()
    local list = self.SAYINGS
    local seed = self.C and self.C.born or 0
    return L[list[((self:DayIndex() - 1) + seed % #list) % #list + 1]]
end

-- the bookplate is a field of the book's own dark paper with its letters tooled in gold, as on the leather (D11,
-- 11.12.: the light cream slip looked pasted on from another book, glaring on the dark marble)
local PLATE = { 0.33, 0.26, 0.19, 1 }
local GOLD = { 0.86, 0.69, 0.35, 1 }
local SOFT = { 0.80, 0.72, 0.56, 1 }
-- the marble of the endpaper, greyed and dyed in the colour of the binding (10.12.)
-- the portrait about as large as the game gives it, so it stays sharp (D11, 11.12.: at 176 x 212 it was blurred)
local OVW, OVH = 112, 136
local MARBLE_DYE = { leder = { 0.62, 0.47, 0.32 }, allianz = { 0.38, 0.46, 0.62 }, horde = { 0.60, 0.30, 0.24 } }

-- four thin lines around a frame, inset from its edges (key: a colour token, or a colour { r, g, b, a })
local function frameLines(parent, key, inset)
    local t = {}
    for i = 1, 4 do
        if type(key) == "table" then
            t[i] = parent:CreateTexture(nil, "ARTWORK")
            t[i]:SetColorTexture(key[1], key[2], key[3], key[4] or 1)
            t[i]:SetHeight(1)
        else
            t[i] = K.Rule(parent, key)
        end
    end
    t[1]:SetPoint("TOPLEFT", inset, -inset) t[1]:SetPoint("TOPRIGHT", -inset, -inset)
    t[2]:SetPoint("BOTTOMLEFT", inset, inset) t[2]:SetPoint("BOTTOMRIGHT", -inset, inset)
    t[3]:SetPoint("TOPLEFT", inset, -inset) t[3]:SetPoint("BOTTOMLEFT", inset, inset)
    t[4]:SetPoint("TOPRIGHT", -inset, -inset) t[4]:SetPoint("BOTTOMRIGHT", -inset, inset)
    t[3]:SetWidth(1) t[4]:SetWidth(1)
    return t
end

UI:RegisterView({
    key = "vorsatz",
    build = function(host)
        local v = {}
        local PW, PH = UI.FOLIO.pw, UI.FOLIO.ph

        ---------------------------------------------------------------- left: marble and bookplate
        -- (10.12.: the marble muted and dyed in the colour of the binding, the leather of the binding turned in round
        -- it with a gilt roll, the bookplate smaller and printed in one ink)
        local left = CreateFrame("Frame", nil, host)
        left:SetPoint("TOPLEFT", 0, 0)
        left:SetSize(PW, PH)
        local T = 22          -- the width of the leather turned in
        local marble = left:CreateTexture(nil, "BACKGROUND", nil, 1)
        marble:SetPoint("TOPLEFT", T, -T)
        marble:SetPoint("BOTTOMRIGHT", -6, T)
        marble:SetTexture(MARBLE, "REPEAT", "REPEAT")
        marble:SetTexCoord(0, (PW - T - 6) / 512, 0, (PH - 2 * T) / 512)
        marble:SetDesaturated(true)
        v.marble = marble
        v.turnin = {}
        for _, side in ipairs({ "TOP", "BOTTOM", "LEFT" }) do
            local t = left:CreateTexture(nil, "BACKGROUND", nil, 0)
            -- (the size kept with it: before the first layout the frame reports 0, the leather would be one pixel)
            if side == "LEFT" then
                t:SetPoint("TOPLEFT") t:SetPoint("BOTTOMLEFT") t:SetWidth(T)
                t.tw, t.th = T, PH
            else
                t:SetPoint(side .. "LEFT") t:SetPoint(side .. "RIGHT") t:SetHeight(T)
                t.tw, t.th = PW, T
            end
            v.turnin[#v.turnin + 1] = t
        end
        -- the edge of the paper on the leather, and the gilt roll on the leather beside it
        local function edgeLines(inset, col, sub)
            local l = {}
            for i = 1, 3 do
                l[i] = left:CreateTexture(nil, "BACKGROUND", nil, sub)
                l[i]:SetColorTexture(col[1], col[2], col[3], col[4])
            end
            l[1]:SetPoint("TOPLEFT", inset, -inset) l[1]:SetPoint("TOPRIGHT", 0, -inset) l[1]:SetHeight(1)
            l[2]:SetPoint("BOTTOMLEFT", inset, inset) l[2]:SetPoint("BOTTOMRIGHT", 0, inset) l[2]:SetHeight(1)
            l[3]:SetPoint("TOPLEFT", inset, -inset) l[3]:SetPoint("BOTTOMLEFT", inset, inset) l[3]:SetWidth(1)
            return l
        end
        edgeLines(T - 1, { 0, 0, 0, 0.7 }, 2)
        edgeLines(T - 7, { 0.87, 0.67, 0.33, 0.9 }, 2)
        -- the paper shades into the fold
        if UI.EdgeFade then UI.EdgeFade(left, "RIGHT", 34, { 0, 0, 0 }, 0.45, "BACKGROUND", 3) end

        -- (larger, so the plate carries the page and does not stand lost on the marble: Bedienung-Plan D11, 11.12.)
        local PLW, PLH = 290, 372
        local plate = CreateFrame("Frame", nil, left)
        plate:SetSize(PLW, PLH)
        plate:SetPoint("CENTER", left, "CENTER", T / 2 - 3, 0)
        local shadow = UI.Fill(plate, { 0, 0, 0 }, "BACKGROUND", 0, 0.35)
        shadow:SetPoint("TOPLEFT", 3, -5)
        shadow:SetPoint("BOTTOMRIGHT", 3, -5)
        local paper = plate:CreateTexture(nil, "BACKGROUND", nil, 1)
        paper:SetAllPoints()
        -- (a flat field in the brown of the title page: the dark paper texture dyed came out nearly black, 11.12.)
        paper:SetColorTexture(PLATE[1], PLATE[2], PLATE[3], 1)
        -- yellowed towards its edges, as old paper is
        if UI.EdgeFade then
            for _, e in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
                UI.EdgeFade(plate, e, 22, { 0, 0, 0 }, 0.30, "BACKGROUND", 2)
            end
        end
        -- (two pixels: lines of one were lost at the top and foot where the book is scaled down, 11.12.)
        for _, fl in ipairs({ frameLines(plate, { GOLD[1], GOLD[2], GOLD[3], 0.9 }, 7), frameLines(plate, { GOLD[1], GOLD[2], GOLD[3], 0.45 }, 12) }) do
            fl[1]:SetHeight(2) fl[2]:SetHeight(2) fl[3]:SetWidth(2) fl[4]:SetWidth(2)
        end
        local function plateText(size, col, font)
            local fs = UI.Text(plate, size, col, "CENTER", font or UI.HEAD, false)
            fs:SetShadowOffset(0, 0)
            return fs
        end
        v.exl = plateText(18, GOLD)
        v.exl:SetPoint("TOP", 0, -50)
        v.exl:SetText("EX LIBRIS")                      -- (Latin, the same in every language)
        -- the crest printed in sepia in a double ring line (no red disc any more)
        local ring = UI.Circle(plate, 112, GOLD, "ARTWORK", 0)
        ring:SetPoint("TOP", 0, -86)
        local ringIn = UI.Circle(plate, 110, PLATE, "ARTWORK", 1)
        ringIn:SetPoint("CENTER", ring, "CENTER")
        local ring2 = UI.Circle(plate, 102, { GOLD[1], GOLD[2], GOLD[3], 0.5 }, "ARTWORK", 2)
        ring2:SetPoint("CENTER", ring, "CENTER")
        local ring2In = UI.Circle(plate, 100, PLATE, "ARTWORK", 3)
        ring2In:SetPoint("CENTER", ring, "CENTER")
        v.crest = plate:CreateTexture(nil, "ARTWORK", nil, 4)
        v.crest:SetSize(76, 76)
        v.crest:SetPoint("CENTER", ring, "CENTER")
        v.from = plateText(12, SOFT, UI.FONT)
        v.from:SetPoint("TOP", ring, "BOTTOM", 0, -20)
        v.owner = plateText(30, GOLD)
        v.owner:SetPoint("TOP", v.from, "BOTTOM", 0, -8)
        local rule = plate:CreateTexture(nil, "ARTWORK")
        rule:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], 0.7)
        rule:SetSize(150, 1)
        rule:SetPoint("TOP", v.owner, "BOTTOM", 0, -12)
        -- the volume and the day it was begun, under the line, as written into a bookplate by hand
        v.vol = plateText(13, SOFT, UI.FONT)
        v.vol:SetPoint("TOP", rule, "BOTTOM", 0, -10)
        v.plate = plate

        ---------------------------------------------------------------- right: the title page
        -- (10.12.: three parts with a clear middle: at the head the gilt headpiece, the name and the line under it;
        -- in the middle the portrait, the saying under it as the motto; at the foot the imprint. The way to the
        -- contents is the link in the corner, as on every page)
        local right = CreateFrame("Frame", nil, host)
        right:SetPoint("TOPLEFT", PW, 0)
        right:SetSize(PW, PH)
        local box = CreateFrame("Frame", nil, right)
        box:SetPoint("TOPLEFT", 40, -40)
        box:SetPoint("BOTTOMRIGHT", -40, 40)
        local W = PW - 80 - 40

        v.head = K.Headpiece(box)
        v.kicker = K.Text(box, "section", "muted", "CENTER")
        v.name = K.Text(box, "display", "rubric", "CENTER")
        v.who = K.Text(box, "small", "muted", "CENTER")
        -- the portrait in an oval gold frame
        local oval = CreateFrame("Frame", nil, box)
        oval:SetSize(OVW, OVH)
        v.oval = oval
        local rim = UI.Circle(oval, 176, { 0.84, 0.64, 0.30, 1 }, "ARTWORK", 0)
        rim:SetAllPoints()
        local back = UI.Circle(oval, 170, { 0.11, 0.075, 0.05, 1 }, "ARTWORK", 1)
        back:SetPoint("TOPLEFT", 3, -3)
        back:SetPoint("BOTTOMRIGHT", -3, 3)
        v.portrait = oval:CreateTexture(nil, "ARTWORK", nil, 2)
        v.portrait:SetPoint("TOPLEFT", 7, -7)
        v.portrait:SetPoint("BOTTOMRIGHT", -7, 7)
        UI.Round(v.portrait, oval)
        v.saying = K.Text(box, "body", "muted", "CENTER")
        -- the imprint: a gold line with the crest as the printer's mark, where and when it began, the books and days
        v.imprint = CreateFrame("Frame", nil, box)
        v.imprint:SetSize(190, 26)
        v.mark = v.imprint:CreateTexture(nil, "ARTWORK")
        v.mark:SetSize(26, 26)
        v.mark:SetPoint("CENTER")
        v.marklines = {}
        for s = -1, 1, 2 do
            local ln = v.imprint:CreateTexture(nil, "ARTWORK")
            ln:SetTexture(UI.WHITE)
            ln:SetSize(70, 1)
            ln:SetPoint("CENTER", v.imprint, "CENTER", s * 50, 0)
            v.marklines[s] = ln
        end
        v.begun = K.Text(box, "body", "ink", "CENTER")
        v.foot = K.Text(box, "small", "muted", "CENTER")
        v.foot:SetPoint("BOTTOM", box, "BOTTOM", 0, 12)
        v.begun:SetPoint("BOTTOM", v.foot, "TOP", 0, 3)
        v.imprint:SetPoint("BOTTOM", v.begun, "TOP", 0, 8)
        v.toc = K.CornerArrow(right, 1, L["To the contents"], function() R.Go({ view = "contents" }) end)

        -- (more: room shared out over the gaps, so the page is filled evenly)
        local function stack(list, y, more)
            for _, e in ipairs(list) do
                local o, gap = e[1], e[2]
                y = y + (gap or 0) + (more or 0)
                o:ClearAllPoints()
                o:SetPoint("TOP", box, "TOP", 0, -y)
                local h = o.GetStringHeight and o:GetStringHeight() or o:GetHeight()
                if o:IsShown() then y = y + (h or 0) end
            end
            return y
        end

        function v:Fill()
            local C = WFD.C or {}
            local name = C.name or UnitName("player") or ""
            local path, tc = UI.FactionCrest()
            self.crest:SetTexture(path)
            self.crest:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
            self.crest:SetDesaturated(true)
            self.crest:SetVertexColor(GOLD[1], GOLD[2], GOLD[3], 1)
            -- the endpaper in the colours of the binding
            local kind = UI.BindingKind and UI.BindingKind() or "leder"
            local dye = MARBLE_DYE[kind] or MARBLE_DYE.leder
            self.marble:SetVertexColor(dye[1], dye[2], dye[3], 1)
            for _, t in ipairs(self.turnin) do
                t:SetTexture("Interface\\AddOns\\" .. ADDON .. "\\Media\\foliant\\binding_" .. kind, "REPEAT", "REPEAT")
                t:SetTexCoord(0, t.tw / 256, 0, t.th / 256)
            end
            self.from:SetText(L["FROM THE LIBRARY OF"])
            self.owner:SetText(name)
            UI.FitText(self.owner, PLW - 50, 30, 14)
            self.vol:SetText(C.born and format(L["Volume I, begun on %s"], date(WFD.loc.date, C.born)) or L["Volume I"])

            self.kicker:SetText(L["THE TRAVEL DIARY OF"])
            self.name:SetText(name)
            local level = UnitLevel and UnitLevel("player") or 1
            self.who:SetText(UI.Raise((C.race or "") .. ", " .. (C.class or "") .. ", " .. format(L["Level %d"], level)))
            self.mark:SetTexture(path)
            self.mark:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
            self.mark:SetDesaturated(true)
            self.mark:SetVertexColor(UI.Tok("gold"))
            local gr, gg, gb = UI.Tok("gold")
            UI.Gradient(self.marklines[-1], "HORIZONTAL", { gr, gg, gb, 0 }, { gr, gg, gb, 0.85 })
            UI.Gradient(self.marklines[1], "HORIZONTAL", { gr, gg, gb, 0.85 }, { gr, gg, gb, 0 })
            if SetPortraitTexture then
                SetPortraitTexture(self.portrait, "player")
                -- (the game draws the portrait as a disc in a square: outside the disc the square holds no picture,
                -- in the oval it showed as a white patch at the upper right, 11.12.; only the middle of the disc is
                -- shown, as wide as the oval asks, so the face is not stretched)
                local ow, oh = self.oval:GetWidth() - 14, self.oval:GetHeight() - 14
                local hy = 0.37
                local hx = hy * (ow > 0 and oh > 0 and ow / oh or 1)
                self.portrait:SetTexCoord(0.5 - hx, 0.5 + hx, 0.5 - hy, 0.5 + hy)
            end
            local first = C.days and C.days[1]
            local zone = C.startZone or (first and WFD.MainZone and WFD:MainZone(first))
            if C.born and type(zone) == "string" and zone ~= "" then
                self.begun:SetText(format(L["Begun in %s on %s"], zone, date(WFD.loc.date, C.born)))
            elseif C.born then
                self.begun:SetText(format(L["Begun on %s"], date(WFD.loc.date, C.born)))
            else
                self.begun:SetText("")
            end
            self.saying:SetText(WFD:Quote(WFD:SayingOfTheDay()))
            local days = WFD.NumDays and WFD:NumDays() or 1
            -- (three figures of the journey under where it began, D11)
            local t = WFD.Totals and WFD:Totals() or {}
            self.foot:SetText(format(L["%s on the road"], WFD:Count("%d days", days)) .. ", "
                .. WFD:Count("%d creatures", t.kills or 0) .. ", " .. WFD:Count("%d quests", t.quests or 0))
        end

        function v:Arrange()
            for _, fs in ipairs({ self.kicker, self.name, self.who, self.begun, self.foot }) do fs:SetWidth(W) end
            self.saying:SetWidth(min(W, 300))
            UI.FitText(self.name, W, 40, 18)
            self.name:SetWidth(W)
            local list = {
                { self.head, 0 }, { self.kicker, 14 }, { self.name, 6 }, { self.who, 6 }, { self.oval, 24 },
                { self.saying, 20 },
            }
            -- the imprint stands on the foot of the page, the rest above it
            local imprint = 12 + self.foot:GetStringHeight() + 3 + self.begun:GetStringHeight() + 8 + 26 + 16
            -- with large writing the portrait gets smaller
            local room = PH - 80 - imprint
            self.oval:SetSize(OVW, OVH)
            self.used = stack(list, 0)
            if self.used > room then
                local oh = max(80, OVH - (self.used - room))
                self.oval:SetSize(floor(oh * OVW / OVH + 0.5), oh)
                self.used = stack(list, 0)
            elseif self.used < room - 8 then
                -- a little of what is left above the portrait and below it, so the portrait is the middle
                local extra = room - 8 - self.used
                self.used = stack(list, 0, min(14, extra / #list))
            end
            K.PlaceCornerArrows(nil, nil, self.toc, right)
            self.toc:Show()
        end

        function v:Show()
            self:Fill()
            self:Arrange()
        end
        function v:Refresh() if host:IsVisible() then self:Fill() self:Arrange() end end
        function v:Layout() self:Arrange() end
        UI.OnRestyle(function() if host:IsVisible() then v:Arrange() end end)
        -- turning on leads to the contents (the very first time to how the book is used); there is nothing before
        -- the endpaper
        function v:Turn(dir)
            if dir and dir > 0 then R.Go({ view = WFD.S.helpSeen and "contents" or "help" }) end
        end
        function v:Folio() return nil end
        function v:Head() return L["Travel Diary"] end
        return v
    end,
})
