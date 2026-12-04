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
            { L["Left / right arrow"], L["turn the days of the diary"] },
            { L["Up / down arrow, Page up / down"], L["scroll the open page"] },
            { L["Backspace"], L["back"] },
            { L["Alt + left / right arrow"], L["back and forward"] },
            { L["Home"], L["Start"] },
            { L["End"], L["today's entry"] },
            { L["Ctrl + F"], L["search the diary"] },
            { L["Escape"], L["closes what lies on top, then the window"] },
        } },
        { L["Mouse"], {
            { L["Mouse buttons 4 and 5"], L["back and forward"] },
            { L["Ctrl + mouse wheel"], L["size of the window"] },
            { L["Corner at the bottom right"], L["drag to change the size of the window"] },
            { L["Head bar"], L["drag to move the window"] },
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
        local _, host = K.BookHost(outer)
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

        function v:Arrange()
            local w = min(760, (self.w or scroll:GetWidth() or 0) - 56)
            if w <= 0 then return end
            -- (the title in the middle of the whole page, the text in a column of reading width)
            local y = head:Place(28, 22, (self.w or scroll:GetWidth() or 0) - 56, L["Help"])
            local kw = min(280, w * 0.42)
            for _, b in ipairs(blocks) do
                b.head:SetWidth(w)
                b.head:ClearAllPoints()
                b.head:SetPoint("TOPLEFT", area, "TOPLEFT", 28, -y)
                y = y + 28
                for _, r in ipairs(b.rows) do
                    r[1]:SetWidth(kw - 12)
                    r[2]:SetWidth(w - kw)
                    r[1]:ClearAllPoints()
                    r[1]:SetPoint("TOPLEFT", area, "TOPLEFT", 28, -y)
                    r[2]:ClearAllPoints()
                    r[2]:SetPoint("TOPLEFT", area, "TOPLEFT", 28 + kw, -y)
                    y = y + max(r[1]:GetStringHeight(), r[2]:GetStringHeight()) + 10
                end
                y = y + 16
            end
            scroll:SetContentHeight(y)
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
