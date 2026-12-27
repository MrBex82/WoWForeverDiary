-- Pictures: a screenshot of the player leaves the place and the hour in the day (d.shots), so the diary can say where
-- a picture was taken. The game tells only that one was taken (SCREENSHOT_SUCCEEDED carries no name of a file), and an
-- addon cannot show the file: the picture itself stays in the folder of the game.
local ADDON, WFD = ...
local L = WFD.L

local MAX_A_DAY = 40
local SAME = 120          -- seconds: several pictures in a row at one place are one entry

------------------------------------------------------------------------
-- A picture of the world alone: for a moment the interface is made invisible and the names over the heads are switched
-- off, so nobody's name and no chat is in it (22.12.2026). The interface is only made transparent, not hidden: hiding
-- it would close the open windows (a trade, a quest, the loot). It comes back when the game has the picture, when a
-- fight begins, and in any case after two seconds. The settings of the names are kept in the saved file until they
-- are back, so that even a game that ends in this very moment leaves nothing switched off.
------------------------------------------------------------------------
local NAMES = { "UnitNameOwn", "UnitNameFriendlyPlayerName", "UnitNameEnemyPlayerName", "UnitNameFriendlyPetName",
    "UnitNameEnemyPetName", "UnitNameFriendlyGuardianName", "UnitNameEnemyGuardianName", "UnitNameFriendlyTotemName",
    "UnitNameEnemyTotemName", "UnitNameFriendlyMinionName", "UnitNameEnemyMinionName", "UnitNameNonCombatCreatureName",
    "UnitNameNPC", "UnitNameInteractiveNPC", "UnitNameHostleNPC", "UnitNameFriendlySpecialNPCName",          -- (the game spells it so)
    "chatBubbles", "chatBubblesParty",          -- (a bubble that would open after the others are faded)
    "nameplateShowAll", "nameplateShowFriends", "nameplateShowFriendlyPlayers", "nameplateShowEnemies" }
-- What is no switch but a number. The game keeps the name over the chosen target even with all names off, and numbers of
-- the fight and experience float on for a moment after it (seen in the Hall of Thanes, 27.12.2026).
local NUMBERS = { MaxUnitNameDistance = "0", WorldTextScale_v2 = "0" }
local SETTLE = 0.3        -- seconds until the names are gone
local TOGETHER = 10       -- milestones closer together than this share one picture
local PATIENCE = 180      -- a picture that waits for the end of a fight waits no longer than this
local veil, waiting, lastMoment

local function getVar(name)
    local ok, v = pcall(C_CVar and C_CVar.GetCVar or GetCVar, name)
    return ok and v or nil
end
local function setVar(name, v) pcall(C_CVar and C_CVar.SetCVar or SetCVar, name, v) end
local function fighting() return InCombatLockdown and InCombatLockdown() and true or false end

local function namesBack()
    local was = WFD.S and WFD.S.namesWere
    if not was then return end
    for name, v in pairs(was) do
        setVar(name, v)
        local is = getVar(name)
        -- (a number may come back written in another way: "1" as "1.000000")
        if is == v or (tonumber(is) and tonumber(is) == tonumber(v)) then was[name] = nil end
    end
    -- (refused in a fight: tried again when it is over)
    if next(was) == nil then WFD.S.namesWere = nil end
end

local function lift()
    local v = veil
    if not v then return end
    veil = nil
    UIParent:SetAlpha(v.alpha)
    for i = #v.others, 1, -1 do pcall(v.others[i][1].SetAlpha, v.others[i][1], v.others[i][2]) end
    if v.map then pcall(v.map.Show, v.map) end
    namesBack()
end
WFD.LiftVeil = lift

-- What does not fade with the interface: windows without a parent, what hangs in the world (plates, speech bubbles),
-- and every frame, picture or line of text told to ignore the fading of its parent.
local function fadeOthers(others)
    if not EnumerateFrames then return end
    local function fade(o)
        local a = o:GetAlpha()
        if issecretvalue and issecretvalue(a) then a = 1 end
        if pcall(o.SetAlpha, o, 0) then others[#others + 1] = { o, a } end
    end
    local function look(f)
        if f == UIParent or f == WorldFrame or not f:IsVisible() then return end
        local parent = f:GetParent()
        if parent == nil or parent == WorldFrame or f:IsIgnoringParentAlpha() then fade(f) end
        for _, r in ipairs({ f:GetRegions() }) do
            if r.IsIgnoringParentAlpha and r:IsIgnoringParentAlpha() then fade(r) end
        end
    end
    local f = EnumerateFrames()
    while f do
        -- (a frame of the game's own that addons may not touch is passed over)
        if not (f.IsForbidden and f:IsForbidden()) then pcall(look, f) end
        f = EnumerateFrames(f)
    end
end

local function cover()
    local v = { alpha = UIParent:GetAlpha() or 1, others = {} }
    veil = v
    C_Timer.After(2, function() if veil == v then lift() end end)
    WFD.S.namesWere = WFD.S.namesWere or {}
    for _, name in ipairs(NAMES) do
        if getVar(name) == "1" then
            WFD.S.namesWere[name] = "1"
            setVar(name, "0")
        end
    end
    for name, off in pairs(NUMBERS) do
        local is = getVar(name)
        if is and tonumber(is) ~= tonumber(off) then
            -- (one the game did not take back yet is off already: what is remembered stays)
            WFD.S.namesWere[name] = WFD.S.namesWere[name] or is
            setVar(name, off)
        end
    end
    fadeOthers(v.others)
    -- (in an instance the bubbles are out of reach for addons: a picture with one of them is not called clean)
    if C_ChatBubbles and C_ChatBubbles.GetAllChatBubbles then
        for _, b in pairs(C_ChatBubbles.GetAllChatBubbles(true) or {}) do
            if b.IsForbidden and b:IsForbidden() then v.words = true end
        end
    end
    -- (the points on the minimap are drawn by the game and never fade: the map itself goes)
    if Minimap and Minimap.IsShown and Minimap:IsShown() and pcall(Minimap.Hide, Minimap) then v.map = Minimap end
    UIParent:SetAlpha(0)
end

-- the game names the file by the moment and the format chosen in its settings
local function fileName()
    local fmt = getVar("screenshotFormat")
    local ext = ({ jpeg = "jpg", jpg = "jpg", png = "png", tga = "tga" })[strlower(tostring(fmt or ""))] or "jpg"
    return "WoWScrnShot_" .. date("%m%d%y_%H%M%S") .. "." .. ext
end

-- ev: the milestone the picture belongs to (nil: a picture of the player)
local function shoot(ev, clean)
    if ev then
        ev.shot, ev.clean = fileName(), clean or nil
        WFD.ownShot = GetTime()          -- (noted with its moment already, not once more as a picture)
    else
        WFD.cleanShot = clean and GetTime() or nil
    end
    Screenshot()
end

-- Is someone else's character (or the pet of one) chosen? Its name may stand in the picture whatever is switched off, so
-- the picture is not called clean then; nor when the game does not tell who it is (in some dungeons).
local function someoneChosen()
    for _, unit in ipairs({ "target", "softfriend" }) do
        local there, me, player = UnitExists(unit), UnitIsUnit(unit, "player"), UnitPlayerControlled(unit)
        if issecretvalue and (issecretvalue(there) or issecretvalue(me) or issecretvalue(player)) then return true end
        if there and not me and player then return true end
    end
    return false
end

local function take(ev)
    local ok, err = pcall(cover)
    if not ok then
        lift()
        WFD:Error("picture", err)
        return
    end
    local mine = veil
    C_Timer.After(SETTLE, function()
        if veil ~= mine then
            -- a fight began in between: the picture comes after it
            if fighting() then waiting = waiting or { ev = ev, t = GetTime() } end
            return
        end
        local fine, why = pcall(function() shoot(ev, not mine.words and not someoneChosen()) end)
        if not fine then lift() WFD:Error("picture", why) end
    end)
end

-- the picture of a milestone
function WFD:MomentShot(ev)
    if lastMoment and GetTime() - lastMoment < TOGETHER then return end
    lastMoment = GetTime()
    if self.S.cleanShots == false then return shoot(ev) end
    if fighting() then waiting = waiting or { ev = ev, t = GetTime() } return end
    -- (a picture of the player's own is being taken: right after it)
    if veil then C_Timer.After(2.5, function() if not veil and not fighting() then take(ev) end end) return end
    take(ev)
end

-- a picture of the player's own ("/wfd photo", key binding)
function WFD:Photo()
    if not self.S or veil then return end
    if self.S.shotBlocked then
        print("|cffffd100WoW Forever Diary:|r " .. L["This game client does not allow addons to take screenshots."])
    elseif fighting() then
        waiting = { t = GetTime() }
        print("|cffffd100WoW Forever Diary:|r " .. L["The picture follows right after the fight."])
    else
        take()
    end
end

WFD:On("PLAYER_REGEN_DISABLED", lift)
WFD:On("PLAYER_REGEN_ENABLED", function()
    if not veil then namesBack() end
    local w = waiting
    waiting = nil
    if w and GetTime() - w.t <= PATIENCE then
        C_Timer.After(0.5, function()
            if fighting() then waiting = waiting or w elseif not veil then take(w.ev) end
        end)
    end
end)
WFD:On("SCREENSHOT_FAILED", lift)
WFD:On("PLAYER_LOGOUT", lift)
WFD:OnInit(namesBack)          -- (left over from a game that ended while a picture was taken)

WFD:On("SCREENSHOT_SUCCEEDED", function()
    lift()
    local clean = WFD.cleanShot and GetTime() - WFD.cleanShot < 3 or nil
    WFD.cleanShot = nil
    if WFD.paused or WFD.demo or not WFD.C then return end
    -- (the one the diary took itself at a milestone stands with its moment)
    if WFD.ownShot and GetTime() - WFD.ownShot < 3 then WFD.ownShot = nil return end
    local d = WFD:Day()
    d.shots = d.shots or {}
    local zone = WFD.zoneName or (GetRealZoneText and GetRealZoneText()) or nil
    local sub = GetSubZoneText and GetSubZoneText() or nil
    if sub == "" then sub = nil end
    local last = d.shots[#d.shots]
    if last and last.zone == zone and last.sub == sub and last.clean == clean and time() - (last.to or last.t) <= SAME then
        last.n, last.to = (last.n or 1) + 1, time()
    elseif #d.shots < MAX_A_DAY then
        local map, x, y = WFD:PlayerPos()
        d.shots[#d.shots + 1] = { t = time(), zone = zone, sub = sub, map = map, x = x, y = y, clean = clean }
    end
    WFD:Touch()
end)
