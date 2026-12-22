-- Goals on the travel desk: the tasks (day, week, month and your own goals) and the collection (how far each
-- collection has come). Cards like on Start, every line leads on.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local R = UI.Router
local floor, max, min, format = math.floor, math.max, math.min, string.format

local PAD, GAP = 16, 14
local MAX_GOALS = 10

-- Where a task is taken on: the part of the desk that shows what it counts (kills: the bestiary, a landmark: the
-- landmarks ...). The tasks of the week and the month (wkills, mkm ...) lead where those of the day do.
local TASK_PART = {
    kills = { view = "bestiary", sort = "last" }, quests = { view = "quests", chip = "open" }, people = { view = "people", sort = "new" },
    places = "atlas", km = "atlas", loot = "treasures", landmark = "landmarks", landmarks = "landmarks", region = "atlas",
    regions = "atlas", honours = "honour", dungeon = "runs",
}
function UI.TaskGo(task)
    local k = task and task.k
    if not k then return nil end
    local to = TASK_PART[k] or TASK_PART[(k:gsub("^[wm]", ""))]
    if not to then return nil end
    local route = type(to) == "table" and to or UI.PartRoute(to)
    return function() R.Go(route) end, UI.PartLabel(route.view == "world" and "atlas" or (type(to) == "string" and to or route.view))
end

-- a task line that leads where the task is taken on: lights up, tells where in its tooltip
function UI.TaskLink(r)
    r:SetScript("OnEnter", function(self)
        if not self.go then return end
        K.HoverTint(self, true)
        K.HoverGold(self.text, true)
        K.ShowTip(self, self.text:GetText(), { { format(L["Click: %s"], self.where or ""), 0.5, 0.8, 1 } }, "ANCHOR_RIGHT")
    end)
    r:SetScript("OnLeave", function(self) K.HoverTint(self, false) K.HoverGold(self.text, false) GameTooltip:Hide() end)
    r:SetScript("OnClick", function(self) if self.go then self.go() end end)
    function r:SetTask(task)
        self.go, self.where = UI.TaskGo(task)
    end
end

-- a card with a heading; lines are added by the view
local function card(parent, title)
    local c = K.Section(parent)
    c.head = K.SectionHead(c, title)
    c.head:SetPoint("TOPLEFT", PAD, -PAD)
    c.head:SetPoint("RIGHT", c, "RIGHT", -PAD, 0)
    return c
end

-- one task: a box (ticked when done), the text, below it a bar with the figures
local function taskLine(parent)
    local r = K.Box(parent, nil, nil, "Button")
    UI.TaskLink(r)
    r.box = K.StatusMark(r)
    r.text = K.Text(r, "body", "ink")
    r.text:SetSpacing(2)
    r.value = K.Text(r, "small", "soft", "RIGHT")
    r.bar = K.Bar(r, 6)
    function r:Set(text, done, value, frac, fill)
        self.text:SetText(text)
        self.box:SetDone(done)
        K.Recolor(self.text, done and "soft" or "ink")
        self.value:SetText(done and L["done"] or (value or ""))
        K.Recolor(self.value, done and "pos" or "soft")
        self.showBar = not done and frac ~= nil
        self.bar:SetValue(frac or 0)
        self.bar:SetFill(fill or "gold")
    end
    function r:Measure(w)
        self:SetWidth(w)
        local size = self.box:Beside(self.text, 0)
        self.text:ClearAllPoints()
        self.text:SetPoint("TOPLEFT", self, "TOPLEFT", size + 10, 0)
        self.text:SetWidth(w - size - 10)
        local y = max(18, self.text:GetStringHeight()) + 6
        self.value:ClearAllPoints()
        self.value:SetPoint("TOPRIGHT", self, "TOPRIGHT", 0, -y)
        self.bar:ClearAllPoints()
        self.bar:SetShown(self.showBar)
        if self.showBar then
            self.bar:SetPoint("TOPLEFT", self, "TOPLEFT", 28, -y - 4)
            self.bar:SetWidth(max(20, w - 28 - self.value:GetStringWidth() - 12))
        end
        local h = y + max(14, self.value:GetStringHeight()) + 2
        self:SetHeight(h)
        return h
    end
    return r
end

-- figures in a row of tiles
local function tilesRow(parent, n)
    local f = CreateFrame("Frame", nil, parent)
    f.tiles = {}
    for i = 1, n do
        local t = K.Box(f, "inset", nil)
        t.value = K.Text(t, "value", "ink")
        t.value:SetPoint("TOPLEFT", 10, -8)
        t.label = K.Text(t, "small", "muted")
        t.label:SetPoint("TOPLEFT", t.value, "BOTTOMLEFT", 0, -3)
        f.tiles[i] = t
    end
    -- (in the book the figures are one sentence, not boxes, 8.12.)
    f.say = K.Text(f, "body", "ink")
    f.say:SetJustifyH("LEFT")
    f.say:SetPoint("TOPLEFT", 0, 0)
    function f:Set(list, say)
        self.book = K.IsBook() and say ~= nil
        for i, t in ipairs(self.tiles) do
            t.value:SetText(list[i] and list[i][1] or "")
            t.label:SetText(list[i] and list[i][2] or "")
            t:SetShown(not self.book)
        end
        self.say:SetShown(self.book)
        if self.book then self.say:SetText(UI.SayText(say, list)) end
    end
    function f:Measure(w)
        if self.book then
            self.say:SetWidth(w)
            local h = self.say:GetStringHeight()
            self:SetSize(w, h)
            return h
        end
        local n = #self.tiles
        local tw = (w - (n - 1) * 10) / n
        local th = 0
        for i, t in ipairs(self.tiles) do
            t.label:SetWidth(tw - 16)
            th = max(th, 8 + t.value:GetStringHeight() + 3 + t.label:GetStringHeight() + 9)
        end
        for i, t in ipairs(self.tiles) do
            t:SetSize(tw, th)
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", self, "TOPLEFT", (i - 1) * (tw + 10), 0)
        end
        self:SetSize(w, th)
        return th
    end
    return f
end

-- lays cards out in one or two columns; rows = { { card, card }, { card } ... } (a single card spans the row)
-- (head, title: the head of the page above the cards, see K.PageHead)
-- (alt: the cards of both pages another way, taken where the first way runs over the height of the leaf: larger
-- writing; a second leaf with one card on it and nothing beside it is no page of a book)
local function leafHeight(scroll)
    local H = scroll.slot and scroll.slot:GetHeight() or 0
    return H >= 100 and H or nil
end
local function arrange(scroll, rows, W, head, title, book, pages, alt)
    local area = scroll.content
    -- the open book, wide enough: the cards of the left page and of the right page side by side
    if book and pages and K.TwoPages() then
        local half = K.Fold(W)
        book:Lay(half)
        local cw = min(half, W - half) - 40
        local bottom = 0
        local H = leafHeight(scroll)
        if alt and H then
            -- (measured first: the first way only where it fits)
            local y = head and head:Place(20, 20, cw, title) or 20
            for _, cd in ipairs(pages[1]) do y = y + cd:Measure(cw) + GAP end
            if y - GAP > H then pages = alt end
        end
        for i, list in ipairs(pages) do
            local x = (i == 1) and 20 or (half + 20)
            local y = (i == 1 and head) and head:Place(x, 20, cw, title) or 20
            for _, cd in ipairs(list) do
                local h = cd:Measure(cw)
                cd:ClearAllPoints()
                cd:SetPoint("TOPLEFT", area, "TOPLEFT", x, -y)
                cd:SetHeight(h)
                y = y + h + GAP
            end
            bottom = max(bottom, y)
        end
        scroll:SetContentHeight(bottom + 6)
        return
    end
    if book then book:Lay(nil) end
    local inner = W - 40
    local y = head and head:Place(20, 20, inner, title) or 20
    -- (a few pixels too many for the leaf: the cards stand closer, rather than a second leaf with nothing on it)
    local GAP, H = GAP, leafHeight(scroll)
    if H and not K.TwoPages() then
        local sum, n = y, 0
        for _, row in ipairs(rows) do for _, cd in ipairs(row) do sum, n = sum + cd:Measure(min(inner, 900)) + GAP, n + 1 end end
        local over = sum - GAP + 6 - H
        if over > 0 and over <= (n - 1) * (GAP - 2) then GAP = GAP - math.ceil(over / (n - 1)) end
    end
    for _, row in ipairs(rows) do
        local two = #row == 2 and inner >= 760 and K.TwoPages()
        if two then
            local cw = (inner - GAP) / 2
            local h1, h2 = row[1]:Measure(cw), row[2]:Measure(cw)
            local h = max(h1, h2)
            for i, cd in ipairs(row) do
                cd:ClearAllPoints()
                cd:SetPoint("TOPLEFT", area, "TOPLEFT", 20 + (i - 1) * (cw + GAP), -y)
                cd:SetHeight(h)
            end
            y = y + h + GAP
        else
            for _, cd in ipairs(row) do
                local h = cd:Measure(min(inner, 900))
                cd:ClearAllPoints()
                cd:SetPoint("TOPLEFT", area, "TOPLEFT", 20, -y)
                cd:SetHeight(h)
                y = y + h + GAP
            end
        end
    end
    scroll:SetContentHeight(y - GAP + 6)          -- (the gap after the last card is no content)
end

------------------------------------------------------------------------
-- Tasks
------------------------------------------------------------------------
UI.PART_VIEW.tasks = "tasks"
UI.VIEW_PLACE.tasks = { "goals", "tasks" }
UI.PART_LABEL.tasks = "Tasks"

UI:RegisterView({
    key = "tasks",
    build = function(outer)
        -- the open book: the tasks on the left page, my own goals on the right
        local book, host = K.BookHost(outer)
        local v = {}
        local scroll = K.Scroll(host)
        scroll:SetAllPoints(host)
        local area = scroll.content

        -- the day
        -- the day: read in full on Start; here only how far it is and the runs of days
        local day = card(area, L["Tasks of the day"])
        day.tiles = tilesRow(day, 3)
        day.start = K.Button(day, L["The tasks of the day on Start"], "ghost", function() R.Go({ view = "start" }) end)
        day.start:AddArrow("right")
        function day:Fill()
            local tasks = WFD.TodayChallenges and WFD:TodayChallenges()
            local list = tasks and tasks.list or {}
            local doneN = 0
            for i in ipairs(list) do if tasks.done[i] then doneN = doneN + 1 end end
            self.head:Set(L["Tasks of the day"], #list > 0 and (doneN .. " / " .. #list) or nil)
            local full, total, best = WFD:ChallengeStats()
            self.tiles:Set({ { full, L["Perfect days"] }, { best, L["Longest run"] }, { total, L["Tasks done"] } },
                L["{3} {3:task|tasks} done, {1} perfect {1:day|days}, the longest run {2} {2:day|days}."])
        end
        function day:Measure(w)
            self:SetWidth(w)
            local y = PAD + 18 + 12
            self.tiles:ClearAllPoints()
            self.tiles:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
            y = y + self.tiles:Measure(w - 2 * PAD) + 10
            self.start:ClearAllPoints()
            self.start:SetPoint("TOPLEFT", self, "TOPLEFT", PAD - 8, -y)
            return y + self.start:GetHeight() + PAD - 4
        end

        -- the week and the month
        local long = card(area, L["Task of the week"])
        long.week = taskLine(long)
        long.monthHead = K.SectionHead(long, L["Task of the month"])
        long.month = taskLine(long)
        long.tiles = tilesRow(long, 2)
        function long:Fill()
            local wk, w
            if WFD.ThisWeek then wk, w = WFD:ThisWeek() end
            self.hasWeek = wk and wk.task and true or false
            if self.hasWeek then
                local from, to = WFD:WeekDays(w)
                self.head:Set(L["Task of the week"], format(L["Days %d-%d"], from, to))
                local val, gl = WFD:WeeklyProgress(w, wk.task)
                self.week:Set(WFD:WeeklyText(wk.task), wk.done, WFD:TaskValueText(wk.task, val) .. " / " .. gl, val / max(1, gl), "gold")
                self.week:SetTask(not wk.done and wk.task or nil)
            end
            self.week:SetShown(self.hasWeek)
            local mo, m
            if WFD.ThisMonth then mo, m = WFD:ThisMonth() end
            self.hasMonth = mo and mo.task and true or false
            if self.hasMonth then
                local from, to = WFD:MonthDays(m)
                self.monthHead:Set(L["Task of the month"], format(L["Days %d-%d"], from, to))
                local val, gl = WFD:MonthlyProgress(m, mo.task)
                self.month:Set(WFD:MonthlyText(mo.task), mo.done, WFD:TaskValueText(mo.task, val) .. " / " .. gl, val / max(1, gl), "gold")
                self.month:SetTask(not mo.done and mo.task or nil)
            end
            self.monthHead:SetShown(self.hasMonth)
            self.month:SetShown(self.hasMonth)
            local months = 0
            for _, e in pairs(WFD.C and WFD.C.monthly or {}) do if e.done then months = months + 1 end end
            self.tiles:Set({ { WFD:WeeksDone(), L["Weeks done"] }, { months, L["Months done"] } },
                L["{1} {1:week|weeks} and {2} {2:month|months} done."])
        end
        function long:Measure(w)
            self:SetWidth(w)
            local y = PAD + 18 + 12
            if self.hasWeek then
                self.week:ClearAllPoints()
                self.week:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
                y = y + self.week:Measure(w - 2 * PAD) + 14
            end
            if self.hasMonth then
                self.monthHead:ClearAllPoints()
                self.monthHead:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
                self.monthHead:SetWidth(w - 2 * PAD)
                y = y + 30
                self.month:ClearAllPoints()
                self.month:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
                y = y + self.month:Measure(w - 2 * PAD) + 14
            end
            self.tiles:ClearAllPoints()
            self.tiles:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
            return y + self.tiles:Measure(w - 2 * PAD) + PAD
        end

        -- your own goals
        local own = card(area, L["My own goals"])
        own.rows = {}
        own.none = K.Text(own, "body", "soft")
        own.none:SetText(L["What I want to do next goes here, ticked off when it is done."])
        own.add = K.Button(own, L["Add a goal"], K.IsBook() and "ghost" or "primary", function()
            UI:Ask({
                title = L["What do I want to do next?"], ok = L["Add a goal"], input = { max = 48 },
                onOk = function(text)
                    text = strtrim(text or "")
                    local C = WFD.C
                    if text == "" then return end
                    C.myGoals = C.myGoals or {}
                    if #C.myGoals < MAX_GOALS then C.myGoals[#C.myGoals + 1] = { text = text } end
                    v:Refresh()
                end,
            })
        end)
        own.full = K.Text(own, "small", "muted")
        own.full:SetText(format(L["%d goals at most: tick one off or remove it first."], MAX_GOALS))
        function own:Fill()
            local list = WFD.C.myGoals or {}
            local doneN = 0
            for i, g in ipairs(list) do
                if g.done then doneN = doneN + 1 end
                local r = self.rows[i]
                if not r then
                    -- the box ticks the goal off, a click on the text edits it, the cross removes it (with undo)
                    r = K.Box(self, nil, nil, "Button")
                    r.box = CreateFrame("Button", nil, r)
                    r.box:SetSize(18, 18)
                    r.box:SetPoint("LEFT", 0, 0)
                    r.box:SetScript("OnClick", function()
                        local gg = WFD.C.myGoals[r.index]
                        if gg then gg.done = not gg.done or nil end
                        v:Refresh()
                    end)
                    K.Tip(r.box, L["Tick off"])
                    r.mark = K.CheckBox(r.box)
                    r.mark:SetAllPoints(r.box)
                    r.text = K.Text(r, "body", "ink")
                    r.text:SetPoint("LEFT", r.box, "RIGHT", 10, 0)
                    r.text:SetWordWrap(false)
                    r.del = K.IconButton(r, "close", { L["Remove this goal"] }, function(b)
                        local list, at = WFD.C.myGoals, b.index
                        local gone = table.remove(list, at)
                        v:Refresh()
                        if gone then
                            UI:Notice(format(L["Goal removed: %s"], gone.text), function()
                                table.insert(list, min(at, #list + 1), gone)
                                v:Refresh()
                            end)
                        end
                    end, 24)
                    r.del:SetFlat(true)
                    r.del:SetPoint("RIGHT", 0, 0)
                    r:SetHeight(28)
                    r:SetScript("OnEnter", function(s)
                        s:SetSurface("hover")
                        K.ShowTip(s, s.text:GetText(), { { L["Click to edit."], 0.5, 0.8, 1 } }, "ANCHOR_RIGHT")
                    end)
                    r:SetScript("OnLeave", function(s) s:SetSurface(nil) GameTooltip:Hide() end)
                    r:SetScript("OnClick", function(b)
                        local gg = WFD.C.myGoals[b.index]
                        if not gg then return end
                        UI:Ask({
                            title = L["Edit the goal"], ok = OKAY or "OK", input = { max = 48, value = gg.text },
                            onOk = function(text)
                                text = strtrim(text or "")
                                if text ~= "" then gg.text = text end
                                v:Refresh()
                            end,
                        })
                    end)
                    self.rows[i] = r
                end
                r.index, r.del.index = i, i
                r.text:SetText(g.text)
                r.mark:SetDone(g.done)
                K.Recolor(r.text, g.done and "soft" or "ink")
                r:Show()
            end
            UI.HideRest(self.rows, #list)
            self.n = #list
            self.head:Set(L["My own goals"], #list > 0 and (doneN .. " / " .. #list) or nil)
            self.add:SetEnabled(#list < MAX_GOALS)
        end
        function own:Measure(w)
            self:SetWidth(w)
            local y = PAD + 18 + 12
            for i = 1, self.n or 0 do
                local r = self.rows[i]
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
                r:SetWidth(w - 2 * PAD)
                r.text:SetWidth(w - 2 * PAD - 28 - 30)
                y = y + 30
            end
            self.none:SetShown((self.n or 0) == 0)
            if (self.n or 0) == 0 then
                self.none:SetWidth(w - 2 * PAD)
                self.none:ClearAllPoints()
                self.none:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
                y = y + self.none:GetStringHeight() + 10
            end
            y = y + 6
            self.add:ClearAllPoints()
            self.add:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
            self.full:SetShown(not self.add:IsEnabled())
            self.full:ClearAllPoints()
            self.full:SetPoint("LEFT", self.add, "RIGHT", 12, 0)
            self.full:SetWidth(max(60, w - 2 * PAD - self.add:GetWidth() - 12))
            return y + self.add:GetHeight() + PAD
        end

        local cards = { day, long, own }
        v.cards = { day = day, long = long, own = own }          -- (for the load test)
        local pageHead = K.PageHead(scroll.content)
        function v:Arrange()
            local W = self.w or scroll:GetWidth() or 0
            if W <= 0 then return end
            arrange(scroll, { { day, long }, { own } }, W, pageHead, UI.PartLabel("tasks"), book, { { day, long }, { own } },
                { { day }, { long, own } })
            scroll.onePage = K.TwoPages() or nil          -- (K.PageAudit: the tasks fit one leaf, not one sheet of big writing)
        end
        function v:Refresh()
            for _, cd in ipairs(cards) do
                local ok, err = pcall(cd.Fill, cd)
                if not ok then WFD:Error("tasks", err) end
            end
            self:Arrange()
        end
        function v:Show() self:Refresh() end
        function v:Layout(w, h) self.w = w - K.BOOK_W self:Arrange() end
        scroll.onResize = function(sf) v.w = sf:GetWidth() v:Arrange() end
        UI.OnRestyle(function() if host:IsVisible() then v:Arrange() end end)
        function v:Head()
            local g = UI.NAV_GROUP.goals
            return L["Tasks"], L[g.label], UI.GroupRoute(g)
        end
        return v
    end,
})

------------------------------------------------------------------------
-- Collection
------------------------------------------------------------------------
UI.PART_VIEW.collection = "collection"
UI.VIEW_PLACE.collection = { "goals", "collection" }
UI.PART_LABEL.collection = "Collection"

local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"

UI:RegisterView({
    key = "collection",
    build = function(outer)
        -- the open book: the albums on the left page, what comes next on the right
        local book, host = K.BookHost(outer)
        local v = { rows = {} }
        local scroll = K.Scroll(host)
        scroll:SetAllPoints(host)
        local area = scroll.content
        v.side = K.Report(host)
        v.side:Hide()
        -- the right page: the next steps in the albums that have them (the honours closest to their next tier, the
        -- creatures closest to their next card), each a way to it
        -- (cut: how many of each list to leave away, so that it fits under the albums that went on to this page)
        function v:FillSide(cut)
            local rp = self.side
            cut = cut or 0
            rp:Begin()
            rp:Title(L["At a glance"], "display")
            for _, x in ipairs({ { "honour", { sort = "next" }, max(1, 4 - cut) }, { "bestiary", { sort = "next" }, max(1, 3 - cut) } }) do
                local def = UI.COLLECTION and UI.COLLECTION[x[1]]
                if def then
                    local head, list = UI.GlanceList(def, x[2], x[3])
                    if head and list and #list > 0 then
                        rp:Head(UI.PartLabel(x[1]) .. ", " .. head)
                        for _, it in ipairs(list) do
                            local o = it.o
                            if o and o.name then
                                local key = it.key
                                rp:Line({ name = o.name, sub = o.sub, icon = o.icon, coords = o.coords, col = o.ring or o.col,
                                    right = o.right, link = o.link, go = function()
                                        local route = UI.PartRoute(x[1])
                                        if def.keyOf then route.key = key end
                                        R.Go(route)
                                    end })
                            end
                        end
                    end
                end
            end
            rp:End()
        end
        -- the next steps as long as they fit on the right page: shorter lists where albums stand above them
        function v:FitSide()
            for cut = 0, 3 do
                local ok, err = pcall(self.FillSide, self, cut)
                if not ok then WFD:Error("collection", err) return end
                local sc = self.side.scroll
                if not (sc and sc.NumPages) or sc:NumPages() <= 1 then return end
            end
        end

        local function makeRow()
            local r = K.Box(area, "card", "line", "Button")
            r.ring = UI.Circle(r, 40, { 1, 1, 1, 1 }, "ARTWORK", 0)
            r.ring:SetPoint("LEFT", 14, 0)
            r.icon = r:CreateTexture(nil, "ARTWORK", nil, 2)
            r.icon:SetSize(32, 32)
            r.icon:SetPoint("CENTER", r.ring, "CENTER")
            r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            UI.Round(r.icon, r)
            r.name = K.Text(r, "heading", "title")
            r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 14 + 40 + 14, -12)
            r.count = K.Text(r, "value", "ink", "RIGHT")
            r.count:SetPoint("TOPRIGHT", -16, -12)
            r.sub = K.Text(r, "small", "soft")
            r.sub:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -3)
            -- the bar below the line under the name (on the foot of the sign it ran through big writing)
            r.bar = K.Bar(r, 6)
            r.bar:SetPoint("TOPLEFT", r.sub, "BOTTOMLEFT", 0, -6)
            r.bar:SetPoint("RIGHT", r, "RIGHT", -16, 0)
            r:SetHeight(72)
            -- in the book an album is written on the page, not boxed: a hairline under it, a faint wash under the
            -- mouse, and a fine ruled line of ink for how far it has come (8.12.: boxed cards with bars)
            r.rule = r:CreateTexture(nil, "ARTWORK")
            r.rule:SetHeight(1)
            r.rule:SetPoint("BOTTOMLEFT", 14, 0)
            r.rule:SetPoint("BOTTOMRIGHT", -14, 0)
            function r:Paint(hover)
                if K.IsBook() then
                    self:SetSurface(hover and "hover" or nil, nil)
                    local cr, cg, cb = UI.Tok("muted")
                    self.rule:SetColorTexture(cr, cg, cb, 0.35)
                    self.rule:Show()
                    self.bar:SetHeight(2)
                else
                    self:SetSurface(hover and "hover" or "card", hover and "gold" or "line")
                    self.rule:Hide()
                    self.bar:SetHeight(6)
                end
            end
            r:SetScript("OnEnter", function(self) self:Paint(true) end)
            r:SetScript("OnLeave", function(self) self:Paint(false) end)
            r:SetScript("OnClick", function(self)
                if type(self.key) == "table" then R.Go(self.key) elseif self.key then R.Go(UI.PartRoute(self.key)) end
            end)
            return r
        end

        function v:Fill()
            local g = UI.CollectionState()
            local beast = g.nextTier or g.lastTier or { 10, "Bronze" }
            local fish = g.nextFish or g.lastFish or { 5 }
            self.items = {
                { L["Book of honour"], g.sum.tiers, g.sum.totalTiers, UI.Icon("honour"), { 0.86, 0.62, 0.18 },
                    format(L["%d honour points"], g.sum.points), "honour" },
                { L["Landmarks"], g.lmFound, g.lmTotal, UI.Icon("sight"), { 0.30, 0.66, 0.62 }, L["Famous places of Azeroth"], "landmarks" },
                { L["Atlas"], g.zVisited, g.zTotal, UI.Icon("map"), { 0.40, 0.72, 0.35 }, L["Regions explored"], "atlas" },
                { L["Bestiary"], g.kinds, beast[1], UI.Icon("bestiary"), { 0.85, 0.40, 0.32 },
                    g.nextTier and format(L["Next rank: %s"], L[g.nextTier[2]]) or L["Complete!"], "bestiary" },
                { L["Angler's log"], g.catches, fish[1], UI.Icon("fish"), { 0.30, 0.58, 0.86 },
                    g.nextFish and format(L["Next rank: %s"], L[g.nextFish[2]]) or L["Complete!"], "fishbook" },
                { L["Dungeons"] .. " & " .. L["Raids"], g.dFound, g.dTotal, UI.Icon("key"), { 0.78, 0.42, 0.08 },
                    L["Dark places, rich rewards"], "landmarks" },
                { L["Secrets"], g.sFound, g.sTotal, QUESTION, { 0.70, 0.45, 0.85 },
                    L["Some honours stay hidden until I find them."], { view = "honour", chip = "secret" } },
            }
            for i, it in ipairs(self.items) do
                local r = self.rows[i] or makeRow()
                self.rows[i] = r
                local total = max(1, it[3])
                local frac = min(1, it[2] / total)
                local col = it[2] > 0 and it[5] or { 0.46, 0.39, 0.30 }
                r.ring:SetVertexColor(col[1], col[2], col[3], 1)
                r.icon:SetTexture(it[4])
                r.icon:SetDesaturated(it[2] == 0)
                r.name:SetText(it[1])
                r.nameText = it[1]
                r.count:SetText(it[2] .. " / " .. it[3])
                r.sub:SetText(it[6])
                r.bar:SetValue(frac)
                r.bar:SetFill(nil, it[5])
                r.key = it[7]
                r:Paint(false)
                r:Show()
            end
        end
        function v:Arrange()
            local W = host:GetWidth() or 0
            if W <= 0 then W = self.w or 0 end
            if W <= 0 then return end
            local spread = K.TwoPages()
            local half = K.Fold(W)
            book:Lay(spread and half or nil)
            scroll:ClearAllPoints()
            scroll:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
            scroll:SetPoint("BOTTOMRIGHT", host, spread and "BOTTOMLEFT" or "BOTTOMRIGHT", spread and half or 0, 0)
            local was = self.side:IsShown()
            local PW = spread and half or W
            local w = min(PW - 40, 820)
            self.head = self.head or K.PageHead(area)
            local y = self.head:Place(20, 20, PW - 40, UI.PartLabel("collection"))
            -- the albums on the left page, closer together where they would not fit it so; where even so the leaf has
            -- no room, the rest stands on the right page under the next steps (an overview never between the
            -- albums, no second leaf with one album on it; play test 6.12.)
            local H = spread and scroll.slot and scroll.slot:GetHeight() or 0
            local function measure(r, close)
                local pad = close and 8 or 12
                r:Paint(false)
                r:SetWidth(w)
                local nw = w - 80 - r.count:GetStringWidth() - 30
                r.name:SetWidth(nw)
                -- a name of one long word ("Sehenswürdigkeiten" at 150 %) cannot wrap: it is set smaller, down to
                -- seven tenths, before it would be cut (layoutcheck 8.12.)
                local font, size = UI.TypeFont("heading")
                local _, _, flags = r.name:GetFont()
                r.name:SetFont(font, size, flags or "")
                local longest = 0
                for word in (r.name:GetText() or ""):gmatch("%S+") do
                    r.name:SetText(word)
                    longest = max(longest, (r.name.GetUnboundedStringWidth and r.name:GetUnboundedStringWidth()) or r.name:GetStringWidth() or 0)
                end
                r.name:SetText(r.nameText or "")
                if longest > nw - 1 and longest > 0 then
                    -- (measured by its longest word: the name may wrap between words)
                    local s0 = max(floor(size * 0.6), floor(size * nw / longest))
                    r.name:SetFont(font, s0, flags or "")
                    local function wordW()
                        local m = 0
                        for word in (r.nameText or ""):gmatch("%S+") do
                            r.name:SetText(word)
                            m = max(m, (r.name.GetUnboundedStringWidth and r.name:GetUnboundedStringWidth()) or r.name:GetStringWidth() or 0)
                        end
                        r.name:SetText(r.nameText or "")
                        return m
                    end
                    while s0 > floor(size * 0.6) and wordW() > nw - 2 do
                        s0 = s0 - 1
                        r.name:SetFont(font, s0, flags or "")
                    end
                end
                r.sub:SetWidth(w - 80 - 30)
                r.name:ClearAllPoints()
                r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 14 + 40 + 14, -pad)
                r.count:ClearAllPoints()
                r.count:SetPoint("TOPRIGHT", -16, -pad)
                -- as tall as the writing needs (the name, the line below it, the bar), at least as the ring
                local h = pad + r.name:GetStringHeight() + 3 + r.sub:GetStringHeight() + 6 + 6 + pad
                return max(close and 52 or 72, h)
            end
            local function total(close)
                local t, gap = y, close and 6 or 10
                for _, r in ipairs(self.rows) do t = t + measure(r, close) + gap end
                return t - gap + 6
            end
            local close = H >= 100 and total(false) > H
            local gap = close and 6 or 10
            local left, right = {}, {}
            local yL = y
            for _, r in ipairs(self.rows) do
                local h = measure(r, close)
                r:SetHeight(h)
                -- (the leaf ends 6 px under the last album: so much is kept as the foot of the content)
                if H >= 100 and (#right > 0 or yL + h + 6 > H) then
                    right[#right + 1] = { r, h }
                else
                    r:SetParent(area)
                    r:ClearAllPoints()
                    r:SetPoint("TOPLEFT", area, "TOPLEFT", 20, -yL)
                    yL = yL + h + gap
                end
            end
            scroll:SetContentHeight(yL - gap + 6)
            scroll.onePage = spread or nil          -- (K.PageAudit: the albums fit one leaf)
            -- the right page: the next steps first, as long as they leave room for the albums that went on
            local below = 0
            for _, it in ipairs(right) do below = below + it[2] + gap end
            self.side:ClearAllPoints()
            self.side:SetPoint("TOPLEFT", host, "TOPLEFT", half + 12, 0)
            self.side:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", -12, below)
            self.side:SetShown(spread)
            if spread and (not was or below ~= self.sideBelow) then self:FitSide() end
            self.sideBelow = below
            local yR = ((self.side.scroll and self.side.scroll.contentH) or 0) + 4
            for _, it in ipairs(right) do
                local r = it[1]
                r:SetParent(host)
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", host, "TOPLEFT", half + 20, -yR)
                yR = yR + it[2] + gap
            end
            self.below = right          -- (for the load test)
        end
        function v:Refresh()
            local ok, err = pcall(self.Fill, self)
            if not ok then WFD:Error("collection", err) end
            self:Arrange()
            if self.side:IsShown() then
                self:FitSide()
                self:Arrange()          -- (the albums that went on under the next steps, as tall as these are now)
            end
        end
        function v:Show() self:Refresh() end
        function v:Layout(w, h) self.w = w - K.BOOK_W self:Arrange() end
        scroll.onResize = function(sf) v.w = sf:GetWidth() v:Arrange() end
        UI.OnRestyle(function() if host:IsVisible() then v:Arrange() end end)
        function v:Head()
            local g = UI.NAV_GROUP.goals
            return L["Collection"], L[g.label], UI.GroupRoute(g)
        end
        return v
    end,
})
