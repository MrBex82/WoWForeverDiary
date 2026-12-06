-- The contents: the spread behind the title page. Liber I to VII, each under its rubric in red, the parts below it
-- with a line of dots and their leaves ("Quest book . . . fol. 1-9"), what is new beside them; then the notebook,
-- the settings, the help and the colophon. Every line opens its place. One spread; where the writing is too large
-- for it, the contents go on on a second one (UI.ReportView runs then as one text over both pages).
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L
local format = string.format

-- the leaves of a part, as far as known: the days of the diary, else counted when the part was last open
-- (WFD.C.leaves, see UI:RefreshFolio); unknown: nothing, rather than a wrong "fol. 1" (play test 6.12.)
local function leaves(key)
    local n
    if key == "diary" then n = WFD.NumDays and WFD:NumDays() or 1
    else n = WFD.C and WFD.C.leaves and WFD.C.leaves[key] end
    if not n then return nil end
    if n > 1 then return format("fol. 1-%d", n) end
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
                right = (not rubric) and key and leaves(key) or nil, bare = true, tight = true, indent = rubric and 0 or 16,
                nameKey = rubric and "rubric" or nil, go = route and function() UI.Router.Go(route) end or nil })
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
        -- behind the seven books, under a rubric of their own after an ornament (the appendix): what is not one of them (they looked
        -- like parts of Liber VII, play test 6.12.)
        rp:Flourish()
        line(L["Appendix"], nil, nil, 0, true)
        local inBooks = {}
        for _, lb in ipairs(UI.LIBRI) do for _, gk in ipairs(lb.groups) do inBooks[gk] = true end end
        if not inBooks.notebook then line(L["Notebook"], "notebook", { view = "notebook" }) end
        line(L["Settings"], "settings", { view = "settings" })
        line(L["Help"], "help", { view = "help" })
        line(L["Colophon"], "kolophon", { view = "kolophon" })
    end,
})

-- /wfd leafcheck: the leaves the book keeps for each part, and what each line of the contents shows (its figure,
-- whether it is shown, how wide), to measure why a figure is missing (play test 6.12.: none after a reload)
function UI.LeafReport()
    local p = "|cffffd100WoW Forever Diary:|r "
    local kept = {}
    for k, n in pairs(WFD.C and WFD.C.leaves or {}) do kept[#kept + 1] = k .. "=" .. tostring(n) end
    table.sort(kept)
    print(p .. L["Leaves kept:"] .. " " .. (#kept > 0 and table.concat(kept, " ") or "-"))
    local v = UI.ViewInstance and UI.ViewInstance("contents")
    if not v then print(p .. L["The contents were not opened yet."]) return end
    print(p .. format(L["Contents shown: %s"], tostring(v.host and v.host:IsVisible())))
    local function walk(f)
        for _, c in ipairs({ f:GetChildren() }) do
            if c:IsShown() and c.name and c.right and c.dots then
                print(format("  %s | %s | %s | %d/%d", c.name:GetText() or "", c.right:GetText() or "",
                    tostring(c.right:IsVisible()), math.floor((c.right:GetStringWidth() or 0) + 0.5), math.floor((c:GetWidth() or 0) + 0.5)))
            end
            walk(c)
        end
    end
    for _, pg in ipairs(v.pages or {}) do walk(pg) end
end
