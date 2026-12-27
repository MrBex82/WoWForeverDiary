-- Today (the view "start"): what you want to know when you open the diary. Left today in figures and a few lines and what
-- is new since you last read, by name; right what comes next: the tasks, what is almost done, the quest story that goes
-- on, the destination of the day, a memory. Every line leads straight to what it names.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local R = UI.Router
local floor, max, min, format = math.floor, math.max, math.min, string.format

local PAD, GAP = 16, 14

------------------------------------------------------------------------
-- Small parts of the cards
------------------------------------------------------------------------
-- a line of what is new: how many in red ink, the part as a link in gold, below it the newest of them by name
local function newsRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r.count = K.Text(r, "strong", "link")
    r.count:SetPoint("TOPLEFT", 6, 0)
    r.text = K.Text(r, "body", "gold")
    r.text:SetWordWrap(false)
    r.sub = K.Text(r, "small", "soft")
    r.sub:SetWordWrap(false)
    r.sub.mayCut = true          -- (two names are an example: a long one may end in "...")
    r.under = r:CreateTexture(nil, "ARTWORK")
    r.under:SetTexture(UI.WHITE)
    K.Thin(r.under)
    r.under:SetPoint("TOPLEFT", r.text, "BOTTOMLEFT", 0, -1)
    function r:Paint(hover)
        K.Recolor(self.text, hover and "title" or "gold")
        local r1, g1, b1 = UI.Tok("gold")
        self.under:SetVertexColor(r1, g1, b1, hover and 0.9 or 0.45)
        self.under:SetWidth(math.max(1, math.min(self.text:GetStringWidth() or 0, self.text:GetWidth() or 0)))
    end
    function r:Measure(w)
        local x = floor(30 * UI.FK() + 0.5)
        self.text:ClearAllPoints()
        self.text:SetPoint("TOPLEFT", self, "TOPLEFT", x, 0)
        self.text:SetWidth(max(40, w - x))
        self.sub:ClearAllPoints()
        self.sub:SetPoint("TOPLEFT", self.text, "BOTTOMLEFT", 0, -3)
        self.sub:SetWidth(max(40, w - x))
        local has = (self.sub:GetText() or "") ~= ""
        self.sub:SetShown(has)
        self:Paint(false)
        local h = self.text:GetStringHeight() + (has and 3 + self.sub:GetStringHeight() or 0) + 9
        self:SetSize(w, h)
        return h
    end
    r:SetScript("OnEnter", function(self) self:Paint(true) end)
    r:SetScript("OnLeave", function(self) self:Paint(false) end)
    r:SetScript("OnClick", function(self) if self.go then self.go() end end)
    return r
end

-- a task with its box: ticked when done
local function taskRow(parent)
    -- a task not yet done leads to where it is taken on (UI.TaskLink, Goals.lua)
    local r = K.Box(parent, nil, nil, "Button")
    UI.TaskLink(r)
    r.box = K.StatusMark(r)
    r.text = K.Text(r, "body", "ink")
    r.value = K.Text(r, "small", "soft", "RIGHT")
    r.value:SetPoint("TOPRIGHT", 0, -1)
    function r:Set(text, done, value)
        self.text:SetText(text)
        self.box:SetDone(done)
        K.Recolor(self.text, done and "soft" or "ink")
        self.value:SetText(value or "")
    end
    function r:Measure(w)
        local size = self.box:Beside(self.text, 0)
        self.text:ClearAllPoints()
        self.text:SetPoint("TOPLEFT", self, "TOPLEFT", size + 10, 0)
        local vw = (self.value:GetText() or "") ~= "" and (self.value:GetStringWidth() + 10) or 0
        self.text:SetWidth(max(40, w - size - 10 - vw))
        local h = max(20, self.text:GetStringHeight() + 4)
        self:SetSize(w, h)
        return h
    end
    return r
end

local function head(card, text)
    card.head = K.SectionHead(card, text)
    card.head:SetPoint("TOPLEFT", PAD, -PAD)
    card.head:SetPoint("RIGHT", card, "RIGHT", -PAD, 0)
    return card.head
end

------------------------------------------------------------------------
-- The cards
------------------------------------------------------------------------
local cards = {}

-- Today: the day in four figures, its mood and its first lines
function cards.today(parent)
    local c = CreateFrame("Frame", nil, parent)
    -- the head of the page of today, as in the old book: "Today" large and centred, the date below, the ornament
    c.head = K.PageHead(c)
    c.mood = CreateFrame("Frame", nil, c)
    c.mood.text = K.Text(c.mood, "small", "soft", "CENTER")
    c.mood.text:SetPoint("CENTER", 0, 0)
    -- the line of the search, open to a click (the same as Ctrl + F)
    c.find = K.Box(c, "inset", "line", "Button")
    c.find.icon = c.find:CreateTexture(nil, "ARTWORK")
    c.find.icon:SetTexture(UI.Icon("search"))
    c.find.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    c.find.icon:SetSize(14, 14)
    c.find.icon:SetPoint("LEFT", 8, 0)
    c.find.text = K.Text(c.find, "small", "muted")
    c.find.text:SetPoint("LEFT", 30, 0)
    c.find.text:SetText(L["Search the diary"])
    c.find.key = K.Text(c.find, "small", "muted", "RIGHT")
    c.find.key:SetPoint("RIGHT", -8, 0)
    c.find.key:SetText(L["Ctrl + F"])
    c.find:SetScript("OnEnter", function(self) self:SetSurface("inset", "gold") K.Recolor(self.text, "ink") end)
    c.find:SetScript("OnLeave", function(self) self:SetSurface("inset", "line") K.Recolor(self.text, "muted") end)
    c.find:SetScript("OnClick", function() UI:FocusSearch() end)
    -- (the way to a day by its number, beside the search: Weniger-Klicks-Plan, 27.12.)
    c.jump = K.Button(c, L["Go to day"], "ghost", function() UI:AskDay(WFD:NumDays()) end)
    -- the day in three figures, each with the one of the day before; a click leads to what they count
    c.stats = {}
    for i = 1, 3 do
        local t = K.Box(c, "inset", "line", "Button")
        t:SetScript("OnEnter", function(self)
            self:SetSurface("inset", "gold")
            K.ShowTip(self, self.leads, { { L["Click to open."], 0.5, 0.8, 1 } })
        end)
        t:SetScript("OnLeave", function(self) self:SetSurface("inset", "line") GameTooltip:Hide() end)
        t:SetScript("OnClick", function(self) if self.route then R.Go(self.route) end end)
        t.v = K.Text(t, "value", "gold", "CENTER")
        t.l = K.Text(t, "small", "ink", "CENTER")
        t.s = K.Text(t, "small", "muted", "CENTER")
        for _, fs in ipairs({ t.v, t.l, t.s }) do fs:SetWordWrap(false) end
        c.stats[i] = t
    end
    c.margin = K.Text(c, "small", "soft", "CENTER")
    c.margin:SetWordWrap(true)
    c.story = K.Text(c, "body", "ink")
    c.story:SetSpacing(3)
    if c.story.SetMaxLines then c.story:SetMaxLines(5) end
    c.read = K.Button(c, L["Read today's entry"], "primary", function() R.Go(UI.PartRoute("diary")) end)
    c.resume = K.Button(c, "", "secondary")

    function c:Fill()
        local C = WFD.C
        local day = WFD:NumDays()
        local d = C.days[day] or {}
        self.dateText = WFD:LongDate(day) .. ", " .. format(L["Day %d"], day)
        local mood = WFD.DayMood and WFD:DayMood(d)
        self.mood.text:SetText(mood and L[mood] or "")
        self.mood:SetShown(mood ~= nil)
        local net = WFD:Sum(d.income or {}) - WFD:Sum(d.spend or {})
        local function figures(x)
            return { tostring(x.killTotal or 0), tostring(#(x.qd or {})), WFD:Dec((x.steps or 0) * 0.9144 / 1000) }
        end
        local now, was = figures(d), C.days[day - 1] and figures(C.days[day - 1])
        for i, label in ipairs({ L["Slain"], L["Quests"], L["km"] }) do
            local t = self.stats[i]
            t.v:SetText(now[i])
            t.l:SetText(label)
            t.s:SetText(was and format(L["yesterday %s"], was[i]) or "")
            -- (green where today is already ahead of yesterday)
            local x = C.days[day - 1]
            local ahead = x and ((i == 1 and (d.killTotal or 0) > (x.killTotal or 0)) or (i == 2 and #(d.qd or {}) > #(x.qd or {}))
                or (i == 3 and (d.steps or 0) > (x.steps or 0)))
            K.Recolor(t.s, ahead and "pos" or "muted")
        end
        self.hasWas = was and true or false
        -- (the same places as the figures at the end of a day in the diary)
        local zone = WFD:MainZone(d)
        local map = zone and C.zoneMaps and C.zoneMaps[zone]
        self.stats[1].route, self.stats[1].leads = { view = "bestiary", sort = "last" }, L["Bestiary"]
        self.stats[2].route, self.stats[2].leads = { view = "quests", sort = "new" }, L["Quest Book"]
        self.stats[3].route = type(map) == "number" and { view = "world", map = map } or UI.PartRoute("atlas")
        self.stats[3].leads = L["Show on the world map"]
        self.margin:SetText(L["Gold"] .. ": " .. (net < 0 and "-" or "+") .. UI.CoinIcons(net, 13))
        self.margin:SetShown(net ~= 0)
        local story = WFD:Narrate(day) or ""
        local paras = {}
        for p in (story .. "\n\n"):gmatch("(.-)\n\n") do
            if p ~= "" and #paras < 2 then paras[#paras + 1] = p end
        end
        self.story:SetText(table.concat(paras, " "))
        -- the day last read in the diary, when it is not the newest
        local rd = WFD.C.readDay
        local resume = rd and rd ~= day and WFD.C.days[rd]
        self.resume:SetShown(resume and true or false)
        if resume then
            self.resume:SetLabel(format(L["Continue reading: %s"], L["Diary"] .. ", " .. format(L["Day %d"], rd)))
            self.resume.onClick = function() UI:OpenShell({ view = "diary", day = rd }) end
        end
    end

    function c:Measure(w)
        self:SetWidth(w)
        local fh = floor(26 * UI.FK() + 0.5)
        self.find:ClearAllPoints()
        self.find:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -PAD + 6)
        local jw = self.jump:GetWidth()
        self.find:SetSize(max(1, w - 2 * PAD - jw - 4), fh)
        self.jump:ClearAllPoints()
        self.jump:SetPoint("LEFT", self.find, "RIGHT", 4, 0)
        -- (big writing: the keys give way to the words)
        self.find.key:SetShown(30 + self.find.text:GetStringWidth() + 12 + self.find.key:GetStringWidth() + 8 <= self.find:GetWidth())
        local y = self.head:Place(PAD, PAD + fh, w - 2 * PAD, L["Today"], self.dateText)
        -- the mood of the day below the head, in the middle
        self.mood:ClearAllPoints()
        self.mood:SetPoint("TOP", self, "TOPLEFT", w / 2, -y + 6)
        self.mood:SetSize(self.mood.text:GetStringWidth() + 20, 24)
        if self.mood:IsShown() then y = y + 24 + 6 end
        -- the figures as one line in the margin, the story right below
        local tw, th = floor((w - 2 * PAD - 16) / 3), 0
        for i, t in ipairs(self.stats) do
            local ty = 6
            for _, fs in ipairs({ t.v, t.l, t.s }) do
                fs:SetWidth(tw - 6)
                fs:ClearAllPoints()
                fs:SetPoint("TOP", t, "TOP", 0, -ty)
                if fs ~= t.s or self.hasWas then ty = ty + fs:GetStringHeight() + 2 end
            end
            t.s:SetShown(self.hasWas)
            th = max(th, ty + 4)
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", self, "TOPLEFT", PAD + (i - 1) * (tw + 8), -y)
        end
        for _, t in ipairs(self.stats) do t:SetSize(tw, th) end
        y = y + th + 8
        if self.margin:IsShown() then
            self.margin:SetWidth(w - 2 * PAD)
            self.margin:ClearAllPoints()
            self.margin:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
            y = y + self.margin:GetStringHeight() + 8
        end
        self.story:SetWidth(min(w - 2 * PAD, 640))
        self.story:ClearAllPoints()
        self.story:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
        y = y + self.story:GetStringHeight() + 10
        self.read:ClearAllPoints()
        self.read:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
        self.resume:ClearAllPoints()
        -- side by side when both fit on the page, else the way back to the last day below (it ran over the fold)
        if not self.resume:IsShown() or self.read:GetWidth() + 6 + self.resume:GetWidth() <= w - 2 * PAD + 12 then
            self.resume:SetPoint("LEFT", self.read, "RIGHT", 6, 0)
            return y + self.read:GetHeight() + PAD
        end
        self.resume:SetPoint("TOPLEFT", self.read, "BOTTOMLEFT", 0, -2)
        return y + self.read:GetHeight() + 2 + self.resume:GetHeight() + PAD
    end
    return c
end

-- the tasks of the day and of the week
function cards.tasks(parent)
    local c = CreateFrame("Frame", nil, parent)
    head(c, L["Tasks of the day"])
    c.rows = {}
    c.rule = K.Rule(c, "line")
    c.week = K.Text(c, "small", "soft")
    c.weekBar = K.Bar(c, 8, "gold")
    c.weekValue = K.Text(c, "small", "ink", "RIGHT")
    c.none = K.Text(c, "body", "soft")
    c.all = K.Button(c, L["All tasks and own goals"], "ghost", function() R.Go(UI.PartRoute("tasks")) end)

    function c:Fill()
        local tasks = WFD.TodayChallenges and WFD:TodayChallenges()
        local list = tasks and tasks.list or {}
        local today = WFD:DayIndex()
        local doneN = 0
        for i, task in ipairs(list) do
            local r = self.rows[i] or taskRow(self)
            self.rows[i] = r
            local done = tasks.done[i] and true or false
            if done then doneN = doneN + 1 end
            local v, gl = WFD:ChallengeProgress(today, task)
            local val = (not done and gl and gl > 1) and (WFD:TaskValueText(task, v) .. " / " .. gl) or nil
            r:Set(WFD:ChallengeText(task), done, val)
            r:SetTask(not done and task or nil)
            r:Show()
        end
        UI.HideRest(self.rows, #list)
        self.count = #list
        self.head:Set(L["Tasks of the day"], #list > 0 and (doneN .. " / " .. #list) or nil)
        self.none:SetShown(#list == 0)
        self.none:SetText(L["No tasks today."])
        local wk, w
        if WFD.ThisWeek then wk, w = WFD:ThisWeek() end
        self.hasWeek = wk and wk.task and true or false
        if self.hasWeek then
            local v, gl = WFD:WeeklyProgress(w, wk.task)
            self.week:SetText(L["Task of the week"] .. ": " .. WFD:WeeklyText(wk.task))
            self.weekBar:SetValue(wk.done and 1 or (v / max(1, gl)))
            self.weekBar:SetFill("gold")
            self.weekValue:SetText(wk.done and L["done"] or (WFD:TaskValueText(wk.task, v) .. " / " .. gl))
        end
        for _, f in ipairs({ self.rule, self.week, self.weekBar, self.weekValue }) do f:SetShown(self.hasWeek) end
    end

    function c:Measure(w)
        self:SetWidth(w)
        local iw = w - 2 * PAD
        -- (tight: the same, closer together, so that the way to all tasks stays under the card at the foot of fol. 1;
        -- play test 6.12.: left away, it was missed)
        local t = self.tight or self.short
        local y = PAD + 18 + (t and 6 or 10)
        for i = 1, self.count or 0 do
            local r = self.rows[i]
            local h = r:Measure(iw)
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
            y = y + h + (t and 2 or 6)
        end
        if (self.count or 0) == 0 then
            self.none:SetWidth(iw)
            self.none:ClearAllPoints()
            self.none:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
            y = y + self.none:GetStringHeight() + 8
        end
        if self.hasWeek then
            y = y + (t and 2 or 4)
            self.rule:ClearAllPoints()
            self.rule:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
            self.rule:SetPoint("RIGHT", self, "RIGHT", -PAD, 0)
            y = y + (t and 6 or 10)
            self.week:SetWidth(iw)
            self.week:ClearAllPoints()
            self.week:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
            y = y + self.week:GetStringHeight() + (t and 5 or 8)
            local vw = self.weekValue:GetStringWidth() + 10
            self.weekBar:ClearAllPoints()
            self.weekBar:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y - 3)
            self.weekBar:SetWidth(max(20, iw - vw))
            self.weekValue:ClearAllPoints()
            self.weekValue:SetPoint("TOPRIGHT", self, "TOPRIGHT", -PAD, -y)
            y = y + (t and 16 or 20)
        end
        -- (short: without the way to all tasks, where only so the card fits the foot of fol. 1; the link alone
        -- began a second leaf with nothing else on it, play test 6.12.)
        self.all:SetShown(not self.short)
        if self.short then return y + PAD - 8 end
        self.all:ClearAllPoints()
        self.all:SetPoint("TOPLEFT", self, "TOPLEFT", PAD - 10, -(y - (t and 4 or 0)))
        return y + self.all:GetHeight() + PAD - (t and 12 or 6)
    end
    return c
end

-- what came into the book since it was last put away
function cards.new(parent)
    local c = CreateFrame("Frame", nil, parent)
    head(c, L["New since I last read"])
    c.rows = {}
    -- (what the page has no room for: the contents mark every part with something new)
    c.more = K.Button(c, "", "ghost", function() R.Go({ view = "contents" }, { nav = true }) end)

    function c:Fill()
        local things = UI.NewThings and UI.NewThings() or {}
        local list, total = {}, 0
        for _, g in ipairs(UI.NAV) do
            for _, key in ipairs(UI.PartsOf(g)) do
                local x = things[key]
                if x and x.n > 0 then
                    list[#list + 1] = { key = key, x = x }
                    total = total + x.n
                end
            end
        end
        self.head:Set(L["New since I last read"], total > 0 and tostring(total) or nil)
        for i, e in ipairs(list) do
            local r = self.rows[i] or newsRow(self)
            self.rows[i] = r
            r.n = e.x.n
            r.text:SetText(UI.PartLabel(e.key))
            r.count:SetText(tostring(e.x.n))
            r.sub:SetText(e.x.names or "")
            -- (straight to the newest of them, where the part opens its entries one by one)
            r.go = function()
                local route = UI.PartRoute(e.key)
                local def = UI.COLLECTION and UI.COLLECTION[e.key]
                if def and def.keyOf then route.key = e.x.key end
                R.Go(route)
            end
        end
        self.count = #list
    end

    -- (limit: no more lines than the page has room for; the contents tell the rest)
    function c:Measure(w)
        self:SetWidth(w)
        local y = PAD + 18 + 10
        local n, rest = min(self.count or 0, self.limit or 6), 0
        for i, r in ipairs(self.rows) do
            r:SetShown(i <= n)
            if i <= n then
                local h = r:Measure(w - 2 * PAD)
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
                y = y + h
            elseif i <= (self.count or 0) then
                rest = rest + (r.n or 0)
            end
        end
        self.more:SetShown(rest > 0)
        if rest > 0 then
            self.more:SetLabel(format(L["%d more in the contents"], rest))
            self.more:ClearAllPoints()
            self.more:SetPoint("TOPLEFT", self, "TOPLEFT", PAD - 10, -y)
            y = y + self.more:GetHeight()
        end
        return y + PAD - 8
    end
    return c
end

-- this day in an earlier year, and the anniversaries that are due
function cards.memory(parent)
    local c = CreateFrame("Frame", nil, parent)
    head(c, L["A memory"])
    c.jubilee = K.Text(c, "strong", "title")
    c.jubilee:SetSpacing(2)
    c.text = K.Text(c, "body", "ink")
    c.text:SetSpacing(3)
    if c.text.SetMaxLines then c.text:SetMaxLines(5) end
    c.link = K.Button(c, "", "ghost")

    function c:Fill()
        local jubilees = WFD.Jubilees and WFD:Jubilees() or {}
        local mem = WFD.OnThisDay and WFD:OnThisDay()
        self.head:Set(L["A memory"], mem and WFD:DateStr(mem.idx) or nil)
        self.jubilee:SetText(jubilees[1] and jubilees[1].text or "")
        self.jubilee:SetShown(jubilees[1] ~= nil)
        if mem then
            self.text:SetText(mem.text)
            K.Recolor(self.text, "ink")
        else
            self.text:SetText(L["Nothing to remember on this day yet. In a year, this card tells what happened today."])
            K.Recolor(self.text, "soft")
        end
        self.link:SetShown(mem ~= nil)
        if mem then
            self.link:SetLabel(format(L["Read that day (day %d)"], mem.idx))
            self.link.onClick = function()
                UI:OpenDay(mem.idx)
            end
        end
    end

    function c:Measure(w)
        self:SetWidth(w)
        local iw = w - 2 * PAD
        local y = PAD + 18 + 10
        if self.jubilee:IsShown() then
            self.jubilee:SetWidth(iw)
            self.jubilee:ClearAllPoints()
            self.jubilee:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
            y = y + self.jubilee:GetStringHeight() + 8
        end
        self.text:SetWidth(iw)
        self.text:ClearAllPoints()
        self.text:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
        y = y + self.text:GetStringHeight() + 8
        if self.link:IsShown() then
            self.link:ClearAllPoints()
            self.link:SetPoint("TOPLEFT", self, "TOPLEFT", PAD - 10, -y)
            y = y + self.link:GetHeight()
        end
        return y + PAD - 4
    end
    return c
end

-- the landmark of the day: a place not seen yet
function cards.destination(parent)
    local c = CreateFrame("Frame", nil, parent)
    head(c, L["Destination of the day"])
    c.icon = c:CreateTexture(nil, "ARTWORK")
    c.icon:SetSize(36, 36)
    c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    c.name = K.Text(c, "heading", "title")
    c.name:SetWordWrap(false)
    c.kind = K.Text(c, "small", "soft")
    c.go = K.Button(c, "", "ghost")

    function c:Fill()
        local dest = UI.DayDestination and UI.DayDestination(UI.startState)
        self.dest = dest
        if dest then
            self.icon:SetTexture(dest.icon)
            self.name:SetText(dest.name)
            self.kind:SetText(dest.group .. ". " .. L["I have not seen this place yet."])
            self.go:SetLabel(dest.go and L["Set a waypoint"] or L["All landmarks"])
            self.go.onClick = function()
                if not (dest.go and dest.go()) then R.Go(UI.PartRoute("landmarks")) end
            end
        else
            self.icon:SetTexture(UI.Icon("sight"))
            self.name:SetText(L["Every landmark seen"])
            self.kind:SetText(L["I have seen every landmark. Remarkable!"])
            self.go:SetLabel(L["All landmarks"])
            self.go.onClick = function() R.Go(UI.PartRoute("landmarks")) end
        end
    end

    function c:Measure(w)
        self:SetWidth(w)
        local y = PAD + 18 + 10
        self.icon:ClearAllPoints()
        self.icon:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
        self.name:SetWidth(w - 2 * PAD - 46)
        self.name:ClearAllPoints()
        self.name:SetPoint("TOPLEFT", self.icon, "TOPRIGHT", 10, 1)
        self.kind:SetWidth(w - 2 * PAD - 46)
        self.kind:ClearAllPoints()
        self.kind:SetPoint("TOPLEFT", self.name, "BOTTOMLEFT", 0, -3)
        y = y + max(36, self.name:GetStringHeight() + 3 + self.kind:GetStringHeight()) + 8
        self.go:ClearAllPoints()
        self.go:SetPoint("TOPLEFT", self, "TOPLEFT", PAD - 10, -y)
        return y + self.go:GetHeight() + PAD - 6
    end
    return c
end

-- the honours closest to their next tier, and the album of sights that lacks the least
function cards.almost(parent)
    local c = CreateFrame("Frame", nil, parent)
    head(c, L["Almost there"])
    c.rows = {}
    for i = 1, 3 do
        local r = CreateFrame("Button", nil, c)
        r.name = K.Text(r, "strong", "ink")
        r.name:SetPoint("TOPLEFT", 0, 0)
        r.name:SetWordWrap(false)
        r.value = K.Text(r, "small", "soft", "RIGHT")
        r.value:SetPoint("TOPRIGHT", 0, -1)
        r.bar = K.Bar(r, 6)
        r.bar:SetPoint("TOPLEFT", 0, -22)
        r.bar:SetPoint("RIGHT", r, "RIGHT", 0, 0)
        r:SetHeight(30)
        -- (a click opens the book of honour at this honour)
        r:SetScript("OnClick", function(self)
            local route = UI.PartRoute(self.part or "honour")
            route.key = self.key
            R.Go(route)
        end)
        r:SetScript("OnEnter", function(self) K.HoverGold(self.name, true) end)
        r:SetScript("OnLeave", function(self) K.HoverGold(self.name, false) end)
        c.rows[i] = r
    end
    c.none = K.Text(c, "body", "soft")
    c.none:SetText(L["Every honour is at its highest tier."])

    function c:Fill()
        local g = UI.startState
        local near = {}
        for _, e in ipairs(g and g.honours or {}) do
            if e.next and not e.hidden then
                near[#near + 1] = { e = e, f = (e.value - e.prev) / max(1, e.next - e.prev) }
            end
        end
        table.sort(near, function(a, b) return a.f > b.f end)
        self.count = min(2, #near)
        for i, r in ipairs(self.rows) do
            local n = near[i]
            r:SetShown(n ~= nil and i <= self.count)
            if n then
                local metal = WFD:MetalOf(n.e.tier + 1, n.e.n)
                r.full = L[n.e.def.name] .. "  |cff" .. UI.Hex(UI.MetalInk(metal.col)) .. L[metal.name] .. "|r"
                r.plain = L[n.e.def.name]
                r.name:SetText(r.full)
                r.value:SetText(UI.HonourProgressText(n.e))          -- (kilometres rounded, as in the book of honour)
                r.bar:SetValue(n.f)
                r.bar:SetFill(nil, metal.col)
                r.key, r.part = n.e.def.key, "honour"
            end
        end
        -- the sights of one kind of which only a few are missing (two of three seen, or more)
        local best
        for _, grp in ipairs(g and g.groups or {}) do
            local f = (grp.total or 0) >= 3 and grp.found / grp.total or 0
            if f >= 0.66 and f < 1 and (not best or f > best.f) then best = { grp = grp, f = f } end
        end
        if best then
            self.count = self.count + 1
            local r = self.rows[self.count]
            r.full, r.plain = L[best.grp.def.label], nil
            r.name:SetText(r.full)
            r.value:SetText(best.grp.found .. " / " .. best.grp.total)
            r.bar:SetValue(best.f)
            r.bar:SetFill("gold")
            r.key, r.part = nil, "landmarks"
            r:Show()
        end
        self.none:SetShown(self.count == 0)
    end

    function c:Measure(w)
        self:SetWidth(w)
        local y = PAD + 18 + 10
        for i = 1, self.count or 0 do
            local r = self.rows[i]
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
            r:SetWidth(w - 2 * PAD)
            local nw = w - 2 * PAD - r.value:GetStringWidth() - 10
            r.name:SetWidth(nw)
            -- the name with the tier it comes to, else the name alone (the bar shows the tier in its metal), else
            -- the name a little smaller ("Meister eines Handwerks  Silber" was cut at 120 %, layoutcheck 9.12.)
            local font, size = UI.TypeFont("strong")
            local _, _, flags = r.name:GetFont()
            r.name:SetFont(font, size, flags or "")
            local function width() return (r.name.GetUnboundedStringWidth and r.name:GetUnboundedStringWidth()) or r.name:GetStringWidth() or 0 end
            r.name:SetText(r.full or "")
            if width() > nw - 1 and r.plain then r.name:SetText(r.plain) end
            if width() > nw - 1 then K.ShrinkTo(r.name, font, size, flags, floor(size * 0.8), nw, width()) end
            y = y + 36
        end
        if (self.count or 0) == 0 then
            self.none:SetWidth(w - 2 * PAD)
            self.none:ClearAllPoints()
            self.none:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
            y = y + self.none:GetStringHeight() + 6
        end
        return y + PAD - 6
    end
    return c
end

-- the quest story that goes on: the one last taken up
function cards.story(parent)
    local c = CreateFrame("Frame", nil, parent)
    head(c, UI.PartLabel("stories"))
    c.row = newsRow(c)
    c.row.count:Hide()
    function c:Fill()
        local best
        for _, s in ipairs(WFD:QuestStories()) do
            if not s.done and s.key ~= nil and (not best or (s.t0 or 0) > (best.t0 or 0)) then best = s end
        end
        self.off = best == nil
        if not best then return end
        self.row.text:SetText(best.title or "?")
        self.row.sub:SetText(L["Not finished yet"] .. (best.zones[1] and (", " .. best.zones[1]) or ""))
        self.row.go = function()
            local route = UI.PartRoute("stories")
            route.key = best.key
            R.Go(route)
        end
    end
    function c:Measure(w)
        self:SetWidth(w)
        local y = PAD + 18 + 10
        -- (no number before it: the line begins at the margin)
        self.row:ClearAllPoints()
        self.row:SetPoint("TOPLEFT", self, "TOPLEFT", PAD - floor(30 * UI.FK() + 0.5), -y)
        return y + self.row:Measure(w - 2 * PAD + floor(30 * UI.FK() + 0.5)) + PAD - 8
    end
    return c
end

-- First steps: five small things that show what the diary can do; ticked off as they are done, gone when all are
-- done or the card is put away
local FIRST_STEPS = {
    { "Read a day in the diary", function(C) return C.readDay ~= nil end, function() R.Go({ view = "diary" }) end },
    { "Set a bookmark below a day", function(C) return #(C.marks or {}) > 0 end, function() R.Go({ view = "diary" }) end },
    { "Search the diary (Ctrl + F)", function(C, S) return S.searched end, function() if UI.FocusSearch then UI:FocusSearch() end end },
    { "Choose a style that suits you", function(C, S) return S.styleChosen end, function() R.Go({ view = "settings", section = 2 }) end },
    { "Show the companion beside the game", function(C, S) return S.companion == true end, function() UI:ShowCompanion(true) end },
}
-- (L["Read a day in the diary"] L["Set a bookmark below a day"] L["Search the diary (Ctrl + F)"]
-- L["Choose a style that suits you"] L["Show the companion beside the game"])

local function stepRow(parent)
    local r = K.Box(parent, nil, nil, "Button")
    r.box = K.StatusMark(r)
    r.box:SetSize(16, 16)
    r.box:SetPoint("LEFT", 6, 0)
    r.arrow = K.Glyph(r, "right", 10, "muted")
    r.arrow:SetPoint("RIGHT", -6, 0)
    r.text = K.Text(r, "body", "ink")
    r.text:SetPoint("LEFT", r.box, "RIGHT", 10, 0)
    r.text:SetPoint("RIGHT", r.arrow, "LEFT", -8, 0)
    r.text:SetWordWrap(false)
    r:SetHeight(30)
    r:SetScript("OnEnter", function(self) self:SetSurface("hover") end)
    r:SetScript("OnLeave", function(self) self:SetSurface(nil) end)
    r:SetScript("OnClick", function(self) if self.go then self.go() end end)
    return r
end

function cards.first(parent)
    local c = CreateFrame("Frame", nil, parent)
    head(c, L["First steps"])
    c.rows = {}
    for i = 1, #FIRST_STEPS do c.rows[i] = stepRow(c) end
    c.hide = K.Button(c, L["Put the card away"], "ghost", function()
        WFD.S.firstStepsHidden = true
        local v = UI.ViewInstance("start")
        if v then v:Refresh() end
    end)
    function c:Fill()
        local C, S = WFD.C, WFD.S
        local doneN = 0
        for i, st in ipairs(FIRST_STEPS) do
            local done = st[2](C, S) and true or false
            if done then doneN = doneN + 1 end
            local r = self.rows[i]
            r.text:SetText(L[st[1]])
            K.Recolor(r.text, done and "soft" or "ink")
            r.box:SetDone(done)
            r.go = st[3]
        end
        self.head:Set(L["First steps"], doneN .. " / " .. #FIRST_STEPS)
        self.off = S.firstStepsHidden or doneN == #FIRST_STEPS or WFD.demo
    end
    function c:Measure(w)
        self:SetWidth(w)
        local y = PAD + 18 + 8
        for _, r in ipairs(self.rows) do
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", self, "TOPLEFT", PAD - 6, -y)
            r:SetPoint("RIGHT", self, "RIGHT", -PAD + 6, 0)
            y = y + 30
        end
        y = y + 6
        self.hide:ClearAllPoints()
        self.hide:SetPoint("TOPLEFT", self, "TOPLEFT", PAD - 8, -y)
        return y + self.hide:GetHeight() + PAD - 6
    end
    return c
end

------------------------------------------------------------------------
-- The view: the cards in two or three columns, scrolling when they do not fit
------------------------------------------------------------------------
UI:RegisterView({
    key = "start",
    build = function(outer)
        local book, host = K.BookHost(outer)
        local v = {}
        local scroll = K.Scroll(host)
        v.scroll = scroll
        scroll.noShortTail = true          -- (K.PageAudit: a last leaf with a mere scrap on it is a finding here)
        scroll:SetPoint("TOPLEFT", 0, 0)
        scroll:SetPoint("BOTTOMRIGHT", 0, 0)
        local area = scroll.content
        local C = {}
        for _, key in ipairs({ "first", "today", "tasks", "new", "story", "memory", "destination", "almost" }) do
            C[key] = cards[key](area)
        end
        v.cards = C
        -- the head of the right page of the open book (the left one is the head of today's card)
        v.rhead = K.PageHead(area)

        function v:Refresh()
            UI.startState = UI.CollectionState and UI.CollectionState() or nil
            for key, card in pairs(C) do
                local ok, err = pcall(card.Fill, card)
                if not ok then WFD:Error("start " .. key, err) end
            end
            C.memory.off = WFD.S.memoryPage == false
            C.memory:SetShown(not C.memory.off)
            C.first:SetShown(not C.first.off)
            C.story:SetShown(not C.story.off)
            self:Arrange()
        end

        -- the open book: on the left page today and what is new since I last read, on the right one what comes next: the
        -- tasks, what is almost done, the story that goes on, where to go, a memory (0.5.3)
        function v:ArrangeSpread(BW)
            local half = K.Fold(BW)
            book:Lay(half)
            local cw = min(half, BW - half) - 40
            local xL, xR = 20, half + 20
            local H = scroll:GetHeight() or 0
            local yL, yR = 20, self.rhead:Place(xR, 20, cw, L["The road ahead"])
            self.rhead:SetShown(true)
            local function fits(y, h) return H <= 100 or y + h <= H - 4 end
            local function place(card, x, y, h)
                card:ClearAllPoints()
                card:SetPoint("TOPLEFT", area, "TOPLEFT", x, -y)
                card:SetWidth(cw)
                card:SetHeight(h)
                card:Show()
                return y + h + GAP
            end
            -- today, below the first steps while they are there
            if not C.first.off then yL = place(C.first, xL, yL, C.first:Measure(cw)) end
            yL = place(C.today, xL, yL, C.today:Measure(cw))
            -- the tasks at the head of the right page: closer together, then without their link, where the leaf is short
            local h = C.tasks:Measure(cw)
            for _, how in ipairs({ "tight", "short" }) do
                if fits(yR, h) then break end
                C.tasks.tight, C.tasks.short = nil, nil
                C.tasks[how] = true
                h = C.tasks:Measure(cw)
            end
            yR = place(C.tasks, xR, yR, h)
            -- what is new: as many lines as the left page still holds (two at least), else on the right page
            local function putNew(x, y, least)
                for n = min(C.new.count, 6), min(C.new.count, least), -1 do
                    C.new.limit = n
                    local nh = C.new:Measure(cw)
                    if fits(y, nh) then return place(C.new, x, y, nh) end
                end
            end
            C.new:Hide()
            if (C.new.count or 0) > 0 then
                local y = putNew(xL, yL, 2)
                if y then yL = y
                else
                    y = putNew(xR, yR, 1)
                    if y then yR = y end
                end
            end
            -- the rest is there while it fits: none of it begins a second leaf (play test 5.12.); where the right page is
            -- full, a card may stand at the foot of the left one
            for _, card in ipairs({ C.almost, C.story, C.destination, C.memory }) do
                card:Hide()
                if not card.off then
                    local ch = card:Measure(cw)
                    if fits(yR, ch) then yR = place(card, xR, yR, ch)
                    elseif fits(yL, ch) then yL = place(card, xL, yL, ch) end
                end
            end
            -- (the gap after the last card is no content: counted, it made an empty fol. 2 where the cards end just
            -- above the foot of fol. 1, play test 5.12.; nor may the margin below it begin a leaf, 22.12.)
            local bottom = max(yL, yR) - GAP
            scroll:SetContentHeight((H > 100 and bottom <= H) and min(bottom + 6, H) or bottom + 6)
        end

        function v:Arrange()
            local BW = self.w or scroll:GetWidth() or 0
            C.tasks.short, C.tasks.tight, C.new.limit = nil, nil, nil
            -- (a stack of cards on one sheet may end anywhere on its last leaf)
            scroll.noShortTail = K.TwoPages() or nil
            if K.TwoPages() then return self:ArrangeSpread(BW) end
            book:Lay(nil)
            self.rhead:SetShown(false)
            local W = BW - 2 * 20
            if W <= 0 then return end
            -- (one sheet of big writing: the cards below each other, over its whole width)
            C.new:Hide()
            local y = 20
            for _, card in ipairs({ C.first, C.today, C.new, C.tasks, C.almost, C.story, C.destination, C.memory }) do
                if not card.off and not (card == C.new and (C.new.count or 0) == 0) then
                    local h = card:Measure(W)
                    card:ClearAllPoints()
                    card:SetPoint("TOPLEFT", area, "TOPLEFT", 20, -y)
                    card:SetWidth(W)
                    card:SetHeight(h)
                    card:Show()
                    y = y + h + GAP
                end
            end
            scroll:SetContentHeight(max(20, y - GAP) + 6)
        end

        function v:Layout(w, h) self.w = w - K.BOOK_W self:Arrange() end
        scroll.onResize = function(sf) v.w = sf:GetWidth() v:Arrange() end
        -- (filled anew: the metals of the tiers have their own tone in every style)
        UI.OnRestyle(function() if host:IsVisible() then v:Refresh() end end)

        function v:Show() self:Refresh() end

        function v:Head()
            return L["Today"] .. "  -  " .. format(L["Day %d"], WFD:NumDays())
        end
        return v
    end,
})
