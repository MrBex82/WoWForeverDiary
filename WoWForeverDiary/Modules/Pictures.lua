-- Pictures: a screenshot of the player leaves the place and the hour in the day (d.shots), so the diary can say where
-- a picture was taken. The game tells only that one was taken (SCREENSHOT_SUCCEEDED carries no name of a file), and an
-- addon cannot show the file: the picture itself stays in the folder of the game.
local ADDON, WFD = ...

local MAX_A_DAY = 40
local SAME = 120          -- seconds: several pictures in a row at one place are one entry

WFD:On("SCREENSHOT_SUCCEEDED", function()
    if WFD.paused or WFD.demo or not WFD.C then return end
    -- (the one the diary took itself at a milestone stands with its moment)
    if WFD.ownShot and GetTime() - WFD.ownShot < 3 then WFD.ownShot = nil return end
    local d = WFD:Day()
    d.shots = d.shots or {}
    local zone = WFD.zoneName or (GetRealZoneText and GetRealZoneText()) or nil
    local sub = GetSubZoneText and GetSubZoneText() or nil
    if sub == "" then sub = nil end
    local last = d.shots[#d.shots]
    if last and last.zone == zone and last.sub == sub and time() - (last.to or last.t) <= SAME then
        last.n, last.to = (last.n or 1) + 1, time()
    elseif #d.shots < MAX_A_DAY then
        local map, x, y = WFD:PlayerPos()
        d.shots[#d.shots + 1] = { t = time(), zone = zone, sub = sub, map = map, x = x, y = y }
    end
    WFD:Touch()
end)
