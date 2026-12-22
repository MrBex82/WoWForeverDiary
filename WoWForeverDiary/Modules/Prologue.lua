------------------------------------------------------------------------
-- WoW Forever Diary - Before the diary
-- What the game still knows of the time the diary did not see: the time played (/played) and the quests
-- completed (C_QuestLog.GetAllCompletedQuestIDs, without day or place), and a prologue in one's own words
------------------------------------------------------------------------
local ADDON, WFD = ...

local MAX_PROLOGUE = 8000

-- time online the diary counted, all days
function WFD:DiaryOnline()
    local s = 0
    for _, d in pairs(self.C.days or {}) do s = s + (d.online or 0) end
    return s
end

------------------------------------------------------------------------
-- The time played: the game answers /played in the chat; each answer is kept (also when the player asks)
------------------------------------------------------------------------
WFD:On("TIME_PLAYED_MSG", function(_, total)
    local C = WFD.C
    if not C or WFD.demo or type(total) ~= "number" then return end
    C.played = { total = total, t = time(), diary = WFD:DiaryOnline() }
    WFD:Signal("played")
end)

-- the game's answer goes to the chat: asked only on a click
function WFD:AskPlayed()
    if RequestTimePlayed then RequestTimePlayed() end
end

-- { total, diary, without, t } from the last answer, or nil
function WFD:PlayedSplit()
    local p = self.C.played
    if not p then return nil end
    return { total = p.total, diary = p.diary, without = math.max(0, p.total - p.diary), t = p.t }
end

------------------------------------------------------------------------
-- Quests the game counts as completed that the diary did not see done
------------------------------------------------------------------------
local asked = {}
function WFD:UnseenQuests()
    local QL = C_QuestLog
    if not (QL and QL.GetAllCompletedQuestIDs) then return nil end
    local done = self.C.quests or {}
    local ids, titles, waiting = {}, {}, 0
    for _, id in ipairs(QL.GetAllCompletedQuestIDs() or {}) do
        if not (done[id] and done[id].done) then
            ids[#ids + 1] = id
            local title = QL.GetTitleForQuestID and QL.GetTitleForQuestID(id)
            if title and title ~= "" then
                titles[#titles + 1] = title
            elseif QL.RequestLoadQuestByID and not asked[id] then
                -- (a title the game has not loaded comes later, QUEST_DATA_LOAD_RESULT)
                asked[id] = true
                QL.RequestLoadQuestByID(id)
                waiting = waiting + 1
            end
        end
    end
    -- a quest repeated under one name is named once
    local seen, names = {}, {}
    for _, t in ipairs(titles) do
        if not seen[t] then seen[t] = true names[#names + 1] = t end
    end
    table.sort(names)
    return { n = #ids, names = names, waiting = waiting }
end

local pending = false
WFD:On("QUEST_DATA_LOAD_RESULT", function()
    if pending or not C_Timer then return end
    pending = true
    C_Timer.After(0.5, function()
        pending = false
        WFD:Signal("questtitles")
    end)
end)

------------------------------------------------------------------------
-- The prologue
------------------------------------------------------------------------
function WFD:Prologue() return self.C.prologue or "" end

function WFD:SetPrologue(text)
    text = self:CutText(text or "", MAX_PROLOGUE)
    self.C.prologue = text ~= "" and text or nil
    self:Touch()
end
WFD.MAX_PROLOGUE = MAX_PROLOGUE
