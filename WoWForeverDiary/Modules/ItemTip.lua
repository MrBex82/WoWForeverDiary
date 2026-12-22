-- Lines in the tooltips of the game: when the diary first saw you find an item, and how often a creature fell.
-- It only reads what the loot tracker has kept on the days; nothing is recorded here.
local ADDON, WFD = ...
local L = WFD.L

-- item id -> { day, src, n }, built from the days and rebuilt when something new was looted
local index, indexKey

local function build()
    local C = WFD.C
    local key = (C.itemTotal or 0) .. ":" .. WFD:NumDays()
    if index and indexKey == key then return index end
    index, indexKey = {}, key
    for idx = 1, WFD:NumDays() do
        local d = C.days[idx]
        if d and d.loot then
            for id, e in pairs(d.loot) do
                local at = index[id]
                if not at then
                    at = { day = idx, src = e.src, n = 0 }
                    index[id] = at
                end
                at.n = at.n + (e.n or 0)
            end
        end
    end
    return index
end

local function addLine(tip, id)
    local C, S = WFD.C, WFD.S
    if not (C and S) or WFD.paused or WFD.demo or S.itemTip == false or not id then return end
    local at = build()[id]
    if not at then return end
    local text = format(L["In the diary: first found on %s"], WFD:DateStr(at.day))
    if at.src then text = text .. "  -  " .. format(L["from %s"], at.src) end
    tip:AddLine(text, 0.78, 0.66, 0.36)
    tip:Show()
end

local function itemIdOf(tip)
    local _, link = tip:GetItem()
    return link and tonumber(link:match("item:(%d+)"))
end

WFD:OnInit(function()
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tip, data)
            if tip ~= GameTooltip and tip ~= ItemRefTooltip then return end
            pcall(addLine, tip, data and data.id)
        end)
    else
        for _, tip in ipairs({ GameTooltip, ItemRefTooltip }) do
            if tip and tip.HookScript then
                tip:HookScript("OnTooltipSetItem", function(self) pcall(function() addLine(self, itemIdOf(self)) end) end)
            end
        end
    end
end)

------------------------------------------------------------------------
-- A line in the tooltip of a creature: how often it fell to me, and whether I am a connoisseur of it.
-- (Inside instances the game may keep the creature a secret: then there is no line.)
------------------------------------------------------------------------
local function addUnitLine(tip, guid)
    local C, S = WFD.C, WFD.S
    if not (C and S) or WFD.paused or WFD.demo or S.unitTip == false then return end
    local kind, id = WFD:ParseGUID(guid)
    if kind ~= "Creature" or not id then return end
    local m = C.mobs and C.mobs[id]
    if not (m and (m.kills or 0) > 0) then return end
    local text = WFD:Count("Slain %d times", m.kills)
    if WFD:MobStage(m) == 3 then text = text .. "  -  " .. L["Connoisseur"] end
    tip:AddLine(L["Diary"] .. ": " .. text, 0.78, 0.66, 0.36)
    tip:Show()
end

------------------------------------------------------------------------
-- Lines in the tooltip of a player I travelled with: how often, when and where last, and my note.
-- (While the game keeps the player or the name a secret there is no line.)
------------------------------------------------------------------------
local function addCompanionLine(tip, guid)
    local C, S = WFD.C, WFD.S
    if not (C and S) or WFD.paused or WFD.demo or S.companionTip == false then return end
    if type(guid) ~= "string" or (issecretvalue and issecretvalue(guid)) or guid:sub(1, 7) ~= "Player-" then return end
    local _, unit = tip:GetUnit()
    if (issecretvalue and issecretvalue(unit)) or type(unit) ~= "string" then return end
    local key = WFD:CompanionOf(unit)
    if not key then return end
    tip:AddLine(L["Diary"] .. ": " .. WFD:CompanionLine(key), 0.78, 0.66, 0.36, true)
    local note = WFD:CompanionNote(key)
    if note then tip:AddLine(note, 0.90, 0.84, 0.70, true) end
    tip:Show()
end

WFD:OnInit(function()
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType
        and Enum.TooltipDataType.Unit then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tip, data)
            if tip ~= GameTooltip then return end
            pcall(addUnitLine, tip, data and data.guid)
            pcall(addCompanionLine, tip, data and data.guid)
        end)
    elseif type(GameTooltip) == "table" and GameTooltip.HookScript then
        GameTooltip:HookScript("OnTooltipSetUnit", function(self)
            pcall(function()
                local _, unit = self:GetUnit()
                if unit then addUnitLine(self, UnitGUID(unit)) end
            end)
            pcall(function()
                local _, unit = self:GetUnit()
                if unit then addCompanionLine(self, UnitGUID(unit)) end
            end)
        end)
    end
end)
