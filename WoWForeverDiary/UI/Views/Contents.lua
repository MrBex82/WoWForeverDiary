-- The contents: the spread behind the title page. Liber I to VII, the numeral of each in red hanging in the margin
-- and its name beside it in capitals, the parts below the name; then the notebook, the settings, the help and the
-- colophon. No leaves and no dots (play test 9.12.: shown only for parts opened before, they made the page uneven);
-- what is new is a red dot behind the name, the tooltip says how much. Every line opens its place. One spread;
-- where the writing is too large for it, the contents go on on a second one (UI.ReportView runs then as one text
-- over both pages).
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local format = string.format

-- the margin the numerals hang in: as wide as the widest of them, in the size of the writing now
local measure
local function margin()
    local K = UI.Kit
    if not measure then
        measure = K.Text(UIParent, "section", "rubric")
        measure:Hide()
    end
    K.Recolor(measure, "rubric", "section")
    local w = 0
    for _, lb in ipairs(UI.LIBRI) do
        measure:SetText(lb.roman)
        w = math.max(w, (measure.GetUnboundedStringWidth and measure:GetUnboundedStringWidth()) or measure:GetStringWidth() or 0)
    end
    return math.ceil(w) + 12
end

UI.ReportView({
    key = "contents", label = "Contents", spread = true,
    fill = function(rp, v)
        -- (K.PageAudit: the contents fit one spread)
        for _, p in ipairs(v.pages) do p.scroll.onePage = true end
        local counts = UI.NewCounts and UI.NewCounts() or {}
        local M = margin()
        local function part(name, key, route)
            local n = (key and counts[key]) or 0
            -- how much a part holds, at the right, without dots (they looked broken, play test 11.12.) (Bedienung-Plan U3.6: the
            -- number of leaves would need every part laid out; only plain counts, the coins of the ledger stay off)
            local stat = key and UI.PartStat and UI.PartStat(key)
            local right = type(stat) == "number" and stat > 0 and tostring(stat) or nil
            rp:Line({ name = name, new = n > 0, tip = n > 0 and { name, format(L["%d new"], n) } or nil, right = right, dots = false,
                bare = true, tight = true, indent = M, go = route and function() UI.Router.Go(route) end or nil })
        end
        -- the rubric of a book: its numeral in the margin, its name in capitals; itself the way to its overview
        local function rubric(roman, name, route)
            rp:Line({ name = UI.Upper(name, 6), lead = roman, bare = true, tight = true, indent = M,
                nameKey = "rubric", go = route and function() UI.Router.Go(route) end or nil })
        end
        -- (without the gilt headpiece: with it Liber IV no longer fitted on the left page, play test 10.12.)
        rp:Title(L["Contents"], "display", nil, true)
        for i, lb in ipairs(UI.LIBRI) do
            -- (Liber I to IV on the left page, V to VII and the rest on the right one)
            if i == 5 then
                rp:Turn()
                if v.cur and not v.flow then v.cur.head = "done" end
            end
            -- (6 between the books, not 12: with the gilt headpiece over the title Liber IV no longer fitted on the
            -- left page and the contents ran over two spreads, play test 10.12.)
            if i > 1 and not (i == 5 and v.two and not v.flow) then rp:Gap(6) end
            rubric(lb.roman, UI.LiberLabel(lb), UI.GroupRoute(UI.NAV_GROUP[lb.groups[1]]))
            for _, gk in ipairs(lb.groups) do
                local g = UI.NAV_GROUP[gk]
                local parts = g and UI.PartsOf(g) or {}
                if g and (g.route or #parts == 0) then
                    part(L[g.label], g.route and g.route.view or gk, UI.GroupRoute(g))
                elseif g then
                    for _, key in ipairs(parts) do part(UI.PartLabel(key), key, UI.PartRoute(key)) end
                end
            end
        end
        -- behind the seven books, after an ornament (the appendix): what is not one of them (they looked like parts
        -- of Liber VII, play test 6.12.); its name stands where the names of the books stand, without a numeral
        rp:Flourish()
        rubric(nil, L["Appendix"])
        local inBooks = {}
        for _, lb in ipairs(UI.LIBRI) do for _, gk in ipairs(lb.groups) do inBooks[gk] = true end end
        if not inBooks.notebook then part(L["Notebook"], "notebook", { view = "notebook" }) end
        part(L["Settings"], "settings", { view = "settings" })
        part(L["Help"], "help", { view = "help" })
        part(L["Colophon"], "kolophon", { view = "kolophon" })
    end,
})
