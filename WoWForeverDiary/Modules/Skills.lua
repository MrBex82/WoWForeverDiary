------------------------------------------------------------------------
-- WoW Forever Diary - Spells and talents
-- Every spell that comes into the spellbook and every talent rank set, with day, level and (at the trainer) the price
------------------------------------------------------------------------
local ADDON, WFD = ...

-- (this client has no GetTalentInfo: talents come from C_ClassTalents and C_Traits, checked in the game 9.12.)
local function bank() return Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player end

local function levelNow() return UnitLevel and UnitLevel("player") or nil end

------------------------------------------------------------------------
-- The trainer: what was bought, a moment before it shows in the book
------------------------------------------------------------------------
local bought = {}
if BuyTrainerService and GetTrainerServiceInfo then
    hooksecurefunc("BuyTrainerService", function(i)
        local name, rank = GetTrainerServiceInfo(i)
        if not name then return end
        local cost = GetTrainerServiceCost and GetTrainerServiceCost(i) or nil
        bought[#bought + 1] = { name = name, rank = rank, cost = cost, who = WFD.Known(UnitName and UnitName("npc") or nil), t = time() }
    end)
end

local function fromTrainer(name, t)
    for i = #bought, 1, -1 do
        local b = bought[i]
        if b.name == name and t - b.t < 30 then
            table.remove(bought, i)
            return b
        end
    end
end

------------------------------------------------------------------------
-- The spellbook
------------------------------------------------------------------------
local function eachSpell(fn)
    local SB = C_SpellBook
    if not (SB and SB.GetNumSpellBookSkillLines and bank()) then return end
    for line = 1, SB.GetNumSpellBookSkillLines() do
        local info = SB.GetSpellBookSkillLineInfo(line)
        if info and not info.isGuild then
            for i = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
                local item = SB.GetSpellBookItemInfo(i, bank())
                if item and item.spellID and not item.isPassive then
                    local name, sub = SB.GetSpellBookItemName(i, bank())
                    fn(item.spellID, name, sub, info.name)
                end
            end
        end
    end
end

local function scanSpells(seen)
    local C = WFD.C
    if not C or WFD.paused or WFD.demo then return end
    C.spells = C.spells or {}
    -- (until the book has been read once, all in it was known before: the book may still be empty at login)
    seen = seen or not C.spellsRead
    local now, lvl, changed, any = time(), levelNow(), false, false
    eachSpell(function(id, name, sub, line)
        any = true
        if C.spells[id] then return end
        local e = { t = now, day = WFD:DayIndex(now), lvl = lvl, name = name, rank = (sub ~= "" and sub) or nil, line = line }
        if seen then
            e.seen = true
        else
            local b = fromTrainer(name, now)
            if b then e.cost, e.who = b.cost, b.who end
        end
        C.spells[id] = e
        changed = true
    end)
    if any then C.spellsRead = true end
    if changed then WFD:Touch() end
end

------------------------------------------------------------------------
-- Talents: one tree of nodes, the three class trees side by side (by position)
------------------------------------------------------------------------
-- node -> { rank, max, spell, name, tree } for every node with a rank
function WFD:TalentRanks()
    local CT, TR = C_ClassTalents, C_Traits
    if not (CT and TR and CT.GetActiveConfigID) then return nil end
    local config = CT.GetActiveConfigID()
    local info = config and TR.GetConfigInfo(config)
    if not (info and info.treeIDs) then return nil end
    local nodes, xs = {}, {}
    for _, treeID in ipairs(info.treeIDs) do
        for _, id in ipairs(TR.GetTreeNodes(treeID) or {}) do
            local n = TR.GetNodeInfo(config, id)
            if n and n.posX then
                xs[#xs + 1] = n.posX
                if (n.activeRank or 0) > 0 and n.activeEntry then
                    local entry = TR.GetEntryInfo(config, n.activeEntry.entryID)
                    local def = entry and entry.definitionID and TR.GetDefinitionInfo(entry.definitionID)
                    local spell = def and def.spellID
                    local name = def and def.overrideName or (spell and C_Spell and C_Spell.GetSpellName(spell))
                    nodes[id] = { rank = n.activeRank, max = n.maxRanks, spell = spell, name = name, x = n.posX }
                end
            end
        end
    end
    -- the trees stand apart by a wide gap; columns in one tree are close (600 apart)
    table.sort(xs)
    local edges = {}
    for i = 2, #xs do
        if xs[i] - xs[i - 1] > 1000 then edges[#edges + 1] = xs[i] end
    end
    for _, n in pairs(nodes) do
        local tree = 1
        for _, edge in ipairs(edges) do if n.x >= edge then tree = tree + 1 end end
        n.tree, n.x = tree, nil
    end
    return nodes
end

local function scanTalents(seen)
    local C = WFD.C
    if not C or WFD.paused or WFD.demo then return end
    local nodes = WFD:TalentRanks()
    if not nodes then return end
    C.talentRanks = C.talentRanks or {}
    C.talents = C.talents or {}
    seen = seen or not C.talentsRead
    C.talentsRead = true
    local now, lvl, changed = time(), levelNow(), false
    local day = WFD:DayIndex(now)
    for id, n in pairs(nodes) do
        local old = C.talentRanks[id] or 0
        if n.rank > old then
            C.talents[#C.talents + 1] = { t = now, day = day, lvl = lvl, node = id, spell = n.spell, name = n.name,
                rank = n.rank, max = n.max, tree = n.tree, seen = seen or nil }
            changed = true
        end
        C.talentRanks[id] = n.rank
    end
    -- (points taken back: the tree was reset)
    for id, old in pairs(C.talentRanks) do
        if not nodes[id] and old > 0 then
            C.talentRanks[id] = nil
            C.talents[#C.talents + 1] = { t = now, day = day, lvl = lvl, node = id, rank = 0, reset = true }
            changed = true
        end
    end
    if changed then WFD:Touch() end
end

------------------------------------------------------------------------
-- Events
------------------------------------------------------------------------
local pending = {}
local function soon(key, fn)
    if pending[key] or not C_Timer then return end
    pending[key] = true
    C_Timer.After(1, function()
        pending[key] = false
        local ok, err = pcall(fn, false)
        if not ok then WFD:Error("skills", err) end
    end)
end

WFD:On("SPELLS_CHANGED", function() soon("spells", scanSpells) end)
WFD:On("LEARNED_SPELL_IN_SKILL_LINE", function() soon("spells", scanSpells) end)
for _, ev in ipairs({ "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED" }) do
    WFD:On(ev, function() soon("talents", scanTalents) end)
end

WFD:OnInit(function()
    if WFD.demo then return end
    -- what is known when the diary looks at login counts as known before (learned while it was not watching)
    local ok, err = pcall(scanSpells, true)
    if not ok then WFD:Error("skills", err) end
    ok, err = pcall(scanTalents, true)
    if not ok then WFD:Error("skills", err) end
end)

------------------------------------------------------------------------
-- Reading
------------------------------------------------------------------------
-- spells and talent ranks gained on one day (not those found already known)
function WFD:SkillsOnDay(day)
    local C = self.C
    local spells, talents = {}, {}
    for id, e in pairs(C.spells or {}) do
        if e.day == day and not e.seen then spells[#spells + 1] = e end
    end
    table.sort(spells, function(a, b) return a.t < b.t end)
    for _, e in ipairs(C.talents or {}) do
        if e.day == day and not e.seen and not e.reset then talents[#talents + 1] = e end
    end
    return spells, talents
end

-- the class trees in the spellbook (the first line is the general one): names, in the book's order
local function bookTrees()
    local SB, out = C_SpellBook, {}
    if not (SB and SB.GetNumSpellBookSkillLines) then return out end
    for line = 2, SB.GetNumSpellBookSkillLines() do
        local info = SB.GetSpellBookSkillLineInfo(line)
        if info and info.name and not info.isGuild then out[#out + 1] = info.name end
    end
    return out
end

-- the talent trees now: { name, pts, talents = { {name, rank, max, ev} } }, by position as in the talent window.
-- A tree is named by an active talent that stands in the spellbook (Pyroschlag under Feuer, seen 9.12.);
-- trees without one take the names left over (the order of empty trees does not matter, they show nothing)
function WFD:TalentTrees()
    local C = self.C
    local nodes = self:TalentRanks()
    if not nodes then return nil end
    local last = {}
    for _, e in ipairs(C.talents or {}) do if not e.reset then last[e.node] = e end end
    local trees, named, used = {}, {}, {}
    for id, n in pairs(nodes) do
        local t = trees[n.tree] or { pts = 0, talents = {} }
        trees[n.tree] = t
        t.pts = t.pts + n.rank
        t.talents[#t.talents + 1] = { name = n.name or "?", rank = n.rank, max = n.max or n.rank, ev = last[id] }
        local s = n.spell and C.spells and C.spells[n.spell]
        if s and s.line and not named[n.tree] then named[n.tree] = s.line used[s.line] = true end
    end
    local left = {}
    for _, name in ipairs(bookTrees()) do if not used[name] then left[#left + 1] = name end end
    local count = math.max(3, #left + (function() local k = 0 for _ in pairs(named) do k = k + 1 end return k end)())
    local out = {}
    for i = 1, count do
        local t = trees[i] or { pts = 0, talents = {} }
        t.name = named[i]
        if not t.name and (t.pts == 0 or #left == 1) then t.name = table.remove(left, 1) end
        table.sort(t.talents, function(a, b) return (a.ev and a.ev.t or 0) > (b.ev and b.ev.t or 0) end)
        out[i] = t
    end
    -- by points, then name: the trees left over have no place of their own (the spellbook lists them in another
    -- order than the talent window, seen 9.12.), so no order by place is claimed
    table.sort(out, function(a, b)
        if a.pts ~= b.pts then return a.pts > b.pts end
        return (a.name or "~") < (b.name or "~")
    end)
    return out
end

-- what was learned since the diary began, by level, newest first:
-- { lvl, day, paid, rows = { {kind="spell"|"talent", name, rank, who, cost, max} } }
function WFD:SkillsByLevel()
    local C = self.C
    local evs = {}
    for _, e in pairs(C.spells or {}) do if not e.seen then evs[#evs + 1] = { kind = "spell", e = e } end end
    for _, e in ipairs(C.talents or {}) do
        if not e.seen and not e.reset then evs[#evs + 1] = { kind = "talent", e = e } end
    end
    table.sort(evs, function(a, b) return a.e.t > b.e.t end)
    local out, byLvl, paid = {}, {}, 0
    for _, x in ipairs(evs) do
        local e = x.e
        local lvl = e.lvl or 1
        local g = byLvl[lvl]
        if not g then
            g = { lvl = lvl, day = e.day or 1, paid = 0, rows = {} }
            byLvl[lvl] = g
            out[#out + 1] = g
        end
        if (e.day or 1) < g.day then g.day = e.day end
        g.paid = g.paid + (e.cost or 0)
        paid = paid + (e.cost or 0)
        g.rows[#g.rows + 1] = { kind = x.kind, name = e.name or "?", rank = e.rank, max = e.max, who = e.who, cost = e.cost }
    end
    table.sort(out, function(a, b) return a.lvl > b.lvl end)
    -- the spells found already known
    local old = {}
    for _, e in pairs(C.spells or {}) do if e.seen and e.name then old[#old + 1] = e end end
    table.sort(old, function(a, b) return a.name < b.name end)
    return out, paid, old
end
