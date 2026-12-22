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
    -- (0.4.7: sayings of the world of the game, the user's wish 17.12.)
    "A hearthstone takes you home, but the road made you who you are.",
    "Every map of Azeroth was drawn by someone who got lost first.",
    "The innkeeper knows more of the world than any king.",
    "Read the quest twice and walk the road once.",
    "The spirit healer is not the end of the journey, only a long walk back.",
    "Bags fill up, coins vanish, stories remain.",
    "Ask the flight master where to go. Ask your heart where to stay.",
    "The sea between the continents is only one voyage wide.",
    "Every dungeon has two doors: in, and wiser.",
    "The murloc does not care about your plans.",
    "Every level is a hill. The view gets better.",
    "Whoever rests at an inn wakes up wiser.",
    "When the ship comes in, every journey begins anew.",
    "A full quest log is a promise to the world.",
    "Rare finds come to those who wait, and to those who walk.",
    "A good trade feeds you, a good road teaches you.",
}
-- the sayings of one side: the places are named by the game (C_Map, C_Map.GetAreaInfo with "a"), in the language
-- of the client, in a place of the sentence where it needs no article; { saying, map, map } or { saying, "a", area }
WFD.SAYINGS_SIDE = {
    Alliance = {
        { "The first steps in %s are the ones you remember longest.", 1429 },
        { "The gates of %s stand open for all who come home.", 1453 },
        { "In %s the forge never sleeps, and neither does wanderlust.", 1455 },
        { "From %s to the peaks of %s: one world, many roads.", 1438, 1426 },
        { "A gryphon knows the way, but not the stories below.", },
        { "In %s every field tells of those who stayed.", 1436 },
    },
    Horde = {
        { "In %s the sun is harsh, in %s the fires are warm.", 1411, 1454 },
        { "On the heights of %s you see far and dream farther.", 1456 },
        { "Even in %s someone keeps a lantern for the lost.", 1458 },
        { "The way through %s is long, but every road ends somewhere.", 1413 },
        { "A wind rider knows the way, but not the stories below.", },
        { "Whoever rides the zeppelin learns that the world is round and the purse is empty.", },
    },
}

-- an article the game writes at the head of a name stands small inside the sentence ("durch das Brachland": the
-- game names it "Das Brachland", seen in the German client 17.12.)
local ARTICLES = { Der = true, Die = true, Das = true, El = true, La = true, Los = true, Las = true, Le = true,
    Les = true, O = true, A = true, Os = true, As = true, The = true }
local function placeName(kind, id, head)
    local name
    if kind == "a" then name = C_Map and C_Map.GetAreaInfo and C_Map.GetAreaInfo(id)
    else
        local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(kind)
        name = info and info.name
    end
    if type(name) ~= "string" then return nil end
    local art, rest = name:match("^(%a+)( .+)$")
    if art and ARTICLES[art] and not head then name = art:lower() .. rest end
    return name
end

-- a saying of one side with its places filled in, nil when the game does not name a place
-- (a translation may put the place at the head of the sentence, "%s: ...": there it keeps its capital)
local function sideSaying(e)
    local names, i = {}, 2
    local template = L[e[1]]
    while e[i] ~= nil do
        local head = #names == 0 and template:find("^%%s") ~= nil
        if e[i] == "a" then
            names[#names + 1] = placeName("a", e[i + 1], head)
            i = i + 2
        else
            names[#names + 1] = placeName(e[i], nil, head)
            i = i + 1
        end
        if not names[#names] or names[#names] == "" then return nil end
    end
    return format(template, unpack(names))
end

-- the same saying all day long, a different one tomorrow (the sayings of all and those of the own side)
function WFD:SayingOfTheDay()
    local list = {}
    for _, k in ipairs(self.SAYINGS) do list[#list + 1] = k end
    local side = UnitFactionGroup and self.SAYINGS_SIDE[UnitFactionGroup("player") or ""]
    for _, e in ipairs(side or {}) do list[#list + 1] = e end
    local seed = self.C and self.C.born or 0
    local start = ((self:DayIndex() - 1) + seed % #list) % #list
    -- (a saying whose place the game does not name gives way to the next)
    for n = 0, #list - 1 do
        local e = list[(start + n) % #list + 1]
        local text = type(e) == "table" and sideSaying(e) or (type(e) == "string" and L[e])
        if text then return text end
    end
    return ""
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
        -- where I was last, as written in by hand under the volume
        v.last = plateText(13, { 0.91, 0.85, 0.71, 1 }, UI.FONT)
        v.last:SetPoint("TOP", v.vol, "BOTTOM", 0, -4)
        v.last:SetWidth(PLW - 50)
        -- the wax seal at the corner of the plate, once a land is explored to its last place
        v.seal = UI.WaxSeal(plate, 46)
        v.seal:SetPoint("CENTER", plate, "BOTTOMRIGHT", -4, 6)
        v.plate = plate

        ---------------------------------------------------------------- right: the title page
        -- (0.4.7, draft B: at the head the gilt headpiece, the name and the line under it; in the middle the portrait
        -- before the compass rose, where and when it began below it; at the foot the saying of the day in a band of
        -- its own. The way to the contents is the link in the corner, as on every page)
        local right = CreateFrame("Frame", nil, host)
        right:SetPoint("TOPLEFT", PW, 0)
        right:SetSize(PW, PH)
        local box = CreateFrame("Frame", nil, right)
        box:SetPoint("TOPLEFT", 40, -40)
        box:SetPoint("BOTTOMRIGHT", -40, 40)
        local W = PW - 80 - 40

        -- the compass rose of the binding, faint behind the portrait (draft B, the user's choice 17.12.)
        v.rose = right:CreateTexture(nil, "BACKGROUND", nil, 2)
        v.rose:SetTexture(UI.ROSE)
        v.rose:SetSize(540, 540)
        v.rose:SetDesaturated(true)
        v.rose:SetVertexColor(UI.Tok("gold"))
        v.rose:SetAlpha(0.32)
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
        -- where and when it began, under the portrait
        v.begun = K.Text(box, "body", "ink", "CENTER")
        v.foot = K.Text(box, "small", "muted", "CENTER")
        -- the saying of the day in a dark band across the page at its foot, between two gold rules
        v.band = CreateFrame("Frame", nil, right)
        v.band:SetPoint("LEFT", 0, 0)
        v.band:SetPoint("RIGHT", 0, 0)
        local shade = v.band:CreateTexture(nil, "BACKGROUND", nil, 3)
        shade:SetColorTexture(0, 0, 0, 0.22)
        shade:SetAllPoints()
        v.bandRules = {}
        for i, side in ipairs({ "TOP", "BOTTOM" }) do
            local r = v.band:CreateTexture(nil, "ARTWORK")
            r:SetHeight(1)
            r:SetPoint(side .. "LEFT")
            r:SetPoint(side .. "RIGHT")
            v.bandRules[i] = r
        end
        v.sayHead = K.Text(v.band, "small", "gold", "CENTER")
        v.sayHead:SetPoint("TOP", 0, -14)
        v.saying = K.Text(v.band, "body", "ink", "CENTER")
        v.saying:SetPoint("TOP", v.sayHead, "BOTTOM", 0, -6)
        v.toc = K.CornerArrow(right, 1, L["To the contents"], function() R.Go({ view = "contents" }, { nav = true }) end)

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
            local name = WFD:FullName(C) or UnitName("player") or ""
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
            local here = GetRealZoneText and GetRealZoneText()
            self.last:SetText((here and here ~= "") and format(L["last in %s"], here) or "")
            local sealed = false
            for zname, id in pairs(C.zoneMaps or {}) do
                if WFD:ZoneSealed(zname, id) then sealed = true break end
            end
            self.seal:SetShown(sealed)

            self.kicker:SetText(L["THE TRAVEL DIARY OF"])
            self.name:SetText(name)
            local level = UnitLevel and UnitLevel("player") or 1
            self.who:SetText(UI.Raise((C.race or "") .. ", " .. (C.class or "") .. ", " .. format(L["Level %d"], level)))
            local gr, gg, gb = UI.Tok("gold")
            for _, r in ipairs(self.bandRules) do UI.Gradient(r, "HORIZONTAL", { gr, gg, gb, 0.1 }, { gr, gg, gb, 0.1 }) end
            UI.Gradient(self.bandRules[1], "HORIZONTAL", { gr, gg, gb, 0 }, { gr, gg, gb, 0.55 })
            UI.Gradient(self.bandRules[2], "HORIZONTAL", { gr, gg, gb, 0.55 }, { gr, gg, gb, 0 })
            self.rose:SetVertexColor(gr, gg, gb)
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
            local days = WFD.NumDays and WFD:NumDays() or 1
            local road = format(L["%s on the road"], WFD:Count("%d days", days))
            if type(zone) == "string" and zone ~= "" then
                self.begun:SetText(format(L["Begun in %s"], zone))
                self.foot:SetText(C.born and (format(L["on %s"], date(WFD.loc.date, C.born)) .. ", " .. road) or road)
            elseif C.born then
                self.begun:SetText(format(L["Begun on %s"], date(WFD.loc.date, C.born)))
                self.foot:SetText(road)
            else
                self.begun:SetText("")
                self.foot:SetText(road)
            end
            self.sayHead:SetText(UI.Raise(L["Saying of the day"]))
            self.saying:SetText(WFD:SayingOfTheDay())
        end

        function v:Arrange()
            for _, fs in ipairs({ self.kicker, self.name, self.who, self.begun, self.foot }) do fs:SetWidth(W) end
            self.saying:SetWidth(W - 20)
            self.sayHead:SetWidth(W)
            UI.FitText(self.name, W, 44, 18)
            self.name:SetWidth(W)
            local list = {
                { self.head, 0 }, { self.kicker, 14 }, { self.name, 6 }, { self.who, 6 }, { self.oval, 24 },
                { self.begun, 20 }, { self.foot, 4 },
            }
            -- the band of the saying stands on the foot of the page (above the way to the contents), the rest above it
            local bandH = 14 + self.sayHead:GetStringHeight() + 6 + self.saying:GetStringHeight() + 14
            self.band:SetHeight(bandH)
            self.band:ClearAllPoints()
            self.band:SetPoint("BOTTOMLEFT", right, "BOTTOMLEFT", 0, 52)
            self.band:SetPoint("BOTTOMRIGHT", right, "BOTTOMRIGHT", 0, 52)
            -- with large writing the portrait gets smaller
            local room = PH - 40 - 52 - bandH - 16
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
            self.rose:ClearAllPoints()
            self.rose:SetPoint("CENTER", self.oval, "CENTER")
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
