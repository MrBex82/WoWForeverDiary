-- The colophon: the last spread of the book, as old prints close. Left the closing word, set as a narrowing
-- column (who kept the book, of which folk and realm, begun when and where, how many days on the road), under
-- it the crest as the printer's mark; right the marbled rear endpaper. At the highest level, or for a hardcore
-- character who fell, the closing word becomes an end (Finis) instead of "for now".
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local R = UI.Router
local floor, max, min, format = math.floor, math.max, math.min, string.format

local MARBLE = "Interface\\AddOns\\" .. ADDON .. "\\Media\\foliant\\marble"

-- the realm as the diary kept it at its start, else as the game names it now ("" when unknown). The game is asked
-- last and guarded: in this client GetRealmName and GetNormalizedRealmName gave nothing (5.12.2026)
local function plain(r)
    local ok, yes = pcall(function() return type(r) == "string" and r:find("%S") ~= nil end)
    return ok and yes and r or nil
end
function UI.RealmName()
    local C = WFD.C or {}
    local r = plain(C.realm) or plain(WFDiaryChar and WFDiaryChar.realm)
    if r then return r end
    for _, fn in ipairs({ "GetRealmName", "GetNormalizedRealmName" }) do
        local f = _G[fn]
        if f then
            local ok, v = pcall(f)
            v = ok and plain(v)
            if v then return v end
        end
    end
    return ""
end

-- the last part of the last book (Liber VII): turning on from its last leaf leads here
function UI.AtBookEnd(view)
    if view == "help" then return true end
    local place = UI.VIEW_PLACE and UI.VIEW_PLACE[view]
    local lb = UI.LIBRI and UI.LIBRI[#UI.LIBRI]
    if not (place and lb) then return false end
    local g = lb.groups[#lb.groups]
    if place[1] ~= g then return false end
    local parts = UI.PartsOf(UI.NAV_GROUP[g])
    return parts[#parts] == place[2]
end

-- how the book ends: "open" (for now), "level" (the highest level reached) or "fate" (a hardcore character fell)
function WFD:BookEnd()
    local C = self.C or {}
    local ob = C.obituary
    if ob then return "fate", ob end
    local top = (GetMaxPlayerLevel and GetMaxPlayerLevel()) or 60
    local level = UnitLevel and UnitLevel("player") or 1
    if level >= top then return "level", { level = top, t = C.levelTimes and C.levelTimes[top] } end
    return "open"
end

UI:RegisterView({
    key = "kolophon",
    build = function(host)
        local v = {}
        local PW, PH = UI.FOLIO.pw, UI.FOLIO.ph
        local W = PW - 120

        ---------------------------------------------------------------- left: the closing word
        local left = CreateFrame("Frame", nil, host)
        left:SetPoint("TOPLEFT", 0, 0)
        left:SetSize(PW, PH)
        local box = CreateFrame("Frame", nil, left)
        box:SetPoint("TOPLEFT", 60, -56)
        box:SetPoint("BOTTOMRIGHT", -60, 48)
        v.box = box

        v.kicker = K.Text(box, "section", "muted", "CENTER")
        v.lines = {}
        local function line(role, key)
            local fs = K.Text(box, role, key, "CENTER")
            v.lines[#v.lines + 1] = fs
            return fs
        end
        v.ends = line("body", "ink")           -- Here ends (for now)
        v.of = line("body", "ink")             -- the travel diary of
        v.name = line("display", "rubric")
        v.who = line("small", "muted")         -- race - class
        v.realm = line("body", "ink")          -- of the realm ...
        v.begun = line("body", "ink")          -- begun on ...
        v.zone = line("body", "ink")           -- in ...
        v.days = line("body", "ink")           -- n days on the road
        v.close = line("body", "red")          -- reached level 60 on ... / fell on ...
        v.finis = line("section", "rubric")    -- Finis / To be continued.

        -- the printer's mark: the crest in red inside a ring
        local mark = CreateFrame("Frame", nil, box)
        mark:SetSize(64, 64)
        v.mark = mark
        local ring = UI.Circle(mark, 64, { 0.56, 0.13, 0.08, 1 }, "ARTWORK", 0)
        ring:SetAllPoints()
        local disc = UI.Circle(mark, 60, { 0.90, 0.84, 0.70, 1 }, "ARTWORK", 1)
        disc:SetPoint("CENTER")
        v.crest = mark:CreateTexture(nil, "ARTWORK", nil, 2)
        v.crest:SetSize(46, 46)
        v.crest:SetPoint("CENTER")
        v.foot = K.Text(box, "small", "muted", "CENTER")
        v.foot:SetPoint("BOTTOM", box, "BOTTOM", 0, 0)

        ---------------------------------------------------------------- right: the rear endpaper
        local right = CreateFrame("Frame", nil, host)
        right:SetPoint("TOPLEFT", PW, 0)
        right:SetSize(PW, PH)
        local marble = right:CreateTexture(nil, "BACKGROUND", nil, 1)
        marble:SetPoint("TOPLEFT", 2, -6)
        marble:SetPoint("BOTTOMRIGHT", -6, 6)
        marble:SetTexture(MARBLE, "REPEAT", "REPEAT")
        marble:SetTexCoord(0, (PW - 8) / 512, 0, (PH - 12) / 512)
        v.marble = marble
        if UI.EdgeFade then UI.EdgeFade(right, "LEFT", 34, { 0, 0, 0 }, 0.35, "BACKGROUND", 3) end

        local function day(t) return t and date(WFD.loc.date, t) or "" end


        function v:Fill()
            local C = WFD.C or {}
            local kind, info = WFD:BookEnd()
            self.kind = kind
            self.kicker:SetText(L["COLOPHON"])
            self.ends:SetText(kind == "open" and L["Here ends for now"] or L["Here ends"])
            self.of:SetText(L["the travel diary of"])
            self.name:SetText(C.name or UnitName("player") or "")
            self.who:SetText(UI.Raise((C.race or "") .. "  -  " .. (C.class or "")))
            local realm = UI.RealmName()
            self.realm:SetText(realm ~= "" and format(L["of the realm %s"], realm) or "")
            self.begun:SetText(C.born and format(L["begun on %s"], day(C.born)) or "")
            local first = C.days and C.days[1]
            local zone = C.startZone or (first and WFD.MainZone and WFD:MainZone(first))
            self.zone:SetText(type(zone) == "string" and zone ~= "" and format(L["in %s,"], zone) or "")
            local days = WFD.NumDays and WFD:NumDays() or 1
            self.days:SetText(format(L["%s on the road"], WFD:Count("%d days", days)))
            if kind == "fate" then
                self.close:SetText(format(L["who fell on %s in %s at level %d."], day(info.t),
                    info.zone or "?", info.level or 0))
                self.finis:SetText("Finis")
            elseif kind == "level" then
                self.close:SetText(info.t and format(L["who reached level %d on %s."], info.level, day(info.t))
                    or format(L["who reached level %d."], info.level))
                self.finis:SetText("Finis")
            else
                self.close:SetText("")
                self.finis:SetText(L["To be continued."])
            end
            local path, tc = UI.FactionCrest()
            self.crest:SetTexture(path)
            self.crest:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
            self.crest:SetDesaturated(true)
            self.crest:SetVertexColor(0.64, 0.16, 0.10, 1)
            self.foot:SetText(L["Set and kept by WoW Forever Diary"])
        end

        -- the lines narrow towards the foot, like the closing column of an old print
        function v:Arrange()
            local list = { { self.kicker, 0 } }
            local w = W
            for i, fs in ipairs(self.lines) do
                local txt = fs:GetText()
                local on = txt ~= nil and txt ~= ""
                fs:SetShown(on)
                if on then
                    fs:SetWidth(max(150, w))
                    w = w - 22
                    list[#list + 1] = { fs, (fs == self.name or fs == self.finis) and 14 or 6 }
                end
            end
            UI.FitText(self.name, W, 40, 18)
            list[#list + 1] = { self.mark, 26 }
            self.kicker:SetWidth(W)
            self.foot:SetWidth(W)
            local y = 0
            for _, e in ipairs(list) do
                local o = e[1]
                y = y + e[2]
                o:ClearAllPoints()
                o:SetPoint("TOP", self.box, "TOP", 0, -y)
                y = y + ((o.GetStringHeight and o:GetStringHeight()) or o:GetHeight() or 0)
            end
            self.used = y
        end

        function v:Show() self:Fill() self:Arrange() end
        function v:Refresh() if host:IsVisible() then self:Fill() self:Arrange() end end
        function v:Layout() self:Arrange() end
        UI.OnRestyle(function() if host:IsVisible() then v:Arrange() end end)
        -- back: to the leaf one came from; nothing lies behind the rear endpaper
        function v:Turn(dir)
            if dir and dir < 0 then
                if R.CanBack() then R.Back() else R.Go({ view = "group", group = "keep" }) end
            end
        end
        function v:Folio() return nil end
        function v:Head() return L["COLOPHON"] end
        return v
    end,
})
