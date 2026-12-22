-- The contents: the spread behind the title page. Liber I to VII, the numeral of each in red hanging in the margin
-- and its name beside it in capitals, the parts below the name; then the notebook, the settings, the help and the
-- colophon. No leaves and no dots (play test 9.12.: shown only for parts opened before, they made the page uneven);
-- what is new is a red dot behind the name, the tooltip says how much; a part with nothing in it yet is written
-- softer, its tooltip says when it fills. Every line opens its place. One spread;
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
        -- (K.PageAudit: the contents fit one spread, each half its page or, in large writing, one text over both)
        for _, p in ipairs(v.pages) do p.scroll.onePage = UI.Kit.TwoPages() and not v.flow or nil end
        local counts = UI.NewCounts and UI.NewCounts() or {}
        local M = margin()
        -- (large writing: the lines closer together, so that the contents stay on one spread at 120 %)
        local snug = (UI.FONT_SCALE or 1) > 1.05
        local function part(name, key, route, fam)
            local n = (key and counts[key]) or 0
            -- (a family is one line: the news of all its parts)
            if fam then n = 0 for _, k in ipairs(fam.parts) do n = n + (counts[k] or 0) end end
            -- how much a part holds, at the right, without dots (they looked broken, play test 11.12.) (Bedienung-Plan U3.6: the
            -- number of leaves would need every part laid out; only plain counts, the coins of the ledger stay off)
            local stat = key and UI.PartStat and UI.PartStat(key)
            local right = type(stat) == "number" and stat > 0 and tostring(stat) or nil
            local empty = key and UI.EmptyHint(key) or nil
            rp:Line({ name = name, new = n > 0, tip = n > 0 and { name, format(L["%d new"], n) } or empty and { name, empty } or nil,
                right = right, dots = false, nameKey = empty and "muted" or nil,
                bare = true, tight = true, snug = snug, indent = M, go = route and function() UI.Router.Go(route, { nav = true }) end or nil })
        end
        -- the rubric of a book: its numeral in the margin, its name in capitals; itself the way to its first part
        local function rubric(roman, name, route)
            rp:Line({ name = UI.Upper(name, 6), lead = roman, bare = true, tight = true, snug = snug, indent = M, heads = true,
                nameKey = "rubric", go = route and function() UI.Router.Go(route, { nav = true }) end or nil })
        end
        -- (without the gilt headpiece: with it Liber IV no longer fitted on the left page, play test 10.12.)
        rp:Title(L["Contents"], "display", nil, true)
        for i, lb in ipairs(UI.LIBRI) do
            -- (Liber I to IV on the left page, V to VII and the rest on the right one)
            -- (where the text flows over both pages the books follow one another, and the name of a book goes to the
            -- next page with its parts: Liber IV stood alone at the foot of the left page at 120 %)
            if i == 5 and not v.flow then
                rp:Turn()
                if v.cur then v.cur.head = "done" end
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
                    for _, key in ipairs(parts) do
                        local fam = UI.FAMILY_OF[key]
                        if not fam then part(UI.PartLabel(key), key, UI.PartRoute(key))
                        elseif fam.parts[1] == key then part(L[fam.label], key, UI.PartRoute(key), fam) end
                    end
                end
            end
        end
        -- behind the seven books, after an ornament (the appendix): what is not one of them (they looked like parts
        -- of Liber VII, play test 6.12.); its name stands where the names of the books stand, without a numeral
        rp:Flourish()
        rubric(nil, L["Appendix"])
        local inBooks = {}
        for _, lb in ipairs(UI.LIBRI) do for _, gk in ipairs(lb.groups) do inBooks[gk] = true end end
        -- (side by side: with a line of its own for each the settings and the help went to a second spread at 120 %)
        local function entry(name, view)
            return { name = name, bare = true, tight = true, snug = snug, indent = M,
                go = function() UI.Router.Go({ view = view }, { nav = true }) end }
        end
        local last = { entry(L["Settings"], "settings"), entry(L["Help"], "help"), entry(L["Colophon"], "kolophon") }
        if not inBooks.notebook then table.insert(last, 1, entry(L["Notebook"], "notebook")) end
        for i = 1, #last, 2 do
            if last[i + 1] then rp:Pair(last[i], last[i + 1]) else rp:Line(last[i]) end
        end
    end,
})

------------------------------------------------------------------------
-- The register: every hit of a search, by kind, over as many leaves as it needs (Bedienung-Plan U3.4). The list
-- under the search field shows the first few; this is the whole of it. A day shows the sentence the word stands in,
-- and the first line leads back to where one was before searching.
------------------------------------------------------------------------
UI.ReportView({
    key = "register", label = "Search", spread = true,
    fill = function(rp, v)
        local route = v.route or {}
        local text = route.q or ""
        local hits, q = UI.Search.Find(text, route.kind)
        q = q or ""
        rp:Title(L["Search"], "display", nil, true)
        local from = route.from
        local place = from and UI.VIEW_PLACE and UI.VIEW_PLACE[from.view]
        local back = place and place[2] and UI.PartLabel(place[2]) or nil
        if from then
            rp:Link(back and format(L["Back to %s"], back) or L["Back to where I was"], nil, function() UI.Router.Go(from) end)
        end
        rp:Text(format(L["%d hits for \"%s\""], #hits, text), "soft", "small", 10)
        if #hits == 0 then
            rp:Text(L["Nothing found. Try a shorter word, or a name the way the diary writes it."], "soft", "body")
            return
        end
        -- (in groups of one kind, in the order the search ranks them)
        local order, groups = {}, {}
        for _, h in ipairs(hits) do
            local k = h.e.kind
            if not groups[k] then
                groups[k] = {}
                order[#order + 1] = k
            end
            local g = groups[k]
            g[#g + 1] = h
        end
        for _, k in ipairs(order) do
            rp:Head(UI.Search.KindLabel(k), tostring(#groups[k]))
            for _, h in ipairs(groups[k]) do
                local e = h.e
                local sub
                if e.kind == "day" and q ~= "" and e.full then
                    sub = UI.Search.Mark(UI.Search.Snippet(e.full, e.hay, q), q)
                elseif e.kind == "day" then
                    sub = e.zone
                end
                rp:Line({ icon = e.icon, name = e.kind == "day" and e.text or UI.Search.Mark(e.text, q), sub = sub, go = e.go })
            end
        end
    end,
})
