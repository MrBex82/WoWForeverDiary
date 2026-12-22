-- The notebook: pages of one's own, each with a title and as much text as one likes, one notebook for all characters
-- of the account (each page says who wrote it). It has a thumb tab of its own, below the settings.
-- On the open book the pages are listed on the left (newest change first, a new page, the open one marked), the
-- open page is written on the right: its title, then the text with the numbers of its lines at the margin, as in
-- an editor. The old notes of the groups (C.notes) became pages of their own here.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local R = UI.Router
local floor, max, min, format = math.floor, math.max, math.min, string.format

local MAX_PAGES, MAX_LETTERS = 300, 20000
local PAD = 18

------------------------------------------------------------------------
-- The pages, one notebook for the whole account (WFDiaryDB.notebook = { pages = { { id, title, text, t, by, byKey,
-- made } }, next = id, open = id }): each page keeps who wrote it and when it was begun. Each character brings its
-- own pages of before (C.notebook, the old notes of the groups C.notes) along the first time it is played with this
-- version (WFDiaryDB.notebookFrom[realm-name]); its own copy stays where it was, so nothing is lost. Empty pages
-- with the name a new page gets are left behind.
------------------------------------------------------------------------
local function isBlank(p)
    local title = p.title or ""
    return not (p.text or ""):find("%S") and (title == "" or title == L["Untitled"] or title == "Untitled")
end

local function bringAlong(nb, S, C)
    local key = WFD.FamilyKey and WFD:FamilyKey() or ((C.realm or "?") .. "-" .. (C.name or "?"))
    S.notebookFrom = S.notebookFrom or {}
    if S.notebookFrom[key] then return end
    local function add(title, text, t)
        local p = { id = nb.next, title = title, text = text or "", t = t or time(), by = C.name, byKey = key, made = t or time() }
        if isBlank(p) then return end
        nb.pages[#nb.pages + 1] = p
        nb.next = nb.next + 1
    end
    -- the pages of the notebook of the character, the gaps of a list lost on the way closed up
    local old = C.notebook
    if type(old) == "table" and type(old.pages) == "table" then
        local maxN = 0
        for k in pairs(old.pages) do if type(k) == "number" and k > maxN then maxN = k end end
        for i = 1, maxN do
            local p = old.pages[i]
            if type(p) == "table" then add(p.title or "", p.text, p.t) end
        end
    end
    -- the notes the groups had before: each a page named after its group
    for gkey, text in pairs(type(C.notes) == "table" and C.notes or {}) do
        if type(text) == "string" and text:find("%S") then
            local gk = tostring(gkey):match("^group:(.+)$")
            if gk == "back" then gk = "keep" end          -- (the keepsakes kept the old key of their notes)
            local g = gk and UI.NAV_GROUP[gk]
            add(g and L[g.label] or tostring(gkey), text)
        end
    end
    S.notebookFrom[key] = time()
end
UI.NotebookBringAlong = bringAlong          -- (for the load test)

function UI.Notebook()
    local S, C = WFD.S, WFD.C
    if not S then return { pages = {}, next = 1 } end
    local nb = S.notebook
    if type(nb) ~= "table" or type(nb.pages) ~= "table" then
        nb = { pages = {}, next = 1 }
        S.notebook = nb
    end
    nb.next = nb.next or 1
    -- a list with a gap (a page lost on the way) is closed up again
    local maxN, count = 0, 0
    for k, p in pairs(nb.pages) do
        if type(k) == "number" and k > maxN then maxN = k end
        if type(p) == "table" then count = count + 1 end
    end
    if count < maxN then
        local list = {}
        for i = 1, maxN do if type(nb.pages[i]) == "table" then list[#list + 1] = nb.pages[i] end end
        nb.pages = list
    end
    if C and C.born then bringAlong(nb, S, C) end
    return nb
end

-- the pages this character wrote, for its moving code; and those of a code taken in where not there yet
function UI.NotebookPagesOf(key)
    local out = {}
    for _, p in ipairs(UI.Notebook().pages) do if p.byKey == key then out[#out + 1] = p end end
    return out
end
function UI.NotebookTakeIn(pages)
    local nb = UI.Notebook()
    local have = {}
    for _, p in ipairs(nb.pages) do have[(p.byKey or "") .. "|" .. tostring(p.made or p.t) .. "|" .. (p.title or "")] = true end
    for _, p in ipairs(type(pages) == "table" and pages or {}) do
        if type(p) == "table" and type(p.text) == "string" then
            local k = (p.byKey or "") .. "|" .. tostring(p.made or p.t) .. "|" .. (p.title or "")
            if not have[k] and #nb.pages < MAX_PAGES then
                nb.pages[#nb.pages + 1] = { id = nb.next, title = tostring(p.title or ""), text = p.text, t = tonumber(p.t) or time(),
                    by = p.by, byKey = p.byKey, made = tonumber(p.made) }
                nb.next = nb.next + 1
                have[k] = true
            end
        end
    end
end

local function pageById(nb, id)
    for i, p in ipairs(nb.pages) do if p.id == id then return p, i end end
end

local function newPage(nb)
    if #nb.pages >= MAX_PAGES then return end
    local C = WFD.C or {}
    local p = { id = nb.next, title = L["Untitled"], text = "", t = time(), by = C.name, made = time(),
        byKey = WFD.FamilyKey and WFD:FamilyKey() or nil }
    nb.next = nb.next + 1
    table.insert(nb.pages, 1, p)
    return p
end

------------------------------------------------------------------------
-- The view
------------------------------------------------------------------------
UI.VIEW_PLACE = UI.VIEW_PLACE or {}
UI.VIEW_PLACE.notebook = { "notebook" }

UI:RegisterView({
    key = "notebook",
    still = true,       -- (your own pages: not redrawn when the diary changes)
    build = function(outer)
        local book, host = K.BookHost(outer)
        local v = { book = book, rows = {}, nums = {} }

        --------------------------------------------------------------------
        -- the left page: the pages
        --------------------------------------------------------------------
        local left = CreateFrame("Frame", nil, host)
        v.left = left
        v.phead = K.PageHead(left)
        v.head = K.SectionHead(left, L["Pages"])
        v.head:SetPoint("TOPLEFT", PAD, -PAD)
        v.head:SetPoint("RIGHT", left, "RIGHT", -PAD, 0)
        v.add = K.Button(left, L["New page"], "secondary", function()
            local p = newPage(UI.Notebook())
            if not p then return end
            R.Go({ view = "notebook", page = p.id }, { noHistory = true })
            v.title:SetFocus()
            v.title:HighlightText()
        end)
        v.add:SetPoint("TOPLEFT", v.head, "BOTTOMLEFT", 0, -10)
        local list = K.Scroll(left)
        v.list = list
        list:SetPoint("TOPLEFT", v.add, "BOTTOMLEFT", 0, -10)
        list:SetPoint("BOTTOMRIGHT", left, "BOTTOMRIGHT", -8, 12)

        local function row(i)
            local r = v.rows[i]
            if r then return r end
            r = K.Box(list.content, nil, nil, "Button")
            r.title = K.Text(r, "strong", "ink")
            r.title:SetPoint("TOPLEFT", 10, -7)
            r.title:SetPoint("RIGHT", r, "RIGHT", -10, 0)
            r.title:SetWordWrap(false)
            r.when = K.Text(r, "small", "muted")
            r.when:SetPoint("TOPLEFT", r.title, "BOTTOMLEFT", 0, -3)
            r:SetScript("OnEnter", function(self) K.HoverTint(self, true) end)
            r:SetScript("OnLeave", function(self) K.HoverTint(self, false) end)
            r:SetScript("OnClick", function(self) R.Go({ view = "notebook", page = self.id }, { noHistory = true }) end)
            v.rows[i] = r
            return r
        end

        function v:FillList()
            local nb = UI.Notebook()
            -- the page changed last on top
            table.sort(nb.pages, function(a, b) return (a.t or 0) > (b.t or 0) end)
            self.head:Set(L["Pages"], tostring(#nb.pages))
            local w = max(60, (list:GetWidth() or 200) - 4)
            local y = 0
            for i, p in ipairs(nb.pages) do
                local r = row(i)
                r.id = p.id
                r.active = (p.id == self.page)
                r.title:SetText(p.title ~= "" and p.title or L["Untitled"])
                K.Recolor(r.title, r.active and "title" or "ink")
                r.when:SetText(format(L["Changed %s"], date(WFD.loc and WFD.loc.date or "%d.%m.%Y", p.t or time())))
                K.ChosenMark(r, r.active)
                K.HoverTint(r, r:IsMouseOver())
                local h = 7 + r.title:GetStringHeight() + 3 + r.when:GetStringHeight() + 8
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", list.content, "TOPLEFT", 0, -y)
                r:SetSize(w, h)
                r:Show()
                y = y + h + 2
            end
            UI.HideRest(self.rows, #nb.pages)
            list.content:SetWidth(w)
            list:SetContentHeight(y + 4)
            self.add:SetEnabled(#nb.pages < MAX_PAGES)
        end

        --------------------------------------------------------------------
        -- the right page: the title and the text with its line numbers
        --------------------------------------------------------------------
        local right = CreateFrame("Frame", nil, host)
        v.right = right
        local title = CreateFrame("EditBox", nil, right)
        v.title = title
        title:SetAutoFocus(false)
        title:SetMaxLetters(80)
        title:SetHeight(30)
        title:SetPoint("TOPLEFT", PAD, -PAD + 4)
        title:SetPoint("RIGHT", right, "RIGHT", -PAD, 0)
        UI.Skin.Add(title, function(e)
            local font, size = UI.TypeFont("display")
            e:SetFont(font, size, "")
            e:SetTextColor(UI.Tok("title"))
            e:SetHeight(size + 12)
        end)
        title:SetScript("OnEscapePressed", function(e) e:ClearFocus() end)
        title:SetScript("OnEnterPressed", function() v.edit:SetFocus() end)
        title:SetScript("OnTextChanged", function(e, user)
            if not user then return end
            local p = v:Page()
            if not p then return end
            p.title = e:GetText() or ""
            p.t = time()
            v:FillList()
        end)
        -- (removing a page: a link beside "New page"; the cross at the head of the page looked like the old way
        -- to close, play test 6.12.)
        v.del = K.Button(left, L["Remove this page"], "ghost", function() v:Remove() end)
        v.del:SetPoint("LEFT", v.add, "RIGHT", 8, 0)
        -- who wrote the page and when it was begun, small under its title
        v.byline = K.Text(right, "small", "muted")
        v.byline:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -1)
        v.rule = K.GoldRule(right)
        v.rule:SetPoint("TOPLEFT", v.byline, "BOTTOMLEFT", 0, -4)
        v.rule:SetPoint("RIGHT", right, "RIGHT", -PAD, 0)

        -- the sheet to write on: a well with the numbers of the lines at its left
        local well = K.Box(right, "inset", "line")
        v.well = well
        well:SetPoint("TOPLEFT", v.rule, "BOTTOMLEFT", 0, -10)
        well:SetPoint("BOTTOMRIGHT", right, "BOTTOMRIGHT", -PAD, PAD)
        local sf = K.Scroll(well, true)          -- (the sheet being written on scrolls)
        v.sf = sf
        sf:SetPoint("TOPLEFT", 1, -1)
        sf:SetPoint("BOTTOMRIGHT", -1, 1)
        local area = sf.content
        v.gutter = area:CreateTexture(nil, "BACKGROUND", nil, 1)
        v.gutter:SetTexture(UI.WHITE)
        v.gutter:SetPoint("TOPLEFT")
        v.gutter:SetPoint("BOTTOMLEFT")
        v.gutterLine = area:CreateTexture(nil, "BACKGROUND", nil, 2)
        v.gutterLine:SetTexture(UI.WHITE)
        v.gutterLine:SetWidth(1)
        v.gutterLine:SetPoint("TOPLEFT", v.gutter, "TOPRIGHT")
        v.gutterLine:SetPoint("BOTTOMLEFT", v.gutter, "BOTTOMRIGHT")
        UI.Skin.Add(well, function()
            local r, g, b = UI.Tok("shade")
            v.gutter:SetVertexColor(r, g, b, 0.18)
            local lr, lg, lb, la = UI.Tok("line")
            v.gutterLine:SetVertexColor(lr, lg, lb, la or 0.3)
        end)

        local eb = CreateFrame("EditBox", nil, area)
        v.edit = eb
        eb:SetMultiLine(true)
        eb:SetAutoFocus(false)
        eb:SetMaxLetters(MAX_LETTERS)
        eb:SetTextInsets(0, 0, 0, 0)
        -- a hidden line of the same writing measures how tall each line of the text is (long lines wrap)
        local measure = area:CreateFontString(nil, "BACKGROUND")
        measure:Hide()
        v.measure = measure
        UI.Skin.Add(eb, function(e)
            local font, size = UI.TypeFont("body")
            e:SetFont(font, size, "")
            e:SetTextColor(UI.Tok("ink"))
            UI.EditBold(e)
            measure:SetFont(font, size, "")
            for _, n in ipairs(v.nums) do n:SetFont(font, max(9, size - 1), "") end
        end)
        eb.hint = K.Text(area, "body", "muted")
        eb.hint:SetPoint("TOPLEFT", eb, "TOPLEFT", 0, 0)
        eb.hint:SetText(L["Write here ..."])
        local function hint(e) e.hint:SetShown((e:GetText() or "") == "" and not e:HasFocus()) end
        eb:SetScript("OnEditFocusGained", hint)
        eb:SetScript("OnEditFocusLost", hint)
        eb:SetScript("OnEscapePressed", function(e) e:ClearFocus() end)
        eb:SetScript("OnTextChanged", function(e, user)
            hint(e)
            if user then
                local p = v:Page()
                if p then
                    p.text = e:GetText() or ""
                    p.t = time()
                    if not v.listDirty then
                        v.listDirty = true
                        C_Timer.After(0.5, function() v.listDirty = nil if host:IsVisible() then v:FillList() end end)
                    end
                end
            end
            v:QueueNumbers()
        end)
        eb:SetScript("OnSizeChanged", function() v:QueueNumbers() end)
        -- the line with the cursor stays in sight
        eb:SetScript("OnCursorChanged", function(e, _, y, _, h)
            if not e:HasFocus() then return end
            local top = 8 - y
            local bottom = top + (h or 16) + 8
            local cur, vh = sf:GetVerticalScroll(), sf:GetHeight() or 0
            if top < cur then sf:ScrollTo(top - 8) elseif bottom > cur + vh then sf:ScrollTo(bottom - vh) end
        end)
        -- a click anywhere on the sheet writes
        well:EnableMouse(true)
        well:SetScript("OnMouseUp", function() eb:SetFocus() end)
        area:EnableMouse(true)
        area:SetScript("OnMouseUp", function() eb:SetFocus() eb:SetCursorPosition(#(eb:GetText() or "")) end)

        -- the numbers of the lines: one for each line of the text, at the height where it begins
        function v:QueueNumbers()
            if self.numPending then return end
            self.numPending = true
            C_Timer.After(0, function()
                self.numPending = nil
                if host:IsVisible() then self:Numbers() end
            end)
        end
        function v:Numbers()
            local text = eb:GetText() or ""
            local w = eb:GetWidth() or 0
            if w <= 1 then return end
            -- (in the book the page has no line numbers, as an editor would: only the red margin rule)
            if K.IsBook() then UI.HideRest(self.nums, 0) return end
            measure:SetWidth(w)
            local y, n = 0, 0
            for line in (text .. "\n"):gmatch("([^\n]*)\n") do
                n = n + 1
                local num = self.nums[n]
                if not num then
                    num = area:CreateFontString(nil, "ARTWORK")
                    local font, size = UI.TypeFont("body")
                    num:SetFont(font, max(9, size - 1), "")
                    num:SetJustifyH("RIGHT")
                    self.nums[n] = num
                end
                num:SetTextColor(UI.Tok("muted"))
                num:SetText(n)
                num:SetWidth(self.gw - 8)
                num:ClearAllPoints()
                num:SetPoint("TOPLEFT", area, "TOPLEFT", 0, -(8 + y))
                num:Show()
                measure:SetText(line ~= "" and line or " ")
                y = y + max(1, measure:GetStringHeight() or 0)
            end
            UI.HideRest(self.nums, n)
            -- a wider margin when the numbers get longer
            local digits = #tostring(n)
            if digits ~= self.digits then
                self.digits = digits
                self:Arrange()
                return
            end
            local h = max(sf:GetHeight() or 0, (eb:GetHeight() or 0) + 16, y + 16)
            area:SetHeight(h)
            sf:SetContentHeight(h)
            -- in the book the sheet is ruled: a faint line under every line of writing, down to the foot
            self.rules = self.rules or {}
            local book = K.IsBook()
            measure:SetText("Ag")
            local lh = max(8, measure:GetStringHeight() or 14)
            local count = book and floor((h - 8) / lh) or 0
            local r, g, b = UI.Tok("rubric")
            for i = 1, count do
                local t = self.rules[i]
                if not t then
                    t = area:CreateTexture(nil, "BACKGROUND", nil, 3)
                    t:SetTexture(UI.WHITE)
                    t:SetHeight(1)
                    self.rules[i] = t
                end
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", area, "TOPLEFT", self.gw + 4, -(8 + i * lh))
                t:SetPoint("RIGHT", area, "RIGHT", -6, 0)
                t:SetVertexColor(r, g, b, 0.16)
                t:Show()
            end
            UI.HideRest(self.rules, count)
        end

        function v:Page()
            return pageById(UI.Notebook(), self.page)
        end

        function v:Remove()
            local nb = UI.Notebook()
            local p, i = pageById(nb, self.page)
            if not p then return end
            table.remove(nb.pages, i)
            local back = nb.pages[1]
            self.page = back and back.id or nil
            nb.open = self.page
            R.Go({ view = "notebook", page = self.page }, { noHistory = true })
            UI:Notice(L["Page removed."], function()
                table.insert(nb.pages, min(i, #nb.pages + 1), p)
                R.Go({ view = "notebook", page = p.id }, { noHistory = true })
            end)
        end

        function v:FillPage()
            local p = self:Page()
            self.title:SetText(p and p.title or "")
            self.byline:SetText((p and p.by) and format(L["by %s, %s"], p.by, date(WFD.loc and WFD.loc.date or "%d.%m.%Y", p.made or p.t or time())) or "")
            self.title:SetCursorPosition(0)
            self.edit:SetText(p and p.text or "")
            self.edit:SetCursorPosition(0)
            hint(self.edit)
            self.del:SetEnabled(p ~= nil)
            self.sf:ScrollTo(0)
            self:QueueNumbers()
        end

        --------------------------------------------------------------------
        -- the layout: the pages on the left page, the open page on the right
        --------------------------------------------------------------------
        function v:Arrange()
            -- (in the book "New page" is a link in ink, as "Remove this page" beside it, 8.12.)
            local as = K.IsBook() and "ghost" or "secondary"
            if self.add.style ~= as then self.add.style = as K.Repaint(self.add) end
            local W, H = self.w or host:GetWidth() or 0, self.fullH and self.fullH - K.BookH() or host:GetHeight() or 0
            if W <= 0 or H <= 0 then return end
            local lw = K.Sides(book, W)          -- the pages on the left page of the folio, the open page on the right one
            left:ClearAllPoints()
            left:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
            left:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 0, 0)
            left:SetWidth(lw)
            -- the head of the left page, then the pages
            local y = self.phead:Place(PAD, 14, lw - 2 * PAD, L["Notebook"])
            self.head:ClearAllPoints()
            self.head:SetPoint("TOPLEFT", left, "TOPLEFT", PAD, -y)
            self.head:SetPoint("RIGHT", left, "RIGHT", -PAD, 0)
            right:ClearAllPoints()
            right:SetPoint("TOPLEFT", host, "TOPLEFT", lw, 0)
            right:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", 0, 0)
            -- the margin with the numbers: as wide as the longest number
            measure:SetWidth(0)
            measure:SetText(string.rep("8", max(2, self.digits or 2)))
            self.gw = floor((measure:GetStringWidth() or 16) + 16)
            -- in the book: the sheet is the page itself, a red margin rule instead of the numbers (8.12.: the line
            -- numbers looked like an editor)
            local bk = K.IsBook()
            if bk then
                self.gw = 14
                well:SetSurface(nil, nil)
                local rr, rg, rb = UI.Tok("rubric")
                self.gutterLine:SetVertexColor(rr, rg, rb, 0.45)
            else
                well:SetSurface("inset", "line")
                local lr, lg, lb, la = UI.Tok("line")
                self.gutterLine:SetVertexColor(lr, lg, lb, la or 0.3)
            end
            self.gutter:SetShown(not bk)
            self.gutter:SetWidth(self.gw)
            -- (the margin rule runs down the whole sheet, not only as far as the text)
            self.gutterLine:ClearAllPoints()
            if bk then
                self.gutterLine:SetPoint("TOPLEFT", well, "TOPLEFT", self.gw + 1, 0)
                self.gutterLine:SetPoint("BOTTOMLEFT", well, "BOTTOMLEFT", self.gw + 1, 0)
            else
                self.gutterLine:SetPoint("TOPLEFT", self.gutter, "TOPRIGHT")
                self.gutterLine:SetPoint("BOTTOMLEFT", self.gutter, "BOTTOMRIGHT")
            end
            local ew = max(60, W - lw - 2 * PAD - 2 - self.gw - 12 - 16)
            eb:ClearAllPoints()
            eb:SetPoint("TOPLEFT", area, "TOPLEFT", self.gw + 10, -8)
            eb:SetWidth(ew)
            area:SetWidth(self.gw + 10 + ew + 6)
            self:FillList()
            self:QueueNumbers()
        end

        function v:Show(route)
            local nb = UI.Notebook()
            if #nb.pages == 0 then newPage(nb) end
            local id = route.page or nb.open
            if not pageById(nb, id) then id = nb.pages[1] and nb.pages[1].id end
            self.page = id
            nb.open = id
            route.page = id
            self:Arrange()
            self:FillPage()
        end
        function v:Hide()
            self.title:ClearFocus()
            self.edit:ClearFocus()
        end
        function v:Layout(w, h)
            self.w, self.fullH = w - K.BOOK_W, h          -- inside the book
            self:Arrange()
        end
        UI.OnRestyle(function() if host:IsVisible() then v:Arrange() end end)
        function v:Head()
            -- (the notebook on the left page, the page that is open on the right, as in every part: the two in one
            -- head were cut, layoutcheck 8.12.)
            local p = self:Page()
            return (p and p.title ~= "") and p.title or L["Notebook"], L["Notebook"]
        end
        return v
    end,
})
