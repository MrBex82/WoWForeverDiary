-- The auction house book: every sale and purchase, read from the invoice of the auction house letters
-- (GetInboxInvoiceInfo) when the mailbox is open. A letter that is never opened in the mailbox is not known.
-- A letter stays in the box for days and is seen at every visit: it is known again by its kind, item, partner,
-- price, count and the moment it runs out (now + daysLeft), which stays the same from visit to visit.
local ADDON, WFD = ...
local floor, abs = math.floor, math.abs

local MAX_ENTRIES = 2000
local SAME_EXPIRY = 900        -- seconds: daysLeft is read at different moments, its end may wander a little

-- per mailbox slot: true when the letter there pays for a sale (Tracker_Money counts its coins as auction house)
WFD.ahMail = {}

local KIND = { seller = "sold", buyer = "bought" }

-- used: the entries already matched by a letter of this visit; each entry stands for one letter only, so two
-- equal sales (two stacks at the same price, run out together) stay two entries and not one (review 10.12.)
local function known(list, e, used)
    for i = #list, 1, -1 do
        local o = list[i]
        -- (the name of the partner may come later than the rest of the invoice: seen in the game 9.12., the
        -- first reading had "" there; it is filled in then)
        if not used[o] and o.k == e.k and o.item == e.item and o.bid == e.bid and o.n == e.n
            and (o.who == e.who or not o.who or not e.who)
            and o.exp and abs(o.exp - e.exp) <= SAME_EXPIRY then
            o.who = o.who or e.who
            used[o] = true
            return true
        end
        -- older than any letter can stay in the box: no need to look further
        if o.exp and e.exp - o.exp > 40 * 86400 then break end
    end
    return false
end

local function scan()
    wipe(WFD.ahMail)
    local C = WFD.C
    if not C or not GetInboxNumItems or not GetInboxInvoiceInfo then return end
    C.auctions = C.auctions or {}
    local list = C.auctions
    local now = time()
    local added, used = false, {}
    for i = 1, GetInboxNumItems() do
        -- (seller_temp_invoice is the "sale pending" letter: its sale comes once more as "seller", counted then)
        -- (the fifth value, a buyout by the documentation, held the count in this client: not kept, 9.12.)
        local kind, item, who, bid, _, deposit, fee, _, _, _, count = GetInboxInvoiceInfo(i)
        local k = KIND[kind or ""]
        if k and item then
            if k == "sold" then WFD.ahMail[i] = true end
            local daysLeft = select(7, GetInboxHeaderInfo(i))
            local e = {
                t = now, day = WFD:DayIndex(now), k = k, item = item, who = (who ~= "" and who) or nil,
                n = (type(count) == "number" and count > 0) and count or 1,
                bid = bid or 0, dep = deposit or 0, fee = fee or 0,
                exp = now + floor((daysLeft or 0) * 86400),
            }
            if not WFD.paused and not WFD.demo and not known(list, e, used) then
                list[#list + 1] = e
                used[e] = true
                added = true
            end
        end
    end
    while #list > MAX_ENTRIES do table.remove(list, 1) end
    if added then WFD:Touch() end
end

WFD:On("MAIL_INBOX_UPDATE", function()
    local ok, err = pcall(scan)
    if not ok then WFD:Error("auctions", err) end
end)
WFD:On("MAIL_CLOSED", function() wipe(WFD.ahMail) end)

------------------------------------------------------------------------
-- Reading
------------------------------------------------------------------------
-- what a sale brought in (the price less the cut of the auction house; the deposit only comes back), what a
-- purchase cost
function WFD:AuctionValue(e)
    if e.k == "sold" then return (e.bid or 0) - (e.fee or 0) end
    return e.bid or 0
end

-- the regular customers: whoever bought my auctions at least twice, most purchases first;
-- { name, n, sum, first, last, list = { sales, newest first } } (the buyer's name is on the invoice of the sale)
function WFD:AuctionRegulars()
    local by = {}
    for _, e in ipairs(self.C and self.C.auctions or {}) do
        if e.k == "sold" and e.who then
            local r = by[e.who]
            if not r then
                r = { name = e.who, n = 0, sum = 0, list = {} }
                by[e.who] = r
            end
            r.n = r.n + 1
            r.sum = r.sum + self:AuctionValue(e)
            r.list[#r.list + 1] = e
            r.first = math.min(r.first or e.t, e.t)
            r.last = math.max(r.last or e.t, e.t)
        end
    end
    local out = {}
    for _, r in pairs(by) do
        if r.n >= 2 then
            table.sort(r.list, function(a, b) return (a.t or 0) > (b.t or 0) end)
            out[#out + 1] = r
        end
    end
    table.sort(out, function(a, b)
        if a.n ~= b.n then return a.n > b.n end
        return a.name < b.name
    end)
    return out
end

-- the sums of all trades, or of one day: { sold, bought, fees, nSold, nBought, best, entries }
function WFD:AuctionSums(day)
    local s = { sold = 0, bought = 0, fees = 0, nSold = 0, nBought = 0, entries = {} }
    for _, e in ipairs(self.C and self.C.auctions or {}) do
        if not day or e.day == day then
            s.entries[#s.entries + 1] = e
            if e.k == "sold" then
                s.sold = s.sold + self:AuctionValue(e)
                s.fees = s.fees + (e.fee or 0)
                s.nSold = s.nSold + 1
                if not s.best or (e.bid or 0) > (s.best.bid or 0) then s.best = e end
            else
                s.bought = s.bought + (e.bid or 0)
                s.nBought = s.nBought + 1
            end
        end
    end
    return s
end
