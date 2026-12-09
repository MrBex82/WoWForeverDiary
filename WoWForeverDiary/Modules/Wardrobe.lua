-- The wardrobe: every piece put on, with the day, the level and where it came from (loot, a quest, the auction
-- house, a vendor, my own hands). C.wardrobe[slot] = { { id, link, t, day, lvl, src, who, what, price, seen }, ... },
-- oldest first. seen = noted after the change (a milestone of an older diary, or a change while the diary was off):
-- the day is the latest it can be, not the day it was put on.
local ADDON, WFD = ...
local floor = math.floor

WFD.WARDROBE_SLOTS = { 1, 2, 3, 15, 5, 4, 19, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16, 17, 18 }
local MAX_PER_SLOT = 60

local function itemId(link) return link and tonumber(link:match("item:(%d+)")) end

-- name and link of an item; this client has only C_Item.GetItemInfo (GetItemInfo is gone, seen in the game 9.12.)
function WFD:ItemInfo(id)
    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not (get and id) then return nil end
    local name, link = get(id)
    return name, link
end

------------------------------------------------------------------------
-- Where a piece came from, looked up in what the diary already keeps
------------------------------------------------------------------------
-- bought from a vendor: the diary keeps the merchant's name for each item bought (C.boughtFrom[id])
if hooksecurefunc and BuyMerchantItem then
    pcall(hooksecurefunc, "BuyMerchantItem", function(index)
        local C = WFD.C
        if not C or WFD.paused or WFD.demo or not GetMerchantItemLink then return end
        local id = itemId(GetMerchantItemLink(index))
        if not id then return end
        local who = UnitName and UnitName("npc")
        C.boughtFrom = C.boughtFrom or {}
        C.boughtFrom[id] = { who = (who ~= "" and who) or nil, t = time() }
    end)
end

function WFD:GearOrigin(id, link, t)
    local C = self.C
    t = t or time()
    -- the vendor
    local b = C.boughtFrom and C.boughtFrom[id]
    if b and b.t <= t + 60 then return { src = "vendor", who = b.who } end
    -- a quest reward, the latest one handed in before
    local best
    for _, q in pairs(C.quests or {}) do
        if q.done and q.done <= t + 60 and itemId(q.reward) == id and (not best or q.done > best.done) then best = q end
    end
    if best then return { src = "quest", what = best.title } end
    -- the auction house, by name (the invoice has no link)
    local name = self:ItemInfo(id) or (link and self:ItemName(link))
    if name then
        for i = #(C.auctions or {}), 1, -1 do
            local e = C.auctions[i]
            if e.k == "bought" and e.item == name and e.t <= t + 60 then return { src = "ah", who = e.who, price = e.bid } end
        end
    end
    -- the first day it was looted (made, when the loot line said so)
    for d = 1, self:NumDays() do
        local day = C.days[d]
        local e = day and day.loot and day.loot[id]
        if e then return { src = e.made and "made" or "loot", who = (not e.made) and e.src or nil } end
    end
    return { src = "unknown" }
end

------------------------------------------------------------------------
-- Noting a change
------------------------------------------------------------------------
local function levelOn(day)
    local C, lvl = WFD.C, 1
    for d = 1, day do
        for _, v in ipairs(C.days[d] and C.days[d].levels or {}) do if v > lvl then lvl = v end end
    end
    return lvl
end

local function note(slot, link, t, day, lvl, seen)
    local C = WFD.C
    C.wardrobe = C.wardrobe or {}
    local list = C.wardrobe[slot] or {}
    C.wardrobe[slot] = list
    local id = itemId(link)
    local last = list[#list]
    -- (a piece read back from an old milestone has only "item:id" until it is worn again: the full link then)
    if last and last.id == id and link:find("|H", 1, true) and not last.link:find("|H", 1, true) then last.link = link end
    if not id or (last and last.id == id) then return false end
    local e = { id = id, link = link, t = t, day = day, lvl = lvl, seen = seen or nil }
    for k, v in pairs(WFD:GearOrigin(id, link, t)) do e[k] = v end
    list[#list + 1] = e
    while #list > MAX_PER_SLOT do table.remove(list, 1) end
    return true
end

-- what is worn now, against the last piece noted for each slot
local function scan(seen)
    local C = WFD.C
    if not C or WFD.paused or WFD.demo or not GetInventoryItemLink then return end
    local now, changed = time(), false
    local lvl = UnitLevel and UnitLevel("player") or nil
    for _, slot in ipairs(WFD.WARDROBE_SLOTS) do
        local link = GetInventoryItemLink("player", slot)
        if link and note(slot, link, now, WFD:DayIndex(now), lvl, seen) then changed = true end
    end
    if changed then WFD:Touch() end
end

-- an older diary: the gear its milestones painted gives the pieces and the latest day they were worn
local function backfill()
    local C = WFD.C
    local evs = {}
    for _, ev in ipairs(C.events or {}) do
        if type(ev.gear) == "table" and next(ev.gear) and ev.t then evs[#evs + 1] = ev end
    end
    table.sort(evs, function(a, b) return a.t < b.t end)
    for _, ev in ipairs(evs) do
        local day = ev.day or WFD:DayIndex(ev.t)
        for slot, id in pairs(ev.gear) do
            local link = select(2, WFD:ItemInfo(id)) or ("item:" .. id)
            note(slot, link, ev.t, day, levelOn(day), true)
        end
    end
end

local pending = false
WFD:On("PLAYER_EQUIPMENT_CHANGED", function()
    -- (a whole set changes one slot after the other: once, a moment later)
    if pending or not C_Timer then return end
    pending = true
    C_Timer.After(0.5, function()
        pending = false
        local ok, err = pcall(scan, false)
        if not ok then WFD:Error("wardrobe", err) end
    end)
end)

WFD:OnInit(function()
    local C = WFD.C
    if WFD.demo then return end
    if not C.wardrobeFilled then
        local ok, err = pcall(backfill)
        if not ok then WFD:Error("wardrobe", err) end
        C.wardrobeFilled = true
    end
    -- changes while the diary was not watching count as seen now
    local ok, err = pcall(scan, true)
    if not ok then WFD:Error("wardrobe", err) end
end)

------------------------------------------------------------------------
-- Reading
------------------------------------------------------------------------
-- the piece worn in each slot at moment t (nil: now): slot -> entry
function WFD:WornAt(t)
    local out = {}
    for slot, list in pairs(self.C and self.C.wardrobe or {}) do
        for i = #list, 1, -1 do
            if not t or list[i].t <= t then out[slot] = list[i] break end
        end
    end
    return out
end

-- the moments to leaf through: each level reached (with its gear noted) and today
function WFD:WardrobeSteps()
    local steps = {}
    for _, ev in ipairs(self.C and self.C.events or {}) do
        if ev.k == "level" and ev.t then
            local lvl = tonumber(tostring(ev.s or ""):match("(%d+)"))
            if lvl then steps[#steps + 1] = { t = ev.t, lvl = lvl, day = ev.day or self:DayIndex(ev.t) } end
        end
    end
    table.sort(steps, function(a, b) return a.t < b.t end)
    steps[#steps + 1] = { now = true, lvl = UnitLevel and UnitLevel("player") or nil, day = self:DayIndex() }
    return steps
end

-- the pieces put on during one day (not the ones only noted then)
function WFD:WornOnDay(day)
    local out = {}
    for slot, list in pairs(self.C and self.C.wardrobe or {}) do
        for i, e in ipairs(list) do
            if e.day == day and not e.seen and i > 1 then out[#out + 1] = e end
        end
    end
    table.sort(out, function(a, b) return a.t < b.t end)
    return out
end
