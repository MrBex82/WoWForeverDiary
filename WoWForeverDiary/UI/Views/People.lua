-- People and money on the travel desk: the companions and trading partners, the mounts, the reputation, and the
-- ledger as an account book - the purse, the savings goal, the purse over the days, the days in columns, where the
-- coins came from and went in one account, and the auction house.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local K = UI.Kit
local floor, ceil, max, min, format = math.floor, math.ceil, math.max, math.min, string.format

-- (labels are keys, translated when the view is built:
-- L["Regular customers"] L["Companions"] L["Trading partners"] L["Most together"] L["A to Z"] L["Met last"] L["First ridden"]
-- L["Most rides"] L["Highest standing"] L["Newest first"] L["All"])

local function readDay(day) local go = UI.DayGo(day) if go then go() end end

------------------------------------------------------------------------
-- Companions and trading partners
------------------------------------------------------------------------
UI.PART_VIEW.companions = "companions"

local function companionData(state)
    local C = WFD.C
    local list = {}
    -- the regular customers of the auction house (whoever bought from me at least twice)
    if state.chip == "regulars" then
        for _, r in ipairs(WFD:AuctionRegulars()) do
            if UI.ListMatches(state.q, r.name) then list[#list + 1] = { regular = true, name = r.name, r = r } end
        end
        if state.sort == "name" then table.sort(list, function(a, b) return a.name < b.name end)
        elseif state.sort == "new" then table.sort(list, function(a, b) return (a.r.last or 0) > (b.r.last or 0) end) end
        return { { items = list } }
    end
    if state.chip == "traders" then
        for name, t in pairs(C.traders or {}) do
            if UI.ListMatches(state.q, name) then list[#list + 1] = { trader = true, name = name, t = t } end
        end
        if state.sort == "name" then table.sort(list, function(a, b) return a.name < b.name end)
        else table.sort(list, function(a, b) return (a.t.count or 0) > (b.t.count or 0) end) end
        return { { items = list } }
    end
    for key, e in pairs(C.companions or {}) do
        if UI.ListMatches(state.q, WFD:FullName(e) or key, e.class, e.zone, WFD:CompanionNote(key)) then list[#list + 1] = { key = key, e = e } end
    end
    if state.sort == "name" then
        table.sort(list, function(a, b) return (WFD:FullName(a.e) or a.key) < (WFD:FullName(b.e) or b.key) end)
    elseif state.sort == "new" then
        table.sort(list, function(a, b) return (a.e.first or 0) > (b.e.first or 0) end)
    else
        table.sort(list, function(a, b)
            return ((a.e.kills or 0) + (a.e.groups or 0) * 10) > ((b.e.kills or 0) + (b.e.groups or 0) * 10)
        end)
    end
    return { { items = list } }
end

-- the report of a companion ("key") or a trading partner ("t:name")
local function companionReport(rp, key)
    local C = WFD.C
    local rname = type(key) == "string" and key:match("^r:(.+)$")
    if rname then
        local r
        for _, x in ipairs(WFD:AuctionRegulars()) do if x.name == rname then r = x end end
        if not r then return end
        rp:Kicker(L["Regular customers"])
        rp:Title(rname)
        rp:Tiles({ { r.n, L["Trades"] }, { UI.CoinIcons(r.sum, 12), L["Received"] } },
            L["{1} {1:purchase|purchases} from me, {2} for me in all."])
        rp:Head(L["Bought from me"], tostring(r.n))
        for i = 1, math.min(12, #r.list) do
            local e = r.list[i]
            rp:DayLink(e.day or WFD:DayIndex(e.t), e.t, ((e.n or 1) > 1 and (e.n .. " ") or "") .. (e.item or "?"))
        end
        if #r.list > 12 then rp:Text(format(L["%d more"], #r.list - 12), "muted", "small") end
        return
    end
    local tname = type(key) == "string" and key:match("^t:(.+)$")
    if tname then
        local t = C.traders and C.traders[tname]
        if not t then return end
        rp:Kicker(L["Trading partners"])
        rp:Title(tname)
        rp:Tiles({ { t.count or 0, L["Trades"] }, { UI.CoinIcons(t.got or 0, 12), L["Received"] }, { UI.CoinIcons(t.gave or 0, 12), L["Given"] } },
            L["{1} {1:trade|trades}, {2} received and {3} given."])
        if t.first then rp:DayLink(WFD:DayIndex(t.first), t.first, L["First trade"]) end
        if t.last and t.last ~= t.first then rp:DayLink(WFD:DayIndex(t.last), t.last, L["Last trade"]) end
        return
    end
    local e = C.companions and C.companions[key]
    if not e then return end
    rp:Kicker(e.class or L["Companions"])
    rp:Title(WFD:FullName(e) or key)
    local days = {}
    for d in pairs(e.days or {}) do if type(d) == "number" then days[#days + 1] = d end end
    table.sort(days)
    rp:Tiles({ { e.groups or 0, L["Grouped"] }, { WFD:Int(e.kills or 0), L["Kills"] }, { #days, L["Days"] } },
        L["In a group {1} {1:time|times}, {2} {2:kill|kills} on {3} {3:day|days} together."])
    if e.level then rp:Text(format(L["Level %d"], e.level), "soft", "body") end
    if e.zone then rp:Text(e.zone, "soft", "body") end
    local note = WFD:CompanionNote(key)
    if note then
        rp:Kicker(L["My own thoughts:"])
        rp:Paragraph(note, "soft", false, true)
    end
    rp:Button(note and L["edit note"] or L["+ note"], function()
        UI:Ask({ title = WFD:FullName(e) or key, text = L["My own thoughts:"], ok = L["Save"],
            input = { value = note or "", lines = 3, max = WFD.MAX_COMPANION_NOTE },
            onOk = function(text)
                WFD:SetCompanionNote(key, text)
                if UI.Search then UI.Search.Forget() end
                UI.SelectIn("companions", key)          -- (the open page is written anew)
            end })
    end, "ghost")
    rp:Head(L["Days together"], tostring(#days))
    for i = #days, max(1, #days - 11), -1 do rp:DayLink(days[i]) end
    if #days > 12 then rp:Text(format(L["%d more"], #days - 12), "muted", "small") end
end

UI.CollectionView({
    key = "companions", label = "Companions", group = "people",
    glance = { { sort = "new" } },
    chips = { { "group", "Companions" }, { "traders", "Trading partners" }, { "regulars", "Regular customers" } },
    sorts = { { "most", "Most together" }, { "name", "A to Z" }, { "new", "Met last" } },
    lead = function()
        local n = 0
        for _ in pairs(WFD.C.companions or {}) do n = n + 1 end
        if n == 0 then return nil end
        return WFD:Count("I have travelled with %d {companion|companions}.", n)
    end,
    summary = function()
        local C = WFD.C
        local n, kills, traders, got, gave = 0, 0, 0, 0, 0
        for _, e in pairs(C.companions or {}) do n = n + 1 kills = kills + (e.kills or 0) end
        for _, t in pairs(C.traders or {}) do
            traders = traders + 1
            got, gave = got + (t.got or 0), gave + (t.gave or 0)
        end
        local out = { { n, L["Fellow adventurers"] }, { WFD:Int(kills), L["Kills"], n = kills }, { traders, L["Trading partners"] } }
        out.say = L["{1} {1:fellow adventurer|fellow adventurers}, {2} {2:kill|kills} together and {3} {3:trading partner|trading partners}."]
        return out
    end,
    data = companionData,
    row = {
        h = 44,
        make = UI.ListRow,
        fill = function(row, item)
            local x = item.entry
            -- a crest of the class atlas shows a part of its texture: back to the whole icon first
            if row.coords then row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) row.coords = nil end
            if x.regular then
                local r = x.r
                row:Set({ icon = UI.IconPath({ "INV_Misc_Coin_02" }, "coin"), ring = { 0.86, 0.66, 0.22 },
                    name = x.name, sub = format(L["%dx bought from me"], r.n),
                    right = "+" .. UI.CoinIcons(r.sum, 11),
                    go = function() UI.SelectIn("companions", "r:" .. x.name) end })
                return
            end
            if x.trader then
                local t = x.t
                local money = {}
                if (t.got or 0) > 0 then money[#money + 1] = "+" .. UI.CoinIcons(t.got, 11) end
                if (t.gave or 0) > 0 then money[#money + 1] = "-" .. UI.CoinIcons(t.gave, 11) end
                row:Set({ icon = UI.IconPath({ "INV_Misc_Coin_02" }, "coin"), ring = { 0.86, 0.66, 0.22 },
                    name = x.name, sub = format(L["%dx traded"], t.count or 0),
                    right = money[1] or "-", right2 = money[2],
                    go = function() UI.SelectIn("companions", "t:" .. x.name) end })
                return
            end
            local e = x.e
            local col = UI.ClassColor(e.classFile)
            local path, coords = UI.ClassCrest(e.classFile)
            local days = 0
            for _ in pairs(e.days or {}) do days = days + 1 end
            -- the line under the name: the class and the day we met, short enough for the page; the place in the tooltip
            local bits, short = {}, {}
            if e.class then bits[#bits + 1] = e.class short[#short + 1] = e.class end
            if e.first then
                bits[#bits + 1] = format(L["first met %s"], date(WFD.loc.date, e.first))
                short[#short + 1] = format(L["since %s"], date(WFD.loc.dayMonth, e.first))
            end
            if e.zone then bits[#bits + 1] = e.zone end
            row:Set({ icon = path, ring = { col[1], col[2], col[3] }, name = WFD:FullName(e) or x.key,
                sub = table.concat(short, ", "),
                right = WFD:Count("%d kills together", e.kills or 0), right2 = WFD:Count("%d times grouped", e.groups or 0),
                go = function(button)
                    if button == "RightButton" and e.first then readDay(WFD:DayIndex(e.first)) return end
                    UI.SelectIn("companions", x.key)
                end,
                tip = function(r)
                    local lines = { table.concat(bits, ", "), WFD:Count("%d times grouped", e.groups or 0),
                        WFD:Count("%d kills together", e.kills or 0) }
                    local note = WFD:CompanionNote(x.key)
                    if note then lines[#lines + 1] = { note, 0.90, 0.84, 0.70 } end
                    lines[#lines + 1] = { L["Click: the report. Right-click: the day."], 0.5, 0.8, 1 }
                    K.ShowTip(r, WFD:FullName(e) or x.key, lines, "ANCHOR_RIGHT")
                end })
            if coords then row.icon:SetTexCoord(coords[1], coords[2], coords[3], coords[4]) end
            row.coords = coords ~= nil
        end,
    },
    detail = companionReport,
    keyOf = function(x) return x.regular and ("r:" .. x.name) or x.trader and ("t:" .. x.name) or x.key end,
    -- the right page while nobody is here yet: what will stand here and how it comes (it was left blank)
    waiting = function(rp, V)
        rp:Kicker(L["Companions"])
        if V.state and V.state.chip == "regulars" then
            rp:Title(L["No regular customers yet"])
            rp:Paragraph(L["Whoever buys my auctions more than once gets a line here: how often, what and for how much."])
        elseif V.state and V.state.chip == "traders" then
            rp:Title(L["Nobody has traded with me yet"])
            rp:Paragraph(L["Everyone I trade with gets a line here: how often we traded, the gold that changed hands and where it was last."])
            rp:Paragraph(L["The diary notes it by itself as soon as the trade window opens."])
        else
            rp:Title(L["Nobody has walked beside me yet"])
            rp:Paragraph(L["Everyone I group with gets a page here: the day we met, how often we went together and how many foes fell at our side."])
            rp:Paragraph(L["The diary notes it by itself as soon as someone joins my group."])
        end
        rp:Flourish()
    end,
    empty = function(state)
        if state.chip == "regulars" then
            if #WFD:AuctionRegulars() == 0 then return L["No regular customers yet"] end
        elseif state.chip == "traders" then
            if next(WFD.C.traders or {}) == nil then return L["No trades yet."] end
        elseif next(WFD.C.companions or {}) == nil then
            return L["I have not grouped with anyone yet."]
        end
        return L["Nothing matches this choice."]
    end,
})

------------------------------------------------------------------------
-- Mounts
------------------------------------------------------------------------
UI.PART_VIEW.stable = "stable"

UI.CollectionView({
    key = "stable", part = "stable", label = "Mounts", group = "people",
    glance = { { sort = "rides" } },
    sorts = { { "first", "First ridden" }, { "rides", "Most rides" }, { "name", "A to Z" } },
    lead = function()
        local n = #WFD:Mounts()
        if n == 0 then return nil end
        return WFD:Count("%d {mount has|mounts have} carried me so far.", n)
    end,
    summary = function()
        local list = WFD:Mounts()
        local rides = 0
        for _, m in ipairs(list) do rides = rides + (m.e.rides or 0) end
        local first
        for _, m in ipairs(list) do if not first or (m.e.first or 0) < (first.first or 0) then first = m.e end end
        local out = { { #list, L["Mounts"] }, { WFD:Int(rides), L["Rides"], n = rides },
            { first and format(L["Day %d"], first.day or 1) or "-", L["First ride"] } }
        out.say = L["{1} {1:mount|mounts}, {2} {2:ride|rides}, the first on {3}."]
        return out
    end,
    data = function(state)
        local list = {}
        for _, m in ipairs(WFD:Mounts()) do
            if UI.ListMatches(state.q, m.e.name, m.e.zone) then list[#list + 1] = m end
        end
        if state.sort == "rides" then
            table.sort(list, function(a, b) return (a.e.rides or 0) > (b.e.rides or 0) end)
        elseif state.sort == "name" then
            table.sort(list, function(a, b) return (a.e.name or "") < (b.e.name or "") end)
        else
            table.sort(list, function(a, b) return (a.e.first or 0) < (b.e.first or 0) end)
        end
        return { { items = list } }
    end,
    row = {
        h = 44,
        make = UI.ListRow,
        fill = function(row, item)
            local e = item.entry.e
            row:Set({ icon = e.icon or UI.Icon("mount"), ring = { 0.86, 0.62, 0.18 }, name = e.name or "?",
                sub = (e.zone and (e.zone .. ", ") or "") .. WFD:Count("%d rides", e.rides or 0),
                right = format(L["Day %d"], e.day or 1), right2 = e.first and date(WFD.loc.date, e.first) or nil,
                go = function(button)
                    if button == "RightButton" then readDay(e.day) return end
                    UI.SelectIn("stable", item.entry.id)
                end,
                tip = function(r)
                    K.ShowTip(r, e.name or "?", { format(L["First ridden on day %d"], e.day or 1),
                        { L["Click: the report. Right-click: the day."], 0.5, 0.8, 1 } }, "ANCHOR_RIGHT")
                end })
        end,
    },
    detail = function(rp, id)
        local e = WFD.C.mounts and WFD.C.mounts[id]
        if not e then return end
        rp:Kicker(L["Mounts"])
        rp:Title(e.name or "?")
        if e.icon then rp:Icons({ { e.icon } }) end
        -- (the first ride in the entry head, the number of rides named under it: D1, D3)
        rp:Kicker(L["First ride"], "soft")
        rp:EntryHead({ zone = e.zone, t = e.first, day = e.day, terms = { e.name } })
        rp:Text(WFD:Count("%d rides", e.rides or 0), "ink", "body")
        rp:OpenDay(e.day)
    end,
    keyOf = function(m) return m.id end,
    -- the right page while no mount was ridden yet: what will stand here and how it comes (it was left blank)
    waiting = function(rp)
        rp:Kicker(L["Mounts"])
        rp:Title(L["The stable is still empty"])
        rp:Paragraph(L["Every mount I ride gets a page here: the day and the place of the first ride and how often it carried me."])
        rp:Paragraph(L["The diary notices a ride by itself as soon as I sit in the saddle. Flights with the flight master do not count."])
        rp:Flourish()
    end,
    empty = function()
        if #WFD:Mounts() == 0 then return L["The first ride is still to come."] end
        return L["Nothing matches this choice."]
    end,
})

------------------------------------------------------------------------
-- Reputation
------------------------------------------------------------------------
UI.PART_VIEW.standing = "standing"

-- the steps seen so far, in order, each with its day
local function stepsText(e)
    local steps = {}
    for st = 1, 8 do
        local t = e.reached and e.reached[st]
        if t then steps[#steps + 1] = WFD:StandingName(st) .. " " .. format(L["Day %d"], WFD:DayIndex(t)) end
    end
    if #steps > 0 then return table.concat(steps, ", ") end
    local day = (WFD:DayIndex(e.first or time())) or e.day or 1
    -- (the standing stands on the right of the line already: only the day, where it has not changed; D8, it was cut
    -- off as "als Wohlwoll...")
    if (e.st0 or e.st) == e.st then return format(L["Since day %d"], day) end
    return format(L["Seen on day %d as %s"], day, WFD:StandingName(e.st0 or e.st))
end

-- the colour of a standing: red when hated, through yellow, to green and gold
local ST_COL = {
    { 0.80, 0.13, 0.13 }, { 0.80, 0.25, 0.10 }, { 0.75, 0.40, 0.10 }, { 0.85, 0.75, 0.25 },
    { 0.30, 0.70, 0.25 }, { 0.25, 0.75, 0.40 }, { 0.30, 0.70, 0.75 }, { 0.93, 0.73, 0.22 },
}

UI.CollectionView({
    key = "standing", part = "standing", label = "Reputation", group = "people",
    glance = { { sort = "new" } },
    sorts = { { "st", "Highest standing" }, { "name", "A to Z" }, { "new", "Newest first" } },
    lead = function()
        local n = #WFD:Factions()
        if n == 0 then return nil end
        return WFD:Count("%d {faction knows|factions know} my name.", n)
    end,
    summary = function()
        local list = WFD:Factions()
        local high = 0
        for _, f in ipairs(list) do if (f.e.st or 0) >= 7 then high = high + 1 end end
        -- (no "0 of them see me as Revered or better": the lead says how many there are; D10, 11.12.)
        if high == 0 then return {} end
        local out = { { #list, L["Reputation"] }, { high, WFD:StandingName(7) .. "+" } }
        out.say = format(L["{2} of them {2:sees|see} me as %s or better."], WFD:StandingName(7))
        return out
    end,
    data = function(state)
        local list = {}
        for _, f in ipairs(WFD:Factions()) do
            if UI.ListMatches(state.q, f.name) then list[#list + 1] = f end
        end
        if state.sort == "name" then
            table.sort(list, function(a, b) return a.name < b.name end)
        elseif state.sort == "new" then
            local function last(e)
                local t = e.first or 0
                for _, x in pairs(e.reached or {}) do if x > t then t = x end end
                return t
            end
            table.sort(list, function(a, b) return last(a.e) > last(b.e) end)
        end
        return { { items = list } }
    end,
    row = {
        h = 44,
        make = UI.ListRow,
        fill = function(row, item)
            local f = item.entry
            local col = ST_COL[f.e.st or 4] or ST_COL[4]
            -- (under the name how far it is to the next standing, where the points are known: "noch 1200 bis
            -- Respektvoll"; the steps with their days then in the tip and the report)
            local togo = WFD:RepToGo(f.e)
            row:Set({ icon = UI.Icon("banner"), ring = col, name = f.name, sub = togo or stepsText(f.e),
                right = WFD:StandingName(f.e.st),
                go = function() UI.SelectIn("standing", f.name) end,
                tip = function(r)
                    local lines = { WFD:StandingName(f.e.st) }
                    if togo then lines[#lines + 1] = togo end
                    lines[#lines + 1] = stepsText(f.e)
                    K.ShowTip(r, f.name, lines, "ANCHOR_RIGHT")
                end })
        end,
    },
    -- the report of a faction: every step reached, each leading to its day
    detail = function(rp, name)
        local e = WFD.C.rep and WFD.C.rep[name]
        if not e then return end
        rp:Kicker(L["Reputation"])
        rp:Title(name)
        local col = ST_COL[e.st or 4] or ST_COL[4]
        rp:Text("|cff" .. UI.Hex(col) .. WFD:StandingName(e.st) .. "|r", "ink", "strong")
        local togo = WFD:RepToGo(e)
        if togo then rp:Text(togo, "soft", "small", 6) end
        rp:Head(L["Steps"])
        local any = false
        for st = 1, 8 do
            local t = e.reached and e.reached[st]
            if t then
                any = true
                rp:DayLink(WFD:DayIndex(t), t, WFD:StandingName(st))
            end
        end
        if not any then
            local t = e.first
            rp:DayLink(t and WFD:DayIndex(t) or e.day, t, WFD:StandingName(e.st0 or e.st))
        end
    end,
    keyOf = function(f) return f.name end,
    empty = function()
        if #WFD:Factions() == 0 then return { icon = UI.Icon("banner"), title = L["Nothing here yet."], hint = L["A faction is noted as soon as my standing with it changes, and its steps appear here."] } end
        return L["Nothing matches this choice."]
    end,
})

------------------------------------------------------------------------
-- The ledger: an account book
------------------------------------------------------------------------
UI.PART_VIEW.ledger = "ledger"
UI.VIEW_PLACE.ledger = { "people", "ledger" }
UI.PART_LABEL.ledger = "Ledger"

local PAD = 16
local DAYS_SHOWN = 14

local function signed(v) return (v < 0 and "-" or "+") .. UI.CoinIcons(v, 12) end
local function money(v) return (v < 0 and "-" or "") .. UI.CoinIcons(v, 12) end

-- every day with its income, expenses and the purse after it
local function ledgerDays()
    local C = WFD.C
    local days, saldo = {}, 0
    for day = 1, WFD:NumDays() do
        local d = C.days[day]
        if d then
            local inc, sp = WFD:Sum(d.income), WFD:Sum(d.spend)
            saldo = saldo + inc - sp
            days[#days + 1] = { day = day, inc = inc, sp = sp, saldo = saldo }
        end
    end
    return days
end

local function card(parent, title)
    local c = CreateFrame("Frame", nil, parent)
    c.head = K.SectionHead(c, title)
    c.head:SetPoint("TOPLEFT", PAD, -PAD)
    c.head:SetPoint("RIGHT", c, "RIGHT", -PAD, 0)
    return c
end

-- the purse over the days: a soft area under a line, gold while there is money, red below zero
local function makeChart(parent)
    local f = CreateFrame("Frame", nil, parent)
    f.bg = K.Fill(f, "inset", "BACKGROUND", 1)
    f.bg:SetAllPoints()
    f.tex, f.lines, f.hots, f.texts = {}, {}, {}, {}
    local function take(list, make, i) return UI.Take(list, i, make) end
    local function tex(i) return take(f.tex, function() local t = f:CreateTexture(nil, "ARTWORK", nil, 1) t:SetTexture(UI.WHITE) return t end, i) end
    local function line(i)
        if not f.CreateLine then return nil end
        return take(f.lines, function() return f:CreateLine(nil, "ARTWORK", nil, 3) end, i)
    end
    local function text(i) return take(f.texts, function() return K.Text(f, "small", "muted") end, i) end
    local function hot(i)
        return take(f.hots, function()
            local b = CreateFrame("Button", nil, f)
            b.hl = b:CreateTexture(nil, "OVERLAY")
            b.hl:SetTexture(UI.WHITE)
            b.hl:SetAllPoints()
            b.hl:SetVertexColor(1, 1, 1, 0.06)
            b.hl:Hide()
            b:SetScript("OnEnter", function(s)
                s.hl:Show()
                K.ShowTip(s, s.title, s.lines, "ANCHOR_TOP")
            end)
            b:SetScript("OnLeave", function(s) s.hl:Hide() GameTooltip:Hide() end)
            b:SetScript("OnClick", function(s) readDay(s.day) end)
            return b
        end, i)
    end

    function f:Draw(days, w, h)
        self:SetSize(w, h)
        -- the gold and the red of the style: they read on dark leather and on light parchment alike
        local gr, gg, gb = UI.Tok("gold")
        local rr, rg, rb = UI.Tok("neg")
        local GOLD_C, RED_C = { gr, gg, gb }, { rr, rg, rb }
        local nt, nl, nh, nx = 0, 0, 0, 0
        local n = #days
        if n > 0 then
            local step = math.ceil(n / 80)
            local pts = {}
            for i = 1, n, step do pts[#pts + 1] = days[i] end
            if pts[#pts] ~= days[n] then pts[#pts + 1] = days[n] end
            local np = #pts
            local hi, lo = 0, 0
            for _, r in ipairs(pts) do hi, lo = max(hi, r.saldo), min(lo, r.saldo) end
            local span = max(1, hi - lo)
            local top, bottom = hi + span * 0.15, lo - (lo < 0 and span * 0.12 or 0)
            local range = max(1, top - bottom)
            local PL, PR, PT, PB = 10, 14, 22, 22
            local iw, ih = w - PL - PR, h - PT - PB
            local function py(v) return -(PT + ih * (top - v) / range) end
            local function px(i) return np == 1 and (PL + iw / 2) or (PL + (i - 1) / (np - 1) * iw) end
            local zeroY = py(0)
            local function valueAt(sx)
                if np == 1 then return pts[1].saldo end
                local fr = sx / iw * (np - 1)
                -- the last point has no next one: at the right edge the step before it is read to its end
                local i = min(np - 2, floor(fr))
                return pts[i + 1].saldo + (pts[i + 2].saldo - pts[i + 1].saldo) * (fr - i)
            end
            -- the area in thin slices
            local SW = 3
            for sx = 0, iw - 1, SW do
                local v = valueAt(min(iw, sx + SW / 2))
                local hgt = math.abs(py(v) - zeroY)
                if hgt >= 1 then
                    nt = nt + 1
                    local t = tex(nt)
                    local col = v >= 0 and GOLD_C or RED_C
                    t:ClearAllPoints()
                    if v >= 0 then
                        t:SetPoint("BOTTOMLEFT", self, "TOPLEFT", PL + sx, zeroY)
                        UI.Gradient(t, "VERTICAL", { col[1], col[2], col[3], 0.04 }, { col[1], col[2], col[3], 0.32 })
                    else
                        t:SetPoint("TOPLEFT", self, "TOPLEFT", PL + sx, zeroY)
                        UI.Gradient(t, "VERTICAL", { col[1], col[2], col[3], 0.32 }, { col[1], col[2], col[3], 0.04 })
                    end
                    t:SetSize(min(SW, iw - sx), hgt)
                end
            end
            -- zero
            nt = nt + 1
            local z = tex(nt)
            UI.Gradient(z, "HORIZONTAL", { 0.6, 0.5, 0.4, 0.5 }, { 0.6, 0.5, 0.4, 0.5 })
            z:ClearAllPoints()
            z:SetPoint("TOPLEFT", self, "TOPLEFT", PL, zeroY)
            z:SetSize(iw, 1)
            -- the line, and a dot on the last day
            for i = 2, np do
                local a, b = pts[i - 1].saldo, pts[i].saldo
                local col = (a >= 0 and b >= 0) and GOLD_C or RED_C
                for _, k in ipairs({ { 0.18, 7 }, { 1, 2 } }) do
                    nl = nl + 1
                    local l = line(nl)
                    if l then
                        l:SetColorTexture(col[1], col[2], col[3], k[1])
                        l:SetThickness(k[2])
                        l:SetStartPoint("TOPLEFT", self, px(i - 1), py(a))
                        l:SetEndPoint("TOPLEFT", self, px(i), py(b))
                    end
                end
            end
            -- hover: the day and its purse; a click reads the day
            for i, r in ipairs(pts) do
                nh = nh + 1
                local b = hot(nh)
                local x0 = (i == 1) and PL or (px(i - 1) + px(i)) / 2
                local x1 = (i == np) and (PL + iw) or (px(i) + px(i + 1)) / 2
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", self, "TOPLEFT", x0, 0)
                b:SetSize(max(2, x1 - x0), h)
                b.day = r.day
                b.title = format(L["Day %d"], r.day) .. ", " .. WFD:DateStr(r.day)
                b.lines = { L["Balance"] .. ": " .. money(r.saldo), L["Click to read this day."] }
            end
            -- the highest purse, and the days at the foot
            nx = nx + 1
            local hiT = text(nx)
            hiT:SetText(UI.CoinIcons(hi, 10))
            hiT:ClearAllPoints()
            hiT:SetPoint("TOPLEFT", self, "TOPLEFT", PL, -4)
            local last = pts[np]
            nx = nx + 1
            local lv = text(nx)
            K.Recolor(lv, last.saldo < 0 and "neg" or "ink", "strong")
            lv:SetText(money(last.saldo))
            lv:ClearAllPoints()
            lv:SetPoint("TOPRIGHT", self, "TOPRIGHT", -PR, -4)
            for k, i in ipairs({ 1, np }) do
                if k == 1 or np > 1 then
                    nx = nx + 1
                    local t = text(nx)
                    K.Recolor(t, "muted", "small")
                    t:SetText(format(L["Day %d"], pts[i].day))
                    t:ClearAllPoints()
                    t:SetPoint(k == 1 and "BOTTOMLEFT" or "BOTTOMRIGHT", self, k == 1 and "BOTTOMLEFT" or "BOTTOMRIGHT", k == 1 and PL or -PR, 4)
                end
            end
        end
        UI.HideRest(self.tex, nt)
        UI.HideRest(self.lines, nl)
        UI.HideRest(self.hots, nh)
        UI.HideRest(self.texts, nx)
    end
    return f
end

-- one day: a diamond (green: profit, red: loss), the day, its income, expenses and the purse after it
local function makeDayRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r.hl = K.Fill(r, "hover", "BACKGROUND", 1)
    r.hl:SetAllPoints()
    r.hl:Hide()
    r.dia = UI.Diamond(r, 7, { 1, 1, 1, 1 }, "ARTWORK", 1)
    r.dia:SetPoint("LEFT", 4, 0)
    r.day = K.Text(r, "body", "ink")
    r.day:SetPoint("LEFT", 16, 0)
    r.date = K.Text(r, "small", "muted")
    r.date:SetPoint("LEFT", r.day, "RIGHT", 6, 0)
    r.cols = {}
    for i = 1, 3 do r.cols[i] = K.Text(r, i == 3 and "strong" or "small", "ink", "RIGHT") end
    r:SetScript("OnEnter", function(s)
        s.hl:Show()
        K.ShowTip(s, s.title, s.lines, "ANCHOR_RIGHT")
    end)
    r:SetScript("OnLeave", function(s) s.hl:Hide() GameTooltip:Hide() end)
    r:SetScript("OnClick", function(s) readDay(s.dayIndex) end)
    return r
end

UI:RegisterView({
    key = "ledger",
    build = function(outer)
        -- the open book: the purse on the left page, the money that came and went on the right one
        local book, host = K.BookHost(outer)
        local v = { all = false }
        local scroll = K.Scroll(host)
        scroll:SetAllPoints(host)
        local area = scroll.content

        -- the ledger is set like an account book (10.12.2026): sums stand right-aligned in columns, ruled in the ink of
        -- the rubrics, the totals ruled twice; one big figure (what is in the purse) and no sums inside sentences
        local function rulePool(parent, key, alpha)
            local pool = { n = 0 }
            function pool:Begin() self.n = 0 end
            function pool:Put(x, y, w, h)
                self.n = self.n + 1
                local t = self[self.n]
                if not t then
                    t = K.Fill(parent, key, "ARTWORK", 2)
                    t:SetAlpha(alpha)
                    self[self.n] = t
                end
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
                t:SetSize(max(1, w), max(1, h or 1))
                t:Show()
            end
            function pool:End() for i = self.n + 1, #self do self[i]:Hide() end end
            return pool
        end
        local TOP = 4          -- (the purse, its line and the days stand under the head of the page, without one of their own)

        -- the purse: what is in it now, the mean of a day and the savings goal beside it
        local purse = CreateFrame("Frame", nil, area)
        purse.label = K.Text(purse, "small", "muted")
        purse.big = K.Text(purse, "title", "ink")
        purse.avg = K.Text(purse, "small", "soft", "RIGHT")
        purse.goal = K.Text(purse, "small", "soft", "RIGHT")
        purse.setGoal = K.Button(purse, L["Set a savings goal"], "ghost", function()
            local have = WFD.C.goldGoal
            UI:Ask({
                title = L["Savings goal in gold (0 removes it):"], ok = OKAY or "OK",
                input = { value = have and tostring(floor(have / 10000)) or "", numeric = true, max = 6 },
                onOk = function(text)
                    local n = tonumber(text) or 0
                    WFD.C.goldGoal = n > 0 and n * 10000 or nil
                    v:Refresh()
                end,
            })
        end)
        function purse:Fill(days)
            local last = days[#days]
            local bal = last and last.saldo or 0
            local have = (not WFD.demo and GetMoney) and GetMoney() or max(0, bal)
            self.label:SetText(format(L["In the purse on day %d"], WFD:DayIndex()))
            self.big:SetText(UI.CoinIcons(have, 13))
            local mean = #days > 0 and bal / #days or 0
            self.avg:SetText(format(L["%s a day on average"], signed(mean)))
            K.Recolor(self.avg, mean < 0 and "neg" or "soft")
            local goal = WFD.C.goldGoal
            self.hasGoal = goal and goal > 0
            self.goal:SetShown(self.hasGoal and true or false)
            if self.hasGoal then
                local done = have >= goal
                self.goal:SetText(done and format(L["Savings goal of %s reached"], UI.CoinIcons(goal, 11))
                    or format(L["Savings goal %s: %d %%"], UI.CoinIcons(goal, 11), floor(have * 100 / goal)))
                K.Recolor(self.goal, done and "pos" or "soft")
                self.setGoal:SetLabel(L["Change the goal"])
            else
                self.setGoal:SetLabel(L["Set a savings goal"])
            end
        end
        function purse:Measure(w)
            self:SetWidth(w)
            local y = TOP
            local inner = w - 2 * PAD
            self.label:ClearAllPoints()
            self.label:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
            self.big:ClearAllPoints()
            self.big:SetPoint("TOPLEFT", self.label, "BOTTOMLEFT", 0, -3)
            local left = max(self.label:GetStringWidth(), self.big:GetStringWidth())
            local rightW = max(80, inner - left - 16)
            self.avg:SetWidth(rightW)
            self.goal:SetWidth(rightW)
            self.avg:ClearAllPoints()
            self.avg:SetPoint("TOPRIGHT", self, "TOPLEFT", PAD + inner, -(y + 2))
            local ry = y + 2 + self.avg:GetStringHeight() + 4
            if self.hasGoal then
                self.goal:ClearAllPoints()
                self.goal:SetPoint("TOPRIGHT", self, "TOPLEFT", PAD + inner, -ry)
                ry = ry + self.goal:GetStringHeight() + 2
            end
            self.setGoal:ClearAllPoints()
            self.setGoal:SetPoint("TOPRIGHT", self, "TOPLEFT", PAD + inner + 6, -ry)
            ry = ry + self.setGoal:GetHeight()
            local ly = y + self.label:GetStringHeight() + 3 + self.big:GetStringHeight()
            return max(ly, ry) + 10
        end

        -- the purse over the days
        local chart = CreateFrame("Frame", nil, area)
        chart.chart = makeChart(chart)
        chart.none = K.Text(chart, "body", "soft")
        chart.none:SetText(L["Every coin I earn or spend is drawn here, day by day."])
        function chart:Fill(days) self.days = days end
        function chart:Measure(w)
            self:SetWidth(w)
            local y = TOP
            local h = max(110, min(150, floor(w * 0.3)))
            self.chart:ClearAllPoints()
            self.chart:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
            self.chart:Draw(self.days or {}, w - 2 * PAD, h)
            self.none:SetShown(#(self.days or {}) == 0)
            self.none:ClearAllPoints()
            self.none:SetPoint("CENTER", self.chart, "CENTER")
            return y + h + 8
        end

        -- the days as lines of the book: newest first, as many as the page holds (all on request)
        local dayCard = CreateFrame("Frame", nil, area)
        dayCard.rows = {}
        dayCard.rubric = rulePool(dayCard, "rubric", 0.6)
        -- the lines stand in a scroll area of their own: with all days shown it scrolls on the page instead of the
        -- book leafing on (wish 10.12.)
        dayCard.list = K.Scroll(dayCard, true)
        dayCard.thin = rulePool(dayCard.list.content, "line", 0.5)
        dayCard.colHeads = {}
        for i, key in ipairs({ "Day", "Income", "Expenses", "Balance" }) do
            dayCard.colHeads[i] = K.Text(dayCard, "small", "muted", i == 1 and "LEFT" or "RIGHT")
            dayCard.colHeads[i]:SetText(L[key])
        end
        dayCard.hint = K.Text(dayCard, "small", "muted")
        dayCard.hint:SetText(L["A click on a line opens the day."])
        dayCard.more = K.Button(dayCard, "", "ghost", function()
            v.all = not v.all
            v:Refresh()
        end)
        function dayCard:Fill(days)
            local best, worst
            for _, r in ipairs(days) do
                local n = r.inc - r.sp
                if not best or n > best.n then best = { n = n, day = r.day } end
                if not worst or n < worst.n then worst = { n = n, day = r.day } end
            end
            if best and worst and best.day == worst.day then worst = nil end
            local shown = v.all and #days or min(DAYS_SHOWN, #days)
            local C = WFD.C
            for i = 1, shown do
                local d = days[#days - i + 1]
                local r = self.rows[i] or makeDayRow(self.list.content)
                self.rows[i] = r
                r.dia:Hide()
                r.mark = r.mark or K.Text(r, "small", "muted")
                local isBest, isWorst = best and best.day == d.day, worst and worst.day == d.day
                r.mark:SetText(isBest and L["best"] or (isWorst and L["worst"]) or "")
                K.Recolor(r.mark, isBest and "pos" or "neg", "small")
                r.day:SetText(tostring(d.day))
                r.date:Hide()
                r.cols[1]:SetText(d.inc > 0 and ("+" .. UI.CoinIcons(d.inc, 11)) or "")
                K.Recolor(r.cols[1], "pos", "small")
                r.cols[2]:SetText(d.sp > 0 and ("-" .. UI.CoinIcons(d.sp, 11)) or "")
                K.Recolor(r.cols[2], "neg", "small")
                r.cols[3]:SetText(money(d.saldo))
                K.Recolor(r.cols[3], d.saldo < 0 and "neg" or "ink", "small")
                -- the tooltip: the money of the day by category
                local day = C.days[d.day]
                local lines = {}
                for _, cat in ipairs(WFD.moneyCats or {}) do
                    local a, b = day and day.income[cat], day and day.spend[cat]
                    if a and a > 0 then lines[#lines + 1] = "+" .. UI.CoinIcons(a, 11) .. "  " .. WFD:CatName(cat) end
                    if b and b > 0 then lines[#lines + 1] = "-" .. UI.CoinIcons(b, 11) .. "  " .. WFD:CatName(cat) end
                end
                lines[#lines + 1] = L["Click to read this day."]
                r.title = format(L["Day %d"], d.day) .. ", " .. WFD:DateStr(d.day)
                r.lines, r.dayIndex = lines, d.day
                r:Show()
            end
            UI.HideRest(self.rows, shown)
            self.n = shown
            self.total = #days
            self.more:SetLabel(v.all and L["Show fewer"] or format(L["Show all %d days"], #days))
        end
        -- room: the height left on the page (nil: no limit)
        function dayCard:Measure(w, room)
            self:SetWidth(w)
            local y = TOP
            local inner = w - 2 * PAD
            local rh = floor(24 * max(1, UI.FONT_SCALE or 1) + 0.5)
            self.rubric:Begin()
            self.thin:Begin()
            local any = (self.n or 0) > 0
            -- as many lines as the page holds below the heads, with the foot line; all of them scroll in that room
            local fit = self.n or 0
            if room then fit = min(fit, max(3, floor((room - y - 22 - 34) / rh))) end
            local scrolls = v.all and (self.n or 0) > fit
            local iw = inner - (scrolls and 10 or 0)          -- (room for the scroll bar)
            -- the columns: the day and its mark on the left, three sums on the right, each as wide as its widest sum
            local cws = {}
            for k = 1, 3 do
                local cw = self.colHeads[k + 1]:GetStringWidth()
                for i = 1, self.n or 0 do cw = max(cw, self.rows[i].cols[k]:GetStringWidth()) end
                cws[k] = ceil(cw) + 14
            end
            local headH = 19
            local rights = { iw - cws[3] - cws[2], iw - cws[3], iw }
            for i, hd in ipairs(self.colHeads) do
                hd:SetShown(any)
                hd:ClearAllPoints()
                if i == 1 then
                    hd:SetPoint("TOPLEFT", self, "TOPLEFT", PAD + 2, -y)
                else
                    hd:SetPoint("TOPRIGHT", self, "TOPLEFT", PAD + rights[i - 1] - 6, -y)
                end
            end
            if any then
                local hh = max(18, ceil(self.colHeads[1]:GetStringHeight()) + 2)
                headH = hh + 1
                y = y + hh
                self.rubric:Put(PAD, y, inner, 1)
                y = y + 1
            end
            local top = y
            local list = self.list
            list:ClearAllPoints()
            list:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -top)
            list:SetSize(inner, max(1, fit * rh))
            local ly = 0
            for i = 1, self.n or 0 do
                local r = self.rows[i]
                if i > fit and not v.all then
                    r:Hide()
                else
                    r:Show()
                    r:ClearAllPoints()
                    r:SetPoint("TOPLEFT", list.content, "TOPLEFT", 0, -ly)
                    r:SetSize(iw, rh)
                    r.day:ClearAllPoints()
                    r.day:SetPoint("LEFT", 2, 0)
                    r.mark:ClearAllPoints()
                    local mx = max(40, ceil(r.day:GetStringWidth()) + 10)
                    r.mark:SetPoint("LEFT", r, "LEFT", mx, 0)
                    r.mark:SetShown(mx + r.mark:GetStringWidth() + 6 <= rights[1] - cws[1])
                    for k, t in ipairs(r.cols) do
                        t:ClearAllPoints()
                        t:SetPoint("RIGHT", r, "LEFT", rights[k] - 6, 0)
                    end
                    ly = ly + rh
                    self.thin:Put(0, ly - 1, iw, 1)
                end
            end
            list:SetContentHeight(ly)
            if not scrolls then list:ScrollTo(0) end
            y = top + fit * rh
            -- the column rules run from the heads to the last line
            if any then
                for k = 1, 3 do self.rubric:Put(PAD + rights[k] - cws[k], top - headH, 1, y - top + headH) end
            end
            self.rubric:End()
            self.thin:End()
            y = y + 6
            -- the button on the right, the hint in the room left of it (it ran under the button, play test 10.12.)
            self.more:SetShown((self.total or 0) > fit or v.all)
            self.more:ClearAllPoints()
            self.more:SetPoint("TOPRIGHT", self, "TOPLEFT", PAD + inner + 6, -y)
            local bw = self.more:IsShown() and (self.more:GetWidth() or 120) + 6 or 0
            self.hint:SetShown(any)
            self.hint:SetWidth(max(60, inner - bw - 8))
            self.hint:ClearAllPoints()
            self.hint:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -(y + 5))
            local hh = any and (self.hint:GetStringHeight() + 10) or 0
            return y + max(self.more:IsShown() and self.more:GetHeight() or 0, hh, 20) + 6
        end

        -- where the money came from and went to: one account in two columns, the sums ruled twice
        local acct = card(area, L["Where from and where to"])
        acct.rubric = rulePool(acct, "rubric", 0.6)
        acct.thin = rulePool(acct, "line", 0.5)
        acct.cols = {}
        for i, spec in ipairs({ { "Came from", "income", "pos" }, { "Went to", "spend", "neg" } }) do
            local col = { which = spec[2], key = spec[3], rows = {} }
            col.title = K.Text(acct, "small", "muted")
            col.title:SetText(L[spec[1]])
            col.sumName = K.Text(acct, "small", spec[3])
            col.sumName:SetText(L["Sum"])
            col.sum = K.Text(acct, "small", spec[3], "RIGHT")
            acct.cols[i] = col
        end
        acct.none = K.Text(acct, "body", "muted")
        acct.none:SetText(L["Nothing here yet."])
        acct.net = K.Text(acct, "small", "soft", "RIGHT")
        function acct:Fill()
            local nets = 0
            for i, col in ipairs(self.cols) do
                local sums, total = {}, 0
                for _, day in pairs(WFD.C.days or {}) do
                    for cat, val in pairs(day[col.which] or {}) do sums[cat] = (sums[cat] or 0) + val end
                end
                local list = {}
                for _, cat in ipairs(WFD.moneyCats or {}) do
                    local val = sums[cat]
                    if val and val > 0 then list[#list + 1] = { cat = cat, v = val } total = total + val end
                end
                table.sort(list, function(a, b) return a.v > b.v end)
                for j, e in ipairs(list) do
                    local r = col.rows[j]
                    if not r then
                        r = { name = K.Text(self, "small", "ink"), pct = K.Text(self, "small", "muted"), value = K.Text(self, "small", "ink", "RIGHT") }
                        r.name:SetWordWrap(false)
                        col.rows[j] = r
                    end
                    r.name:SetText(WFD:CatName(e.cat))
                    local p = e.v * 100 / max(1, total)
                    r.pct:SetText(p < 1 and "<1 %" or (floor(p + 0.5) .. " %"))
                    r.value:SetText(UI.CoinIcons(e.v, 11))
                end
                for j = #list + 1, #col.rows do for _, fs in pairs(col.rows[j]) do fs:Hide() end end
                col.n = #list
                col.total = total
                col.sum:SetText(UI.CoinIcons(total, 11))
                nets = nets + (i == 1 and total or -total)
            end
            self.empty = self.cols[1].n + self.cols[2].n == 0
            self.net:SetText(format(L["Bottom line: %s"], signed(nets)))
            K.Recolor(self.net, nets < 0 and "neg" or "soft")
        end
        function acct:Measure(w)
            self:SetWidth(w)
            local y = PAD + 18 + 12
            local inner = w - 2 * PAD
            self.rubric:Begin()
            self.thin:Begin()
            self.none:SetShown(self.empty)
            self.net:SetShown(not self.empty)
            if self.empty then
                self.none:ClearAllPoints()
                self.none:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
                for _, col in ipairs(self.cols) do
                    col.title:Hide() col.sum:Hide() col.sumName:Hide()
                end
                self.rubric:End()
                self.thin:End()
                return y + 20 + PAD
            end
           local GUT = 14
            local rh = floor(22 * max(1, UI.FONT_SCALE or 1) + 0.5)
            -- side by side where every name fits beside its sum, else one under the other over the whole width (in
            -- big writing "Questbelohnungen" was cut, layoutcheck 10.12.)
            local cw = (inner - 2 * GUT) / 2
            local wide = true
            for _, col in ipairs(self.cols) do
                for j = 1, col.n do
                    local r = col.rows[j]
                    r.name:SetWidth(0)
                    local nw = (r.name.GetUnboundedStringWidth and r.name:GetUnboundedStringWidth()) or r.name:GetStringWidth()
                    if nw + 8 + r.value:GetStringWidth() > cw then wide = false end
                end
            end
            if not wide then cw = inner end
            local rows = max(self.cols[1].n, self.cols[2].n)
            local top = y
            for i, col in ipairs(self.cols) do
                local x = wide and PAD + (i - 1) * (cw + 2 * GUT) or PAD
                if not wide and i > 1 then y = y + 12 end
                local y0 = wide and top or y
                col.title:Show()
                col.title:ClearAllPoints()
                col.title:SetPoint("TOPLEFT", self, "TOPLEFT", x, -y0)
                local ry = y0 + 18
                self.rubric:Put(x, ry, cw, 1)
                ry = ry + 1
                for j = 1, col.n do
                    local r = col.rows[j]
                    for _, fs in pairs(r) do fs:Show() end
                    r.value:ClearAllPoints()
                    r.value:SetPoint("RIGHT", self, "TOPLEFT", x + cw, -(ry + rh / 2))
                    local vw = r.value:GetStringWidth()
                    -- the share only where the whole name fits beside it (names were cut short, play test 10.12.)
                    local pw = r.pct:GetStringWidth()
                    r.name:SetWidth(0)
                    local nw = (r.name.GetUnboundedStringWidth and r.name:GetUnboundedStringWidth()) or r.name:GetStringWidth()
                    local withPct = nw + 5 + pw + 8 + vw <= cw
                    r.pct:SetShown(withPct)
                    r.name:SetWidth(max(30, min(ceil(nw) + 2, cw - vw - 8)))
                    r.name:ClearAllPoints()
                    r.name:SetPoint("LEFT", self, "TOPLEFT", x, -(ry + rh / 2))
                    r.pct:ClearAllPoints()
                    r.pct:SetPoint("LEFT", r.name, "LEFT", min(r.name:GetStringWidth(), r.name:GetWidth()) + 5, 0)
                    ry = ry + rh
                    self.thin:Put(x, ry - 1, cw, 1)
                end
                -- side by side the sum stands at the same height in both columns, ruled twice below
                ry = (wide and y0 + 19 + rows * rh or ry) + 4
                col.sumName:Show()
                col.sum:Show()
                col.sumName:ClearAllPoints()
                col.sumName:SetPoint("LEFT", self, "TOPLEFT", x, -(ry + rh / 2))
                col.sum:ClearAllPoints()
                col.sum:SetPoint("RIGHT", self, "TOPLEFT", x + cw, -(ry + rh / 2))
                self.rubric:Put(x, ry + rh, cw, 1)
                self.rubric:Put(x, ry + rh + 3, cw, 1)
                if not wide then y = ry + rh + 3 end
            end
            -- the red line between the columns
            if wide then self.rubric:Put(PAD + cw + GUT, top, 1, 19 + rows * rh + 4 + rh + 4) end
            self.rubric:End()
            self.thin:End()
            y = wide and (top + 19 + rows * rh + 4 + rh + 10) or (y + 7)
            self.net:SetWidth(inner)
            self.net:ClearAllPoints()
            self.net:SetPoint("TOPRIGHT", self, "TOPLEFT", PAD + inner, -y)
            return y + self.net:GetStringHeight() + PAD
        end

        -- the auction house: three figures, then the latest trades as lines
        local AH_SHOWN = 6
        local ah = card(area, L["Auction house"])
        ah.thin = rulePool(ah, "line", 0.5)
        ah.say = K.Text(ah, "body", "soft")
        ah.say:SetJustifyH("LEFT")
        ah.say:SetText(L["Every sale and purchase is noted here once I open its letter at the mailbox."])
        ah.figs = {}
        for i = 1, 3 do ah.figs[i] = { value = K.Text(ah, "strong", "ink"), label = K.Text(ah, "small", "soft") } end
        ah.best = K.Text(ah, "small", "soft")
        ah.rows = {}
        function ah:Fill()
            local s = WFD:AuctionSums()
            self.any = #s.entries > 0
            local figs = {}
            if s.nSold > 0 then
                figs[#figs + 1] = { "+" .. UI.CoinIcons(s.sold, 12), WFD:Count("%d lots sold", s.nSold), "pos" }
                figs[#figs + 1] = { "-" .. UI.CoinIcons(s.fees, 12), L["kept as fees"], "neg" }
            end
            if s.nBought > 0 then
                figs[#figs + 1] = { "-" .. UI.CoinIcons(s.bought, 12), WFD:Count("%d lots bought", s.nBought), "neg" }
            end
            for i, f in ipairs(self.figs) do
                local e = figs[i]
                f.value:SetShown(e ~= nil)
                f.label:SetShown(e ~= nil)
                if e then
                    f.value:SetText(e[1])
                    K.Recolor(f.value, e[3], "strong")
                    f.label:SetText(e[2])
                end
            end
            self.nFigs = #figs
            self.best:SetText(s.best and UI.SayText(L["Best sale: {1} for {2}."], { { s.best.item }, { UI.CoinIcons(s.best.bid or 0, 11) } }) or "")
            -- newest first
            local n = min(AH_SHOWN, #s.entries)
            for i = 1, n do
                local e = s.entries[#s.entries - i + 1]
                local r = self.rows[i]
                if not r then
                    r = { day = K.Text(self, "small", "muted"), name = K.Text(self, "small", "ink"),
                        value = K.Text(self, "small", "ink", "RIGHT"), sub = K.Text(self, "small", "muted") }
                    r.name:SetWordWrap(true)  -- (long names wrap, seen in the game 9.12.)
                    r.sub:SetWordWrap(false)
                    self.rows[i] = r
                end
                local sold = e.k == "sold"
                r.day:SetText(format(L["Day %d"], e.day or 1))
                r.name:SetText(((e.n or 1) > 1 and (e.n .. " ") or "") .. (e.item or "?"))
                r.value:SetText((sold and "+" or "-") .. UI.CoinIcons(WFD:AuctionValue(e), 11))
                K.Recolor(r.value, sold and "pos" or "neg", "small")
                r.sub:SetText(e.who and format(sold and L["sold to %s"] or L["bought from %s"], e.who) or "")
                for _, fs in pairs(r) do fs:Show() end
            end
            for i = n + 1, #self.rows do for _, fs in pairs(self.rows[i]) do fs:Hide() end end
            self.n = n
            self.head:Set(L["Auction house"], self.any and tostring(#s.entries) or nil)
        end
        function ah:Measure(w)
            self:SetWidth(w)
            local y = PAD + 18 + 12
            local inner = w - 2 * PAD
            self.thin:Begin()
            self.say:SetShown(not self.any)
            if not self.any then
                self.say:SetWidth(inner)
                self.say:ClearAllPoints()
                self.say:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
                y = y + self.say:GetStringHeight() + 10
            end
            -- the figures side by side
            if (self.nFigs or 0) > 0 then
                local fw = (inner - 2 * 10) / 3
                local fh = 0
                for i, f in ipairs(self.figs) do
                    if i <= self.nFigs then
                        local x = PAD + (i - 1) * (fw + 10)
                        f.value:ClearAllPoints()
                        f.value:SetPoint("TOPLEFT", self, "TOPLEFT", x, -y)
                        f.label:SetWidth(fw)
                        f.label:ClearAllPoints()
                        f.label:SetPoint("TOPLEFT", f.value, "BOTTOMLEFT", 0, -2)
                        fh = max(fh, f.value:GetStringHeight() + 2 + f.label:GetStringHeight())
                    end
                end
                y = y + fh + 10
            end
            -- the trades: the day, the piece and to whom, the sum
            local dayW = 0
            for i = 1, self.n or 0 do dayW = max(dayW, self.rows[i].day:GetStringWidth()) end
            dayW = ceil(dayW) + 10
            for i = 1, self.n or 0 do
                local r = self.rows[i]
                local top = y + 4
                r.value:ClearAllPoints()
                r.value:SetPoint("TOPRIGHT", self, "TOPLEFT", PAD + inner, -top)
                r.day:ClearAllPoints()
                r.day:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -top)
                local nw = max(40, inner - dayW - r.value:GetStringWidth() - 10)
                r.name:SetWidth(nw)
                r.name:ClearAllPoints()
                r.name:SetPoint("TOPLEFT", self, "TOPLEFT", PAD + dayW, -top)
                local h = r.name:GetStringHeight()
                if r.sub:GetText() ~= "" then
                    r.sub:SetWidth(nw)
                    r.sub:ClearAllPoints()
                    r.sub:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -1)
                    h = h + 1 + r.sub:GetStringHeight()
                end
                y = top + h + 4
                self.thin:Put(PAD, y, inner, 1)
                y = y + 1
            end
            self.thin:End()
            local hasBest = (self.best:GetText() or "") ~= ""
            self.best:SetShown(hasBest)
            if hasBest then
                y = y + 6
                self.best:SetWidth(inner)
                self.best:ClearAllPoints()
                self.best:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, -y)
                y = y + self.best:GetStringHeight()
            end
            return y + PAD
        end

        -- the left page of the folio: the purse, the chart and the days; the right page: the account, the auction house
        function v:Arrange()
            local W = self.w or scroll:GetWidth() or 0
            if W <= 0 then return end
            local cw, x2, sheet = K.Columns(book, W)
            self.head = self.head or K.PageHead(area)
            local y = self.head:Place(20, 20, cw, UI.PartLabel("ledger"))
            local function put(cd, x, at, room)
                local h = cd:Measure(cw, room)
                cd:ClearAllPoints()
                cd:SetPoint("TOPLEFT", area, "TOPLEFT", x, -at)
                cd:SetWidth(cw)
                cd:SetHeight(h)
                return at + h + 6
            end
            local yl = put(purse, 20, y)
            yl = put(chart, 20, yl)
            -- the days end on the page (the rest on request)
            -- (the leaf is the height of the scroll area, less the foot of the page: 16 px left the hint of the days
            -- on the next leaf, play test 10.12.)
            local pageH = scroll:GetHeight() or host:GetHeight() or 0
            local room = (pageH > 0 and not sheet) and (pageH - yl - 48) or nil
            yl = put(dayCard, 20, yl, room)
            local yr = put(acct, x2, sheet and yl or 20)
            yr = put(ah, x2, yr)
            scroll:SetContentHeight(max(yl, yr) + 6)
        end
        function v:Refresh()
            local ok, err = pcall(function()
                local days = ledgerDays()
                purse:Fill(days)
                chart:Fill(days)
                acct:Fill()
                ah:Fill()
                dayCard:Fill(days)
            end)
            if not ok then WFD:Error("ledger", err) end
            self:Arrange()
        end
        function v:Show() self:Refresh() end
        function v:Layout(w, h) self.w = w - K.BOOK_W self:Arrange() end
        scroll.onResize = function(sf) v.w = sf:GetWidth() v:Arrange() end
        UI.OnRestyle(function() if host:IsVisible() then v:Refresh() end end)
        function v:Head()
            local g = UI.NAV_GROUP.people
            return L["Ledger"], L[g.label], UI.GroupRoute(g)
        end
        return v
    end,
})
