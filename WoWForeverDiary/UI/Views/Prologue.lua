-- Before the diary: the left page tells what the game still knows of the time the diary did not see (time played,
-- quests completed, with the level the diary began at), the right page holds a prologue in one's own words.
-- A diary begun late is "Before the diary"; one begun at level 1 "What the diary did not see". Data: Modules/Prologue.lua.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local max, min, format, floor = math.max, math.min, string.format, math.floor

UI.PART_VIEW.prologue = "prologue"
UI.VIEW_PLACE.prologue = { "diary", "prologue" }
UI.PART_LABEL.prologue = "Before the diary"

local SHOW_QUESTS = 16     -- (24 pushed the last line onto a second leaf, play test 9.12.)
local LINE = 22         -- the ruled lines of the prologue

-- hours with one decimal: the tiles are narrow ("43,7 Std.")
local function hrs(sec) return sec and format(L["%s hrs"], WFD:Dec(sec / 3600)) or "?" end

local function titleOf()
    return (WFD.C and WFD.C.fresh) and L["What the diary did not see"] or L["Before the diary"]
end

UI:RegisterView({
    key = "prologue",
    build = function(outer)
        local book, host = K.BookHost(outer)
        local v = {}
        local scroll = K.Scroll(host)
        scroll:SetAllPoints(host)
        local area = scroll.content

        local lead = K.Text(area, "body", "ink", "CENTER")
        local knowHead = K.SectionHead(area, L["What the game still knows"])
        local tiles = {}
        for i = 1, 3 do
            local b = K.Box(area, "inset", nil)
            b.value = K.Text(b, "title", "gold")
            b.value:SetPoint("TOPLEFT", 10, -8)
            b.label = K.Text(b, "small", "soft")
            b.label:SetPoint("TOPLEFT", b.value, "BOTTOMLEFT", 0, -3)
            tiles[i] = b
        end
        local asOf = K.Text(area, "small", "muted")
        local ask = K.Button(area, L["Ask the game"], "ghost", function() WFD:AskPlayed() end)
        local questHead = K.SectionHead(area, "")
        local quests = {}
        local more = K.Text(area, "small", "muted")
        local already = K.Text(area, "small", "soft")
        local links = {
            K.Button(area, "", "ghost", function() UI.Router.Go(UI.PartRoute("spells")) end),
            K.Button(area, "", "ghost", function() UI.Router.Go(UI.PartRoute("wardrobe")) end),
        }

        -- the right page: the prologue on ruled lines
        local proHead = K.SectionHead(area, L["Prologue, in my own words"])
        local proHint = K.Text(area, "small", "muted")
        local lines = {}
        local eb = CreateFrame("EditBox", nil, area)
        eb:SetMultiLine(true)
        eb:SetAutoFocus(false)
        eb:SetMaxLetters(WFD.MAX_PROLOGUE or 8000)
        eb:SetTextInsets(0, 0, 0, 0)
        UI.Skin.Add(eb, function(e)
            local font, size = UI.TypeFont("body")
            e:SetFont(font, size + 1, "")
            e:SetSpacing(LINE - (size + 1))
            e:SetTextColor(UI.Tok("ink"))
        end)
        eb.hint = K.Text(area, "body", "muted")
        eb.hint:SetPoint("TOPLEFT", eb, "TOPLEFT", 0, 0)
        local function hint(e) e.hint:SetShown((e:GetText() or "") == "" and not e:HasFocus()) end
        eb:SetScript("OnEditFocusGained", hint)
        eb:SetScript("OnEditFocusLost", hint)
        eb:SetScript("OnEscapePressed", function(e) e:ClearFocus() end)
        eb:SetScript("OnTextChanged", function(e, user)
            hint(e)
            if user then WFD:SetPrologue(e:GetText()) end
        end)
        local saved = K.Text(area, "small", "muted")

        function v:Refresh()
            local ok, err = pcall(function()
                self.played = WFD:PlayedSplit()
                self.unseen = WFD:UnseenQuests() or { n = 0, names = {}, waiting = 0 }
                self.spells = 0
                for _, e in pairs(WFD.C.spells or {}) do if e.seen then self.spells = self.spells + 1 end end
                self.pieces = 0
                for _, list in pairs(WFD.C.wardrobe or {}) do
                    for _, e in ipairs(list) do if e.seen then self.pieces = self.pieces + 1 end end
                end
                if not eb:HasFocus() then eb:SetText(WFD:Prologue()) end
                hint(eb)
            end)
            if not ok then WFD:Error("prologue", err) end
            self:Arrange()
        end

        function v:Arrange()
            local W = self.w or scroll:GetWidth() or 0
            if W <= 0 or not self.unseen then return end
            local C = WFD.C
            local hw = host:GetWidth() or 0
            local half = K.Fold(hw > 0 and hw or W)
            book:Lay(half)
            local cw = min(half, W - half) - 40
            self.head = self.head or K.PageHead(area)
            local y = self.head:Place(20, 20, cw, titleOf())
            local zone = C.startZone and WFD:Place(C.startZone, "in")
            local date0 = date(WFD.loc.date or "%d.%m.%Y", C.born)
            if C.fresh then
                lead:SetText(zone and format(L["The diary began with me at level 1 in %s. Some things still happened while it was closed."], zone)
                    or L["The diary began with me at level 1. Some things still happened while it was closed."])
            else
                lead:SetText(format(L["When the diary began on %s, I was already level %d. What came before, only the game still knows."], date0, C.startLevel or 1))
            end
            lead:SetWidth(cw)
            lead:ClearAllPoints()
            lead:SetPoint("TOP", area, "TOPLEFT", 20 + cw / 2, -y)
            y = y + lead:GetStringHeight() + 16

            knowHead:ClearAllPoints()
            knowHead:SetPoint("TOPLEFT", area, "TOPLEFT", 20, -y)
            knowHead:SetWidth(cw)
            y = y + 26
            -- three figures
            local p, n = self.played, self.unseen.n
            local fig
            if C.fresh then
                fig = {
                    { hrs(p and p.total), L["played, says the game"] },
                    { hrs(p and p.diary), L["of it in the diary"] },
                    { hrs(p and p.without), L["without the diary"] },
                }
            else
                fig = {
                    { hrs(p and p.without), L["played without the diary"] },
                    { tostring(n), L["quests done before day 1"] },
                    { format(L["Level %d"], C.startLevel or 1), L["at the first look into the diary"] },
                }
            end
            local gap = 8
            local tw = (cw - 2 * gap) / 3
            local th = 0
            for i, b in ipairs(tiles) do
                b.value:SetText(fig[i][1])
                b.label:SetWidth(tw - 16)
                b.label:SetText(fig[i][2])
                th = max(th, b.value:GetStringHeight() + b.label:GetStringHeight() + 22)
            end
            for i, b in ipairs(tiles) do
                b:SetSize(tw, th)
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", area, "TOPLEFT", 20 + (i - 1) * (tw + gap), -y)
            end
            y = y + th + 6
            asOf:ClearAllPoints()
            asOf:SetPoint("TOPLEFT", area, "TOPLEFT", 20, -(y + 4))
            asOf:SetWidth(cw - (ask:GetWidth() or 130) - 12)
            asOf:SetText(p and format(L["Time played as the game told it on day %d."], WFD:DayIndex(p.t))
                or L["The game tells the time played when asked (in the chat)."])
            ask:ClearAllPoints()
            ask:SetPoint("TOPRIGHT", area, "TOPLEFT", 20 + cw + 6, -y)
            y = y + max(asOf:GetStringHeight() + 8, 26) + 12

            -- the quests
            questHead:ClearAllPoints()
            questHead:SetPoint("TOPLEFT", area, "TOPLEFT", 20, -y)
            questHead:SetWidth(cw)
            questHead:Set(format(C.fresh and L["Quests without the diary, %d"] or L["Quests before the diary, %d"], n))
            y = y + 26
            local names = self.unseen.names
            local shown = min(#names, SHOW_QUESTS)
            -- two columns where every name fits its half, else one with half as many names (they were cut in big
            -- writing, layoutcheck 10.12.); the rows as high as the writing
            local _, size = UI.TypeFont("small")
            local rowH = max(16, floor((size or 11) * 1.4 + 0.5))
            local colW = (cw - 16) / 2
            local fits = true
            for i = 1, shown do
                local q = quests[i]
                if not q then
                    q = K.Text(area, "small", "ink")
                    q:SetWordWrap(false)
                    quests[i] = q
                end
                q:SetWidth(0)
                q:SetText(names[i])
                if (q.GetUnboundedStringWidth and q:GetUnboundedStringWidth() or q:GetStringWidth()) > colW then fits = false end
            end
            if not fits then colW, shown = cw, min(shown, SHOW_QUESTS / 2) end
            local rowsN = fits and math.ceil(shown / 2) or shown

            for i = 1, shown do
                local q = quests[i]
                if not q then
                    q = K.Text(area, "small", "ink")
                    q:SetWordWrap(false)
                    quests[i] = q
                end
                local col = (i <= rowsN) and 0 or 1
                local row = (i <= rowsN) and i or (i - rowsN)
                q:SetWidth(colW)
                q:SetText(names[i])
                q:ClearAllPoints()
                q:SetPoint("TOPLEFT", area, "TOPLEFT", 20 + col * (colW + 16), -(y + (row - 1) * rowH))
                q:Show()
            end
            for i = shown + 1, #quests do quests[i]:Hide() end
            y = y + rowsN * rowH + 4
            local rest = n - shown
            if n == 0 then
                more:SetText(L["The game knows no quest the diary did not see."])
            elseif self.unseen.waiting > 0 and #names == 0 then
                more:SetText(L["The game is still looking up the names ..."])
            elseif rest > 0 then
                more:SetText(format(L["and %d more. When they were done, the game does not say."], rest))
            else
                more:SetText(L["When they were done, the game does not say."])
            end
            more:SetWidth(cw)
            more:ClearAllPoints()
            more:SetPoint("TOPLEFT", area, "TOPLEFT", 20, -y)
            y = y + more:GetStringHeight() + 16

            -- what was already there
            already:ClearAllPoints()
            already:SetPoint("TOPLEFT", area, "TOPLEFT", 20, -(y + 5))
            already:SetText(L["Already there when I began:"])
            local x = 20 + already:GetStringWidth() + 8
            local labels = { format(L["%d spells"], self.spells), format(L["%d pieces worn"], self.pieces) }
            -- (a link that would run over the fold goes on the next line, layoutcheck 10.12.)
            local _, lsize = UI.TypeFont("strong")
            local lineH = max(26, lsize + 16)
            for i, b in ipairs(links) do
                b:SetLabel(labels[i])
                b:SetShown((i == 1 and self.spells or self.pieces) > 0)
                if b:IsShown() then
                    local bw = b:GetWidth() or 100
                    if x > 20 and x + bw > 20 + cw then x, y = 20, y + lineH end
                    b:ClearAllPoints()
                    b:SetPoint("TOPLEFT", area, "TOPLEFT", x, -y)
                    x = x + bw + 6
                end
            end
            already:SetShown(self.spells + self.pieces > 0)
            local yl = y + 34

            -- right page
            local xr, yr = half + 20, 20
            proHead:ClearAllPoints()
            proHead:SetPoint("TOPLEFT", area, "TOPLEFT", xr, -yr)
            proHead:SetWidth(cw)
            yr = yr + 26
            proHint:SetWidth(cw)
            proHint:ClearAllPoints()
            proHint:SetPoint("TOPLEFT", area, "TOPLEFT", xr, -yr)
            proHint:SetText(L["Who was I before these pages began? Where did I come from, what drove me out? What stands here is mine alone."])
            yr = yr + proHint:GetStringHeight() + 14
            eb.hint:SetText(L["Write here ..."])
            local hostH = host:GetHeight() or 500
            local nLines = max(10, floor((max(hostH, yl) - yr - 50) / LINE))
            eb:ClearAllPoints()
            eb:SetPoint("TOPLEFT", area, "TOPLEFT", xr, -yr)
            eb:SetWidth(cw)
            eb:SetHeight(nLines * LINE)
            local lr, lg, lb, la = UI.Tok("line")
            for i = 1, nLines do
                local l = lines[i]
                if not l then
                    l = area:CreateTexture(nil, "BACKGROUND", nil, 2)
                    l:SetTexture(UI.WHITE)
                    l:SetHeight(1)
                    lines[i] = l
                end
                l:SetVertexColor(lr, lg, lb, la or 0.3)
                l:ClearAllPoints()
                l:SetPoint("TOPLEFT", area, "TOPLEFT", xr, -(yr + i * LINE - 3))
                l:SetWidth(cw)
                l:Show()
            end
            for i = nLines + 1, #lines do lines[i]:Hide() end
            yr = yr + nLines * LINE + 10
            saved:ClearAllPoints()
            saved:SetPoint("TOPLEFT", area, "TOPLEFT", xr, -yr)
            saved:SetWidth(cw)
            saved:SetText(L["Kept as you write. It stands before day 1 in the export."])
            yr = yr + saved:GetStringHeight() + 6
            scroll:SetContentHeight(max(yl, yr) + 6)
        end
        function v:Show() self:Refresh() end
        function v:Layout(w, h) self.w = w - K.BOOK_W self:Arrange() end
        scroll.onResize = function(sf) v.w = sf:GetWidth() v:Arrange() end
        UI.OnRestyle(function() if host:IsVisible() then v:Refresh() end end)
        WFD:OnSignal("played", function() if host:IsVisible() then v:Refresh() end end)
        WFD:OnSignal("questtitles", function() if host:IsVisible() then v:Refresh() end end)
        function v:Head()
            local g = UI.NAV_GROUP.diary
            return titleOf(), L[g.label], UI.GroupRoute(g)
        end
        return v
    end,
})

-- the part's name in the book follows the diary: begun at level 1, the page tells what it did not see
WFD:OnInit(function()
    UI.PART_LABEL.prologue = (WFD.C and WFD.C.fresh) and "What the diary did not see" or "Before the diary"
end)
