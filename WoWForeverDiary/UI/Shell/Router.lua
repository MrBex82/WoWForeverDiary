-- Where the travel desk can go: the register (groups and their parts, in one place), the views that can be shown,
-- and the way there and back. Every way into the diary (the minimap, slash commands, notes, the search, the
-- companion, links on the pages) ends here as a route: { view = "start" }, { view = "legacy", page = n },
-- { view = "settings", section = 2 } ...
local ADDON, WFD = ...
local UI = WFD.UI

------------------------------------------------------------------------
-- The register: the groups of the left column and the parts in them. This table is the only place that
-- orders them. A part is the key of a section of the book (UI:RegisterSection). The first part of a group is the
-- one it opens at (0.5.3: no overview pages any more, a tab always opens a part).
-- families: parts that belong together stand as one word in the line of neighbours over the page (UI.NavRows), and
-- below it each of them as a filter; all = what the first one is called there.
------------------------------------------------------------------------
UI.NAV = {
    { key = "start", label = "Today", icon = "time", route = { view = "start" } },
    { key = "diary", label = "Diary", icon = "quill", parts = { "prologue", "diary", "quests", "memoriam" },
        -- (read in the order of the time, the page before day 1 first; sought in the order of use)
        line = { "diary", "quests", "prologue", "memoriam" } },
    { key = "notebook", label = "Notebook", icon = "journal", route = { view = "notebook" } },
    { key = "chronicle", label = "Chronicle", icon = "records",
        parts = { "milestones", "firsts", "deeds", "records", "stories", "levels", "spells", "recap", "yearbook", "gallery" },
        families = {
            { label = "Milestones", all = "All", parts = { "milestones", "firsts", "deeds", "records" } },
            { label = "Stories", parts = { "stories" } },
            { label = "My path", parts = { "levels", "spells" } },
            { label = "Looking back", parts = { "recap", "yearbook", "gallery" } },
        } },
    { key = "goals", label = "Goals and honour", icon = "album", parts = { "tasks", "collection", "honour" } },
    { key = "world", label = "The world", icon = "atlas", parts = { "atlas", "landmarks", "runs" } },
    { key = "hunt", label = "Hunt and loot", icon = "beast", parts = { "bestiary", "fishbook", "fishwaters", "treasures", "wardrobe", "fates" } },
    { key = "people", label = "People and money", icon = "party", parts = { "people", "companions", "stable", "standing", "ledger" } },
    { key = "keep", label = "Keepsakes", icon = "kin", parts = { "library", "family", "capsule" } },
}
UI.NAV_GROUP = {}
UI.NAV_OF_PART = {}
for _, g in ipairs(UI.NAV) do
    UI.NAV_GROUP[g.key] = g
    for _, p in ipairs(g.parts or {}) do UI.NAV_OF_PART[p] = g.key end
end
-- (L["Today"] L["Stories"] L["My path"] L["Looking back"])
UI.FAMILY_OF = {}
for _, g in ipairs(UI.NAV) do
    for _, fam in ipairs(g.families or {}) do
        for _, p in ipairs(fam.parts) do UI.FAMILY_OF[p] = fam end
    end
end
UI.NAV_OF_PART.today = "start"

-- the name of a part as the register writes it
function UI.PartLabel(key)
    if key == "diary" then return WFD.L["Days"] end
    if UI.PART_LABEL and UI.PART_LABEL[key] then return WFD.L[UI.PART_LABEL[key]] end
    return key
end

-- the parts of a group that are there (a part that only shows when it has something asks PART_ENABLED)
-- (inLine: in the order of the line of neighbours, where a group has one of its own)
function UI.PartsOf(g, inLine)
    local out = {}
    for _, key in ipairs(inLine and g.line or g.parts or {}) do
        local there = UI.PART_VIEW and UI.PART_VIEW[key] ~= nil
        local en = UI.PART_ENABLED and UI.PART_ENABLED[key]
        if there and en then there = en() and true or false end
        if there then out[#out + 1] = key end
    end
    return out
end

-- shorter names for the line of neighbours, where the name of the part is long
local NAV_SHORT = { prologue = "Before", runs = "Dungeons" }          -- (L["Before"] L["Dungeons"])

-- The line of neighbours over the left page: the parts of the open book, below them the filters of the open family.
-- lists = the groups of the book, group and part = what is open. Gives rows of { label, route, on }.
function UI.NavRows(groups, group, part)
    local row, filters = {}, nil
    local counts = UI.NewCounts and UI.NewCounts() or {}
    for _, gk in ipairs(groups) do
        local g = UI.NAV_GROUP[gk]
        if g.route then
            row[#row + 1] = { label = WFD.L[g.label], route = g.route, on = gk == group }
        else
            local done = {}
            for _, p in ipairs(UI.PartsOf(g, true)) do
                local fam = UI.FAMILY_OF[p]
                if not fam then
                    row[#row + 1] = { label = NAV_SHORT[p] and WFD.L[NAV_SHORT[p]] or UI.PartLabel(p), route = UI.PartRoute(p), on = p == part, new = counts[p] }
                else
                    local open = UI.FAMILY_OF[part or ""] == fam
                    if not done[fam] then
                        done[fam] = true
                        local new = 0
                        for _, q in ipairs(fam.parts) do new = new + (counts[q] or 0) end
                        row[#row + 1] = { label = WFD.L[fam.label], route = UI.PartRoute(p), on = open, new = new }
                    end
                    if open and #fam.parts > 1 then
                        filters = filters or {}
                        filters[#filters + 1] = { label = p == fam.parts[1] and fam.all and WFD.L[fam.all] or UI.PartLabel(p),
                            route = UI.PartRoute(p), on = p == part, new = counts[p] }
                    end
                end
            end
        end
    end
    return { row, filters }
end

------------------------------------------------------------------------
-- Views: what can stand on the desk
------------------------------------------------------------------------
-- def = { key, build = function(host) return view end }; a view has Show(route), Hide(), Layout(w, h) and may
-- have Refresh(), Head(route) -> title, path, group, part
UI.Views = {}
function UI:RegisterView(def) self.Views[def.key] = def end

------------------------------------------------------------------------
-- The way there and back
------------------------------------------------------------------------
local R = { back = {}, fwd = {}, cur = nil }
UI.Router = R
local MAX = 40

-- a route also carries what was chosen inside its view: the chip (chip), the order (sort), the words of the filter
-- (q) and the entry open on the right (key); two routes are the same place only when all of it agrees
local function same(a, b)
    if not a or not b or a.view ~= b.view then return false end
    return a.section == b.section and a.group == b.group and a.key == b.key and a.map == b.map and a.cont == b.cont
        and a.day == b.day and a.chip == b.chip and a.sort == b.sort and (a.q or "") == (b.q or "") and a.layer == b.layer
end
R.Same = same

local function copy(route)
    local r = {}
    for k, v in pairs(route) do r[k] = v end
    return r
end

-- A view tells what was chosen inside it (a chip, an order, the filter, an entry): the place in the history is
-- changed, no new one is made, so Back leads to the view before and the view comes back as it was left.
-- v = nil takes the value away.
function R.Note(k, v)
    if R.cur then R.cur[k] = v end
end

-- the overview of a group is gone (0.5.3): an old bookmark, note or place kept leads to the first part of the group
function UI.LiveRoute(route)
    if route and route.view == "group" then
        local g = UI.NAV_GROUP[route.group]
        return g and UI.GroupRoute(g) or { view = "start" }
    end
    return route
end

-- opts.nav: a way through the book itself (a tab, the line of neighbours, the contents, a leaf turned). Every other way
-- is a link out of what one reads: the place then says so (linked), and the foot of the page offers the way back.
function R.Go(route, opts)
    R.dir = (opts and opts.dir) or 1
    opts = opts or {}
    if not route then return end
    -- a copy: the history writes into its places (R.Note), the route given may be a bookmark's
    route = copy(UI.LiveRoute(route))
    route.linked = nil
    if R.cur and same(R.cur, route) then route.linked = R.cur.linked end
    if R.cur and not opts.noHistory and not same(R.cur, route) then
        route.linked = not opts.nav and R.cur.view ~= route.view or nil
        R.back[#R.back + 1] = R.cur
        if #R.back > MAX then table.remove(R.back, 1) end
        R.fwd = {}
    end
    R.cur = route
    if UI.ShowRoute then UI:ShowRoute(route) end
end

function R.CanBack() return #R.back > 0 end

function R.Back()
    local to = table.remove(R.back)
    if not to then return end
    R.dir = -1
    R.fwd[#R.fwd + 1] = R.cur
    R.cur = to
    if UI.ShowRoute then UI:ShowRoute(to) end
end

function R.Forward()
    local to = table.remove(R.fwd)
    if not to then return end
    R.dir = 1
    R.back[#R.back + 1] = R.cur
    R.cur = to
    if UI.ShowRoute then UI:ShowRoute(to) end
end

function R.Reset()
    R.back, R.fwd = {}, {}
end

-- the place to come back to when the window opens again
function R.Resume() return R.cur end

-- the route of a part of the book
function UI.PartRoute(key)
    -- a part with a view of its own on the desk
    -- (a view's name, or a route of its own: a layer of the world map)
    local pv = UI.PART_VIEW and UI.PART_VIEW[key]
    if type(pv) == "table" then
        local r = {}
        for k, v in pairs(pv) do r[k] = v end
        return r
    end
    if pv then return { view = pv } end
    return { view = "start" }
end

-- the route of a group: its own view (Start, the notebook), else its first part
function UI.GroupRoute(g)
    if g.route then return g.route end
    return UI.PartRoute(UI.PartsOf(g, true)[1])
end
