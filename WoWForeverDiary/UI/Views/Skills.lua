-- Spells and talents: the left page tells what was learned, level by level (spells with rank, trainer and price,
-- talent ranks marked gold), the right page the talent trees with their points and the talents of the chosen tree.
-- Data: Modules/Skills.lua.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local max, min, format = math.max, math.min, string.format

UI.PART_VIEW.spells = "spells"
UI.VIEW_PLACE.spells = { "chronicle", "spells" }
UI.PART_LABEL.spells = "Spells and talents"

local SHOW_OLD = 40     -- names of spells known before the diary, at most

UI:RegisterView({
    key = "spells",
    build = function(outer)
        local book, host = K.BookHost(outer)
        local v = { tree = nil, old = false }
        local scroll = K.Scroll(host)
        scroll:SetAllPoints(host)
        local area = scroll.content

        -- texts made as needed and kept: kind -> list
        local pool, used = {}, {}
        local function take(kind, role, key, justify)
            pool[kind] = pool[kind] or {}
            used[kind] = (used[kind] or 0) + 1
            local fs = pool[kind][used[kind]]
            if not fs then
                fs = K.Text(area, role, key, justify)
                pool[kind][used[kind]] = fs
            end
            K.Recolor(fs, key, role)
            fs:SetJustifyH(justify or "LEFT")
            fs:ClearAllPoints()
            fs:Show()
            return fs
        end
        local function hideRest()
            for kind, list in pairs(pool) do
                for i = (used[kind] or 0) + 1, #list do list[i]:Hide() end
            end
        end
        local pips, nPips = {}, 0
        local function pip(x, y, full)
            nPips = nPips + 1
            local d = pips[nPips]
            if not d then
                d = UI.Diamond(area, 7, { 1, 1, 1, 1 }, "ARTWORK", 2)
                pips[nPips] = d
            end
            local r, g, b = UI.Tok("gold")
            d:SetVertexColor(r, g, b, full and 1 or 0.25)
            d:ClearAllPoints()
            d:SetPoint("CENTER", area, "TOPLEFT", x, -y)
            d:Show()
        end

        local intro = K.Text(area, "small", "muted", "CENTER")
        local spent = K.Text(area, "small", "soft")
        local toggle = K.Button(area, "", "ghost", function() v.old = not v.old v:Refresh() end)
        local talentHead = K.SectionHead(area, "")
        local treeHead = K.SectionHead(area, "")
        local tiles = {}
        for i = 1, 3 do
            local b = CreateFrame("Button", nil, area)
            b.name = K.Text(b, "body", "ink", "CENTER")
            b.name:SetPoint("TOP", 0, -8)
            b.pts = K.Text(b, "display", "ink", "CENTER")
            b.pts:SetPoint("TOP", b.name, "BOTTOM", 0, -2)
            b.bar = K.Fill(b, "gold", "ARTWORK")
            b.bar:SetHeight(2)
            b:SetScript("OnClick", function() v.tree = i v:Refresh() end)
            -- (without a box the name lights in gold under the mouse, as a link does)
            b:SetScript("OnEnter", function() if i ~= v.tree then K.HoverGold(b.name, true) end end)
            b:SetScript("OnLeave", function() K.HoverGold(b.name, false) end)
            tiles[i] = b
        end

        function v:Refresh()
            local ok, err = pcall(function()
                self.levels, self.paid, self.oldSpells = WFD:SkillsByLevel()
                self.trees = WFD:TalentTrees() or {}
                -- (the tree with the most points, until one is chosen)
                if not self.tree or not self.trees[self.tree] then
                    local best = 1
                    for i, t in ipairs(self.trees) do if t.pts > (self.trees[best].pts or 0) then best = i end end
                    self.tree = best
                end
            end)
            if not ok then WFD:Error("spells", err) end
            self:Arrange()
        end

        -- (not twice at once: a new width while laying out began a second round inside the first, whose texts then lay
        -- over the first ones, "Beschleuniger" on "Beschleuniger", layoutcheck 10.12.; the late width is laid out after)
        local arrange
        function v:Arrange()
            if self.arranging then self.again = true return end
            self.arranging = true
            local ok, err = pcall(arrange, self)
            self.arranging = nil
            if not ok then WFD:Error("view spells", err) end
            -- (once more at most, with the width it has now)
            if self.again then
                self.arranging = true
                pcall(arrange, self)
                self.arranging, self.again = nil, nil
            end
        end
        function arrange(self)
            local W = self.w or scroll:GetWidth() or 0
            if W <= 0 or not self.levels then return end
            for k in pairs(used) do used[k] = 0 end
            nPips = 0
            local cw, x2, sheet = K.Columns(book, W)
            self.head = self.head or K.PageHead(area)
            local y = self.head:Place(20, 20, cw, UI.PartLabel("spells"))
            intro:SetWidth(cw)
            intro:ClearAllPoints()
            intro:SetPoint("TOP", area, "TOPLEFT", 20 + cw / 2, -y)
            intro:SetText(L["What I learned, level by level"])
            y = y + intro:GetStringHeight() + 14

            -- left page: the levels
            if #self.levels == 0 then
                local none = take("none", "body", "soft")
                none:SetWidth(cw)
                none:SetPoint("TOPLEFT", area, "TOPLEFT", 20, -y)
                none:SetText(L["Nothing learned since the diary began. New spells and talent points show here with day, level and price."])
                y = y + none:GetStringHeight() + 14
            end
            for _, g in ipairs(self.levels) do
                local lv = take("lvl", "heading", "red")
                lv:SetPoint("TOPLEFT", area, "TOPLEFT", 20, -y)
                lv:SetText(format(L["Level %d"], g.lvl))
                local day = take("lvlday", "small", "muted")
                day:SetPoint("BOTTOMLEFT", lv, "BOTTOMRIGHT", 10, 1)
                day:SetText(format(L["Day %d"], g.day))
                local paid = take("lvlpaid", "small", "soft", "RIGHT")
                paid:SetPoint("BOTTOMRIGHT", area, "TOPLEFT", 20 + cw, -(y + lv:GetStringHeight() - 1))
                paid:SetText(g.paid > 0 and WFD:CoinWords(g.paid) or "")
                y = y + lv:GetStringHeight() + 6
                for _, r in ipairs(g.rows) do
                    local isTalent = r.kind == "talent"
                    local name = take("row", "body", isTalent and "gold" or "ink")
                    name:SetPoint("TOPLEFT", area, "TOPLEFT", 34, -y)
                    local sub = isTalent and format("%d/%d", r.rank or 1, r.max or r.rank or 1) or r.rank
                    name:SetText(sub and format("%s  |cff%s%s|r", r.name, UI.Hex({ UI.Tok("muted") }), sub) or r.name)
                    local note = take("rownote", "small", "soft", "RIGHT")
                    note:SetPoint("TOPRIGHT", area, "TOPLEFT", 20 + cw, -(y + 1))
                    if isTalent then
                        note:SetText(L["Talent"])
                    elseif r.cost and r.who then
                        note:SetText(format(L["from %s, %s"], r.who, WFD:CoinWords(r.cost)))
                    elseif r.cost then
                        note:SetText(WFD:CoinWords(r.cost))
                    else
                        note:SetText("")
                    end
                    -- the note beside the name, or below it where the two do not fit one line ("Aura der Vergeltung
                    -- Rang 1" was cut beside its trainer from 120 % on, layoutcheck 27.12.)
                    name:SetWidth(0)
                    local room = cw - 14 - note:GetStringWidth() - 10
                    local below = (name.GetUnboundedStringWidth and name:GetUnboundedStringWidth() or name:GetStringWidth()) > room
                    name:SetWidth(below and cw - 14 or room)
                    name:SetWordWrap(true)
                    pip(27, y + 7, isTalent)
                    y = y + max(name:GetStringHeight(), 14) + 3
                    if below then
                        note:ClearAllPoints()
                        note:SetPoint("TOPRIGHT", area, "TOPLEFT", 20 + cw, -(y - 1))
                        y = y + note:GetStringHeight() + 4
                    end
                end
                y = y + 10
            end
            -- known before the diary
            if self.old and #self.oldSpells > 0 then
                local h = take("lvl", "heading", "muted")
                h:SetPoint("TOPLEFT", area, "TOPLEFT", 20, -y)
                h:SetText(L["Before the diary"])
                y = y + h:GetStringHeight() + 6
                local names, seen = {}, {}
                for _, e in ipairs(self.oldSpells) do
                    if not seen[e.name] then
                        seen[e.name] = true
                        names[#names + 1] = e.name
                    end
                end
                local more = #names - SHOW_OLD
                if more > 0 then for i = #names, SHOW_OLD + 1, -1 do names[i] = nil end end
                local list = take("old", "small", "soft")
                list:SetWidth(cw - 14)
                list:SetPoint("TOPLEFT", area, "TOPLEFT", 34, -y)
                list:SetText(table.concat(names, ", ") .. (more > 0 and format(L[" and %d more."], more) or "."))
                y = y + list:GetStringHeight() + 10
            end
            spent:ClearAllPoints()
            spent:SetPoint("TOPLEFT", area, "TOPLEFT", 20, -(y + 6))
            spent:SetText(self.paid > 0 and format(L["Spent at trainers: %s"], WFD:CoinWords(self.paid)) or "")
            local nOld = #self.oldSpells
            toggle:SetShown(nOld > 0)
            toggle:SetLabel(self.old and L["Hide the older ones"] or format(L["Known before: %d spells"], nOld))
            toggle:ClearAllPoints()
            -- (the toggle stands right of the sum spent; where both do not fit in one line, below it: "Beim Lehrer
            -- ausgegeben" and "Schon gekonnt" overlapped at 120 %, layout check 17.12.)
            local yt, yl = y, y + 34
            if toggle:IsShown() and spent:GetStringWidth() + toggle:GetWidth() + 16 > cw + 6 then
                yt = y + 6 + spent:GetStringHeight() + 6
                yl = yt + 34
            end
            toggle:SetPoint("TOPRIGHT", area, "TOPLEFT", 20 + cw + 6, -yt)

            -- right page: the trees
            local x, yr = x2, sheet and yl + 20 or 20
            local total = 0
            for _, t in ipairs(self.trees) do total = total + t.pts end
            talentHead:ClearAllPoints()
            talentHead:SetPoint("TOPLEFT", area, "TOPLEFT", x, -yr)
            talentHead:SetWidth(cw)
            talentHead:Set(format(L["Talents, %d points"], total))
            yr = yr + 30
            local gap = 10
            local tw = (cw - 2 * gap) / 3
            local th = 0
            for i, b in ipairs(tiles) do
                local t = self.trees[i]
                b:SetShown(t ~= nil)
                if t then
                    b:ClearAllPoints()
                    b:SetPoint("TOPLEFT", area, "TOPLEFT", x + (i - 1) * (tw + gap), -yr)
                    b.name:SetWidth(tw - 8)
                    b.name:SetText(t.name or format(L["Tree %d"], i))
                    b.pts:SetText(tostring(t.pts))
                    local chosen = i == self.tree
                    K.Recolor(b.name, chosen and "gold" or (t.pts > 0 and "ink" or "muted"))
                    K.Recolor(b.pts, chosen and "gold" or (t.pts > 0 and "ink" or "muted"))
                    -- (a long name of a tree is set smaller, not cut: "Dämonologie" at 150 %, layout check 11.12.)
                    local font, size, flags = b.name:GetFont()
                    while size and size > 9 and b.name.GetUnboundedStringWidth and (b.name:GetUnboundedStringWidth() or 0) > tw - 8 do
                        size = size - 1
                        b.name:SetFont(font, size, flags)
                    end
                    th = max(th, b.name:GetStringHeight() + b.pts:GetStringHeight() + 26)
                    -- no boxes and no bars as in an app: name and points in ink, the chosen tree in gold with a
                    -- stroke of ink under its points (D7, 17.12.)
                    b.bar:ClearAllPoints()
                    b.bar:SetPoint("TOP", b.pts, "BOTTOM", 0, -2)
                    b.bar:SetWidth(max(12, b.pts:GetStringWidth() + 10))
                    b.bar:SetShown(chosen)
                end
            end
            for _, b in ipairs(tiles) do b:SetSize(tw, th) end
            yr = yr + th + 20
            local t = self.trees[self.tree]
            treeHead:SetShown(t ~= nil)
            if t then
                treeHead:ClearAllPoints()
                treeHead:SetPoint("TOPLEFT", area, "TOPLEFT", x, -yr)
                treeHead:SetWidth(cw)
                treeHead:Set(format(L["%s, %d points"], t.name or format(L["Tree %d"], self.tree), t.pts))
                yr = yr + 28
                if #t.talents == 0 then
                    local none = take("none", "body", "soft")
                    none:SetWidth(cw)
                    none:SetPoint("TOPLEFT", area, "TOPLEFT", x, -yr)
                    none:SetText(L["No point set in this tree yet."])
                    yr = yr + none:GetStringHeight() + 10
                end
                local pw = 5 * 11 + 40
                for _, k in ipairs(t.talents) do
                    local name = take("tname", "body", "ink")
                    name:SetWidth(cw - pw - 10)
                    name:SetPoint("TOPLEFT", area, "TOPLEFT", x, -yr)
                    name:SetText(k.name)
                    local story = take("tstory", "small", "muted")
                    story:SetWidth(cw - pw - 10)
                    story:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -2)
                    local e = k.ev
                    if e and e.seen then
                        story:SetText(format(L["Set by day %d at the latest, level %d."], e.day or 1, e.lvl or 1))
                    elseif e then
                        story:SetText(format(L["Rank %d on day %d, level %d."], e.rank or k.rank, e.day or 1, e.lvl or 1))
                    else
                        story:SetText("")
                    end
                    local rank = take("trank", "body", "gold", "RIGHT")
                    rank:SetPoint("TOPRIGHT", area, "TOPLEFT", x + cw, -(yr + 6))
                    rank:SetText(format("%d/%d", k.rank, k.max))
                    local h = name:GetStringHeight() + 2 + story:GetStringHeight()
                    for j = 1, min(k.max, 5) do
                        pip(x + cw - 40 - (min(k.max, 5) - j) * 11, yr + 12, j <= k.rank)
                    end
                    yr = yr + max(h, 24) + 10
                end
            end
            hideRest()
            for i = nPips + 1, #pips do pips[i]:Hide() end
            scroll:SetContentHeight(max(yl, yr) + 6)
        end
        function v:Show() self:Refresh() end
        function v:Layout(w, h) self.w = w - K.BOOK_W self:Arrange() end
        scroll.onResize = function(sf) v.w = sf:GetWidth() v:Arrange() end
        UI.OnRestyle(function() if host:IsVisible() then v:Refresh() end end)
        function v:Head()
            local g = UI.NAV_GROUP.chronicle
            return L["Spells and talents"], L[g.label], UI.GroupRoute(g)
        end
        return v
    end,
})
