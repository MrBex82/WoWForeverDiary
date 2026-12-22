-- The wardrobe: a doll in the gear of a chosen moment on the left page, the slots around it as in the character
-- window; the right page tells the story of the chosen slot (since when, from where, what was there before).
-- The moments are the levels reached and today. Data: Modules/Wardrobe.lua.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local floor, max, min, format = math.floor, math.max, math.min, string.format

UI.PART_VIEW.wardrobe = "wardrobe"
UI.VIEW_PLACE.wardrobe = { "hunt", "wardrobe" }
UI.PART_LABEL.wardrobe = "Wardrobe"

-- the slots as the character window has them: left column, right column, the weapons below
local LEFT = { 1, 2, 3, 15, 5, 4, 19, 9 }
local RIGHT = { 10, 6, 7, 8, 11, 12, 13, 14 }
local BOTTOM = { 16, 17, 18 }
local SLOT_NAME = { [1] = "HEADSLOT", [2] = "NECKSLOT", [3] = "SHOULDERSLOT", [15] = "BACKSLOT", [5] = "CHESTSLOT",
    [4] = "SHIRTSLOT", [19] = "TABARDSLOT", [9] = "WRISTSLOT", [10] = "HANDSSLOT", [6] = "WAISTSLOT", [7] = "LEGSSLOT",
    [8] = "FEETSLOT", [11] = "FINGER0SLOT", [12] = "FINGER1SLOT", [13] = "TRINKET0SLOT", [14] = "TRINKET1SLOT",
    [16] = "MAINHANDSLOT", [17] = "SECONDARYHANDSLOT", [18] = "RANGEDSLOT" }

local function slotLabel(slot) return rawget(_G, SLOT_NAME[slot] or "") or SLOT_NAME[slot] or tostring(slot) end
local function emptyIcon(slot)
    if not GetInventorySlotInfo then return nil end
    local ok, _, tex = pcall(GetInventorySlotInfo, SLOT_NAME[slot])
    return ok and tex or nil
end

local function quality(e) return e and WFD:ItemQuality(e.link, e.id) or 1 end
-- a name the game has not loaded yet is asked for; the page is built again once names come (GET_ITEM_INFO_RECEIVED)
local waiting = false
local function inked(e)
    -- (the link has the whole name, "of the Eagle" too; the game's item data only the base name)
    -- (noted before the game had loaded the piece, the link has an empty name, seen in play 22.12.)
    local name = e.link and e.link:match("%[(.+)%]") or WFD:ItemInfo(e.id)
    if not name then waiting = true end
    local ink = UI.TreasureInk(min(5, quality(e))) or { 1, 1, 1 }
    return "|cff" .. UI.Hex(ink) .. (name or "...") .. "|r"
end
WFD:On("GET_ITEM_INFO_RECEIVED", function()
    if not waiting or not C_Timer then return end
    waiting = false
    C_Timer.After(0.3, function()
        local v = UI.ViewInstance and UI.ViewInstance("wardrobe")
        if v and v.Refresh then v:Refresh() end
    end)
end)

-- where a piece came from, in a sentence
function UI.GearOrigin(e)
    local s = e.src
    if s == "loot" then return e.who and format(L["Loot from %s."], e.who) or L["Loot."] end
    if s == "quest" then return format(L["Quest reward: %s."], e.what or "?") end
    if s == "ah" then
        local price = WFD:CoinWords(e.price or 0)
        return e.who and format(L["Bought at the auction house from %s for %s."], e.who, price)
            or format(L["Bought at the auction house for %s."], price)
    end
    if s == "vendor" then return e.who and format(L["Bought from %s."], e.who) or L["Bought from a vendor."] end
    if s == "made" then return L["Made by my own hands."] end
    return L["Where it came from is not known."]
end

local function since(e)
    if e.seen then return format(L["Worn by day %d at the latest, level %d."], e.day or 1, e.lvl or 1) end
    return format(L["Since day %d, level %d."], e.day or 1, e.lvl or 1)
end

local function makeSlot(parent, v, slot)
    local b = K.Box(parent, "inset", nil, "Button")
    b.slot = slot
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", 2, -2)
    b.icon:SetPoint("BOTTOMRIGHT", -2, 2)
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b:SetScript("OnEnter", function(s)
        K.TipOwner(s, "ANCHOR_RIGHT")
        if s.entry and pcall(GameTooltip.SetHyperlink, GameTooltip, s.entry.link) then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(since(s.entry), 0.9, 0.82, 0.6, true)
            GameTooltip:AddLine(UI.GearOrigin(s.entry), 0.9, 0.82, 0.6, true)
        else
            GameTooltip:SetText(slotLabel(s.slot), 1, 0.86, 0.5)
        end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnClick", function(s) v.slot = s.slot v:Refresh() end)
    return b
end

UI:RegisterView({
    key = "wardrobe",
    build = function(outer)
        local book, host = K.BookHost(outer)
        local v = { slot = 3 }
        local scroll = K.Scroll(host)
        scroll:SetAllPoints(host)
        local area = scroll.content

        -- the doll; it turns when dragged
        local doll = CreateFrame("DressUpModel", nil, area)
        doll.rot = 0.35
        doll:EnableMouse(true)
        doll:SetScript("OnMouseDown", function(s) s.x0 = GetCursorPosition() end)
        doll:SetScript("OnMouseUp", function(s) s.x0 = nil end)
        doll:SetScript("OnUpdate", function(s)
            if not s.x0 then return end
            local x = GetCursorPosition()
            s.rot = s.rot + (x - s.x0) * 0.012
            s.x0 = x
            pcall(s.SetRotation, s, s.rot)
        end)
        doll:SetScript("OnEnter", function(s) K.ShowTip(s, L["Wardrobe"], { L["Drag to turn."] }, "ANCHOR_TOP") end)
        doll:SetScript("OnLeave", function() GameTooltip:Hide() end)

        local slots = {}
        for _, list in ipairs({ LEFT, RIGHT, BOTTOM }) do
            for _, slot in ipairs(list) do slots[slot] = makeSlot(area, v, slot) end
        end
        v.slots, v.scroll = slots, scroll
        local when = K.Text(area, "small", "muted", "CENTER")
        local prev = K.Button(area, L["‹ earlier"], "ghost", function() v.step = max(1, (v.step or 1) - 1) v:Refresh() end)
        local nxt = K.Button(area, L["later ›"], "ghost", function() v.step = min(#v.steps, (v.step or 1) + 1) v:Refresh() end)
        local stepText = K.Text(area, "body", "ink", "CENTER")

        -- the right page
        local head = K.SectionHead(area, "")
        local name = K.Text(area, "display", "ink")
        name:SetJustifyH("LEFT")
        local story = K.Text(area, "body", "ink")
        story:SetJustifyH("LEFT")
        local beforeHead = K.SectionHead(area, L["Before this"])
        local rows = {}
        v.older = rows
        local none = K.Text(area, "body", "soft")
        none:SetJustifyH("LEFT")

        function v:Refresh()
            local ok, err = pcall(function()
                self.steps = WFD:WardrobeSteps()
                self.step = min(self.step or #self.steps, #self.steps)
                local st = self.steps[self.step]
                local worn = WFD:WornAt(not st.now and st.t or nil)
                -- today: a slot emptied since counts as empty
                if st.now and GetInventoryItemLink then
                    for slot in pairs(worn) do if not GetInventoryItemLink("player", slot) then worn[slot] = nil end end
                end
                self.worn = worn
                for slot, b in pairs(slots) do
                    local e = worn[slot]
                    b.entry = e
                    b.icon:SetTexture(e and (WFD:ItemIcon(e.link) or UI.Icon("loot")) or emptyIcon(slot))
                    b.icon:SetDesaturated(not e)
                    b.icon:SetAlpha(e and 1 or 0.45)
                    local fr = e and UI.TreasureFrame[min(5, quality(e))] or nil
                    b:SetSurface("inset", nil)
                    if fr then b:SetBackdropBorderColor(fr[1], fr[2], fr[3], 1) end
                    if slot == self.slot then b:SetBackdropBorderColor(UI.Tok("gold")) end
                end
                stepText:SetText(st.now and format(L["Today: level %d, day %d"], st.lvl or 1, st.day or 1)
                    or format(L["Level %d, day %d"], st.lvl or 1, st.day or 1))
                prev:SetShown(self.step > 1)
                nxt:SetShown(self.step < #self.steps)
                when:SetText(L["Drag the figure to turn it. A click on a slot tells its story."])
                -- the doll in the gear of the moment
                pcall(function()
                    doll:SetUnit("player")
                    if not st.now then
                        doll:Undress()
                        -- (the weapons last and each into its hand; the ranged one only where the hands are empty: it
                        -- took the place of the weapon worn, 0.5.3)
                        for slot, e in pairs(worn) do if slot < 16 or slot > 18 then doll:TryOn(e.link) end end
                        for _, slot in ipairs({ 16, 17 }) do
                            local e = worn[slot]
                            if e and not pcall(doll.TryOn, doll, e.link, SLOT_NAME[slot]) then doll:TryOn(e.link) end
                        end
                        if worn[18] and not worn[16] and not worn[17] then doll:TryOn(worn[18].link) end
                    end
                    doll:SetRotation(doll.rot)
                    if doll.SetPortraitZoom then doll:SetPortraitZoom(0) end
                end)
                -- the story of the slot
                local e = worn[self.slot]
                head:Set(slotLabel(self.slot))
                name:SetText(e and inked(e) or L["Empty"])
                story:SetText(e and (since(e) .. " " .. UI.GearOrigin(e)) or L["Nothing worn in this place yet."])
                local list = (WFD.C.wardrobe or {})[self.slot] or {}
                local older = {}
                for i = #list, 1, -1 do
                    local o = list[i]
                    if o ~= e and (not e or o.t < e.t) then older[#older + 1] = o end
                end
                for i, o in ipairs(older) do
                    local r = rows[i]
                    if not r then
                        r = { day = K.Text(area, "body", "rubric"), name = K.Text(area, "body", "ink"), src = K.Text(area, "small", "muted") }
                        r.name:SetJustifyH("LEFT")
                        r.src:SetJustifyH("LEFT")
                        rows[i] = r
                    end
                    r.day:SetText(format(L["Day %d"], o.day or 1))
                    r.name:SetText(inked(o))
                    r.src:SetText(UI.GearOrigin(o))
                    for _, fs in pairs(r) do fs:Show() end
                end
                for i = #older + 1, #rows do for _, fs in pairs(rows[i]) do fs:Hide() end end
                self.n = #older
                none:SetText(e and L["Nothing changed here yet: the first piece in this place."] or "")
                none:SetShown(e ~= nil and #older == 0)
            end)
            if not ok then WFD:Error("wardrobe", err) end
            self:Arrange()
        end

        function v:Arrange()
            local W = self.w or scroll:GetWidth() or 0
            if W <= 0 then return end
            local half = K.Sides(book, W, 0.45)
            local cw = min(half, W - half) - 40
            self.head = self.head or K.PageHead(area)
            local y = self.head:Place(20, 20, cw, UI.PartLabel("wardrobe"))
            -- left page: the steps, the doll between the two columns of slots, the weapons below
            local S = floor(34 * min(1.5, max(1, UI.FONT_SCALE or 1)) + 0.5)          -- (larger the doll would not fit its page)
            local G = 6
            when:SetWidth(cw)
            stepText:SetWidth(cw)
            stepText:ClearAllPoints()
            stepText:SetPoint("TOP", area, "TOPLEFT", 20 + cw / 2, -y)
            y = y + max(stepText:GetStringHeight(), 18) + 12
            -- (the slots as large as the leaf holds them: in a small book the weapons began a second leaf, 0.5.3)
            local steps = prev:IsShown() or nxt:IsShown()
            local H = scroll:GetHeight() or 0
            local below = 10 + (steps and prev:GetHeight() + 6 or 0) + when:GetStringHeight() + 8
            if H > 100 then S = max(22, min(S, floor((H - y - below + G) / #LEFT - G))) end
            local colH = #LEFT * (S + G) - G
            for i, slot in ipairs(LEFT) do
                local b = slots[slot]
                b:SetSize(S, S)
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", area, "TOPLEFT", 20, -(y + (i - 1) * (S + G)))
            end
            for i, slot in ipairs(RIGHT) do
                local b = slots[slot]
                b:SetSize(S, S)
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", area, "TOPLEFT", 20 + cw - S, -(y + (i - 1) * (S + G)))
            end
            doll:ClearAllPoints()
            doll:SetPoint("TOPLEFT", area, "TOPLEFT", 20 + S + 14, -y)
            doll:SetSize(max(60, cw - 2 * S - 28), colH - S - G)
            -- the weapons between the feet of the two columns, as in the character window
            local wy = y + colH - S
            local bw = #BOTTOM * (S + G) - G
            for i, slot in ipairs(BOTTOM) do
                local b = slots[slot]
                b:SetSize(S, S)
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", area, "TOPLEFT", 20 + (cw - bw) / 2 + (i - 1) * (S + G), -wy)
            end
            y = y + colH + 10
            -- earlier and later under the two columns (play test 9.12.: arrows alone were too small)
            prev:ClearAllPoints()
            prev:SetPoint("TOPLEFT", area, "TOPLEFT", 14, -y)
            nxt:ClearAllPoints()
            nxt:SetPoint("TOPRIGHT", area, "TOPLEFT", 26 + cw, -y)
            if steps then y = y + prev:GetHeight() + 6 end
            when:ClearAllPoints()
            when:SetPoint("TOP", area, "TOPLEFT", 20 + cw / 2, -y)
            local yl = y + when:GetStringHeight()
            -- right page
            local x = half + 20
            local yr = 20
            if not K.TwoPages() then cw = W - half - 40 end
            head:ClearAllPoints()
            head:SetPoint("TOPLEFT", area, "TOPLEFT", x, -yr)
            head:SetWidth(cw)
            yr = yr + 30
            name:SetWidth(cw)
            name:ClearAllPoints()
            name:SetPoint("TOPLEFT", area, "TOPLEFT", x, -yr)
            yr = yr + name:GetStringHeight() + 6
            story:SetWidth(cw)
            story:ClearAllPoints()
            story:SetPoint("TOPLEFT", area, "TOPLEFT", x, -yr)
            yr = yr + story:GetStringHeight() + 22
            beforeHead:ClearAllPoints()
            beforeHead:SetPoint("TOPLEFT", area, "TOPLEFT", x, -yr)
            beforeHead:SetWidth(cw)
            -- (an empty place has no before: no heading over nothing, rundgang 11.12.)
            local hasBefore = (self.n or 0) > 0 or none:IsShown()
            beforeHead:SetShown(hasBefore)
            if hasBefore then yr = yr + 28 end
            local dw = 70
            for i = 1, self.n or 0 do
                local r = rows[i]
                r.day:ClearAllPoints()
                r.day:SetPoint("TOPLEFT", area, "TOPLEFT", x, -yr)
                r.name:SetWidth(cw - dw)
                r.name:ClearAllPoints()
                r.name:SetPoint("TOPLEFT", area, "TOPLEFT", x + dw, -yr)
                local h = r.name:GetStringHeight() + 2
                r.src:SetWidth(cw - dw)
                r.src:ClearAllPoints()
                r.src:SetPoint("TOPLEFT", area, "TOPLEFT", x + dw, -(yr + h))
                yr = yr + h + r.src:GetStringHeight() + 10
            end
            none:SetWidth(cw)
            none:ClearAllPoints()
            none:SetPoint("TOPLEFT", area, "TOPLEFT", x, -yr)
            if none:IsShown() then yr = yr + none:GetStringHeight() + 10 end
            scroll:SetContentHeight(max(yl, yr) + 6)
        end
        function v:Show() self.step = nil self:Refresh() end
        function v:Layout(w, h) self.w = w - K.BOOK_W self:Arrange() end
        scroll.onResize = function(sf) v.w = sf:GetWidth() v:Arrange() end
        UI.OnRestyle(function() if host:IsVisible() then v:Refresh() end end)
        function v:Head()
            local g = UI.NAV_GROUP.hunt
            return L["Wardrobe"], L[g.label], UI.GroupRoute(g)
        end
        return v
    end,
})
