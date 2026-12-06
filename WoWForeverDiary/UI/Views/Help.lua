-- Help: every key, every click and every command in one place, behind the "?" of the head bar.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local max, min = math.max, math.min

-- { what to press, what it does } (looked up when shown: the language is known only after loading)
local function sections()
    return {
        { L["Keys while the mouse is over the window"], {
            { L["Left / right arrow"], L["turn the leaf"] },
            { L["Up / down arrow, Page up / down"], L["scroll the open page"] },
            { L["Backspace"], L["back"] },
            { L["Alt + left / right arrow"], L["back and forward"] },
            { L["Home"], L["Start"] },
            { L["End"], L["today's entry"] },
            { L["Ctrl + F"], L["search the diary"] },
            { L["Escape"], L["closes what lies on top, then the window"] },
        } },
        { L["Mouse"], {
            { L["Dog's ears at the lower corners"], L["turn the leaf"] },
            { L["Mouse wheel on the pages"], L["turn the leaf"] },
            { L["Links at the foot of a page"], L["to the entry before or after"] },
            { L["Reading ribbon at the head of the book"], L["back to the list or the place before"] },
            { L["Running head of a part"], L["back to its list"] },
            { L["Running head of a book"], L["its overview; in Liber I the menu of its parts"] },
            { L["Clasp"], L["closes the book"] },
            { L["Mouse buttons 4 and 5"], L["back and forward"] },
            { L["Ctrl + mouse wheel"], L["size of the window"] },
            { L["Corner at the bottom right"], L["drag to change the size of the window"] },
            { L["Leather of the binding"], L["drag to move the window"] },
            { L["Button below a day"], L["bookmark"] },
            { L["Right-click a bookmark in the register"], L["removes it (the note at the foot can undo it)"] },
            { L["Mouse wheel on the companion"], L["size of the companion"] },
            { L["Mouse wheel on a note"], L["size of the notes"] },
            { L["Right-click a note"], L["closes it without opening the diary"] },
        } },
        { L["Commands"], {
            { "/wfd", L["open or close the diary"] },
            { "/wfd bestiary", L["open a part: today, bestiary, honour, ledger, atlas, settings ... or a day number"] },
            { "/wfd demo", L["explore with invented data"] },
            { "/wfd companion", L["show or hide the companion"] },
            { "/wfd memory", L["show today's memory again"] },
            { "/wfd recap", L["open the look back at the week"] },
            { "/wfd export", L["moving code of this character"] },
            { "/wfd import", L["read a moving code"] },
            { "/wfd shot", L["screenshots on or off"] },
            { "/wfd minimap", L["minimap button on or off"] },
            { "/wfd resettoast", L["put the notes back at the top of the screen"] },
            { "/wfd restore", L["bring back the diary put aside"] },
            { "/wfd backup", L["bring back the copy from before the last update"] },
            { "/wfd cleanup", L["find strangers from battlegrounds among the companions"] },
            { "/wfd blocked", L["list what the game blocked"] },
            { "/wfd help", L["list the commands in the chat"] },
        } },
    }
end

UI:RegisterView({
    key = "help",
    still = true,       -- (nothing on it changes while playing: not redrawn when the diary changes)
    build = function(outer)
        local book, host = K.BookHost(outer)
        local v = {}
        local scroll = K.Scroll(host)
        scroll:SetAllPoints(host)
        local area = scroll.content
        local head = K.PageHead(area)
        local blocks = {}

        local function build()
            for _, sec in ipairs(sections()) do
                local b = { head = K.SectionHead(area, sec[1]), rows = {} }
                for _, r in ipairs(sec[2]) do
                    local key = K.Text(area, "strong", "title")
                    key:SetText(r[1])
                    local what = K.Text(area, "body", "ink")
                    what:SetText(r[2])
                    b.rows[#b.rows + 1] = { key, what }
                end
                blocks[#blocks + 1] = b
            end
        end

        -- the sections in two columns, one on each page of the folio (the left one fills first)
        function v:Arrange()
            local W = self.w or scroll:GetWidth() or 0
            local hw = host:GetWidth() or 0
            local half = K.Fold(hw > 0 and hw or W)
            book:Lay(half)
            local w = min(half, W - half) - 48
            if w <= 0 then return end
            local y = head:Place(28, 22, w, L["Help"])
            local kw = min(200, w * 0.40)
            -- the height of each block, to share them out between the two pages
            local hs, total = {}, 0
            for i, b in ipairs(blocks) do
                local h = 28 + 16
                for _, r in ipairs(b.rows) do
                    r[1]:SetWidth(kw - 12)
                    r[2]:SetWidth(w - kw)
                    h = h + max(r[1]:GetStringHeight(), r[2]:GetStringHeight()) + 10
                end
                hs[i], total = h, total + h
            end
            local x, top, yl = 28, 22, y
            local acc = y
            for i, b in ipairs(blocks) do
                if x == 28 and acc > y and acc + hs[i] / 2 > (total + y) / 2 then
                    yl, x, y = y, half + 28, top
                end
                b.head:SetWidth(w)
                b.head:ClearAllPoints()
                b.head:SetPoint("TOPLEFT", area, "TOPLEFT", x, -y)
                y = y + 28
                for _, r in ipairs(b.rows) do
                    r[1]:ClearAllPoints()
                    r[1]:SetPoint("TOPLEFT", area, "TOPLEFT", x, -y)
                    r[2]:ClearAllPoints()
                    r[2]:SetPoint("TOPLEFT", area, "TOPLEFT", x + kw, -y)
                    y = y + max(r[1]:GetStringHeight(), r[2]:GetStringHeight()) + 10
                end
                y = y + 16
                acc = acc + hs[i]
            end
            scroll:SetContentHeight(max(y, yl))
        end

        function v:Show()
            if #blocks == 0 then build() end
            scroll:ScrollTo(0)
            self:Arrange()
        end
        function v:Layout(w, h) self.w = w - K.BOOK_W self:Arrange() end
        scroll.onResize = function(sf) v.w = sf:GetWidth() v:Arrange() end
        UI.OnRestyle(function() if host:IsVisible() then v:Arrange() end end)
        function v:Head() return L["Help"] end
        return v
    end,
})
