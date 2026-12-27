-- The settings: one schema, four sections. The view on the travel desk and the entry in the game's own options
-- are both built from it, so they always offer the same. A change takes effect at once; only the language
-- needs the interface reloaded, and asks first.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local R = UI.Router
local floor, min, max, format = math.floor, math.min, math.max, string.format
local SIZES = { 1, 1.1, 1.2, 1.3, 1.4, 1.5, 1.75, 2 }          -- the sizes of the writing

local function S() return WFD.S end
local function flag(key, after)
    return function() return S()[key] and true or false end,
        function(v) S()[key] = v and true or false if after then after(v) end end
end

-- (the texts are looked up when they are shown: the language is only known once the addon has loaded)
local function themeName(key)
    return ({ codex = L["Leather and gold"], parchment = L["Parchment"], modern = L["Modern"], contrast = L["Strong contrast"] })[key]
end
local LANG_NAMES = {
    deDE = "German", enUS = "English", enGB = "English", frFR = "French", esES = "Spanish", esMX = "Spanish",
    ptBR = "Portuguese", ruRU = "Russian", koKR = "Korean", zhTW = "Chinese (traditional)",
}

local function languages()
    local game = WFD.GetGameLanguage and WFD:GetGameLanguage() or GetLocale()
    local list = { { "game", format(L["Game language (%s)"], L[LANG_NAMES[game] or game]) } }
    for _, code in ipairs(WFD.languages) do
        if code ~= game then list[#list + 1] = { code, L[LANG_NAMES[code] or code] } end
    end
    return list
end

local function setLanguage(code)
    local cur = WFDiaryDB.language or "game"
    if code == cur then return end
    UI:Confirm({
        title = L["Change the language?"],
        text = L["The diary will reload the interface to switch the language."],
        ok = L["Reload now"],
        reload = true,
        onOk = function()
            WFDiaryDB.language = (code ~= "game") and code or nil
        end,
    })
end

-- the backups and the tidying up (also /wfd restore, /wfd backup, /wfd cleanup): asked first, told in the window
local function restorePrevious()
    local old = WFDiaryChar and WFDiaryChar.previous
    if WFD.demo then UI:Notice(L["Leave demo mode first."]) return end
    if type(old) ~= "table" or not old.born then UI:Notice(L["No diary has been put aside."]) return end
    UI:Confirm({ title = L["Bring back the diary put aside"], ok = L["Bring back"],
        text = L["The diary written now is put aside in its place. The interface is reloaded."],
        onOk = function() WFD:RestorePrevious() end })
end
local function dropPrevious()
    local old = WFDiaryChar and WFDiaryChar.previous
    if WFD.demo then UI:Notice(L["Leave demo mode first."]) return end
    if type(old) ~= "table" or not old.born then UI:Notice(L["No diary has been put aside."]) return end
    local days = 0
    for d in pairs(type(old.days) == "table" and old.days or {}) do if type(d) == "number" then days = days + 1 end end
    UI:Confirm({ title = L["Delete the diary put aside"], ok = L["Remove for good"], danger = true,
        text = format(L["The diary of %s put aside here (days: %d) is deleted. This cannot be taken back. The diary written now stays as it is."], WFD:FullName(old) or "?", days),
        onOk = function()
            WFD:DropPrevious()
            UI:Notice(L["The diary put aside is deleted."])
            local v = UI.ViewInstance and UI.ViewInstance("settings")
            if v then v:Arrange() end          -- (the two buttons for it go)
        end })
end
local function restoreBackup()
    local b = WFDiaryChar and WFDiaryChar.backup
    if WFD.demo then UI:Notice(L["Leave demo mode first."]) return end
    if type(b) ~= "table" or type(b.data) ~= "table" or not b.data.born then UI:Notice(L["There is no copy from before an update."]) return end
    UI:Confirm({ title = L["Bring back the copy from before the update"], ok = L["Bring back"],
        text = L["The diary written now is put aside in its place. The interface is reloaded."],
        onOk = function() WFD:RestoreBackup() end })
end
local function cleanCompanions()
    local n, list = WFD:CleanCompanions(false)
    if n == 0 then UI:Notice(L["No companions to remove."]) return end
    UI:Confirm({ title = L["Remove strangers from battlegrounds"], ok = L["Remove"], danger = true,
        text = format(L["%d companions would be removed (strangers from battlegrounds): %s"], n,
            table.concat(list, ", ", 1, math.min(#list, 15)) .. (#list > 15 and ", ..." or "")),
        onOk = function()
            local done = WFD:CleanCompanions(true)
            UI:Notice(format(L["%d companions removed."], done))
        end })
end

local function resetWindow()
    S().shellSize = nil
    UI:ResetPosition()
    UI:SetScale(1)
    if UI.holder and UI.inShell then UI:SetHolderMode("shell") end
end

------------------------------------------------------------------------
-- The schema
------------------------------------------------------------------------
-- item types: toggle (get, set), choice (options), stepper, dropdown, theme, buttons, copy, note
local function notifyGet() return S().notify or "all" end
local function notifySet(v) S().notify = v end

function UI.SettingsSchema()
    if UI.SETTINGS then return UI.SETTINGS end
    UI.SETTINGS = {
    {
        -- (right = true: with this one begins the right page of a section, where both pages hold it)
        -- (four sections, each a page of its own: the notes belong to what the diary does in the game, the companion to
        -- the window; Einheit-Plan step 5, 9.12.)
        key = "general", label = L["General"],
        items = {
            { type = "toggle", label = L["A memory on the page of today"], flag = "memoryPage" },
            { type = "toggle", label = L["Show when an item was first found in its tooltip"], flag = "itemTip" },
            { type = "toggle", label = L["Show in a creature's tooltip how often it fell"], flag = "unitTip" },
            { type = "toggle", label = L["Show in a companion's tooltip when we last travelled, and my note"], flag = "companionTip" },
            { type = "toggle", label = L["Take a screenshot at milestones"], flag = "screenshots" },
            { type = "toggle", label = L["Milestone screenshots without the interface and without names"], flag = "cleanShots" },
            { type = "toggle", label = L["Show minimap button"], flag = "minimap", after = function() UI:UpdateMinimapButton() end },
            { type = "toggle", label = L["Lock the minimap button"], flag = "minimapLocked" },
            -- the notes: first how many, then which ones, then where they stand
            { type = "toggle", label = L["Show a note for new discoveries"], flag = "toasts", head = L["Pop-up notes"], right = true,
                hint = L["Switched off, no note comes at all; the diary still writes everything down."] },
            { type = "choice", label = L["Notifications"], get = notifyGet, set = notifySet,
                options = { { "all", L["All"] }, { "important", L["Important only"] }, { "quiet", L["Quiet"] } },
                hint = L["Important: levels, bosses, rare creatures and finds, dungeons, honours and letters."] },
            { type = "toggle", label = L["Weekly look back at login"], flag = "recap" },
            { type = "toggle", label = L["A memory as a note at login"], flag = "memoryToast" },
            { type = "choice", label = L["Size of the notes"],
                options = { { 1, "100%" }, { 1.25, "125%" }, { 1.5, "150%" }, { 1.75, "175%" }, { 2, "200%" } },
                get = function()
                    -- a size set with the mouse wheel shows as the nearest step
                    local v, best, d = UI:ToastSize(), 1, 9
                    for _, k in ipairs({ 1, 1.25, 1.5, 1.75, 2 }) do
                        if math.abs(v - k) < d then best, d = k, math.abs(v - k) end
                    end
                    return best
                end,
                set = function(v) UI:SetToastSize(v) end,
                hint = L["Mouse wheel changes the size."] },
            { type = "buttons", label = L["Place of the notes"], buttons = {
                { L["Show a note to move it"], function()
                    UI:Toast({ k = "memory", jubilee = true, when = L["Anniversary"], title = L["The diary's birthday"],
                        hint = L["Drag to move."], day = 1, t = time(), quiet = true }, true)
                end },
                { L["Put the notes back at the top"], function()
                    UI:ResetToastPlace()
                    UI:Notice(L["The notes are back at the top of the screen."])
                end },
            } },
        },
    },
    {
        key = "look", label = L["Appearance"],
        items = {
            { type = "theme", label = L["Style of the book"],
                hint = L["Leather and gold is the classic book. Modern is flat and calm, strong contrast makes all writing brighter."] .. " "
                    .. L["Parchment is bright, like old quest paper."] },
            { type = "toggle", label = L["Binding in the colours of my faction"],
                get = function() return S().binding == "faction" end,
                set = function(v)
                    UI.SetReading("binding", v and "faction" or nil)
                    if UI.RefreshCover then UI:RefreshCover() end
                end },
            -- (N6: kept with the character, the days are told anew in it)
            { type = "choice", label = L["Voice of the narrator"],
                options = { { "wry", L["Wry"] }, { "plain", L["Plain"] }, { "heroic", L["Heroic"] } },
                get = function() return WFD.C and WFD.C.voice or "wry" end,
                set = function(v)
                    if WFD.C then WFD.C.voice = (v ~= "wry") and v or nil end
                    UI:Reflow()
                end,
                hint = L["For this character. Every day of the diary is told anew in it."] },
            -- (smaller and larger, step by step: the open book itself is the sample)
            { type = "stepper", label = L["Size of the writing"], right = true, lo = 1, hi = #SIZES, step = 1,
                fmt = function(i) return floor(SIZES[i] * 100 + 0.5) .. "%" end,
                hint = L["From 175% on the book opens as one broad sheet instead of two pages."],
                get = function()
                    local now, best = S().fontScale or 1, 1
                    for i, k in ipairs(SIZES) do if math.abs(k - now) < math.abs(SIZES[best] - now) then best = i end end
                    return best
                end,
                set = function(i) UI.SetFontScale(SIZES[i]) end },
            { type = "toggle", label = L["Bold writing"],
                get = function() return S().boldText and true or false end,
                set = function(v) UI.SetReading("boldText", v and true or nil) UI.RefreshBold() end,
                hint = L["Thicker letters in every size. No line breaks elsewhere."] },
            { type = "choice", label = L["Space between the lines"],
                options = { { "tight", L["Tight"] }, { "normal", L["Normal"] }, { "wide", L["Wide"] } },
                get = function() return S().lineGap or "normal" end,
                set = function(v) UI.SetReading("lineGap", (v ~= "normal") and v or nil) end,
                hint = L["For the diary and the reports: more space makes long text easier to follow."] },
            { type = "toggle", label = L["Plain headings"],
                get = function() return S().plainHeads and true or false end,
                set = function(v) UI.SetReading("plainHeads", v and true or nil) end,
                hint = L["Headings in the clear text font instead of the old book letters. Always so in Modern and strong contrast."] },
            { type = "toggle", label = L["Turn the leaves visibly"],
                get = function() return S().turnAnim ~= false end, set = function(v) S().turnAnim = (not v) and false or nil end },
            { type = "toggle", label = L["Sounds of the book"],
                get = function() return S().bookSound ~= false end, set = function(v) S().bookSound = (not v) and false or nil end },
        },
    },
    {
        key = "window", label = L["The window"],
        items = {
            { type = "stepper", label = L["Size of the window"], lo = 0.6, hi = 1.4, step = 0.05,
                get = function() return S().scale or 1 end,
                set = function(v) UI:SetScale(floor(v * 100 + 0.5) / 100) if UI.LayoutShell then UI.LayoutShell() end end,
                fmt = function(v) return floor(v * 100 + 0.5) .. "%" end,
                hint = L["The whole book grows or shrinks: with Ctrl + mouse wheel, or drag its corner at the bottom right."] },
            { type = "toggle", label = L["Lock the window"], flag = "locked",
                hint = L["It can no longer be moved or resized by mistake."] },
            { type = "buttons", label = L["Place and size"], buttons = {
                { L["Reset the position and size"], resetWindow },
            } },
            { type = "toggle", label = L["Close the book in a fight"],
                get = function() return S().combatClose ~= false end, set = function(v) S().combatClose = (not v) and false or nil end,
                hint = L["Afterwards it opens again on the same page."] },
            { type = "buttons", label = L["Keys"], buttons = {
                { L["Show all keys and commands"], function() R.Go({ view = "help" }) end },
            }, hint = L["A key to open the book can be set in the game's key bindings, under AddOns."] },
            { type = "dropdown", label = L["When the window opens"], right = true,
                options = function() return { { "auto", L["Today after logging in"] }, { "start", L["Today"] }, { "last", L["Where I left it"] } } end,
                get = function() return S().openAt or "auto" end, set = function(v) S().openAt = (v ~= "auto") and v or nil end,
                hint = L["Back always leads to where the window was left, also after /reload."] },
            { type = "dropdown", label = L["The cover"],
                options = function() return { { "never", L["Never"] }, { "once", L["Only the very first time"] }, { "session", L["After every login"] }, { "always", L["Every time"] } } end,
                get = function() return S().coverMode or "once" end, set = function(v) S().coverMode = v end },
            { type = "toggle", label = L["Show the companion beside the game"], head = L["The companion"],
                get = function() return S().companion and true or false end, set = function(v) UI:ShowCompanion(v) end,
                hint = L["A small window with today's figures, the tasks and the honours closest to their next tier. Drag it by its title, fold it with the minus."] },
            { type = "toggle", label = L["Lock the companion in place"], flag = "compLocked",
                hint = L["The mouse wheel over its title changes its size."] },
        },
    },
    {
        key = "data", label = L["Data"],
        items = {
            { type = "dropdown", label = L["Language"], options = languages,
                get = function() return WFDiaryDB.language or "game" end, set = setLanguage,
                hint = L["Names from the game (places, creatures, items) stay in the language of the game client."] .. " "
                    .. L["Korean and Chinese text needs a game client with those fonts."] },
            { type = "buttons", label = L["Transcript"], buttons = {
                { L["My journey so far, to share"], function() UI:ShowTranscript("share") end },
                { L["Copy the diary as text"], function() UI:ShowTranscript("text") end },
                { L["Copy the diary as JSON"], function() UI:ShowTranscript("json") end },
                { L["Copy for forum or Discord (Markdown)"], function() UI:ShowTranscript("markdown") end },
                { L["Copy for the printed book"], function() UI:ShowTranscript("book") end },
                { L["Copy a report of errors"], function() UI:ShowTranscript("errors") end },
            } },
            { type = "buttons", label = L["Moving to another computer"], right = true, buttons = {
                { L["Make a moving code"], function() UI:ShowMovingExport() end },
                { L["Read a moving code"], function() UI:ShowMovingImport() end },
            }, hint = L["Or simply take the WTF folder of the game with you: it holds the diaries of all characters."] },
            { type = "buttons", label = L["Backups and tidying up"], buttons = {
                -- (the two ways back are offered only while there is something to bring back)
                { L["Bring back the diary put aside"], restorePrevious, function()
                    local old = WFDiaryChar and WFDiaryChar.previous
                    return type(old) == "table" and old.born ~= nil end },
                { L["Delete the diary put aside"], dropPrevious, function()
                    local old = WFDiaryChar and WFDiaryChar.previous
                    return type(old) == "table" and old.born ~= nil end },
                { L["Bring back the copy from before the update"], restoreBackup, function()
                    local b = WFDiaryChar and WFDiaryChar.backup
                    return type(b) == "table" and type(b.data) == "table" and b.data.born ~= nil end },
                { L["Remove strangers from battlegrounds"], cleanCompanions },
            }, hint = L["A diary is put aside when another character's diary was found here; a copy is kept for 30 days when an update changes how the diary is stored."] },
            { type = "buttons", label = L["Demo"], buttons = {
                { function() return WFD.demo and L["Leave demo mode"] or L["Start demo mode"] end, function() WFD:ToggleDemo() end },
            } },
            { type = "copy", label = L["Support"], value = "https://linktr.ee/MrBex82",
                hint = L["If you enjoy the diary, you can support its development:"] },
        },
    },
}
    for _, sec in ipairs(UI.SETTINGS) do
        for _, it in ipairs(sec.items) do
            if it.flag then it.get, it.set = flag(it.flag, it.after) end
        end
    end
    return UI.SETTINGS
end

------------------------------------------------------------------------
-- Controls for the view
------------------------------------------------------------------------
local function caption(parent, text)
    local h = K.SectionHead(parent, text)
    return h
end

-- the four styles, each shown in its own colours
-- The choice of the style: four small open books, each in the leather and the paper of its style, with a line of
-- the heading ink and two of writing on each page; the name under it, the chosen one underlined as a tab is
-- (Einheit-Plan step 4: the boxed tiles with stripes of colour looked like a form, not like a book)
-- leather: the binding, page: the paper, edge: the edges of the leaves (gold: a line in the accent)
local SAMPLE = {
    codex = { leather = { 0.30, 0.18, 0.10 }, page = { 0.205, 0.150, 0.105 } },
    parchment = { leather = { 0.29, 0.196, 0.125 }, page = { 0.925, 0.875, 0.755 } },
    modern = { leather = { 0.13, 0.155, 0.195 }, page = { 0.118, 0.130, 0.152 } },
    contrast = { leather = { 0.07, 0.07, 0.07 }, page = { 0.015, 0.015, 0.015 }, gold = true },
}
local function themeCards(parent)
    local f = CreateFrame("Frame", nil, parent)
    f.cards = {}
    local function tex(b, sub, col, a)
        local t = b:CreateTexture(nil, "ARTWORK", nil, sub)
        t:SetTexture(UI.WHITE)
        t:SetVertexColor(col[1], col[2], col[3], a or 1)
        return t
    end
    for i, key in ipairs(UI.THEME_ORDER) do
        local tk, sm = UI.TOKENS[key], SAMPLE[key]
        local b = CreateFrame("Button", nil, f)
        b.key = key
        b.shadow = tex(b, -2, { 0, 0, 0 }, 0.35)
        b.leather = tex(b, -1, sm.leather)
        b.pages, b.lines = {}, {}
        for side = 1, 2 do
            b.pages[side] = tex(b, 0, sm.page)
            -- the heading in the ink of the style's headings, then two lines of writing
            b.lines[#b.lines + 1] = tex(b, 1, key == "parchment" and tk.rubric or tk.gold)
            b.lines[#b.lines + 1] = tex(b, 1, tk.ink, 0.75)
            b.lines[#b.lines + 1] = tex(b, 1, tk.soft, 0.6)
        end
        b.fold = tex(b, 2, { 0, 0, 0 }, 0.45)
        if sm.gold then
            b.edgeL = tex(b, 2, tk.gold)
            b.edgeR = tex(b, 2, tk.gold)
        end
        b.name = K.Text(b, "strong", "ink", "CENTER")
        b.name:SetText(themeName(key))
        b.under = tex(b, 2, { 1, 1, 1 })
        K.Thin(b.under)
        b:SetScript("OnClick", function(self)
            WFD.S.styleChosen = true
            if (UI.THEME or "codex") ~= self.key then UI.SetTheme(self.key) end
        end)
        b:SetScript("OnEnter", function(self) self.hover = true f:Refresh() end)
        b:SetScript("OnLeave", function(self) self.hover = nil f:Refresh() end)
        f.cards[i] = b
    end
    function f:Refresh()
        for _, b in ipairs(self.cards) do
            local on = (UI.THEME or "codex") == b.key
            -- (only the colour: K.Recolor would set the writing back to its size, a name set smaller would be cut)
            b.name:SetTextColor(UI.Tok(on and "title" or "ink"))
            local r, g, bl = UI.Tok(on and "title" or "link")
            b.under:SetVertexColor(r, g, bl, on and 0.9 or 0.45)
            b.under:SetShown(on or b.hover or false)
            -- (the chosen book lies a little higher, as if just picked up)
            b.leather:ClearAllPoints()
            b.leather:SetPoint("TOPLEFT", b.x0 or 0, on and 0 or -3)
        end
    end
    function f:Measure(w)
        local n = #self.cards
        -- (all four in one row while each book is at least 80 px wide: the names may take two lines; two rows
        -- pushed the last switch of the look onto fol. 2, layoutcheck 9.12.)
        local per = ((w - (n - 1) * 12) / n >= 80) and n or 2
        local cw = (w - (per - 1) * 12) / per
        local nameH = 0
        local font, size = UI.TypeFont("strong")
        for _, b in ipairs(self.cards) do
            b.name:SetWidth(cw)
            -- (a name of one long word, "Pergament" in a narrow column, is set smaller, not cut)
            local _, _, flags = b.name:GetFont()
            b.name:SetFont(font, size, flags or "")
            local longest = 0
            for word in themeName(b.key):gmatch("%S+") do
                b.name:SetText(word)
                longest = math.max(longest, (b.name.GetUnboundedStringWidth and b.name:GetUnboundedStringWidth()) or b.name:GetStringWidth() or 0)
            end
            b.name:SetText(themeName(b.key))
            if longest > cw - 1 then K.ShrinkTo(b.name, font, size, flags, floor(size * 0.55), cw, longest) end
            nameH = math.max(nameH, b.name:GetStringHeight())
        end
        local bw = math.min(cw, 120)
        local bh = floor(bw * 0.62)
        local ch = 3 + bh + 8 + nameH + 5
        for i, b in ipairs(self.cards) do
            local row, col = floor((i - 1) / per), (i - 1) % per
            b:SetSize(cw, ch)
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", self, "TOPLEFT", col * (cw + 12), -row * (ch + 12))
            local x0 = floor((cw - bw) / 2)
            b.x0 = x0
            b.leather:ClearAllPoints()
            b.leather:SetSize(bw, bh)
            b.leather:SetPoint("TOPLEFT", x0, -3)
            b.shadow:ClearAllPoints()
            b.shadow:SetPoint("TOPLEFT", b.leather, "TOPLEFT", 2, -3)
            b.shadow:SetPoint("BOTTOMRIGHT", b.leather, "BOTTOMRIGHT", 3, -3)
            local pw = floor((bw - 8) / 2)
            for side = 1, 2 do
                local pg = b.pages[side]
                pg:ClearAllPoints()
                pg:SetSize(pw, bh - 8)
                pg:SetPoint("TOPLEFT", b.leather, "TOPLEFT", 4 + (side - 1) * pw, -4)
                local l1, l2, l3 = b.lines[side * 3 - 2], b.lines[side * 3 - 1], b.lines[side * 3]
                l1:ClearAllPoints()
                l1:SetSize(floor(pw * 0.5), 3)
                l1:SetPoint("TOP", pg, "TOP", 0, -floor(bh * 0.16))
                l2:ClearAllPoints()
                l2:SetSize(floor(pw * 0.7), 2)
                l2:SetPoint("TOP", l1, "BOTTOM", 0, -floor(bh * 0.12))
                l3:ClearAllPoints()
                l3:SetSize(floor(pw * 0.6), 2)
                l3:SetPoint("TOP", l2, "BOTTOM", 0, -floor(bh * 0.08))
            end
            b.fold:ClearAllPoints()
            b.fold:SetSize(2, bh - 8)
            b.fold:SetPoint("TOP", b.leather, "TOP", 0, -4)
            if b.edgeL then
                b.edgeL:ClearAllPoints()
                b.edgeL:SetSize(2, bh - 8)
                b.edgeL:SetPoint("TOPLEFT", b.pages[1], "TOPLEFT", 0, 0)
                b.edgeR:ClearAllPoints()
                b.edgeR:SetSize(2, bh - 8)
                b.edgeR:SetPoint("TOPRIGHT", b.pages[2], "TOPRIGHT", 0, 0)
            end
            b.name:ClearAllPoints()
            b.name:SetPoint("TOP", b, "TOP", 0, -(3 + bh + 8))
            local nw = math.min(cw, b.name:GetStringWidth())
            b.under:ClearAllPoints()
            b.under:SetWidth(math.max(1, nw))
            b.under:SetPoint("TOP", b.name, "BOTTOM", 0, -2)
        end
        self:Refresh()
        local rows = floor((n - 1) / per) + 1
        local h = rows * (ch + 12) - 12
        self:SetSize(w, h)
        return h
    end
    UI.Skin.Add(f, function(s) s:Refresh() end)
    return f
end

local function buttonRow(parent, list)
    local f = CreateFrame("Frame", nil, parent)
    f.buttons = {}
    for i, b in ipairs(list) do
        local label = type(b[1]) == "function" and b[1]() or b[1]
        local btn = K.Button(f, label, "secondary", function(self)
            b[2]()
            if type(b[1]) == "function" then self:SetLabel(b[1]()) end
        end)
        btn.labelFn = type(b[1]) == "function" and b[1] or nil
        btn.shownFn = b[3]          -- (optional: the button is there only while this says so)
        f.buttons[i] = btn
    end
    function f:Measure(w)
        local x, y, h = 0, 0, 0
        for _, btn in ipairs(self.buttons) do
            local shown = not btn.shownFn or btn.shownFn()
            btn:SetShown(shown)
            if shown then
                if btn.labelFn then btn:SetLabel(btn.labelFn()) end
                -- (measured in the writing of the moment: at 150 % a link kept its old width and ran 49 px over the
                -- edge, layoutcheck 8.12.)
                K.Repaint(btn)
                btn:SetScale(1)
                local bw = btn:GetWidth()
                if x > 0 and x + bw > w then x, y = 0, y + h + 8 end
                -- a link wider than the whole line on its own is set a little smaller, down to three quarters
                -- ("Copy for forum or Discord (Markdown)" at 150 % ran 49 px over the edge even alone in its line)
                local k = (bw > w and w > 0) and max(0.75, w / bw) or 1
                btn:SetScale(k)
                btn:ClearAllPoints()
                btn:SetPoint("TOPLEFT", self, "TOPLEFT", x / k, -y / k)
                x = x + bw * k + 8
                h = btn:GetHeight() * k
            end
        end
        self:SetSize(w, y + h)
        return y + h
    end
    return f
end

local function copyField(parent, value)
    local e = K.Box(parent, "inset", "line", "EditBox")
    e:SetHeight(30)
    e:SetAutoFocus(false)
    e:SetTextInsets(8, 8, 0, 0)
    e:SetFontObject(ChatFontNormal)
    UI.Skin.Add(e, function(s)
        local font, size = UI.TypeFont("body")
        s:SetFont(font, size, "")
        s:SetTextColor(UI.Tok("soft"))
    end)
    e:SetText(value)
    e:SetCursorPosition(0)
    -- the text stays as it is, it can only be selected and copied
    e:SetScript("OnTextChanged", function(s, user) if user then s:SetText(value) s:HighlightText() end end)
    e:SetScript("OnEditFocusGained", function(s) s:HighlightText() end)
    e:SetScript("OnEditFocusLost", function(s) s:HighlightText(0, 0) end)
    e:SetScript("OnEscapePressed", function(s) s:ClearFocus() end)
    e:SetScript("OnEnterPressed", function(s) s:ClearFocus() end)
    return e
end

-- one item of the schema as a control with its caption and hint: { frame, x, Measure(w, y) -> height }; frame holds all
-- of it, so a control stands as a whole on one page
local controlBody
-- a setting, with the heading of a part of its section above it where it begins one ("Pop-up notes" in General)
local function control(page, it)
    local parent = CreateFrame("Frame", nil, page)
    local c = controlBody(parent, it)
    c.frame, c.item, c.x = parent, it, 0
    if not it.head then return c end
    local h = K.Text(parent, "heading", "title")
    h:SetText(it.head)
    local rule = K.Rule(parent, "line")
    local inner = c.Measure
    function c:Measure(w, y)
        h:SetWidth(w)
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", parent, "TOPLEFT", self.x, -(y + 10))
        local hh = h:GetStringHeight()
        rule:ClearAllPoints()
        rule:SetPoint("TOPLEFT", parent, "TOPLEFT", self.x, -(y + 10 + hh + 4))
        rule:SetWidth(w)
        return 10 + hh + 14 + inner(self, w, y + 10 + hh + 14)
    end
    return c
end

function controlBody(parent, it)
    local c = { frames = {} }
    if it.type == "toggle" then
        local t = K.Toggle(parent, it.label, it.get, it.set, it.hint)
        c.frames[1] = t
        function c:Measure(w, y)
            t:SetWidth(w)
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", parent, "TOPLEFT", self.x, -y)
            t:Refresh()
            return t:Measure(w)
        end
        function c:Refresh() t:Refresh() end
        return c
    end
    local cap = caption(parent, it.label)
    local hint
    if it.hint then
        hint = K.Text(parent, "small", "muted")
        hint:SetText(it.hint)
        hint:SetSpacing(2)
    end
    local body
    if it.type == "choice" then
        body = K.Segmented(parent, it.options, it.get, it.set)
    elseif it.type == "stepper" then
        body = K.Stepper(parent, it.get, it.set, it.lo, it.hi, it.step, it.fmt)
    elseif it.type == "dropdown" then
        body = K.Dropdown(parent, it.options(), it.get, it.set, 280)
    elseif it.type == "theme" then
        body = themeCards(parent)
    elseif it.type == "buttons" then
        body = buttonRow(parent, it.buttons)
    elseif it.type == "copy" then
        body = copyField(parent, it.value)
    end
    function c:Measure(w, y)
        local y0 = y
        cap:SetWidth(w)
        cap:ClearAllPoints()
        cap:SetPoint("TOPLEFT", parent, "TOPLEFT", self.x, -y)
        y = y + 20
        if hint and it.type == "copy" then
            hint:SetWidth(w)
            hint:ClearAllPoints()
            hint:SetPoint("TOPLEFT", parent, "TOPLEFT", self.x, -y)
            y = y + hint:GetStringHeight() + 8
        end
        body:ClearAllPoints()
        body:SetPoint("TOPLEFT", parent, "TOPLEFT", self.x, -y)
        -- (a list to open is never wider than its page: 280 at 150 % are 420)
        if it.type == "dropdown" then
            K.Repaint(body)
            if (body.fixedW or 0) > w then
                body.fixedW = w
                body:SetWidth(w)
            end
        end
        local bh
        if body.Measure then
            bh = body:Measure(w)
        elseif it.type == "copy" then
            body:SetWidth(min(w, 360))
            bh = 30
        else
            if body.Refresh then body:Refresh() end
            bh = body:GetHeight()
        end
        y = y + bh
        if hint and it.type ~= "copy" then
            y = y + 8
            hint:SetWidth(min(w, 620))
            hint:ClearAllPoints()
            hint:SetPoint("TOPLEFT", parent, "TOPLEFT", self.x, -y)
            y = y + hint:GetStringHeight()
        end
        return y - y0
    end
    function c:Refresh() if body.Refresh then body:Refresh() end end
    c.frames = { cap, body, hint }
    return c
end

------------------------------------------------------------------------
-- The view: the sections as words over the left page, as the parts of every book, and the chosen one on both pages
-- (0.5.3: they stood alone on the left page, and every section ran on onto a second leaf of the right one)
------------------------------------------------------------------------
-- Which page each control stands on. hs = their heights, first = the control that begins the right page, H = the
-- height of a page, top = the room of the title on the first one, two = two pages lie side by side. The sides as
-- the schema sorts them where they fit, with as much air between the controls as there is; else (big writing) the
-- controls flow on from page to page. Returns the page of each control, the number of pages and the air.
local GAPS = { 14, 10, 6 }
local function sortPages(hs, first, H, top, two)
    if two and first then
        for _, gap in ipairs(GAPS) do
            local l, r = top - gap, -gap
            for i, h in ipairs(hs) do
                if i < first then l = l + h + gap else r = r + h + gap end
            end
            if l <= H and r <= H then
                local at = {}
                for i = 1, #hs do at[i] = i < first and 1 or 2 end
                return at, 2, gap
            end
        end
    end
    local best, pages, air
    for _, gap in ipairs(GAPS) do
        local at, page, y = {}, 1, top
        for i, h in ipairs(hs) do
            if y + h > H and y > (page == 1 and top or 0) then page, y = page + 1, 0 end
            at[i] = page
            y = y + h + gap
        end
        -- (less air only where it saves a leaf)
        local leaves = two and math.ceil(page / 2) or page
        if not best or leaves < (two and math.ceil(pages / 2) or pages) then best, pages, air = at, page, gap end
    end
    return best, pages, air
end
UI.SettingsPages = sortPages          -- (for the load test)

UI:RegisterView({
    key = "settings",
    still = true,       -- (not redrawn when the diary changes)
    build = function(outer)
        local book, host = K.BookHost(outer)
        local v = { section = 1, panes = {}, book = book, spread = 1, spreads = 1 }
        host:EnableMouseWheel(true)
        host:SetScript("OnMouseWheel", function(_, delta)
            if IsControlKeyDown() and UI.StepScale then UI:StepScale(delta) return end
            if UI.TurnPage then UI.TurnPage(delta > 0 and -1 or 1) end
        end)

        -- the words over the left page (going through the sections makes no places in the history)
        function v:NavRows(route)
            local row = {}
            local open = math.min(route and route.section or self.section or 1, #UI.SettingsSchema())
            for i, sec in ipairs(UI.SettingsSchema()) do
                row[i] = { label = sec.label, route = { view = "settings", section = i }, on = i == open, opts = { noHistory = true } }
            end
            return { row }
        end

        local function pane(i)
            if v.panes[i] then return v.panes[i] end
            local sec = UI.SettingsSchema()[i]
            local p = CreateFrame("Frame", nil, host)
            p:SetAllPoints(host)
            p.first = CreateFrame("Frame", nil, p)
            p.first:SetAllPoints(p)
            p.head = K.PageHead(p.first)
            p.label = sec.label
            p.controls = {}
            for k, it in ipairs(sec.items) do
                p.controls[k] = control(p, it)
                if it.right then p.right = k end
            end
            v.panes[i] = p
            return p
        end

        function v:Arrange()
            local p = self.panes[self.section]
            if not p then return end
            local W = self.w or 2 * UI.FOLIO.pw
            local w, x2, one = K.Columns(book, W)
            local H = (self.h or UI.FOLIO.ph) - book:Room() - K.PAGE_FOOT - 8
            if w <= 0 or H <= 0 then return end
            w = w - 16          -- (a margin of 28 at the left, as the title has)
            local top = p.head:Place(28, 14, w, p.label)
            local hs = {}
            for i, c in ipairs(p.controls) do
                c.frame:SetWidth(w)
                hs[i] = c:Measure(w, 0)
                c.frame:SetHeight(max(1, hs[i]))
            end
            local at, pages, gap = sortPages(hs, p.right, H - 14, top - 14, not one)
            local page, y = 0, 0
            for i, c in ipairs(p.controls) do
                if at[i] ~= page then page, y = at[i], at[i] == 1 and top or 14 end
                c.page = page
                c.frame:ClearAllPoints()
                c.frame:SetPoint("TOPLEFT", p, "TOPLEFT", (not one and page % 2 == 0) and x2 + 8 or 28, -y)
                c.bottom = y + hs[i]
                y = y + hs[i] + gap
            end
            self.pageH, self.one = H, one
            self.spreads = one and pages or math.ceil(pages / 2)
            self:ShowSpread(self.spread)
        end

        -- the leaves of a section: one, unless the writing is big
        function v:NumSpreads() return self.spreads end
        function v:ShowSpread(k)
            k = max(1, min(self.spreads, k or 1))
            self.spread = k
            local p = self.panes[self.section]
            if not p then return end
            p.first:SetShown(k == 1)
            for _, c in ipairs(p.controls) do
                c.frame:SetShown((self.one and c.page or math.ceil((c.page or 1) / 2)) == k)
            end
        end
        function v:Turn(dir)
            local to = self.spread + dir
            if to >= 1 and to <= self.spreads then
                K.CloseMenu()
                self:ShowSpread(to)
                UI:RefreshFolio()
            end
        end
        -- what is wrong with the pages (for /wfd layoutcheck and the load test): a control over the foot of its page, a
        -- second leaf though the writing is of the usual size
        function v:PageAudit()
            local out = {}
            for i, c in ipairs(self.panes[self.section] and self.panes[self.section].controls or {}) do
                if (c.bottom or 0) > (self.pageH or 0) + 1 then
                    out[#out + 1] = format("switch %d reaches %d px down on a page of %d px", i, floor(c.bottom), floor(self.pageH or 0))
                end
            end
            if (UI.FONT_SCALE or 1) <= 1.2 and self.spreads > 1 then
                out[#out + 1] = format("the section takes %d leaves", self.spreads)
            end
            return out
        end
        function v:Folio() return tostring(self.spread) end
        function v:Folios() return self.spreads end

        function v:Show(route)
            -- (a section kept from before there were four leads to the nearest one that is left)
            local to = math.min(route.section or self.section or 1, #UI.SettingsSchema())
            self.section, self.spread = to, 1
            for i, p in pairs(self.panes) do p:SetShown(i == to) end
            local p = pane(to)
            p:Show()
            for _, c in ipairs(p.controls) do if c.Refresh then c:Refresh() end end
            self:Arrange()
        end
        function v:Layout(w, h)
            self.w, self.h = w, h
            self:Arrange()
        end
        UI.OnRestyle(function() if host:IsVisible() then v:Arrange() end end)
        function v:Head() return L["Settings"], nil end
        return v
    end,
})

------------------------------------------------------------------------
-- The entry in the game's options (Interface -> AddOns): the switches of the schema, and the way to the rest
------------------------------------------------------------------------
local function buildOptions()
    local p = CreateFrame("Frame")
    p.name = "WoW Forever Diary"
    local title = p:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("WoW Forever Diary")
    local sub = p:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    sub:SetWidth(560)
    sub:SetJustifyH("LEFT")
    sub:SetText(L["Just play, I'll write along. Every day you play becomes a page in this book."])

    local function closeOptions()
        for _, f in ipairs({ _G.SettingsPanel, _G.InterfaceOptionsFrame }) do
            if f and f:IsShown() then pcall(HideUIPanel, f) end
        end
    end
    local function button(text, x, y, fn)
        local b = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
        b:SetSize(220, 24)
        b:SetPoint("TOPLEFT", x, y)
        b:SetText(text)
        b:SetScript("OnClick", fn)
        return b
    end
    button(L["Open the diary"], 16, -64, function() closeOptions() UI:Toggle() end)
    button(L["Open the settings"], 246, -64, function() closeOptions() UI:OpenSettings() end)

    local boxes = {}
    local y = -104
    for _, sec in ipairs(UI.SettingsSchema()) do
        local any = false
        for _, it in ipairs(sec.items) do if it.type == "toggle" then any = true end end
        if any then
            local h = p:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            h:SetPoint("TOPLEFT", 16, y)
            h:SetText(sec.label)
            y = y - 20
            for _, it in ipairs(sec.items) do
                if it.type == "toggle" then
                    local cb = CreateFrame("CheckButton", nil, p, "UICheckButtonTemplate")
                    cb:SetPoint("TOPLEFT", 16, y)
                    local tl = rawget(cb, "Text") or rawget(cb, "text")
                    if type(tl) ~= "table" or not tl.SetText then tl = nil end
                    local label = tl or cb:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
                    if not tl then label:SetPoint("LEFT", cb, "RIGHT", 4, 0) end
                    label:SetText(it.label)
                    cb:SetScript("OnClick", function(s) it.set(s:GetChecked() and true or false) end)
                    boxes[#boxes + 1] = { cb, it }
                    y = y - 26
                end
            end
            y = y - 10
        end
    end
    local more = p:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    more:SetPoint("TOPLEFT", 16, y)
    more:SetWidth(560)
    more:SetJustifyH("LEFT")
    more:SetText(L["Style, size of the writing, language and data are in the settings of the diary."])

    p:SetScript("OnShow", function()
        for _, b in ipairs(boxes) do b[1]:SetChecked(b[2].get() and true or false) end
    end)

    if type(Settings) == "table" and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local cat = Settings.RegisterCanvasLayoutCategory(p, p.name)
        Settings.RegisterAddOnCategory(cat)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(p)
    end
end

WFD:OnInit(function()
    local ok, err = pcall(buildOptions)
    if not ok then WFD:Error("options", err) end
end)
