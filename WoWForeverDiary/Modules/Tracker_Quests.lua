-- Quest book: accepted, completed, abandoned
local ADDON, WFD = ...
local L = WFD.L
local time, format = time, string.format

local snapshot = {}      -- questID -> true (currently visible in the log)
local titles = {}        -- questID -> title
local detailTitle, completeTitle
local detailText, detailNpc       -- what the quest giver said, for a quote in the diary
local rewardText                  -- what was said at the hand-in, the end of a quest story (N2)
local pendingReward

-- A trace of what the game reported about quests, kept with the character (the last 40 lines), so a missed
-- acceptance can be read in the game with /wfd questcheck (play test 6.12.: quests of day 10 came in without
-- time, place and giver)
local function trace(text)
    local C = WFD.C
    if not C or WFD.demo then return end
    C.qtrace = C.qtrace or {}
    local t = C.qtrace
    t[#t + 1] = date("%H:%M:%S ") .. text
    while #t > 40 do table.remove(t, 1) end
end

-- Right after a login or a loading screen the quest log is not to be trusted: it may still be empty or only half
-- read, and the place is not known yet (the map is the continent). Until the world has settled, a quest found
-- in the log is one taken earlier, and one missing from it is not given up.
local settled = false
local scan

-- the area a map belongs to: a zone or a place inside one, never a continent or the world (map types below 3)
local function zoneMap(map)
    if not map then return nil end
    local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
    if info and info.mapType and info.mapType < 3 then return nil end
    return map
end

-- is the character still on the quest, whatever the log shows just now (a collapsed heading, a loading screen)?
local function onQuest(qid)
    if C_QuestLog and C_QuestLog.IsOnQuest then return C_QuestLog.IsOnQuest(qid) and true or false end
    if GetQuestLogIndexByID then return (GetQuestLogIndexByID(qid) or 0) > 0 end
    return false
end

local QUEST_STEPS = { [1] = true, [10] = true, [25] = true, [50] = true, [100] = true, [200] = true, [300] = true }

local function record(id, title, level)
    local C = WFD.C
    local q = C.quests[id]
    if not q then
        q = { title = title }
        C.quests[id] = q
    end
    if title and title ~= "" then q.title = title end
    if level and level > 0 then q.level = level end
    return q
end

-- the opening words of a quest text: one or two sentences, never more than about 160 letters
function WFD:QuoteOf(text)
    if not text or text == "" then return nil end
    text = text:gsub("[\r\n]+", " "):gsub("%s+", " "):gsub("^%s+", "")
    local out = ""
    for sentence in text:gmatch("[^%.!%?]+[%.!%?]+[\"']?") do
        local try = (out == "") and sentence:gsub("^%s+", "") or (out .. sentence)
        if #out >= 40 or #try > 160 then break end
        out = try
    end
    if out == "" then out = text end
    if #out > 160 then
        out = out:sub(1, 157):gsub("[%z\128-\191]*$", ""):gsub("[\192-\255][\128-\191]*$", ""):gsub("%s+%S*$", "") .. " ..."
    end
    return out
end

-- The game's event and the look at the quest log both report a new quest: noted[id] keeps it to once
-- per session. A quest that turns up in the log without the event was accepted in an earlier session
-- (q.open, or for older diaries: accepted and neither done nor abandoned) and is not noted again.
-- The event itself always counts, so a q.open left over from a turn-in the diary missed (demo mode)
-- cannot swallow the next time a repeatable quest is taken.
local noted = {}
local function accepted(id, title, byEvent, header)
    if WFD.paused or not id or noted[id] then return end
    noted[id] = true
    local C = WFD.C
    local q = C.quests[id]
    if not byEvent and q and (q.open or (q.acc and not q.done and not q.abandoned)) then
        q.open = true
        return
    end
    q = record(id, title or titles[id])
    q.acc = time()
    -- (taken by the game's event, or found in the log later: then the time is when it was found)
    q.accFrom = (not byEvent) and "log" or nil
    q.open = true
    q.abandoned = nil
    -- the place: where you are, else the heading it stands under in the log; never an area known taken away
    if WFD.zoneName then q.zone, q.zoneFrom = WFD.zoneName, nil
    elseif not q.zone and header and header ~= "" then q.zone, q.zoneFrom = header, "log" end
    local npc = WFD.lastNPC
    if npc and time() - npc.t < 30 then q.giver = npc.key end
    if detailText and (q.title == detailTitle) then
        q.quote = WFD:QuoteOf(detailText)
        q.giverName = detailNpc
    end
    local map, x, y = WFD:PlayerPos()
    if zoneMap(map) then q.map, q.x, q.y = map, x, y end
    trace(format("%s %d %s zone=%s map=%s giver=%s", byEvent and "ACCEPTED" or "LOG-NEW", id, tostring(q.title),
        tostring(q.zone), tostring(map), tostring(q.giver)))
    local d = WFD:Day()
    d.qa[#d.qa + 1] = id
    WFD:Log("quest", format(L["Quest accepted: %s"], q.title or ("#" .. id)))
end

function scan(initial)
    initial = initial or not settled
    local seen = {}
    local num = 0
    if GetNumQuestLogEntries then
        num = GetNumQuestLogEntries()
    elseif C_QuestLog and C_QuestLog.GetNumQuestLogEntries then
        num = C_QuestLog.GetNumQuestLogEntries()
    end
    -- (the heading a quest stands under in the log: in this game the area it belongs to, or a kind like a class)
    local header
    for i = 1, num do
        -- "_" must stay local: writing the global "_" taints Blizzard's own code and gets the addon blocked
        local title, level, isHeader, qid, _
        if GetQuestLogTitle then
            title, level, _, isHeader, _, _, _, qid = GetQuestLogTitle(i)
        elseif C_QuestLog and C_QuestLog.GetInfo then
            local info = C_QuestLog.GetInfo(i)
            if info then title, level, isHeader, qid = info.title, info.level, info.isHeader, info.questID end
        end
        if isHeader then header = title end
        if not isHeader and qid and qid > 0 then
            seen[qid] = true
            titles[qid] = title
            if not snapshot[qid] then
                if initial then
                    record(qid, title, level).open = true
                else
                    record(qid, title, level)
                    accepted(qid, title, false, header)
                end
            end
            -- a quest without an area (taken in before the place was known, or found in the log at login) takes
            -- the heading it stands under (play test 6.12.: quests of day 10 stood under "Before the diary")
            local q = WFD.C.quests[qid]
            if q and not q.zone and header and header ~= "" then q.zone, q.zoneFrom = header, "log" end
        end
    end
    -- removed from log: turned in or abandoned (not while the world is loading: the log may be empty then)
    for qid in pairs(snapshot) do
        if not seen[qid] then
            if initial or onQuest(qid) then
                seen[qid] = true        -- merely hidden by a collapsed header, or the log is not read yet
            else
                noted[qid] = nil        -- taken again later, it counts again
                C_Timer.After(1.5, function()
                    -- back in the log meanwhile, or still on it: nothing was given up
                    if snapshot[qid] or onQuest(qid) then return end
                    local q = WFD.C and WFD.C.quests[qid]
                    if q and q.open and not WFD.paused then
                        q.open = nil
                        q.abandoned = time()
                        trace(format("GONE %d %s", qid, tostring(q.title)))
                        WFD:Log("quest", format(L["Quest abandoned: %s"], q.title or ("#" .. qid)))
                    end
                end)
            end
        end
    end
    snapshot = seen
    WFD.questLog = seen          -- (what stands in the quest log now: the quest book calls only these open)
end

-- is the quest in the log now? Live for this character once the log was read; before that (and in a demo) the
-- last known state the diary kept (q.open)
function WFD:InQuestLog(id, q)
    if self.questLog and not self.demo then return self.questLog[id] == true end
    return q and q.open and true or false
end

WFD:OnInit(function()
    scan(true)
    -- (a continent kept as the place of a quest, from before play test 6.12.: it says nothing, so it goes)
    for _, q in pairs(WFD.C.quests or {}) do
        if q.map and not zoneMap(q.map) then q.map, q.x, q.y = nil, nil, nil end
    end
end)

-- a loading screen: the log is read again once the world has settled (a few seconds after it is entered)
WFD:On("PLAYER_LEAVING_WORLD", function() settled = false end)
WFD:On("PLAYER_ENTERING_WORLD", function()
    settled = false
    trace("ENTERING_WORLD")
    C_Timer.After(3, function()
        scan(true)
        settled = true
    end)
end)

WFD:On("QUEST_DETAIL", function()
    detailTitle = GetTitleText()
    detailText = GetQuestText and GetQuestText() or nil
    detailNpc = UnitName("questnpc") or UnitName("npc")
    trace(format("DETAIL %s npc=%s", tostring(detailTitle), tostring(detailNpc)))
end)
WFD:On("QUEST_COMPLETE", function()
    completeTitle = GetTitleText()
    rewardText = GetRewardText and GetRewardText() or nil
end)
WFD:On("QUEST_PROGRESS", function() completeTitle = GetTitleText() end)

WFD:On("QUEST_ACCEPTED", function(_, a, b)
    local qid = b or a
    trace(format("QUEST_ACCEPTED %s %s", tostring(a), tostring(b)))
    if type(qid) == "number" and qid > 0 and detailTitle and not titles[qid] then
        titles[qid] = detailTitle
    end
    if type(qid) == "number" and qid > 0 then accepted(qid, titles[qid], true) end
    scan(false)
end)
WFD:On("QUEST_LOG_UPDATE", function() scan(false) end)

-- remember which reward the player picked
if hooksecurefunc then
    pcall(hooksecurefunc, "GetQuestReward", function(choice)
        local link
        if choice and choice > 0 and GetQuestItemLink then
            link = GetQuestItemLink("choice", choice)
        end
        if not link and GetNumQuestRewards and GetNumQuestRewards() > 0 then
            link = GetQuestItemLink("reward", 1)
        end
        pendingReward = link
    end)
end

WFD:On("QUEST_TURNED_IN", function(_, id, xp, money)
    if WFD.paused or not WFD.C or not id then return end
    local C = WFD.C
    local q = record(id, titles[id] or completeTitle)
    q.done = time()
    q.open = nil
    q.abandoned = nil
    q.xp = xp
    q.money = money
    q.reward = pendingReward
    pendingReward = nil
    -- the closing words, only when they belong to this quest (the window shown last had its title)
    if rewardText and completeTitle and q.title == completeTitle then q.endQuote = WFD:QuoteOf(rewardText) end
    rewardText = nil
    local npc = WFD.lastNPC
    if npc and time() - npc.t < 60 then q.turnin = npc.key end
    local map, x, y = WFD:PlayerPos()
    if map then q.dmap, q.dx, q.dy = map, x, y end
    q.zone = q.zone or WFD.zoneName

    local d = WFD:Day()
    d.qd[#d.qd + 1] = id
    C.questTotal = (C.questTotal or 0) + 1
    WFD:Log("quest", format(L["Quest completed: %s"], q.title or ("#" .. id)))
    if QUEST_STEPS[C.questTotal] then
        if C.questTotal == 1 then
            WFD:Milestone("quest", format(L["First quest completed: %s"], q.title or "?"), true)
        else
            WFD:Milestone("quest", format(L["%d quests completed"], C.questTotal), false)
        end
    end
    WFD:Touch()
end)

-- /wfd questcheck: what the diary keeps of each quest in the log (to measure, not to guess: area, taken, done,
-- on which days it was noted as taken), then the last lines of the trace
function WFD:QuestReport()
    local C = self.C
    if not C then return end
    local takenOn = {}
    for idx, d in pairs(C.days or {}) do
        for _, id in ipairs(d.qa or {}) do
            takenOn[id] = takenOn[id] and (takenOn[id] .. "," .. idx) or tostring(idx)
        end
    end
    local function when(t) return t and date("%d.%m. %H:%M", t) or "-" end
    local n = 0
    for id, q in pairs(C.quests or {}) do
        if self:InQuestLog(id, q) or not q.zone then
            n = n + 1
            print(format("|cffffd100%d|r %s  zone=%s%s  acc=%s%s  done=%s  gone=%s  open=%s  map=%s  giver=%s  days=%s", id,
                tostring(q.title), tostring(q.zone), q.zoneFrom and ("(" .. q.zoneFrom .. ")") or "", when(q.acc),
                q.accFrom and ("(" .. q.accFrom .. ")") or "", when(q.done), when(q.abandoned), tostring(q.open),
                tostring(q.map), tostring(q.giver), takenOn[id] or "-"))
        end
    end
    print("|cffffd100WoW Forever Diary:|r " .. format(L["%d quests in the log or without an area"], n))
    local t = C.qtrace or {}
    print("|cffffd100WoW Forever Diary:|r " .. format(L["Quest trace, last %d lines:"], math.min(#t, 20)))
    for i = math.max(1, #t - 19), #t do print("  " .. t[i]) end
end
-- Quest book: accepted, completed, abandoned
local ADDON, WFD = ...
local L = WFD.L
local time, format = time, string.format

local snapshot = {}      -- questID -> true (currently visible in the log)
local titles = {}        -- questID -> title
local detailTitle, completeTitle
local detailText, detailNpc       -- what the quest giver said, for a quote in the diary
local rewardText                  -- what was said at the hand-in, the end of a quest story (N2)
local pendingReward

-- A trace of what the game reported about quests, kept with the character (the last 40 lines), so a missed
-- acceptance can be read in the game with /wfd questcheck (play test 6.12.: quests of day 10 came in without
-- time, place and giver)
local function trace(text)
    local C = WFD.C
    if not C or WFD.demo then return end
    C.qtrace = C.qtrace or {}
    local t = C.qtrace
    t[#t + 1] = date("%H:%M:%S ") .. text
    while #t > 40 do table.remove(t, 1) end
end

-- Right after a login or a loading screen the quest log is not to be trusted: it may still be empty or only half
-- read, and the place is not known yet (the map is the continent). Until the world has settled, a quest found
-- in the log is one taken earlier, and one missing from it is not given up.
local settled = false
local scan

-- the area a map belongs to: a zone or a place inside one, never a continent or the world (map types below 3)
local function zoneMap(map)
    if not map then return nil end
    local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
    if info and info.mapType and info.mapType < 3 then return nil end
    return map
end

-- is the character still on the quest, whatever the log shows just now (a collapsed heading, a loading screen)?
local function onQuest(qid)
    if C_QuestLog and C_QuestLog.IsOnQuest then return C_QuestLog.IsOnQuest(qid) and true or false end
    if GetQuestLogIndexByID then return (GetQuestLogIndexByID(qid) or 0) > 0 end
    return false
end

local QUEST_STEPS = { [1] = true, [10] = true, [25] = true, [50] = true, [100] = true, [200] = true, [300] = true }

local function record(id, title, level)
    local C = WFD.C
    local q = C.quests[id]
    if not q then
        q = { title = title }
        C.quests[id] = q
    end
    if title and title ~= "" then q.title = title end
    if level and level > 0 then q.level = level end
    return q
end

-- the opening words of a quest text: one or two sentences, never more than about 160 letters
function WFD:QuoteOf(text)
    if not text or text == "" then return nil end
    text = text:gsub("[\r\n]+", " "):gsub("%s+", " "):gsub("^%s+", "")
    local out = ""
    for sentence in text:gmatch("[^%.!%?]+[%.!%?]+[\"']?") do
        local try = (out == "") and sentence:gsub("^%s+", "") or (out .. sentence)
        if #out >= 40 or #try > 160 then break end
        out = try
    end
    if out == "" then out = text end
    if #out > 160 then
        out = out:sub(1, 157):gsub("[%z\128-\191]*$", ""):gsub("[\192-\255][\128-\191]*$", ""):gsub("%s+%S*$", "") .. " ..."
    end
    return out
end

-- The game's event and the look at the quest log both report a new quest: noted[id] keeps it to once
-- per session. A quest that turns up in the log without the event was accepted in an earlier session
-- (q.open, or for older diaries: accepted and neither done nor abandoned) and is not noted again.
-- The event itself always counts, so a q.open left over from a turn-in the diary missed (demo mode)
-- cannot swallow the next time a repeatable quest is taken.
local noted = {}
local function accepted(id, title, byEvent, header)
    if WFD.paused or not id or noted[id] then return end
    noted[id] = true
    local C = WFD.C
    local q = C.quests[id]
    if not byEvent and q and (q.open or (q.acc and not q.done and not q.abandoned)) then
        q.open = true
        return
    end
    q = record(id, title or titles[id])
    q.acc = time()
    -- (taken by the game's event, or found in the log later: then the time is when it was found)
    q.accFrom = (not byEvent) and "log" or nil
    q.open = true
    q.abandoned = nil
    -- the place: where you are, else the heading it stands under in the log; never an area known taken away
    if WFD.zoneName then q.zone, q.zoneFrom = WFD.zoneName, nil
    elseif not q.zone and header and header ~= "" then q.zone, q.zoneFrom = header, "log" end
    local npc = WFD.lastNPC
    if npc and time() - npc.t < 30 then q.giver = npc.key end
    if detailText and (q.title == detailTitle) then
        q.quote = WFD:QuoteOf(detailText)
        q.giverName = detailNpc
    end
    local map, x, y = WFD:PlayerPos()
    if zoneMap(map) then q.map, q.x, q.y = map, x, y end
    trace(format("%s %d %s zone=%s map=%s giver=%s", byEvent and "ACCEPTED" or "LOG-NEW", id, tostring(q.title),
        tostring(q.zone), tostring(map), tostring(q.giver)))
    local d = WFD:Day()
    d.qa[#d.qa + 1] = id
    WFD:Log("quest", format(L["Quest accepted: %s"], q.title or ("#" .. id)))
end

function scan(initial)
    initial = initial or not settled
    local seen = {}
    local num = 0
    if GetNumQuestLogEntries then
        num = GetNumQuestLogEntries()
    elseif C_QuestLog and C_QuestLog.GetNumQuestLogEntries then
        num = C_QuestLog.GetNumQuestLogEntries()
    end
    -- (the heading a quest stands under in the log: in this game the area it belongs to, or a kind like a class)
    local header
    for i = 1, num do
        -- "_" must stay local: writing the global "_" taints Blizzard's own code and gets the addon blocked
        local title, level, isHeader, qid, _
        if GetQuestLogTitle then
            title, level, _, isHeader, _, _, _, qid = GetQuestLogTitle(i)
        elseif C_QuestLog and C_QuestLog.GetInfo then
            local info = C_QuestLog.GetInfo(i)
            if info then title, level, isHeader, qid = info.title, info.level, info.isHeader, info.questID end
        end
        if isHeader then header = title end
        if not isHeader and qid and qid > 0 then
            seen[qid] = true
            titles[qid] = title
            if not snapshot[qid] then
                if initial then
                    record(qid, title, level).open = true
                else
                    record(qid, title, level)
                    accepted(qid, title, false, header)
                end
            end
            -- a quest without an area (taken in before the place was known, or found in the log at login) takes
            -- the heading it stands under (play test 6.12.: quests of day 10 stood under "Before the diary")
            local q = WFD.C.quests[qid]
            if q and not q.zone and header and header ~= "" then q.zone, q.zoneFrom = header, "log" end
        end
    end
    -- removed from log: turned in or abandoned (not while the world is loading: the log may be empty then)
    for qid in pairs(snapshot) do
        if not seen[qid] then
            if initial or onQuest(qid) then
                seen[qid] = true        -- merely hidden by a collapsed header, or the log is not read yet
            else
                noted[qid] = nil        -- taken again later, it counts again
                C_Timer.After(1.5, function()
                    -- back in the log meanwhile, or still on it: nothing was given up
                    if snapshot[qid] or onQuest(qid) then return end
                    local q = WFD.C and WFD.C.quests[qid]
                    if q and q.open and not WFD.paused then
                        q.open = nil
                        q.abandoned = time()
                        trace(format("GONE %d %s", qid, tostring(q.title)))
                        WFD:Log("quest", format(L["Quest abandoned: %s"], q.title or ("#" .. qid)))
                    end
                end)
            end
        end
    end
    snapshot = seen
    WFD.questLog = seen          -- (what stands in the quest log now: the quest book calls only these open)
end

-- is the quest in the log now? Live for this character once the log was read; before that (and in a demo) the
-- last known state the diary kept (q.open)
function WFD:InQuestLog(id, q)
    if self.questLog and not self.demo then return self.questLog[id] == true end
    return q and q.open and true or false
end

WFD:OnInit(function()
    scan(true)
    -- (a continent kept as the place of a quest, from before play test 6.12.: it says nothing, so it goes)
    for _, q in pairs(WFD.C.quests or {}) do
        if q.map and not zoneMap(q.map) then q.map, q.x, q.y = nil, nil, nil end
    end
end)

-- a loading screen: the log is read again once the world has settled (a few seconds after it is entered)
WFD:On("PLAYER_LEAVING_WORLD", function() settled = false end)
WFD:On("PLAYER_ENTERING_WORLD", function()
    settled = false
    trace("ENTERING_WORLD")
    C_Timer.After(3, function()
        scan(true)
        settled = true
    end)
end)

WFD:On("QUEST_DETAIL", function()
    detailTitle = GetTitleText()
    detailText = GetQuestText and GetQuestText() or nil
    detailNpc = UnitName("questnpc") or UnitName("npc")
    trace(format("DETAIL %s npc=%s", tostring(detailTitle), tostring(detailNpc)))
end)
WFD:On("QUEST_COMPLETE", function()
    completeTitle = GetTitleText()
    rewardText = GetRewardText and GetRewardText() or nil
end)
WFD:On("QUEST_PROGRESS", function() completeTitle = GetTitleText() end)

WFD:On("QUEST_ACCEPTED", function(_, a, b)
    local qid = b or a
    trace(format("QUEST_ACCEPTED %s %s", tostring(a), tostring(b)))
    if type(qid) == "number" and qid > 0 and detailTitle and not titles[qid] then
        titles[qid] = detailTitle
    end
    if type(qid) == "number" and qid > 0 then accepted(qid, titles[qid], true) end
    scan(false)
end)
WFD:On("QUEST_LOG_UPDATE", function() scan(false) end)

-- remember which reward the player picked
if hooksecurefunc then
    pcall(hooksecurefunc, "GetQuestReward", function(choice)
        local link
        if choice and choice > 0 and GetQuestItemLink then
            link = GetQuestItemLink("choice", choice)
        end
        if not link and GetNumQuestRewards and GetNumQuestRewards() > 0 then
            link = GetQuestItemLink("reward", 1)
        end
        pendingReward = link
    end)
end

WFD:On("QUEST_TURNED_IN", function(_, id, xp, money)
    if WFD.paused or not WFD.C or not id then return end
    local C = WFD.C
    local q = record(id, titles[id] or completeTitle)
    q.done = time()
    q.open = nil
    q.abandoned = nil
    q.xp = xp
    q.money = money
    q.reward = pendingReward
    pendingReward = nil
    -- the closing words, only when they belong to this quest (the window shown last had its title)
    if rewardText and completeTitle and q.title == completeTitle then q.endQuote = WFD:QuoteOf(rewardText) end
    rewardText = nil
    local npc = WFD.lastNPC
    if npc and time() - npc.t < 60 then q.turnin = npc.key end
    local map, x, y = WFD:PlayerPos()
    if map then q.dmap, q.dx, q.dy = map, x, y end
    q.zone = q.zone or WFD.zoneName

    local d = WFD:Day()
    d.qd[#d.qd + 1] = id
    C.questTotal = (C.questTotal or 0) + 1
    WFD:Log("quest", format(L["Quest completed: %s"], q.title or ("#" .. id)))
    if QUEST_STEPS[C.questTotal] then
        if C.questTotal == 1 then
            WFD:Milestone("quest", format(L["First quest completed: %s"], q.title or "?"), true)
        else
            WFD:Milestone("quest", format(L["%d quests completed"], C.questTotal), false)
        end
    end
    WFD:Touch()
end)

-- /wfd questcheck: what the diary keeps of each quest in the log (to measure, not to guess: area, taken, done,
-- on which days it was noted as taken), then the last lines of the trace
function WFD:QuestReport()
    local C = self.C
    if not C then return end
    local takenOn = {}
    for idx, d in pairs(C.days or {}) do
        for _, id in ipairs(d.qa or {}) do
            takenOn[id] = takenOn[id] and (takenOn[id] .. "," .. idx) or tostring(idx)
        end
    end
    local function when(t) return t and date("%d.%m. %H:%M", t) or "-" end
    local n = 0
    for id, q in pairs(C.quests or {}) do
        if self:InQuestLog(id, q) or not q.zone then
            n = n + 1
            print(format("|cffffd100%d|r %s  zone=%s%s  acc=%s%s  done=%s  gone=%s  open=%s  map=%s  giver=%s  days=%s", id,
                tostring(q.title), tostring(q.zone), q.zoneFrom and ("(" .. q.zoneFrom .. ")") or "", when(q.acc),
                q.accFrom and ("(" .. q.accFrom .. ")") or "", when(q.done), when(q.abandoned), tostring(q.open),
                tostring(q.map), tostring(q.giver), takenOn[id] or "-"))
        end
    end
    print("|cffffd100WoW Forever Diary:|r " .. format(L["%d quests in the log or without an area"], n))
    local t = C.qtrace or {}
    print("|cffffd100WoW Forever Diary:|r " .. format(L["Quest trace, last %d lines:"], math.min(#t, 20)))
    for i = math.max(1, #t - 19), #t do print("  " .. t[i]) end
end

-- Quest stories (N2): quests that hang together, told as one story in the chronicle.
-- The game names no quest before another, so the diary links them by what it saw: a quest taken from the person
-- I had just handed one in to, within two minutes, carries that story on. Where that person gave more than one,
-- only one with the same title counts (Die Legende von Stalvan), else none. A story needs three parts.
-- Nothing new is kept for this: it is read from the quest book each time it changed, old diaries included.

local WINDOW = 120          -- seconds between a hand-in and the next quest taken there
local MIN_PARTS = 3

local cache, cacheC, cacheSig

-- what changes the stories: a quest taken, handed in, or a person learned
local function signature(quests)
    local n, sum = 0, 0
    for _, q in pairs(quests) do
        n = n + 1
        sum = sum + (q.acc or 0) % 100000 + (q.done or 0) % 100000 + (q.open and 1 or 0)
    end
    return n .. ":" .. sum
end

local function build(C)
    local quests = C.quests or {}
    -- the quests each person gave, with the time they were taken
    local byGiver = {}
    for id, q in pairs(quests) do
        if type(q) == "table" and q.giver and q.acc then
            local l = byGiver[q.giver]
            if not l then l = {} byGiver[q.giver] = l end
            l[#l + 1] = id
        end
    end
    local nextOf, prevOf = {}, {}
    for id, a in pairs(quests) do
        if type(a) == "table" and a.done and a.turnin and byGiver[a.turnin] then
            local cands = {}
            for _, bid in ipairs(byGiver[a.turnin]) do
                local b = quests[bid]
                if bid ~= id and b.acc >= a.done and b.acc - a.done <= WINDOW then cands[#cands + 1] = bid end
            end
            local pick
            if #cands == 1 then
                pick = cands[1]
            else
                for _, bid in ipairs(cands) do
                    if quests[bid].title and quests[bid].title == a.title then pick = bid break end
                end
            end
            if pick then
                -- one quest carries on one story: the hand-in closest before it wins
                local old = prevOf[pick]
                if not old or quests[old].done < a.done then
                    if old then nextOf[old] = nil end
                    prevOf[pick] = id
                    nextOf[id] = pick
                end
            end
        end
    end
    local out = {}
    for id in pairs(nextOf) do
        if not prevOf[id] then
            local parts, seen, cur = {}, {}, id
            while cur and not seen[cur] do
                seen[cur] = true
                parts[#parts + 1] = cur
                cur = nextOf[cur]
            end
            if #parts >= MIN_PARTS then
                local first, last = quests[parts[1]], quests[parts[#parts]]
                local s = { parts = parts, title = first.title, done = last.done and true or false,
                    t0 = first.acc or first.done, t1 = last.done or last.acc }
                -- the places and people in the order they came up; xp, money and rewards together
                local zones, zseen, people, pseen, xp, money, rewards = {}, {}, {}, {}, 0, 0, {}
                local function person(key)
                    local n = key and C.npcs and C.npcs[key]
                    if n and not n.obj and n.name and not pseen[key] then pseen[key] = true people[#people + 1] = key end
                end
                for _, pid in ipairs(parts) do
                    local q = quests[pid]
                    if q.zone and not zseen[q.zone] then zseen[q.zone] = true zones[#zones + 1] = q.zone end
                    person(q.giver)
                    person(q.turnin)
                    xp = xp + (q.xp or 0)
                    money = money + (q.money or 0)
                    if q.reward then rewards[#rewards + 1] = q.reward end
                end
                s.zones, s.people, s.xp, s.money, s.rewards = zones, people, xp, money, rewards
                -- the words at the start and at the end: the first part that has them, the last that has them
                for _, pid in ipairs(parts) do
                    local q = quests[pid]
                    if q.quote then s.quote, s.quoteBy = q.quote, q.giverName or q.giver break end
                end
                if s.done then
                    for i = #parts, 1, -1 do
                        local q = quests[parts[i]]
                        if q.endQuote then s.endQuote, s.endBy = q.endQuote, q.turnin break end
                    end
                end
                s.key = tostring(parts[1])
                out[#out + 1] = s
            end
        end
    end
    table.sort(out, function(a, b) return (a.t0 or 0) > (b.t0 or 0) end)
    return out
end

-- the stories of this character, newest first
function WFD:QuestStories(C)
    C = C or self.C
    if not C or not C.quests then return {} end
    local sig = signature(C.quests)
    if cache and cacheC == C and cacheSig == sig then return cache end
    cache, cacheC, cacheSig = build(C), C, sig
    return cache
end

function WFD:QuestStory(key)
    for _, s in ipairs(self:QuestStories()) do if s.key == key then return s end end
end

-- the name of whoever said a quote: kept as a name, or a person of the register
function WFD:StoryPerson(who)
    if type(who) == "string" and not (self.C.npcs and self.C.npcs[who]) then return who end
    local n = who and self.C.npcs and self.C.npcs[who]
    return n and not n.obj and n.name or nil
end
