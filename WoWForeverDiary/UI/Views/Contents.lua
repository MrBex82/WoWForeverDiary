-- The contents: the spread behind the title page. Liber I to VII, each under its rubric in red, the parts below it
-- with a line of dots and their leaves ("Quest book . . . fol. 1-9"), what is new beside them; then the notebook,
-- the settings, the help and the colophon. Every line opens its place. One spread; where the writing is too large
-- for it, the contents go on on a second one (UI.ReportView runs then as one text over both pages).
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local format = string.format

-- the leaves of a part, as far as known: the days of the diary, else counted when the part was last open
-- (UI.PART_LEAVES, see UI:RefreshFolio)
local function leaves(key)
    local n
    if key == "diary" then n = WFD.NumDays and WFD:NumDays() or 1
    else n = UI.PART_LEAVES and UI.PART_LEAVES[key] end
    if n and n > 1 then return format("fol. 1-%d", n) end
    return "fol. 1"
end

UI.ReportView({
    key = "contents", label = "Contents", spread = true,
    fill = function(rp, v)
        -- (K.PageAudit: the contents fit one spread)
        for _, p in ipairs(v.pages) do p.scroll.onePage = true end
        local counts = UI.NewCounts and UI.NewCounts() or {}
        -- (indent: the parts under their book; the rubric of a book is itself the way to its overview)
        local function line(name, key, route, n, rubric)
            n = n or (key and counts[key]) or 0
            rp:Line({ name = name .. (n > 0 and ("  |cffd04a30" .. format(L["%d new"], n) .. "|r") or ""),
                right = (not rubric) and leaves(key) or nil, bare = true, tight = true, indent = rubric and 0 or 16,
                nameKey = rubric and "rubric" or nil, go = function() UI.Router.Go(route) end })
        end
        rp:Title(L["Contents"], "display")
        for i, lb in ipairs(UI.LIBRI) do
            -- (Liber I to IV on the left page, V to VII and the rest on the right one)
            if i == 5 then
                rp:Turn()
                if v.cur and not v.flow then v.cur.head = "done" end
            end
            -- the rubric in red: the book, the way to its overview where it has one, with what is new in all its parts
            local first = UI.NAV_GROUP[lb.groups[1]]
            local all = 0
            for _, gk in ipairs(lb.groups) do
                for _, key in ipairs(UI.PartsOf(UI.NAV_GROUP[gk])) do all = all + (counts[key] or 0) end
            end
            if i > 1 and not (i == 5 and v.two and not v.flow) then rp:Gap(2) end
            line(UI.LiberName(lb) .. "  -  " .. UI.LiberLabel(lb), nil, UI.GroupRoute(first), all, true)
            for _, gk in ipairs(lb.groups) do
                local g = UI.NAV_GROUP[gk]
                local parts = g and UI.PartsOf(g) or {}
                if g and (g.route or #parts == 0) then
                    line(L[g.label], g.route and g.route.view or gk, UI.GroupRoute(g))
                elseif g then
                    for _, key in ipairs(parts) do line(UI.PartLabel(key), key, UI.PartRoute(key)) end
                end
            end
        end
        -- behind the seven books: what is not one of them
        rp:Gap(4)
        local inBooks = {}
        for _, lb in ipairs(UI.LIBRI) do for _, gk in ipairs(lb.groups) do inBooks[gk] = true end end
        if not inBooks.notebook then line(L["Notebook"], "notebook", { view = "notebook" }) end
        line(L["Settings"], "settings", { view = "settings" })
        line(L["Help"], "help", { view = "help" })
        line(L["COLOPHON"], "kolophon", { view = "kolophon" })
        rp:Flourish()
    end,
})
