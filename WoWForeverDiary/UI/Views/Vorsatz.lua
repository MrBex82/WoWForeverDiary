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

-- the bookplate is pasted paper: the same light paper and dark ink in every style
local PLATE = { 0.86, 0.79, 0.63, 1 }          -- (old cream: the light page, a little yellowed)
local PAGE = "Interface\\AddOns\\" .. ADDON .. "\\Media\\foliant\\page_light"
local INK = { 0.23, 0.14, 0.07, 1 }
local RED = { 0.56, 0.13, 0.08, 1 }
local SEPIA = { 0.45, 0.33, 0.20, 1 }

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
        local left = CreateFrame("Frame", nil, host)
        left:SetPoint("TOPLEFT", 0, 0)
        left:SetSize(PW, PH)
        local marble = left:CreateTexture(nil, "BACKGROUND", nil, 1)
        marble:SetPoint("TOPLEFT", 6, -6)
        marble:SetPoint("BOTTOMRIGHT", -2, 6)
        marble:SetTexture(MARBLE, "REPEAT", "REPEAT")
        marble:SetTexCoord(0, (PW - 8) / 512, 0, (PH - 12) / 512)
        v.marble = marble
        -- the paper shades into the fold
        if UI.EdgeFade then UI.EdgeFade(left, "RIGHT", 34, { 0, 0, 0 }, 0.35, "BACKGROUND", 3) end

        local plate = CreateFrame("Frame", nil, left)
        plate:SetSize(250, 300)
        plate:SetPoint("CENTER", left, "CENTER", 0, 10)
        local shadow = UI.Fill(plate, { 0, 0, 0 }, "BACKGROUND", 0, 0.35)
        shadow:SetPoint("TOPLEFT", 4, -5)
        shadow:SetPoint("BOTTOMRIGHT", 4, -5)
        local paper = plate:CreateTexture(nil, "BACKGROUND", nil, 1)
        paper:SetAllPoints()
        if paper:SetTexture(PAGE, "REPEAT", "REPEAT") == false then
            paper:SetColorTexture(PLATE[1], PLATE[2], PLATE[3], 1)
        else
            paper:SetTexCoord(0.1, 0.1 + 250 / 512, 0.2, 0.2 + 300 / 512)
            paper:SetVertexColor(0.93, 0.87, 0.74, 1)
        end
        -- yellowed towards its edges, as old paper is
        if UI.EdgeFade then
            for _, e in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
                UI.EdgeFade(plate, e, 22, { 0.45, 0.30, 0.12 }, 0.22, "BACKGROUND", 2)
            end
        end
        frameLines(plate, { SEPIA[1], SEPIA[2], SEPIA[3], 0.9 }, 8)
        frameLines(plate, { SEPIA[1], SEPIA[2], SEPIA[3], 0.5 }, 12)
        local function plateText(size, col, font)
            local fs = UI.Text(plate, size, col, "CENTER", font or UI.HEAD, false)
            fs:SetShadowOffset(0, 0)
            return fs
        end
        v.exl = plateText(15, RED)
        v.exl:SetPoint("TOP", 0, -28)
        v.exl:SetText("EX LIBRIS")                      -- (Latin, the same in every language)
        local ring = UI.Circle(plate, 92, RED, "ARTWORK", 0)
        ring:SetPoint("TOP", 0, -56)
        local disc = UI.Circle(plate, 88, { 0.90, 0.84, 0.70, 1 }, "ARTWORK", 1)
        disc:SetPoint("CENTER", ring, "CENTER")
        local inner = UI.Circle(plate, 80, RED, "ARTWORK", 1)
        inner:SetPoint("CENTER", ring, "CENTER")
        inner:SetAlpha(0.18)
        -- the crest is printed: a light under-print set off a little gives it the depth of a pressed plate
        v.crestLight = plate:CreateTexture(nil, "ARTWORK", nil, 2)
        v.crestLight:SetSize(70, 70)
        v.crestLight:SetPoint("CENTER", ring, "CENTER", -1, 1)
        v.crest = plate:CreateTexture(nil, "ARTWORK", nil, 3)
        v.crest:SetSize(70, 70)
        v.crest:SetPoint("CENTER", ring, "CENTER")
        v.from = plateText(10, SEPIA, UI.FONT)
        v.from:SetPoint("TOP", ring, "BOTTOM", 0, -16)
        v.owner = plateText(24, INK)
        v.owner:SetPoint("TOP", v.from, "BOTTOM", 0, -8)
        local rule = plate:CreateTexture(nil, "ARTWORK")
        rule:SetColorTexture(SEPIA[1], SEPIA[2], SEPIA[3], 0.8)
        rule:SetSize(120, 1)
        rule:SetPoint("TOP", v.owner, "BOTTOM", 0, -10)
        v.plate = plate

        ---------------------------------------------------------------- right: the title page
        local right = CreateFrame("Frame", nil, host)
        right:SetPoint("TOPLEFT", PW, 0)
        right:SetSize(PW, PH)
        local box = CreateFrame("Frame", nil, right)
        box:SetPoint("TOPLEFT", 40, -40)
        box:SetPoint("BOTTOMRIGHT", -40, 40)
        -- (8.12.: no frame round it any more, a title page as printed: the title, the portrait, a motto, and at the
        -- foot the imprint with the crest as the printer's mark)
        local W = PW - 80 - 40

        v.kicker = K.Text(box, "section", "muted", "CENTER")
        v.name = K.Text(box, "display", "rubric", "CENTER")
        v.who = K.Text(box, "small", "muted", "CENTER")
        -- the portrait in an oval gold frame
        local oval = CreateFrame("Frame", nil, box)
        oval:SetSize(140, 168)
        v.oval = oval
        local rim = UI.Circle(oval, 140, { 0.78, 0.60, 0.28, 1 }, "ARTWORK", 0)
        rim:SetAllPoints()
        local back = UI.Circle(oval, 134, { 0.10, 0.07, 0.05, 1 }, "ARTWORK", 1)
        back:SetPoint("TOPLEFT", 3, -3)
        back:SetPoint("BOTTOMRIGHT", -3, 3)
        v.portrait = oval:CreateTexture(nil, "ARTWORK", nil, 2)
        v.portrait:SetPoint("TOPLEFT", 4, -4)
        v.portrait:SetPoint("BOTTOMRIGHT", -4, 4)
        UI.Round(v.portrait, oval)
        -- a small ornament under the portrait
        v.orn = CreateFrame("Frame", nil, box)
        v.orn:SetSize(120, 10)
        local d = UI.Diamond(v.orn, 8, { 0.78, 0.60, 0.28, 1 }, "ARTWORK", 1)
        d:SetPoint("CENTER")
        for s = -1, 1, 2 do
            local ln = K.Rule(v.orn, "gold")
            ln:SetWidth(44)
            ln:SetPoint("CENTER", v.orn, "CENTER", s * 30, 0)
        end
        v.begun = K.Text(box, "body", "ink", "CENTER")
        v.zone = K.Text(box, "small", "muted", "CENTER")
        v.sayHead = K.Text(box, "section", "gold", "CENTER")
        v.saying = K.Text(box, "body", "muted", "CENTER")
        v.toc = K.Button(box, "", "ghost", function() R.Go({ view = "contents" }) end)
        v.foot = K.Text(box, "small", "muted", "CENTER")
        v.foot:SetPoint("BOTTOM", box, "BOTTOM", 0, 10)
        -- the imprint: the crest as the printer's mark, where and when the journey began, the line of the foot
        v.mark = box:CreateTexture(nil, "ARTWORK")
        v.mark:SetSize(46, 46)
        v.zone:Hide()
        v.sayHead:Hide()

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
            for _, t in ipairs({ self.crestLight, self.crest }) do
                t:SetTexture(path)
                t:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
                t:SetDesaturated(true)
            end
            self.crestLight:SetVertexColor(1, 0.97, 0.88, 0.7)
            self.crest:SetVertexColor(RED[1] * 1.15, RED[2] * 1.2, RED[3] * 1.2, 1)
            self.from:SetText(L["FROM THE LIBRARY OF"])
            self.owner:SetText(name)
            UI.FitText(self.owner, 210, 24, 14)

            self.kicker:SetText(L["THE TRAVEL DIARY OF"])
            self.name:SetText(name)
            local level = UnitLevel and UnitLevel("player") or 1
            self.who:SetText(UI.Raise((C.race or "") .. ", " .. (C.class or "") .. ", " .. format(L["Level %d"], level)))
            self.mark:SetTexture(path)
            self.mark:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
            self.mark:SetDesaturated(true)
            self.mark:SetVertexColor(UI.Tok("gold"))
            if SetPortraitTexture then SetPortraitTexture(self.portrait, "player") end
            local first = C.days and C.days[1]
            local zone = C.startZone or (first and WFD.MainZone and WFD:MainZone(first))
            if C.born and type(zone) == "string" and zone ~= "" then
                self.begun:SetText(format(L["Begun in %s on %s"], zone, date(WFD.loc.date, C.born)))
            elseif C.born then
                self.begun:SetText(format(L["Begun on %s"], date(WFD.loc.date, C.born)))
            else
                self.begun:SetText("")
            end
            self.zone:SetText("")
            self.sayHead:SetText(L["SAYING OF THE DAY"])
            self.saying:SetText(WFD:Quote(WFD:SayingOfTheDay()))
            self.toc:SetLabel(L["To the contents"])          -- (SetText left the link empty, a lone dot; 8.12.)
            local days = WFD.NumDays and WFD:NumDays() or 1
            self.foot:SetText(L["In seven books"] .. ", " .. format(L["%s on the road"], WFD:Count("%d days", days)))
        end

        function v:Arrange()
            for _, fs in ipairs({ self.kicker, self.name, self.who, self.begun, self.zone, self.sayHead, self.saying, self.foot }) do
                fs:SetWidth(W)
            end
            UI.FitText(self.name, W, 40, 18)
            self.name:SetWidth(W)
            -- (used: how far down the frame the title page reaches; the foot line keeps the last 40 px)
            local list = {
                { self.kicker, 28 }, { self.name, 8 }, { self.who, 6 }, { self.orn, 12 }, { self.oval, 14 },
                { self.saying, 14 }, { self.toc, 10 },
            }
            -- the imprint stands on the foot of the page, the rest above it
            self.begun:ClearAllPoints()
            self.begun:SetPoint("BOTTOM", self.foot, "TOP", 0, 4)
            self.mark:ClearAllPoints()
            self.mark:SetPoint("BOTTOM", self.begun, "TOP", 0, 4)
            local imprint = 10 + self.foot:GetStringHeight() + 4 + self.begun:GetStringHeight() + 4 + 46 + 14
            -- the portrait is as large as the draft (132 x 160 inside its rim); with large writing it gets smaller
            local room = PH - 80 - imprint
            self.oval:SetSize(140, 168)
            self.used = stack(list, 0)
            if self.used > room then
                local oh = max(96, 168 - (self.used - room))
                self.oval:SetSize(floor(oh * 140 / 168 + 0.5), oh)
                self.used = stack(list, 0)
            elseif self.used < room - 8 then
                -- what is left below is shared out: a little above the first line, the rest between the parts
                local extra = room - 8 - self.used
                local top = floor(extra * 0.2)
                local each = (extra - top) / #list
                self.used = stack(list, top, each)
            end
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
