-- A load test of the interface outside the game.
-- Usage:  lua tools/ui_sim.lua [addon folder]      (default: WoWForeverDiary)
--         lua tools/ui_sim.lua [addon folder] CHARACTER.lua [ACCOUNT.lua]
--   with saved data (the WoWForeverDiary.lua of a character, and of the account): the update test. The diary of
--   a real character is loaded as the game would, every view is opened with it, the demo is not switched on.
--
-- Loads every file of the addon (the interface too) with a fake game: frames, textures and font strings that keep
-- their state (size, anchors, text, shown or hidden). Then it logs in, switches the demo on, opens the window and
-- goes everywhere: every group and part of the register, every section of the settings, the help, the search,
-- the four styles, three sizes of writing, a narrow and a wide window, back and forward.
-- Every error is listed; exit code 1. Like in the game, text on a font string without a font is an error.
--
-- Limits: nothing is drawn, so nothing about the look is checked; text widths are estimated; mouse-over is never
-- true. Methods the fake game does not know do nothing: they are listed at the end (a typo shows up there).

local dir = arg and arg[1] or "WoWForeverDiary"
local errors, seen = {}, {}
local function report(where, err)
    local key = tostring(where) .. ": " .. tostring(err)
    if not seen[key] then seen[key] = true errors[#errors + 1] = key end
end

------------------------------------------------------------------------ Lua 5.1 behaviour of the game
-- the game's string.format cuts a fraction for %d; Lua 5.4 refuses it
local rawformat = string.format
string.format = function(fmt, ...)
    local args = table.pack(...)
    local i = 0
    for flags, spec in tostring(fmt):gmatch("%%([%-%+ #0]*%d*%.?%d*)([%a%%])") do
        if spec ~= "%" then
            i = i + 1
            if (spec == "d" or spec == "i" or spec == "x" or spec == "X" or spec == "c") and type(args[i]) == "number" then
                args[i] = math.floor(args[i])
            end
        end
    end
    return rawformat(fmt, table.unpack(args, 1, args.n))
end

------------------------------------------------------------------------ the fake widgets
local unknown = {}
local W = {}           -- methods by widget type
local function noop() end

local function newObject(kind, parent)
    local o = { _kind = kind, _shown = true, _alpha = 1, _scale = 1, _level = 1, _points = {}, _scripts = {},
        _regions = {}, _children = {}, _parent = parent }
    if parent and parent._children and kind ~= "Texture" and kind ~= "FontString" and kind ~= "MaskTexture" then
        parent._children[#parent._children + 1] = o
        o._level = (parent._level or 0) + 1
    elseif parent and parent._regions then
        parent._regions[#parent._regions + 1] = o
    end
    return setmetatable(o, { __index = function(t, k)
        local m = W[kind] and W[kind][k] or W.Region[k]
        if m then return m end
        -- a method of the game the fake does not model: does nothing. Only names that look like the game's own
        -- (a method of the addon, probed with "if f.Measure then", must stay nil)
        if type(k) == "string" and (k:find("^Set") or k:find("^Enable") or k:find("^Disable") or k:find("^Register")
            or k:find("^Unregister") or k:find("^Clear") or k:find("^Highlight") or k:find("^Add") or k:find("^Lock")
            or k:find("^Unlock") or k:find("^Stop") or k:find("^Start") or k:find("^Raise") or k:find("^Lower")
            or k:find("^Insert") or k:find("^UpdateScrollChildRect") or k:find("^Play") or k:find("^Refresh[A-Z]")
            or k:find("^Get") or k:find("^Is") or k:find("^Can") or k:find("^Has") or k:find("^Use")
            or k:find("^Fade") or k:find("^Transform") or k:find("^ApplySpellVisual") or k:find("^Show[A-Z]")) then
            unknown[kind .. ":" .. k] = true
            return noop
        end
        return nil
    end })
end

W.Region = {}
local R = W.Region
function R:SetSize(w, h) self._w, self._h = w, h end
function R:SetWidth(w) self._w = w end
function R:SetHeight(h) self._h = h end
function R:GetWidth()
    if self._w and self._w > 0 then return self._w end
    local p = self._allPoints or (self._both and self._parent)
    if p and p.GetWidth then return p:GetWidth() end
    return self._w or 0
end
function R:GetHeight()
    if self._h and self._h > 0 then return self._h end
    local p = self._allPoints or (self._bothV and self._parent)
    if p and p.GetHeight then return p:GetHeight() end
    return self._h or 0
end
function R:GetSize() return self:GetWidth(), self:GetHeight() end
function R:SetPoint(point, rel, relPoint, x, y)
    if type(rel) == "number" then rel, relPoint, x, y = nil, nil, rel, relPoint end
    if type(rel) == "string" then rel = nil end
    self._points[#self._points + 1] = { point, rel or self._parent, relPoint or point, x or 0, y or 0 }
    local hasL, hasR, hasT, hasB = false, false, false, false
    for _, p in ipairs(self._points) do
        local pt = p[1]
        if pt:find("LEFT") then hasL = true end
        if pt:find("RIGHT") then hasR = true end
        if pt:find("TOP") then hasT = true end
        if pt:find("BOTTOM") then hasB = true end
    end
    self._both, self._bothV = hasL and hasR, hasT and hasB
end
function R:ClearAllPoints() self._points = {} self._allPoints = nil self._both, self._bothV = false, false end
function R:SetAllPoints(rel) self._allPoints = (type(rel) == "table" and rel) or self._parent end
function R:GetPoint(i)
    local p = self._points[i or 1]
    if p then return p[1], p[2], p[3], p[4], p[5] end
end
function R:GetNumPoints() return #self._points end
function R:Show()
    local was = self._shown
    self._shown = true
    if not was and self._scripts.OnShow then self._scripts.OnShow(self) end
end
function R:Hide()
    local was = self._shown
    self._shown = false
    if was and self._scripts.OnHide then self._scripts.OnHide(self) end
end
function R:SetShown(v) if v then self:Show() else self:Hide() end end
function R:IsShown() return self._shown end
function R:IsVisible()
    local o = self
    while o do
        if not o._shown then return false end
        o = o._parent
    end
    return true
end
function R:SetAlpha(a) self._alpha = a end
function R:GetAlpha() return self._alpha end
function R:SetParent(p)
    if self._parent and self._parent._children then
        for i, c in ipairs(self._parent._children) do if c == self then table.remove(self._parent._children, i) break end end
    end
    self._parent = p
    if p and p._children then p._children[#p._children + 1] = self end
end
function R:GetParent() return self._parent end
function R:SetScale(s) self._scale = s end
function R:GetScale() return self._scale end
function R:GetEffectiveScale()
    local s, o = 1, self
    while o do s = s * (o._scale or 1) o = o._parent end
    return s
end
function R:GetLeft() return 0 end
function R:GetRight() return self:GetWidth() end
function R:GetTop() return self:GetHeight() end
function R:GetBottom() return 0 end
function R:GetCenter() return self:GetWidth() / 2, self:GetHeight() / 2 end
function R:IsMouseOver() return false end
function R:GetName() return self._name end
function R:GetObjectType() return self._kind end
function R:IsObjectType(t) return self._kind == t end
function R:SetDrawLayer(l, s) self._layer = l end

W.Frame = {}
local F = W.Frame
function F:SetScript(name, fn) self._scripts[name] = fn end
function F:GetScript(name) return self._scripts[name] end
function F:HookScript(name, fn)
    local old = self._scripts[name]
    self._scripts[name] = old and function(...) old(...) fn(...) end or fn
end
function F:SetFrameLevel(l) self._level = l end
function F:GetFrameLevel() return self._level end
function F:SetFrameStrata(s) self._strata = s end
function F:GetFrameStrata() return self._strata or "MEDIUM" end
function F:CreateTexture() return newObject("Texture", self) end
function F:CreateMaskTexture() return newObject("MaskTexture", self) end
function F:CreateLine() return newObject("Texture", self) end
function F:CreateAnimationGroup()
    local g = newObject("Frame", nil)
    g.CreateAnimation = function() return newObject("Frame", nil) end
    return g
end
function F:CreateFontString(_, _, template)
    local fs = newObject("FontString", self)
    if template then fs._font, fs._size = "template", 12 end
    return fs
end
function F:GetRegions() return table.unpack(self._regions) end
function F:GetChildren() return table.unpack(self._children) end
function F:GetNumChildren() return #self._children end
function F:SetBackdrop(b) self._backdrop = b end
function F:IsMouseEnabled() return true end
function F:RegisterEvent() return true end
function F:UnregisterEvent() end
function F:RegisterUnitEvent() return true end
function F:IsEventRegistered() return true end
function F:GetFrameLevel() return self._level end

-- buttons
local function inherit(kind, base)
    W[kind] = setmetatable({}, { __index = function(_, k) return W[base] and W[base][k] or W.Frame[k] end })
    return W[kind]
end
local B = inherit("Button", "Frame")
function B:SetText(t) self._text = t end
function B:GetText() return self._text end
-- (as in the game: a button reacts to the buttons it is registered for, without a registration to the left one;
-- play test 6.12.: the thumb tabs took only the left button, the menu of the parts never opened)
function B:RegisterForClicks(...)
    self._clicks = {}
    for i = 1, select("#", ...) do self._clicks[(select(i, ...))] = true end
end
function B:Click(button)
    button = button or "LeftButton"
    local reg = self._clicks or { LeftButtonUp = true }
    if not (reg[button .. "Up"] or reg[button .. "Down"] or reg.AnyUp or reg.AnyDown) then return end
    if self._scripts.OnClick and self:IsEnabled() then self._scripts.OnClick(self, button) end
end
function B:IsEnabled() return self._enabled ~= false end
function B:Enable() local was = self:IsEnabled() self._enabled = true if not was and self._scripts.OnEnable then self._scripts.OnEnable(self) end end
function B:Disable() local was = self:IsEnabled() self._enabled = false if was and self._scripts.OnDisable then self._scripts.OnDisable(self) end end
function B:SetEnabled(v) if v then self:Enable() else self:Disable() end end
function B:GetFontString() return self._fs end
local CB = inherit("CheckButton", "Button")
function CB:SetChecked(v) self._checked = v end
function CB:GetChecked() return self._checked end
local E = inherit("EditBox", "Frame")
function E:SetText(t)
    if not self._font then error("EditBox:SetText(): Font not set", 2) end
    self._text = tostring(t)
    if self._scripts.OnTextChanged then self._scripts.OnTextChanged(self, false) end
end
function E:GetText() return self._text or "" end
function E:SetFont(f, s) self._font, self._size = f, s return true end
function E:SetFontObject() self._font = self._font or "object" end
function E:SetFocus()
    self._focus = true
    if self._scripts.OnEditFocusGained then self._scripts.OnEditFocusGained(self) end
end
function E:ClearFocus()
    local was = self._focus
    self._focus = false
    if was and self._scripts.OnEditFocusLost then self._scripts.OnEditFocusLost(self) end
end
function E:HasFocus() return self._focus end
function E:GetNumber() return tonumber(self._text) or 0 end
local SF = inherit("ScrollFrame", "Frame")
function SF:SetScrollChild(c) self._child = c c:SetParent(self) end
function SF:GetScrollChild() return self._child end
function SF:SetVerticalScroll(v) self._vs = v end
function SF:GetVerticalScroll() return self._vs or 0 end
function SF:GetVerticalScrollRange() return math.max(0, (self._child and self._child:GetHeight() or 0) - self:GetHeight()) end
for _, k in ipairs({ "PlayerModel", "DressUpModel", "Model", "CinematicModel", "ModelScene", "Slider", "StatusBar", "GameTooltip", "Cooldown" }) do
    inherit(k, "Frame")
end
W.GameTooltip.GetOwner = function(self) return self._owner end
W.GameTooltip.SetOwner = function(self, o) self._owner = o end
W.GameTooltip.NumLines = function() return 0 end

local T = setmetatable({}, { __index = W.Region })
W.Texture, W.MaskTexture = T, T
function T:SetTexture(path) self._tex = path return true end
function T:GetTexture() return self._tex end
function T:SetVertexColor(r, g, b, a) self._vc = { r, g, b, a or 1 } end
function T:GetVertexColor() local c = self._vc or { 1, 1, 1, 1 } return c[1], c[2], c[3], c[4] end
function T:SetColorTexture() end

local FS = setmetatable({}, { __index = W.Region })
W.FontString = FS
function FS:SetFont(f, s) if not f or not s then error("FontString:SetFont(): bad font", 2) end self._font, self._size = f, s return true end
function FS:GetFont() return self._font, self._size, "" end
function FS:SetFontObject() self._font, self._size = self._font or "object", self._size or 12 end
function FS:SetText(t)
    if not self._font then error("FontString:SetText(): Font not set", 2) end
    self._text = t ~= nil and tostring(t) or nil
end
function FS:GetText() return self._text end
function FS:SetFormattedText(fmt, ...) self:SetText(string.format(fmt, ...)) end
function FS:SetWordWrap(v) self._wrap = v end
function FS:CanWordWrap() return self._wrap ~= false end
function FS:SetSpacing(s) self._spacing = s end
function FS:SetMaxLines(n) self._max = n end
local function plain(t) return (t or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "WW"):gsub("|H.-|h(.-)|h", "%1") end
function FS:GetStringWidth()
    local t = plain(self._text)
    return #t * (self._size or 12) * 0.5
end
FS.GetUnboundedStringWidth = FS.GetStringWidth
function FS:GetStringHeight()
    local size = self._size or 12
    local w = self:GetWidth()
    local lines = 1
    if w and w > 0 and self._wrap ~= false then lines = math.max(1, math.ceil(self:GetStringWidth() / w)) end
    if self._max and self._max > 0 then lines = math.min(lines, self._max) end
    if (self._text or "") == "" then return 0 end
    return lines * (size + (self._spacing or 0))
end
function FS:IsTruncated() return false end
function FS:GetLineHeight() return self._size or 12 end

------------------------------------------------------------------------ the fake game
local env = {}
local realType = type
setmetatable(env, { __index = function(_, k)
    local v = _G[k]
    if v ~= nil then return v end
    return nil
end })
env._G = env
env.type = realType
env.unpack = table.unpack
env.getn = function(t) return #t end
env.format, env.floor, env.ceil, env.min, env.max, env.abs = string.format, math.floor, math.ceil, math.min, math.max, math.abs
env.strlower, env.strupper, env.strlen, env.strsub, env.strfind, env.strrep = string.lower, string.upper, string.len, string.sub, string.find, string.rep
env.gsub, env.strmatch, env.strbyte, env.strchar = string.gsub, string.match, string.byte, string.char
env.strtrim = function(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end
env.strsplit = function(sep, s)
    local out, pos = {}, 1
    while true do
        local a, b = s:find(sep, pos, true)
        if not a then out[#out + 1] = s:sub(pos) break end
        out[#out + 1] = s:sub(pos, a - 1)
        pos = b + 1
    end
    return table.unpack(out)
end
env.strjoin = function(sep, ...) return table.concat({ ... }, sep) end
env.tinsert, env.tremove, env.wipe = table.insert, table.remove, function(t) for k in pairs(t) do t[k] = nil end return t end
env.sort = table.sort
env.tContains = function(t, v) for _, x in ipairs(t) do if x == v then return true end end return false end
env.time, env.date, env.difftime = os.time, os.date, os.difftime
local clock = 1000
env.GetTime = function() clock = clock + 0.1 return clock end
env.GetServerTime = os.time
env.debugprofilestop = function() return os.clock() * 1000 end
env.bit = { band = function(a, b) return a & b end, bor = function(a, b) return a | b end, bxor = function(a, b) return a ~ b end,
    lshift = function(a, b) return a << b end, rshift = function(a, b) return a >> b end, bnot = function(a) return ~a end }
env.hooksecurefunc = function(t, name, fn)
    if realType(t) == "string" then t, name, fn = env, t, name end
    local old = t[name]
    t[name] = function(...) local r = table.pack(old(...)) fn(...) return table.unpack(r, 1, r.n) end
end
env.securecall = function(fn, ...) return fn(...) end
env.BuyTrainerService = function() end
env.GetTrainerServiceInfo = function() end
env.issecretvalue = function() return false end

env.CreateFrame = function(kind, name, parent)
    local o = newObject(W[kind] and kind or "Frame", parent)
    o._name = name
    if name then env[name] = o end
    return o
end
env.UIParent = env.CreateFrame("Frame", "UIParent")
env.UIParent:SetSize(1600, 900)
env.WorldFrame = env.CreateFrame("Frame", "WorldFrame")
env.Minimap = env.CreateFrame("Frame", "Minimap", env.UIParent)
env.Minimap:SetSize(140, 140)
env.GameTooltip = env.CreateFrame("GameTooltip", "GameTooltip", env.UIParent)
env.ItemRefTooltip = env.CreateFrame("GameTooltip", "ItemRefTooltip", env.UIParent)
env.UISpecialFrames = {}
env.SOUNDKIT = {}
env.PlaySound = noop
env.PlaySoundFile = noop
env.RAID_CLASS_COLORS = setmetatable({}, { __index = function() return { r = 1, g = 1, b = 1, colorStr = "ffffffff" } end })
env.STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
env.ChatFontNormal, env.GameFontNormal, env.GameFontHighlight, env.GameFontHighlightSmall, env.GameFontNormalLarge = {}, {}, {}, {}, {}
env.BackdropTemplateMixin = {}
env.CreateColor = function(r, g, b, a) return { r = r, g = g, b = b, a = a } end
env.CreateVector2D = function(x, y) return { x = x, y = y } end
env.GetCursorPosition = function() return 0, 0 end
env.IsControlKeyDown, env.IsShiftKeyDown, env.IsAltKeyDown = function() return false end, function() return false end, function() return false end
env.InCombatLockdown = function() return false end
env.GetCurrentKeyBoardFocus = function() return nil end
env.GetFileIDFromPath = function() return 1 end
env.GetLocale = function() return "deDE" end
env.GetRealmName = function() return "Realm" end
env.GetBuildInfo = function() return "1.15.7", "1", "Jan 1 2026", 11507 end
env.UnitName = function() return "Tester", "Realm" end
env.UnitGUID = function(u) return u == "player" and "Player-1-00000001" or nil end
env.UnitLevel = function() return 12 end
env.UnitClass = function() return "Krieger", "WARRIOR", 1 end
env.UnitRace = function() return "Mensch", "Human" end
env.UnitSex = function() return 2 end
env.UnitFactionGroup = function() return "Alliance", "Allianz" end
env.UnitExists = function(u) return u == "player" end
env.UnitIsPlayer = function(u) return u == "player" end
env.UnitIsDeadOrGhost, env.UnitIsDead, env.UnitAffectingCombat = function() return false end, function() return false end, function() return false end
env.UnitXP, env.UnitXPMax, env.GetXPExhaustion = function() return 10 end, function() return 1000 end, function() return 0 end
env.UnitHealth, env.UnitHealthMax = function() return 100 end, function() return 100 end
env.GetMoney = function() return 123456 end
env.GetZoneText, env.GetRealZoneText, env.GetSubZoneText, env.GetMinimapZoneText = function() return "Wald von Elwynn" end,
    function() return "Wald von Elwynn" end, function() return "Goldhain" end, function() return "Goldhain" end
env.IsInInstance = function() return false, "none" end
env.GetInstanceInfo = function() return "Azeroth", "none" end
env.GetNumGroupMembers, env.IsInRaid, env.IsInGroup = function() return 0 end, function() return false end, function() return false end
env.GetNumQuestLogEntries = function() return 0, 0 end
env.GetQuestLogTitle = function() return nil end
env.GetNumSkillLines = function() return 0 end
env.GetNumFactions = function() return 0 end
env.GetBindLocation = function() return "Goldhain" end
env.GetPlayerMapPosition = function() return 0.5, 0.5 end
env.GetMinimapShape = function() return "ROUND" end
env.GetItemInfo = function() return nil end
env.GetItemQualityColor = function() return 1, 1, 1, "ffffffff" end
env.GetMouseFocus = function() return nil end
env.GetScreenWidth, env.GetScreenHeight = function() return 1600 end, function() return 900 end
env.ReloadUI = function() env.__reloaded = true end
env.Screenshot = noop
env.HideUIPanel, env.ShowUIPanel = noop, noop
env.InterfaceOptions_AddCategory = noop
env.Settings = { RegisterCanvasLayoutCategory = function() return {} end, RegisterAddOnCategory = noop }
env.C_Map = setmetatable({ GetBestMapForUnit = function() return 1429 end, GetPlayerMapPosition = function() return nil end,
    GetMapInfo = function(id) return { mapID = id, name = "Karte " .. tostring(id), mapType = 3, parentMapID = 1415 } end,
    GetMapChildrenInfo = function(id)
        if id == 1415 then return { { mapID = 1429, name = "Wald von Elwynn" }, { mapID = 1436, name = "Westfall" } } end
        if id == 1414 then return { { mapID = 1411, name = "Durotar" } } end
        return {}
    end, GetAreaInfo = function() return "Gebiet" end,
    GetMapArtLayerTextures = function() return {} end, GetMapArtLayers = function() return {} end,
    GetMapRectOnMap = function() return 0, 1, 0, 1 end, GetWorldPosFromMapPos = function() return 0, { x = 0, y = 0 } end },
    { __index = function() return noop end })
env.C_Timer = {}
local timers = {}
env.C_Timer.After = function(_, fn) timers[#timers + 1] = fn end
env.C_Timer.NewTicker = function() return { Cancel = noop, IsCancelled = function() return false end } end
env.C_Timer.NewTimer = function(_, fn) timers[#timers + 1] = fn return { Cancel = noop } end
env.TooltipDataProcessor = { AddTooltipPostCall = noop }
env.Enum = { TooltipDataType = { Item = 0 } }
env.SlashCmdList = {}
env.OKAY, env.CLOSE, env.CANCEL = "Okay", "Schließen", "Abbrechen"
env.print = function() end
env.WFDiaryDB, env.WFDiaryChar = {}, {}
local SAVED = arg and arg[2]
if SAVED then
    for i = 2, 3 do
        if arg[i] then
            local scratch = {}
            local chunk = assert(loadfile(arg[i], "t", scratch))
            chunk()
            for k, v in pairs(scratch) do env[k] = v end
        end
    end
    env.WFDiaryDB, env.WFDiaryChar = env.WFDiaryDB or {}, env.WFDiaryChar or {}
    -- the character of the diary logs in: with another GUID or class the addon takes the diary for that of an earlier
    -- character, puts it aside, and an empty one was tested (so it was until 22.12.2026)
    local c = env.WFDiaryChar
    if c.guid then env.UnitGUID = function(u) return u == "player" and c.guid or nil end end
    if c.name then env.UnitName = function() return c.name, c.realm end end
    if c.classFile then env.UnitClass = function() return c.class, c.classFile, 1 end end
end

local function flushTimers()
    for _ = 1, 5 do
        local list = timers
        timers = {}
        for _, fn in ipairs(list) do
            local ok, err = pcall(fn)
            if not ok then report("timer", err) end
        end
        if #timers == 0 then return end
    end
end

------------------------------------------------------------------------ load
local WFD = {}
local f = assert(io.open(dir .. "/WoWForeverDiary.toc", "r"))
local toc = f:read("a")
f:close()
for line in toc:gmatch("[^\r\n]+") do
    if not line:find("^#") and line:find("%.lua%s*$") then
        local path = dir .. "/" .. line:gsub("\\", "/"):gsub("%s+$", "")
        local chunk, err = loadfile(path, "t", env)
        if not chunk then report("load " .. line, err)
        else
            local ok, e = pcall(chunk, "WoWForeverDiary", WFD)
            if not ok then report("load " .. line, e) end
        end
    end
end
WFD.Error = function(_, where, err) report(where, err) end

local evf = WFD.evf
local function fire(event, ...)
    local fn = evf and evf:GetScript("OnEvent")
    if fn then
        local ok, err = pcall(fn, evf, event, ...)
        if not ok then report(event, err) end
    end
    flushTimers()
end

local UI = WFD.UI
local glancesWritten = 0
local function step(name, fn)
    local ok, err = pcall(fn)
    if not ok then report(name, err) end
    flushTimers()
end

fire("ADDON_LOADED", "WoWForeverDiary")
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD", true, false)

------------------------------------------------------------------------ go everywhere

local reportsOpened = 0
-- F5: leaves that are mostly empty and headings with nothing under them, in every place the round opens
local auditFound = {}
local function audit(tag)
    local Rt = UI.Router
    local v = Rt.cur and UI.ViewInstance(Rt.cur.view)
    local sf = v and v.host and UI.Kit.MainScroll(v.host, false)
    local found = UI.Kit.PageAudit(sf)
    for _, msg in ipairs(v and v.PageAudit and v:PageAudit() or {}) do found[#found + 1] = msg end
    for _, msg in ipairs(found) do auditFound[#auditFound + 1] = tag .. ": " .. msg end
    -- (a real diary may end a list wherever it likes: told, but no failure)
    if #found > 0 and not SAVED then error(found[1]) end
end
local function everywhere(label)
    local Rt = UI.Router
    step(label .. " start", function() UI:OpenStart() audit(label .. " start") end)
    for _, g in ipairs(UI.NAV) do
        step(label .. " group " .. g.key, function()
            Rt.Go(UI.GroupRoute(g))
        end)
        for _, key in ipairs(UI.PartsOf(g)) do
            step(label .. " part " .. key, function() Rt.Go(UI.PartRoute(key)) audit(label .. " " .. key) end)
        end
    end
    for i = 1, #UI.SettingsSchema() do
        step(label .. " settings " .. i, function() Rt.Go({ view = "settings", section = i }) audit(label .. " settings " .. i) end)
    end
    step(label .. " help", function() Rt.Go({ view = "help" }) audit(label .. " help") end)
    -- the views of the collections: every chip, every order, the first card opened and leafed through
    for part in pairs(UI.PART_VIEW or {}) do
        step(label .. " view " .. part, function()
            local route = UI.PartRoute(part)
            Rt.Go(route)
            local key = route.view
            local v = UI.ViewInstance(key)
            for _, b in ipairs(v.chips or {}) do b:Click() end
            if v.chips and v.chips[1] then v.chips[1]:Click() end
            for _, so in ipairs(v.def and v.def.sorts or {}) do v.state.sort = so[1] v:Refresh() end
            if v.search then v.search:SetText("a") v.search:SetText("") end
            for item, f in pairs(v.list and v.list.active or {}) do
                local click = f:GetScript("OnClick")
                if click and item.entry and not item.entry.hint then click(f, "LeftButton") break end
            end
            if v.report and v.selected ~= nil then reportsOpened = reportsOpened + 1 end
            if v.detail and v.cnext and v.cnext:IsShown() then v.cnext:Click() v.cprev:Click() end
            if v.detail and v.detail:IsShown() then v:CloseDetail() end
            -- the right page at a glance (the window here is too narrow to show it by itself): every short list
            -- is written once, errors are not caught here
            if v.FillGlance then
                v.glance = true
                v:FillGlance()
                v.glanceRp:Begin()
                for _, g in ipairs(v.def and v.def.glance or {}) do v:GlanceAt(v.glanceRp, g) end
                v.glanceRp:End()
                glancesWritten = glancesWritten + 1
                v.glance = false
            end
        end)
    end
    -- the world map: a continent, the replay, a region with every layer on and off, the places on no continent
    step(label .. " world", function()
        Rt.Go({ view = "world", cont = 1415 })
        local v = UI.ViewInstance("world")
        -- idea 1 (8.12.): fol. 1 the plate over both pages, the report from fol. 2 on, flowing left to right
        if v.spread ~= 1 or not v.plate:IsShown() or v.side:IsShown() then error("the world does not open on its plate") end
        if v:NumSpreads() < 2 then error("the report of the continent has no leaf after the plate") end
        UI.TurnPage(1)
        if v.spread ~= 2 or v.plate:IsShown() or not (v.side:IsShown() and v.sideL:IsShown()) then
            error("turning the plate did not open the report on both pages")
        end
        if v.reportL.scroll.page ~= 1 or not (v.report.scroll.page == 2 or v.report.scroll.blank) then error("the report does not flow from the left page to the right one") end
        if UI.shell and UI.shell.folio and v:Folio() ~= "2" then error("the leaf after the plate is not fol. 2") end
        UI.TurnPage(-1)
        if v.spread ~= 1 or not v.plate:IsShown() then error("turning back did not show the plate again") end
        v.replay:Click()
        if v.map:IsReplaying() and v.map.rp.i < #v.map.rp.days then v.map:StepReplay() end
        v.map:StopReplay()
        Rt.Go({ view = "world", cont = 1415, map = 1429 })
        for _, b in ipairs(v.chips) do b:Click() end
        for _, b in ipairs(v.chips) do b:Click() end
        v:Layout(700, 500)
        v:Layout(1300, 860)
        Rt.Go({ view = "world", cont = "other" })
        Rt.Go({ view = "world", layer = "hunt" })
        Rt.Go({ view = "world", layer = "finds" })
        v.up:Click()
        Rt.Back()
    end)
    -- the diary: the newest day, a day back and on, a bookmark set and taken away, a small window
    step(label .. " diary", function()
        Rt.Go({ view = "diary" })
        local v = UI.ViewInstance("diary")
        v:Turn(-1)
        v:Turn(1)
        v:ToggleMark()
        for _, m in ipairs(UI.MarkList()) do m.go() end
        Rt.Go({ view = "diary" })
        v:ToggleMark()
        -- the folio: the index on the left page, the day on the right one; the dog-ears turn the days
        if not v.index:IsShown() then error("the index is not on the left page") end
        UI.shell.dogR:Click("LeftButton")
        UI.shell.dogL:Click("LeftButton")
        UI.shell.today:Click()
        if Rt.cur.view ~= "diary" or Rt.cur.day ~= WFD:NumDays() then error("the gold ribbon did not open today") end
        if v.day and v.day > 1 then Rt.Go({ view = "diary", day = 1 }) end
    end)
    step(label .. " back", function() for _ = 1, 6 do Rt.Back() end end)
    step(label .. " forward", function() for _ = 1, 3 do Rt.Forward() end end)
    step(label .. " search", function()
        UI:OpenStart()
        UI:FocusSearch()
        local box, res = UI.shell.search, UI.shell.results
        box:SetText("wolf")
        -- a filter for days chooses the chip of the diary, and gives the chip back when it is gone
        res.chips[4]:Click()
        local chosen = res.kind
        box:SetText("z:Elwynn")
        if res.kind ~= "day" then error("a filter for days did not choose the diary") end
        box:SetText("wolf")
        if res.kind ~= chosen then error("the chip chosen before did not come back") end
        -- the filters as words to click: each writes itself into the field, takes the place of its like, and goes again
        box:SetText("wolf")
        res.quick[2]:Click()
        if box:GetText() ~= "wolf d:30" or res.quick[2].style ~= "tabOn" then error("the word for 30 days did not set its filter: " .. box:GetText()) end
        res.quick[1]:Click()
        if box:GetText() ~= "wolf d:7" then error("7 days did not take the place of 30: " .. box:GetText()) end
        res.quick[4]:Click()
        if not box:GetText():find("^wolf d:7 lv:%d+$") then error("the level was not added: " .. box:GetText()) end
        res.quick[4]:Click()
        res.quick[1]:Click()
        if box:GetText() ~= "wolf" or res.quick[1].style ~= "tab" then error("the filters did not go again: " .. box:GetText()) end
        res.chips[4]:Click()
        -- nothing under one kind: the button searches everywhere
        res.chips[2]:Click()
        box:SetText("zzqx")
        res.widen:Click()
        if res.kind ~= nil then error("searching everywhere kept the chip") end
        -- out of the field and back in: the results are there again
        res:Hide()
        box:ClearFocus()
        box:SetFocus()
        if not res:IsShown() then error("the results did not come back with the focus") end
        box:SetText("")
        -- nothing written: the kinds and the filters stand there, no hit and no "nothing found"; closed with it the
        -- field goes too
        if not res:IsShown() or res.none:IsShown() or res.all:IsShown() or res.sel then error("the empty search does not show its kinds and filters alone") end
        res:Hide()
        if box:IsShown() then error("the empty search field stayed when its kinds closed") end
        -- Enter opens the register; a hit only once it was chosen with the keys, and only that one is lit
        if label == "demo" and not SAVED then
            UI:FocusSearch()
            box:SetText("wolf")
            if res.sel then error("a hit is lit although Enter opens the register") end
            box._scripts.OnArrowPressed(box, "DOWN")
            if res.sel ~= 1 then error("the arrow down did not choose the first hit: " .. tostring(res.sel)) end
            box:SetText("wolf")
            box._scripts.OnEnterPressed(box)
            if Rt.cur.view ~= "register" then error("Enter did not open the register: " .. tostring(Rt.cur.view)) end
            -- several words, in any order: every one of them, and each marked
            local one, both, turned = #UI.Search.Find("wolf"), UI.Search.Find("young wolf"), UI.Search.Find("wolf young")
            if #both == 0 or #turned < #both or #turned > one then error("words in another order find " .. #turned .. " of " .. #both) end
            -- a single hit: it is lit, Enter opens it, no way to a register of one
            local find = UI.Search.Find
            UI.Search.Find = function(q, k) local h, w, f = find(q, k) return { h[1] }, w, f end
            UI:FocusSearch()
            box:SetText("wolf")
            UI.Search.Find = find
            if res.sel ~= 1 or res.all:IsShown() then error("a single hit is not chosen alone") end
            box._scripts.OnEnterPressed(box)
            if Rt.cur.view == "register" then error("Enter on a single hit opened the register") end
            if #UI.Search.Find("wolf zzqx") > 0 then error("a word that is nowhere still finds something") end
            local m = UI.Search.Mark("Young Wolf", "wolf young")
            if m ~= UI.TokCode("rubric") .. "Young|r " .. UI.TokCode("rubric") .. "Wolf|r" then error("the words are not marked: " .. m) end
            UI:OpenStart()
        end
    end)
end

step("toggle (cover)", function() UI:Toggle() end)
step("cover click", function() UI.cover:GetScript("OnClick")(UI.cover) end)
-- F4: the cover is the painted binding of the chosen kind, behind it lies the endpaper, turning on leads to Start
step("cover and endpaper", function()
    local Rt = UI.Router
    -- (a saved diary from before the update sees the news first; Back leads to the endpaper)
    if UI.Router.cur.view == "news" then UI.Router.Back() end
    if Rt.cur.view ~= "vorsatz" then error("the cover did not open at the endpaper: " .. tostring(Rt.cur.view)) end
    local w, h = UI.CoverSize()
    if h ~= 688 or w < 530 or w > 550 then error("cover size " .. w .. " x " .. h) end
    local art = UI.cover.art:GetTexture() or ""
    if not SAVED and not art:find("foliant\\cover_leder", 1, true) then error("cover art " .. art) end
    WFD.S.binding = "faction"
    UI:RefreshCover()
    art = UI.cover.art:GetTexture() or ""
    WFD.S.binding = nil
    UI:RefreshCover()
    if not art:find("cover_allianz", 1, true) and not art:find("cover_horde", 1, true) then error("faction cover " .. art) end
    local v = UI.ViewInstance("vorsatz")
    if (v.owner:GetText() or "") == "" or (v.saying:GetText() or "") == "" or (v.toc.text:GetText() or "") == "" then
        error("endpaper texts missing")
    end
    if not (v.marble:GetTexture() or ""):find("foliant\\marble", 1, true) then error("no marble") end
    -- the title page stays inside its frame: the link to the contents above the line at the foot
    local room = UI.FOLIO.ph - 80 - 40
    if not v.used or v.used > room then error("title page runs into its foot: " .. tostring(v.used) .. " / " .. room) end
    -- play test 6.12.: behind the title page lie the contents, behind them Start
    -- (the very first time it leads to how the book is used, 9.12.; after that to the contents)
    WFD.S.helpSeen = nil
    UI.TurnPage(1)
    if Rt.cur.view ~= "help" then error("the first turn from the endpaper did not lead to the help: " .. tostring(Rt.cur.view)) end
    if not WFD.S.helpSeen then error("the help did not mark itself as read") end
    UI:OpenShell({ view = "vorsatz" })
    UI.TurnPage(1)
    if Rt.cur.view ~= "contents" then error("turning on from the endpaper did not lead to the contents: " .. tostring(Rt.cur.view)) end
    if UI.TurnTarget(1) ~= WFD.L["Today"] then error("the ear of the contents names " .. tostring(UI.TurnTarget(1))) end
    UI.TurnPage(1)
    if Rt.cur.view ~= "start" then error("turning on from the contents did not lead to Start") end
    if UI.TurnTarget(-1) ~= WFD.L["Contents"] then error("the ear before Start names " .. tostring(UI.TurnTarget(-1))) end
    UI.TurnPage(-1)
    if Rt.cur.view ~= "contents" then error("turning back from Start did not lead to the contents") end
    Rt.Back()
    if Rt.cur.view ~= "start" then error("back did not lead to Start") end
    Rt.Go({ view = "contents" })
    UI.TurnPage(-1)
    if Rt.cur.view ~= "vorsatz" then error("turning back from the contents did not lead to the endpaper") end
    -- turning back from the first leaf of Start leads to the title page
    Rt.Go({ view = "start" })
    UI.TurnPage(-1)
    UI.TurnPage(-1)
    if Rt.cur.view ~= "vorsatz" then error("turning back from fol. 1 of Start over the contents did not lead to the endpaper") end
    -- the clasp closes the book: the window goes away, not onto the cover (the user's choice)
    UI.shell.clasp:Click()
    if UI.holder:IsShown() then error("the clasp did not close the window") end
    -- "every time": the cover shows when the book is opened, a click on it leads to the endpaper
    WFD.S.coverMode = "always"
    if not UI:WantsCover() then error("cover mode always does not show the cover") end
    UI:Show()
    if UI.inShell or not UI.cover:IsShown() then error("opening the book with cover mode always did not show the cover") end
    UI.cover:GetScript("OnClick")(UI.cover)
    flushTimers()          -- (the clasps spring open first, then the cover turns)
    if not UI.inShell or Rt.cur.view ~= "vorsatz" then error("the cover did not open at the endpaper") end
    WFD.S.coverMode = nil
end)
if SAVED then
    if WFD.startedOver then report("saved data", "the diary was put aside, an empty one is tested") end
    everywhere("saved")
    step("close", function() UI:Hide() end)
else
everywhere("empty")
step("close", function() UI:Hide() end)
step("demo", function() WFD:ToggleDemo() end)
everywhere("demo")
end
for _, theme in ipairs({ "parchment", "modern", "contrast", "codex" }) do
    step("theme " .. theme, function() UI.SetTheme(theme) end)
    step("theme " .. theme .. " book", function() UI.Router.Go(UI.PartRoute("bestiary")) end)
    step("theme " .. theme .. " start", function() UI:OpenStart() end)
end
for _, k in ipairs({ 1.1, 1.2, 1.3, 1.4, 1.5, 1 }) do step("font " .. k, function() UI.SetFontScale(k) end) end
step("a card used again", function()
    local card = UI.NewCreatureCard(UI.holder)
    local was = UI.FONT_SCALE
    local sizes = {}
    for _, k in ipairs({ 1, 2, 1 }) do
        UI.FONT_SCALE = k
        card:Fit(k)
        local _, a = card.num:GetFont()
        local _, b = card.badge.text:GetFont()
        sizes[#sizes + 1] = a + b
    end
    UI.FONT_SCALE = was
    if sizes[2] <= sizes[1] or sizes[3] ~= sizes[1] then error("the writing of a card keeps its old size: " .. table.concat(sizes, " ")) end
end)
step("a line used again", function()
    local host = UI.Frame(UI.holder, 400, 400)
    local r = UI.ListRow(host)
    r:SetSize(300, 44)
    r:Set({ name = "Tales of the Mine", right = "To read later" })
    local want = r.name:GetWidth()
    UI.Kit.Recolor(r.right, "soft", "small")
    r:Set({ name = "Tales of the Mine", right = "To read later" })
    if r.name:GetWidth() ~= want then error("measured in the writing of the line before: " .. r.name:GetWidth() .. " for " .. want) end
end)
-- one broad sheet (large writing): every part opens, every entry covers its list and leads back to it, no leaf of the
-- diary or the world gets lost; bold writing on and off
for _, k in ipairs({ 1.75, 2 }) do
    local tag = "sheet " .. k
    step(tag, function() UI.SetFontScale(k) UI.SetReading("boldText", k == 2 or nil) UI.RefreshBold() end)
    step(tag .. " start", function() UI:OpenStart() audit(tag .. " start") if not UI.shell.sheet then error("the fold is still there") end end)
    for _, g in ipairs(UI.NAV) do step(tag .. " group " .. g.key, function() UI.Router.Go(UI.GroupRoute(g)) audit(tag .. " group " .. g.key) end) end
    for part in pairs(UI.PART_VIEW or {}) do
        step(tag .. " " .. part, function()
            UI.Router.Go(UI.PartRoute(part))
            audit(tag .. " " .. part)
            local v = UI.ViewInstance(UI.PartRoute(part).view)
            if v.book and v.book.split then error("still laid out on two pages") end
            if v.Select and v.CloseDetail and v.order and v.order[1] ~= nil and v.report then
                v:Select(v.order[1])
                if v.list.sf:IsShown() then error("the list shows through the open entry") end
                -- (past the only entry turning leads on into the next part)
                if #v.order > 1 then UI.TurnPage(1) end
                if not (v.book.headBtn:IsShown() and v.book.sheetBack) then error("no way back to the list in the head") end
                v.book.headBtn:Click()
                if v.detail:IsShown() or not v.list.sf:IsShown() then error("the head did not lead back to the list") end
            end
        end)
    end
    step(tag .. " diary", function()
        UI.Router.Go({ view = "diary" })
        local v = UI.ViewInstance("diary")
        if v:NumSpreads() ~= v.read.scroll:NumPages() then error("leaves of the day are left out") end
        v.indexBtn:Click()
        if not v.index:IsShown() then error("the chapters do not open") end
        v.indexBtn:Click()
        if v.index:IsShown() then error("the chapters do not close") end
    end)
    step(tag .. " world", function()
        UI.Router.Go({ view = "world", cont = 1415 })
        local v = UI.ViewInstance("world")
        if v:NumSpreads() ~= 1 + v.report.scroll:NumPages() then error("leaves of the report are left out") end
        UI.TurnPage(1)
        if v.sideL:IsShown() or not v.side:IsShown() then error("the report is not on the sheet") end
        UI.TurnPage(-1)
    end)
    step(tag .. " cover", function()
        UI:RefreshCover()
        local _, size = UI.cover.name:GetFont()
        if size > 36 then error("the name on the cover grew over its plate: " .. size) end
        if UI.FONT_SCALE ~= k then error("the size of the writing was not set back") end
    end)
    for i = 1, #UI.SettingsSchema() do step(tag .. " settings " .. i, function() UI.Router.Go({ view = "settings", section = i }) end) end
    step(tag .. " help", function() UI.Router.Go({ view = "help" }) audit(tag .. " help") end)
end
step("two pages again", function()
    UI.SetFontScale(1)
    UI.SetReading("boldText", nil)
    UI.RefreshBold()
    UI.Router.Go(UI.PartRoute("bestiary"))
    if UI.shell.sheet or not UI.ViewInstance(UI.PartRoute("bestiary").view).book.split then error("the fold did not come back") end
end)
if SAVED then          -- (the checks below expect the demo's data: with saved data the test ends here)
    for _, msg in ipairs(auditFound) do print("  leaf: " .. msg) end
    if #errors == 0 then print("OK: saved data of " .. tostring(arg[2]) .. " loaded, every view opened without an error") os.exit(0) end
    print(#errors .. " error(s) with saved data:")
    for _, e in ipairs(errors) do print("  " .. e) end
    os.exit(1)
end
for _, size in ipairs({ { 760, 520 }, { 1400, 900 }, { 1080, 700 } }) do
    step("size " .. size[1], function()
        UI.holder:SetSize(size[1], size[2])
        UI.LayoutShell()
        UI.Router.Go(UI.PartRoute("diary"))
        UI.LayoutShell()
        UI:OpenStart()
        UI.LayoutShell()
    end)
end
-- the smallest window with the biggest writing, in every style: every part opens; the chips of a long list fold
for _, theme in ipairs({ "parchment", "modern", "contrast", "codex" }) do
    step("small big " .. theme, function()
        UI.SetTheme(theme)
        UI.SetFontScale(1.5)
        UI:OpenStart()
        UI.holder:SetSize(760, 520)
        UI.LayoutShell()
        for part in pairs(UI.PART_VIEW) do UI.Router.Go(UI.PartRoute(part)) end
        UI.Router.Go({ view = "settings" })
        UI.Router.Go({ view = "help" })
        UI.Router.Go(UI.PartRoute("treasures"))
        local v = UI.ViewInstance("treasures")
        -- (in the book the folded chips are one word in gold, v.bk.filter; a list of fewer than six entries shows
        -- no filter at all, U2.2)
        if v.fewEntries then
            for _, b in ipairs(v.chips) do if b:IsShown() then error("a short list shows its filter") end end
        else
            local f = v.bk.filter
            if not f:IsShown() then error("seven chips in a small window with big writing did not fold") end
            f:Click()
            UI.Kit.CloseMenu()
        end
    end)
end
step("back to normal", function()
    UI.SetFontScale(1)
    UI.holder:SetSize(1080, 700)
    UI.LayoutShell()
end)
-- every switch of the settings, twice (back to where it was)
step("settings switches", function()
    for _, sec in ipairs(UI.SettingsSchema()) do
        for _, it in ipairs(sec.items) do
            if it.type == "toggle" and it.flag ~= "locked" then
                local v = it.get()
                it.set(not v)
                it.set(v)
            end
        end
    end
end)
-- a button and a sign pressed and let go: what they carry moves down and back to the same place
step("press", function()
    local K = UI.Kit
    local b = K.Button(UI.holder, "Knopf", "primary")
    local i = K.IconButton(UI.holder, "left", nil, nil)
    for _, x in ipairs({ b, i }) do
        local part = x.label or x.glyph
        local _, _, _, _, y0 = part:GetPoint(1)
        x:GetScript("OnMouseDown")(x, "LeftButton")
        if not x.pressed then error("not pressed") end
        local _, _, _, _, y1 = part:GetPoint(1)
        x:GetScript("OnMouseUp")(x, "LeftButton")
        local _, _, _, _, y2 = part:GetPoint(1)
        if y1 ~= y0 - 1 or y2 ~= y0 then error("pressed part not moved and back: " .. tostring(y0) .. " " .. tostring(y1) .. " " .. tostring(y2)) end
        x:Disable()
        x:GetScript("OnMouseDown")(x, "LeftButton")
        if x.pressed then error("a button that cannot be used is pressed") end
        x:Enable()
    end
    -- a long list: it opens with the chosen entry in sight, scrolls, and a pick closes it
    local items, val = {}, 25
    for n = 1, 40 do items[n] = { n, "Eintrag " .. n } end
    local dd = K.Dropdown(UI.holder, items, function() return val end, function(v) val = v end)
    dd:Click()
    local menu = dd.menuFrame and dd.menuFrame()
    if not (menu and menu:IsShown()) then error("the list did not open") end
    if menu.visible >= 40 then error("a long list is not limited in height") end
    if menu.first > 25 or menu.first + menu.visible - 1 < 25 then error("the chosen entry is not in sight") end
    menu:GetScript("OnMouseWheel")(menu, -1)
    menu:GetScript("OnMouseWheel")(menu, 50)
    if menu.first ~= 1 then error("scrolling to the top did not stop at the first entry") end
    menu.rows[2]:Click()
    if val ~= 2 or menu:IsShown() then error("picking an entry: " .. tostring(val)) end
end)
-- the keys of the window: scrolling the open view, back and forward
step("keys", function()
    UI:OpenShell({ view = "help" })
    for _, k in ipairs({ "DOWN", "PAGEDOWN", "UP", "PAGEUP", "ALT-LEFT", "ALT-RIGHT", "LEFT", "RIGHT" }) do UI.KEYS[k]() end
end)
-- Escape with a question open: the game may close the question only, the window stays
local function special(name)
    for _, n in ipairs(env.UISpecialFrames) do if n == name then return true end end
    return false
end
step("escape layer open", function()
    UI:Confirm({ title = "Frage", text = "Text", ok = "Ja" })
end)
step("escape layer check", function()
    if special("WoWForeverDiaryFrame") or not special("WoWForeverDiaryDialog") then
        error("with a question open, Escape would close the window: " .. table.concat(env.UISpecialFrames, ","))
    end
    UI.Kit.CloseDialog()
end)
step("escape layer closed", function()
    if not special("WoWForeverDiaryFrame") or special("WoWForeverDiaryDialog") then
        error("the window is not closed by Escape again: " .. table.concat(env.UISpecialFrames, ","))
    end
end)
-- a chip, an order and the filter chosen in a list come back with Back, and do not make places of their own
step("route keeps the state", function()
    local Rt = UI.Router
    UI:OpenShell({ view = "fates" })
    local v = UI.ViewInstance("fates")
    local depth = #Rt.back
    v.chips[2]:Click()
    v.search:SetText("ab")
    if #Rt.back ~= depth then error("choosing a chip made a new place in the history") end
    if Rt.cur.chip ~= v.chips[2].key or Rt.cur.q ~= "ab" then error("the route did not take the chip and the filter") end
    Rt.Go({ view = "start" })
    Rt.Back()
    if v.state.chip ~= v.chips[2].key or v.search:GetText() ~= "ab" then error("Back did not bring the chip and the filter back") end
    Rt.Go({ view = "fates" })
    if v.state.chip ~= v.chips[1].key or v.search:GetText() ~= "" then error("a route without a chip kept the old one") end
    -- a bookmark's route is not changed by what is chosen after it was opened
    local mark = { view = "fates" }
    Rt.Go(mark)
    v.chips[2]:Click()
    if mark.chip then error("the route given was changed") end
    -- with a filter the button to reset it shows, and takes it all back
    v.search:SetText("zzqx")
    local function clearShown() return v.bk.clear:IsShown() end
    if not clearShown() then error("no button to reset the filter") end
    v.emptyClear:Click()
    if v.state.chip ~= v.chips[1].key or v.state.q ~= "" or Rt.cur.chip or Rt.cur.q then error("resetting the filter left something") end
    if clearShown() then error("the reset button stays without a filter") end
end)
-- the place where the window was left survives closing and a reload (here: the session's copy forgotten)
step("last place", function()
    local Rt = UI.Router
    local demo = WFD.demo
    if demo then WFD:ToggleDemo() end
    UI:OpenShell({ view = "fates", chip = "nemesis" })
    UI:Hide()
    UI:OpenShell()
    if Rt.cur.view ~= "fates" or Rt.cur.chip ~= "nemesis" then error("closing and opening lost the place") end
    UI:Hide()
    UI.lastPlace = nil                    -- as after /reload
    UI:OpenShell()
    if Rt.cur.view ~= "start" then error("after logging in the window did not open at Start") end
    Rt.Back()
    if Rt.cur.view ~= "fates" or Rt.cur.chip ~= "nemesis" then error("Back did not lead to the place before the reload") end
    UI:Hide()
    UI.lastPlace = nil
    WFD.S.openAt = "last"
    UI:OpenShell()
    if Rt.cur.view ~= "fates" then error("'where I left it' did not open there") end
    WFD.S.openAt = nil
    -- a place of a view that is gone is not taken
    UI:Hide()
    UI.lastPlace = nil
    WFD.C.lastPlace = { route = { view = "gone" }, back = { { view = "gone" } } }
    UI:OpenShell()
    if Rt.cur.view ~= "start" or #Rt.back ~= 0 then error("a place of a view that is gone was taken") end
    if demo then WFD:ToggleDemo() end
end)
-- news go per part: looking at one part reads its news, the others keep theirs, closing reads nothing
step("news per part", function()
    local demo = WFD.demo
    if demo then WFD:ToggleDemo() end
    local C = WFD.C
    C.seenAt, C.partSeen = os.time() - 100, nil
    C.mobs = C.mobs or {}
    C.mobs[999001] = { name = "Neuer Wolf", first = os.time(), last = os.time(), kills = 1, min = 5, max = 5, zone = "Westfall" }
    C.quests = C.quests or {}
    C.quests[999002] = { title = "Neue Quest", done = os.time() }
    UI:OpenShell({ view = "start" })
    local n = UI.NewCounts()
    if (n.bestiary or 0) < 1 or (n.quests or 0) < 1 then error("the news were not counted") end
    -- (0.5.3: today names the newest of them, and its line opens that very entry)
    do
        local card = UI.ViewInstance("start").cards.new
        local row
        for i = 1, card.count do if card.rows[i].text:GetText() == UI.PartLabel("bestiary") then row = card.rows[i] end end
        if not row or not (row.sub:GetText() or ""):find("Neuer Wolf", 1, true) then error("today does not name the new creature") end
        local seen = C.partSeen
        C.partSeen = nil
        row:Click()
        if UI.Router.cur.view ~= "bestiary" or UI.Router.cur.key ~= 999001 then error("the line of the news did not open the new creature") end
        C.partSeen = seen
        UI.Router.Go({ view = "start" })
    end
    UI:Hide()
    UI:OpenShell({ view = "start" })
    if (UI.NewCounts().bestiary or 0) < 1 then error("closing the window read the news") end
    UI.Router.Go(UI.PartRoute("bestiary"))
    -- marked as new while looked at the first time, not on the next visit
    if not UI.IsNew("bestiary", C.mobs[999001].first) then error("a new creature was not marked new") end
    UI.Router.Go({ view = "start" })
    UI.Router.Go(UI.PartRoute("bestiary"))
    if UI.IsNew("bestiary", C.mobs[999001].first - 200) then error("an old creature was marked new") end
    n = UI.NewCounts()
    if (n.bestiary or 0) ~= 0 then error("looking at the bestiary did not read its news") end
    if (n.quests or 0) < 1 then error("looking at the bestiary read the news of the quests") end
    -- what is new stands once more at the top of the list, marked in the margin; a filter hides that section
    UI.Router.Go(UI.PartRoute("quests"))
    local qv = UI.ViewInstance("quests")
    local top = qv and qv.sections and qv.sections[1]
    if not (top and top.news) then error("the news of the quests do not stand at the top of the list") end
    local found
    for _, e in ipairs(top.items) do if e.q == C.quests[999002] then found = true end end
    if not found then error("the new quest is missing from the news at the top") end
    for _, e in ipairs(top.items) do
        if not UI.IsNew("quests", e.q.done) then error("an old quest stands among the news") end
    end
    qv.state.q = "neue"
    qv:Refresh()
    if qv.sections[1] and qv.sections[1].news then error("the news stay at the top while the search chooses") end
    qv:ClearFilter()
    C.mobs[999001], C.quests[999002] = nil, nil
    if demo then WFD:ToggleDemo() end
end)
-- the albums of the whole account: the kinds of every character, the counts of all added up, this character's own
-- count as it is now (not the one stored at its last login); in the demo only the own diary
step("all characters", function()
    local demo = WFD.demo
    if demo then WFD:ToggleDemo() end
    local C, S = WFD.C, WFD.S
    local me = WFD:AccountKey()
    C.mobs[999101] = { name = "Kontowolf", kills = 3, first = os.time(), zone = "Elwynn" }
    S.creatures = S.creatures or {}
    S.creatures[999101] = { n = "Kontowolf", z = "Elwynn", by = { ["Realm-Zweitchar"] = 7, [me] = 1 } }
    S.creatures[999102] = { n = "Fremdbaer", z = "Westfall", by = { ["Realm-Zweitchar"] = 12 } }
    S.creatures[999103] = { n = "Altwolf", z = "Westfall", who = "Zweitchar" }          -- known, never counted
    C.catch = C.catch or {}
    C.catch[999202] = { n = 2, name = "Eigenfisch", kind = "fish", q = 1, first = os.time(), zones = {} }
    S.catches = S.catches or {}
    S.catches[999201] = { n = "Fremdfisch", z = "See", kind = "fish", q = 1, by = { ["Realm-Zweitchar"] = 4 } }
    S.catches[999202] = { n = "Eigenfisch", z = "See", kind = "fish", q = 1, by = { ["Realm-Zweitchar"] = 5 } }
    local function find(view, id)
        local v = UI.ViewInstance(view)
        for _, sec in ipairs(v.sections or {}) do
            for _, e in ipairs(sec.items or {}) do if e.id == id then return e end end
        end
    end
    UI:OpenShell({ view = "bestiary", chip = "account" })
    local own, other = find("bestiary", 999101), find("bestiary", 999102)
    if not own or own.m.kills ~= 10 then error("account bestiary: 3 own + 7 other should be 10, is " .. tostring(own and own.m.kills)) end
    if not other or other.m.kills ~= 12 then error("account bestiary: the kind of another character is missing") end
    local old = find("bestiary", 999103)
    if not old or not old.hint then error("account bestiary: a kind without counts is not a covered card") end
    UI:OpenShell({ view = "bestiary", chip = "account", sort = "kills" })
    if not find("bestiary", 999103) then error("account bestiary: sorting by kills loses the covered card") end
    UI.ViewInstance("bestiary"):Select(999102)
    UI.ViewInstance("bestiary"):Select(999101)
    UI:OpenShell({ view = "bestiary", chip = "account", q = "fremd" })
    if find("bestiary", 999101) or not find("bestiary", 999102) then error("account bestiary: the search does not choose") end
    UI:OpenShell({ view = "fishbook", chip = "account" })
    local fo, ff = find("fishbook", 999202), find("fishbook", 999201)
    if not fo or fo.e.n ~= 7 then error("account angler's log: 2 own + 5 other should be 7, is " .. tostring(fo and fo.e.n)) end
    if not ff or ff.e.n ~= 4 then error("account angler's log: the catch of another character is missing") end
    UI.ViewInstance("fishbook"):Select(999201)
    UI.ViewInstance("fishbook"):Select(999202)
    -- the word among the tools that tells whose it is: kept, with the filters, the telling and the right page of all characters
    UI:OpenShell({ view = "bestiary", scope = "own" })
    local bv = UI.ViewInstance("bestiary")
    if not bv.bk.whose:IsShown() or bv.bk.whose.fs:GetText() ~= WFD.L["This character"] then error("scope: the tools do not say whose it is") end
    if find("bestiary", 999102) then error("scope: this character shows the kinds of another") end
    bv.SetScope("account")
    if bv.bk.whose.fs:GetText() ~= WFD.L["All characters"] then error("scope: the word does not follow the choice") end
    if not find("bestiary", 999102) then error("scope: the switch does not lead to all characters") end
    local told = bv.def.lead(bv.state) or ""
    if not told:find("^Zusammen") and not told:find("^Together") then error("scope: the telling is still this character's: " .. told) end
    if UI.Router.cur.scope ~= "account" then error("scope: the history does not know the choice") end
    UI:OpenStart()
    UI.Router.Go(UI.PartRoute("bestiary"))
    if bv.state.scope ~= "account" then error("scope: the choice is not kept") end
    UI.Router.Go({ view = "bestiary", key = 999101 })
    if bv.state.scope then error("scope: a card asked for by name is not this character's own") end
    for _, chip in ipairs({ "rare", "master", "nemesis", "find" }) do
        for _, sort in ipairs({ "zone", "kind", "kills", "next", "last" }) do UI.Router.Go({ view = "bestiary", scope = "account", chip = chip, sort = sort }) end
    end
    for _, chip in ipairs({ "fish", "treasure", "junk", "other", "find" }) do
        for _, sort in ipairs({ "zone", "kind", "most", "new" }) do UI.Router.Go({ view = "fishbook", scope = "account", chip = chip, sort = sort }) end
    end
    UI.Router.Go({ view = "bestiary", scope = "account", chip = "find" })
    if not find("bestiary", 999103) or find("bestiary", 999102) then error("scope: still to find of all characters is wrong") end
    WFD.S.scope = nil
    -- nobody else: no switch
    local keep, keepC = S.creatures, S.charNames
    S.creatures = { [999101] = { n = "Kontowolf", by = { [me] = 1 } } }
    UI.Router.Go(UI.PartRoute("bestiary"))
    if bv.bk.whose:IsShown() then error("scope: a switch with only one character") end
    S.creatures, S.charNames = keep, keepC
    -- the demo shows only its own diary
    WFD:ToggleDemo()
    UI:OpenShell({ view = "bestiary", chip = "account" })
    if find("bestiary", 999102) then error("account bestiary: the demo shows other characters") end
    WFD:ToggleDemo()
    C.mobs[999101], C.catch[999202] = nil, nil
    S.creatures[999101], S.creatures[999102], S.creatures[999103], S.catches[999201], S.catches[999202] = nil, nil, nil, nil, nil
    if demo then WFD:ToggleDemo() end
end)
-- the moving code: its own code reads back; damaged, cut, oversized, too deep and made-up codes are refused; bad
-- entries of the account's creature list are dropped and display codes in texts are removed
step("moving code", function()
    local function sum(s)
        local a, b = 1, 0
        for i = 1, #s do a = (a + s:byte(i)) % 65521 b = (b + a) % 65521 end
        return b * 65536 + a
    end
    local function code(data)
        local raw = WFD:Serialize(data)
        return string.format("WFD1:%d:%d:%s", #raw, sum(raw), WFD:Pack(raw))
    end
    local C = WFD.C
    local own = WFD:MovingCode()
    if own then
        if not WFD:ReadMovingCode(own) then error("moving code: the own code does not read back") end
        if WFD:ReadMovingCode(own:sub(1, -4)) then error("moving code: a cut code was taken") end
    end
    if WFD:ReadMovingCode("WFD1:5:5:AAAA") then error("moving code: a damaged code was taken") end
    if WFD:ReadMovingCode("WFD1:99999999:1:AB") then error("moving code: an oversized code was taken") end
    if WFD:ReadMovingCode(code({ v = 1, char = { born = "x" } })) then error("moving code: something that is no diary was taken") end
    local deep, t = {}, nil
    t = deep
    for _ = 1, 60 do t.x = {} t = t.x end
    if WFD:ReadMovingCode(code({ v = 1, char = C, deep = deep })) then error("moving code: a code nested too deep was taken") end
    local d = WFD:ReadMovingCode(code({ v = 1, char = C, creatures = { [5] = "x", [6] = { n = "Wolf|Tx|t" }, bad = {} },
        names = { ["Player-1-AB"] = "Zweit" } }))
    if not d then error("moving code: a made-up but proper code was refused") end
    if d.creatures[5] or d.creatures.bad then error("moving code: bad creature entries were kept") end
    if d.creatures[6].n ~= "Wolf" then error("moving code: a texture code in a name was kept") end
    if WFD:ReadMovingCode(code({ v = 1, char = C, names = "x" })) then error("moving code: names that are no table were taken") end
end)
-- the settings: going through their sections makes no places in the history, the gear leaves them in one step;
-- the buttons for backups and tidying up ask or tell in the window
step("settings in one step", function()
    local Rt = UI.Router
    UI:OpenShell({ view = "start" })
    UI.shell.gear:Click("LeftButton")
    local v = UI.ViewInstance("settings")
    -- (the sections stand as words over the left page, 0.5.3)
    local nav = v.host.book
    if nav.navN ~= #UI.SettingsSchema() then error("not every section of the settings stands over the page: " .. tostring(nav.navN)) end
    for i = 1, nav.navN do
        nav.navWords[i]:Click()
        if v.section ~= i or not nav.navWords[i].item.on then error("the word of section " .. i .. " does not open it") end
    end
    -- the tab of the open settings: a menu with the settings and the help behind them
    UI.shell.gear:Click("LeftButton")
    local menu = env.WoWForeverDiaryMenu
    if not (menu and menu:IsShown()) then error("the tab of the settings opened no menu") end
    menu.rows[2]:Click()
    if Rt.cur.view ~= "help" then error("the help is not behind the settings: " .. tostring(Rt.cur.view)) end
    Rt.Back()
    Rt.Back()
    if Rt.cur.view ~= "start" then error("the settings did not go in one step: " .. tostring(Rt.cur.view)) end
    for _, sec in ipairs(UI.SettingsSchema()) do
        for _, it in ipairs(sec.items) do
            if it.type == "buttons" and sec.key == "data" then
                -- (the demo button has a label that changes, a function: it is left alone)
                for _, b in ipairs(it.buttons) do
                    if type(b[1]) == "string" then
                        b[2]()
                        UI.Kit.CloseDialog()
                    end
                end
            end
        end
    end
end)
-- tasks lead where they are taken on; an own goal removed comes back with undo
step("tasks and goals", function()
    for _, k in ipairs({ "kills", "wquests", "mkm", "landmark", "region", "loot", "people", "places" }) do
        local go = UI.TaskGo({ k = k })
        if not go then error("the task " .. k .. " leads nowhere") end
        go()
    end
    WFD.C.myGoals = { { text = "Eins" }, { text = "Zwei" } }
    UI:OpenShell(UI.PartRoute("tasks"))
    local v = UI.ViewInstance("tasks")
    -- the second goal's cross, then the undo of the note
    local list = WFD.C.myGoals
    local found
    local function walk(f)
        if found then return end
        if f.del and f.index == 2 then found = f return end
        for _, ch in ipairs({ f:GetChildren() }) do walk(ch) end
    end
    walk(v.host)
    if not found then error("no row of an own goal") end
    found.del:Click()
    if #list ~= 1 then error("the goal was not removed") end
    UI.shell.notice.act:Click()
    if #list ~= 2 or list[2].text ~= "Zwei" then error("undo did not bring the goal back to its place") end
    found.box:Click()
    WFD.C.myGoals = nil
end)
-- the thumb tabs: each Liber opens, a second click (or a right-click) shows its parts; the register opens the search
-- F6: each book opens where it was left (part and leaf); a fight closes the book, afterwards it opens there again
step("book keeps its place, fight closes", function()
    local Rt = UI.Router
    UI:OpenShell({ view = "start" })
    UI.SetFontScale(1.5)
    Rt.Go(UI.PartRoute("bestiary"))
    local v = UI.ViewInstance(Rt.cur.view)
    if v.ShowSpread and v:NumSpreads() > 1 then v:ShowSpread(2) UI:RefreshFolio() end
    local li
    for k, p in pairs(UI.liberPlace) do if p.route.view == Rt.cur.view then li = k end end
    if not li then error("the book of the bestiary did not keep its place") end
    Rt.Go({ view = "start" })
    UI.shell.tabs[li]:Click("LeftButton")
    if Rt.cur.view ~= UI.liberPlace[li].route.view then error("the tab did not open the bestiary again") end
    if v.ShowSpread and v:NumSpreads() > 1 and v.spread ~= 2 then error("the bestiary did not open on its leaf: " .. tostring(v.spread)) end
    UI.SetFontScale(1)
    Rt.Go({ view = "help" })
    fire("PLAYER_REGEN_DISABLED")
    if UI.holder:IsShown() then error("the book stayed open in a fight") end
    fire("PLAYER_REGEN_ENABLED")
    if not UI.holder:IsShown() or Rt.cur.view ~= "help" then error("after the fight the book did not open at the same place") end
end)
-- F6: a herb picked for the first time is pressed into its day, a first fine find pasted in
step("pressed finds", function()
    local Rt = UI.Router
    local C = WFD.C
    local first
    for _, list in pairs(C.gather or {}) do
        for _, sp in ipairs(list) do
            if sp.k == "herb" and sp.item and (not first or sp.day < first.day) then first = sp end
        end
    end
    if not first then error("the diary holds no herb to press") end
    C.firsts = C.firsts or {}
    local keep = C.firsts.green
    C.firsts.green = { t = first.t, day = first.day, s = "Sim Cloak" }
    UI.storyCache = nil
    UI:OpenShell({ view = "start" })
    Rt.Go({ view = "diary", day = first.day })
    local v = UI.ViewInstance("diary")
    local herb, item
    local function look(f)
        for _, c in ipairs({ f:GetChildren() }) do
            if c.tape and c:IsShown() and c.name then
                local t = c.name:GetText()
                if t == first.item then herb = c end
                if t == "Sim Cloak" then item = c end
            end
            look(c)
        end
    end
    look(v.host)
    C.firsts.green = keep
    if not herb then error("the first " .. first.item .. " was not pressed into day " .. first.day) end
    if herb.rim:IsShown() or herb.tape[2]:IsShown() then error("a pressed herb wears the frame of a picture") end
    if not item or not item.rim:IsShown() then error("the first uncommon item was not pasted in") end
    local r, g, b = item.name:GetTextColor()
    if r and r + g + b > 1.2 then error("the name on a pasted picture is not written in dark ink") end
    if not (item.tape[1]:IsShown() and item.tape[2]:IsShown()) then error("a pasted picture has no strips of tape") end
    -- play test 5.12.: as plain as on a painted memory: light against the cream slip, nearly opaque, with a shadow
    for i, t in ipairs(item.tape) do
        local tr, tg, tb, ta = t:GetVertexColor()
        if (ta or 0) < 0.8 then error("strip " .. i .. " is too faint: " .. tostring(ta)) end
        if (tr + tg + tb) / 3 < 0.86 + 0.04 then error("strip " .. i .. " has the colour of the slip and is not seen") end
        if t:GetWidth() < 32 or t:GetHeight() < 10 then error("strip " .. i .. " is smaller than on a painted memory") end
        if not (item.tapeShadow[i] and item.tapeShadow[i]:IsShown()) then error("strip " .. i .. " has no shadow") end
    end
    -- the strips lie above the picture on a layer of their own (as on a painted memory) and wholly on the slip,
    -- which stands inside the page
    if item.tape[1]:GetParent():GetFrameLevel() <= item:GetFrameLevel() then error("the strips of tape lie under the picture") end
    local cw, ch = item:GetWidth(), item:GetHeight()
    local rw, rh = item.rim:GetWidth(), item.rim:GetHeight()
    local _, _, _, _, rimY = item.rim:GetPoint(1)
    local rx0, ry0 = (cw - rw) / 2, -rimY                -- (the picture hangs from the top of the slip, in its middle)
    for i, t in ipairs(item.tape) do
        local pt, rel, rp, x, y = t:GetPoint(1)
        if rel ~= item.rim or pt ~= "CENTER" then error("strip " .. i .. " is not set on a corner of the picture") end
        local cx = rx0 + (rp:find("RIGHT") and rw or 0) + x
        local cy = ry0 + (rp:find("BOTTOM") and rh or 0) - y
        local hw, hh = t:GetWidth() / 2, t:GetHeight() / 2
        if cx - hw < 0 or cx + hw > cw or cy - hh < 0 or cy + hh > ch then
            error(string.format("strip %d reaches past the slip (%d,%d on %dx%d)", i, cx, cy, cw, ch))
        end
    end
    local _, _, _, sx = item:GetPoint(1)
    -- (the fake game knows no width of the content: the report's own width of type, inside its margin of 16)
    local typeW = v.read and v.read.w or 0
    if typeW <= 0 then error("the day has no width of type to measure against") end
    if sx < 0 or sx + cw > 16 + typeW + 1 then
        error(string.format("the pasted picture reaches past its page (%s + %s on %s)", tostring(sx), tostring(cw), tostring(16 + typeW)))
    end
end)
-- F6: a list hidden beside "At a glance" (or a blank leaf past its end) shows no "(continued)" heading, even when it
-- is turned while hidden (the place a book keeps)
step("no stray continued head", function()
    local Rt = UI.Router
    UI:OpenShell({ view = "start" })
    UI.SetFontScale(1.5)
    Rt.Go(UI.PartRoute("bestiary"))
    local v = UI.ViewInstance(Rt.cur.view)
    local l2 = v.list2
    if not l2 then error("the bestiary has no second half of its list") end
    if v.ShowSpread and v:NumSpreads() > 1 then v:ShowSpread(2) v:ShowSpread(1) end
    -- (the fake game has no geometry: a short leaf, so the list runs over several and a leaf begins inside a group)
    l2.sf.slot:SetHeight(160)
    l2.sf.pageList = nil
    local n = l2.sf:NumPages()
    local inside
    l2.sf:Show()
    for p = 2, n do
        l2.sf:PageTo(p)
        if (l2.sf.pageOff or 0) > 0 then inside = p break end
    end
    if not inside then error("no leaf of the bestiary begins inside a group (" .. n .. " leaves)") end
    if not (l2.cont and l2.cont:IsShown()) then error("a leaf inside a group does not carry its heading") end
    l2.sf:Hide()
    l2.sf:PageTo(inside, true)
    if l2.cont and l2.cont:IsShown() then error("a hidden list shows a continued heading over 'At a glance'") end
    l2.sf:Show()
    l2.sf:PageTo(n + 1, true)
    if l2.cont and l2.cont:IsShown() then error("a blank leaf past the end shows a continued heading") end
    UI.SetFontScale(1)
end)
-- F6: open is only what stands in the quest log now; neither done nor given up and gone from the log: lost from sight
step("quest book: open and lost", function()
    local C = WFD.C
    local demo, log = WFD.demo, WFD.questLog
    C.quests[990001] = { title = "Im Log", open = true }
    C.quests[990002] = { title = "Banner der Gefallenen", open = true }
    WFD.demo, WFD.questLog = nil, { [990001] = true }
    local a, b = UI.QuestState(C.quests[990001], 990001), UI.QuestState(C.quests[990002], 990002)
    UI.Router.Go(UI.PartRoute("quests"))
    local v = UI.ViewInstance("quests")
    local lost
    for _, sec in ipairs(v.sections or {}) do
        for _, e in ipairs(sec.items or {}) do if e.id == 990002 then lost = e.st end end
    end
    local lead = v.lead:GetText() or ""
    WFD.demo, WFD.questLog = demo, log
    C.quests[990001], C.quests[990002] = nil, nil
    if a ~= "open" then error("a quest in the log is not open: " .. tostring(a)) end
    if b ~= "lost" then error("a quest gone from the log is not lost from sight: " .. tostring(b)) end
    if lost ~= "lost" then error("the list does not show the lost quest as lost: " .. tostring(lost)) end
end)
-- F6: the arrows at the foot of a page (the quest book "1 of 125", the days) stand clear of the dog's ears and as far
-- in on both sides; one that cannot be used stays visible, dimmed
step("corner arrows clear of the dog's ears", function()
    local Rt = UI.Router
    local K = UI.Kit
    UI:OpenShell({ view = "start" })
    Rt.Go(UI.PartRoute("quests"))
    local v = UI.ViewInstance("quests")
    local first = v.order and v.order[1]
    if first == nil then error("the quest book of the demo has no quest to open") end
    v:Select(first)
    for name, b in pairs({ prev = v.cprev, next = v.cnext }) do
        if not b:IsShown() then error("the " .. name .. " arrow of the quest book is not shown") end
        local pt, _, _, x = b:GetPoint(1)
        if math.abs(x or 0) < 34 + 4 then error("the " .. name .. " arrow lies under the dog's ear: " .. tostring(x)) end
        if math.abs(x) ~= K.CORNER_IN then error("the two arrows do not stand as far in: " .. tostring(x)) end
    end
    -- S2: the way from entry to entry is two links in ink, not yellow arrow buttons
    if not (v.cprev.text and (v.cprev.text:GetText() or ""):find(WFD.L["Previous"], 1, true)) then error("the way to the entry before is no link in ink") end
    if not (v.cnext.text and (v.cnext.text:GetText() or ""):find(WFD.L["Next"], 1, true)) then error("the way to the next entry is no link in ink") end
    v.cnext:SetEnabled(false)
    if not v.cnext:IsShown() or v.cnext:GetAlpha() >= 1 or v.cnext:GetAlpha() <= 0.2 then
        error("a disabled arrow is not shown dimmed: " .. tostring(v.cnext:GetAlpha()))
    end
    v.cnext:SetEnabled(true)
    if v.cnext:GetAlpha() ~= 1 then error("an arrow that can be used again stays dimmed") end
    -- play test 5.12.: before the first entry and after the last the link is dimmed and does nothing (no way round)
    v:Select(first)
    if v.cprev:IsEnabled() then error("the link before the first quest is not dimmed") end
    if not v.cnext:IsEnabled() then error("the link after the first quest is dimmed") end
    v:Step(-1)
    if v.selected ~= first then error("the link before the first quest still leads somewhere: " .. tostring(v.selected)) end
    local last = v.order[#v.order]
    v:Select(last)
    if v.cnext:IsEnabled() then error("the link after the last quest is not dimmed") end
    v:Step(1)
    if v.selected ~= last then error("the link after the last quest leads round to the first") end
end)
-- Book controls S1: turning only by the dog's ears (wheel, arrow keys); no < > under the book any more; the ear
-- lifts on the mouse and names the leaf it leads to
step("controls: dog's ears", function()
    local Rt = UI.Router
    UI:OpenShell({ view = "start" })
    if UI.shell.back or UI.shell.fwd then error("the small arrows under the book are still there") end
    Rt.Go(UI.PartRoute("bestiary"))
    local v = UI.ViewInstance(Rt.cur.view)
    if not (v.NumSpreads and v:NumSpreads() > 1) then error("the bestiary has one spread only: the target is not checked") end
    v:ShowSpread(1)
    if UI.TurnTarget(1) ~= WFD.L["Next"] then error("the right ear does not lead to fol. 2: " .. tostring(UI.TurnTarget(1))) end
    -- (before fol. 1 of a part lies the place before it in the book: here the last part of Liber IV, no overview, 0.5.3)
    local hunt = UI.PartLabel("runs")
    if UI.TurnTarget(-1) ~= hunt then error("the left ear of fol. 1 does not name the place before: " .. tostring(UI.TurnTarget(-1))) end
    -- play test 6.12.: one line, the guillemet on the side it turns to ("fol. 2 >", "< Hunt and loot"), no right-click
    if UI.DogearTip(1) ~= WFD.L["Next"] .. " \194\187" then error("the right ear says " .. tostring(UI.DogearTip(1))) end
    if UI.DogearTip(-1) ~= "\194\171 " .. hunt then error("the left ear says " .. tostring(UI.DogearTip(-1))) end
    local ear = UI.shell.dogR
    ear:GetScript("OnClick")(ear, "RightButton")
    if Rt.cur.view ~= "bestiary" or v.spread ~= 2 then error("a click on the right ear does not turn the leaf (or goes back): " .. tostring(Rt.cur.view) .. " " .. tostring(v.spread)) end
    v:ShowSpread(1)
    ear:GetScript("OnEnter")(ear)
    if ear:GetWidth() <= 34 then error("the dog's ear does not lift on the mouse") end
    ear:GetScript("OnLeave")(ear)
    if ear:GetWidth() ~= 34 then error("the dog's ear stays lifted") end
    if not (UI.KEYS.LEFT and UI.KEYS.RIGHT) then error("the arrow keys do not turn the leaves") end
end)
-- play test 5.12.: at the end of a part the dog's ear turns on into the next part of the book (Start > Days >
-- Quest book > Notebook > Liber II), naming it; at the beginning of a part back into the last leaf of the one before
step("turning across the parts", function()
    local Rt = UI.Router
    local L = WFD.L
    UI:OpenShell({ view = "start" })
    local said
    for _ = 1, 30 do
        if Rt.cur.view ~= "start" then break end
        said = UI.TurnTarget(1)
        UI.TurnPage(1)
    end
    -- (0.5.0: the page before day 1 stands between Start and the days)
    if Rt.cur.view ~= "prologue" then error("the last leaf of Start does not turn on to the page before the diary: " .. tostring(Rt.cur.view)) end
    if said ~= UI.PartLabel("prologue") then error("the ear at the end of Start names " .. tostring(said)) end
    for _ = 1, 10 do
        if Rt.cur.view ~= "prologue" then break end
        said = UI.TurnTarget(1)
        UI.TurnPage(1)
    end
    if Rt.cur.view ~= "diary" then error("the page before the diary does not turn on into the days: " .. tostring(Rt.cur.view)) end
    if said ~= UI.PartLabel("diary") then error("the ear at the end of the prologue names " .. tostring(said)) end
    local dv = UI.ViewInstance("diary")
    local days = dv:Days()
    if Rt.cur.day ~= days[1] then error("turning on into the days does not open the first day: " .. tostring(Rt.cur.day)) end
    if tostring(UI.TurnTarget(-1)):sub(1, #UI.PartLabel("prologue")) ~= UI.PartLabel("prologue") then error("the ear before the first day does not name the page before the diary: " .. tostring(UI.TurnTarget(-1))) end
    UI.TurnPage(-1)
    if Rt.cur.view ~= "prologue" then error("turning back from the first day does not lead to the page before the diary: " .. tostring(Rt.cur.view)) end
    for _ = 1, 10 do
        if Rt.cur.view ~= "prologue" then break end
        UI.TurnPage(-1)
    end
    if Rt.cur.view ~= "start" then error("turning back from the page before the diary does not lead to Start: " .. tostring(Rt.cur.view)) end
    -- back from the first leaf of the quest book: the last day, at its last leaf
    Rt.Go(UI.PartRoute("quests"))
    local qv = UI.ViewInstance("quests")
    if qv.ShowSpread then qv:ShowSpread(1) end
    for _ = 1, 30 do
        if Rt.cur.view ~= "quests" then break end
        UI.TurnPage(-1)
    end
    if Rt.cur.view ~= "diary" or Rt.cur.day ~= days[#days] then
        error("turning back from the quest book does not lead to the last day: " .. tostring(Rt.cur.view) .. " " .. tostring(Rt.cur.day))
    end
    if dv.spread ~= dv:NumSpreads() then error("turning back into the days does not open the last leaf of the last day") end
    -- at the end of Liber I (its last part; the notebook has a tab of its own now) on into Liber II
    local p1 = UI.PartsOf(UI.NAV_GROUP.diary)
    Rt.Go(UI.PartRoute(p1[#p1]))
    local lastView = Rt.cur.view
    for _ = 1, 60 do
        if Rt.cur.view ~= lastView then break end
        UI.TurnPage(1)
    end
    local first2 = UI.LIBRI[2].groups[1]
    if Rt.cur.view ~= UI.GroupRoute(UI.NAV_GROUP[first2]).view then
        error("the end of Liber I does not turn on into Liber II: " .. tostring(Rt.cur.view))
    end
end)
-- F6 Start und Tagebuch: the arrows at the foot of the days go as far as turning goes, the spreads of a long day
-- included (the arrow after the first spread of the last day was dimmed)
step("diary arrows follow the spreads", function()
    local Rt = UI.Router
    local dv = UI.ViewInstance("diary")
    local days = dv:Days()
    Rt.Go({ view = "diary", day = days[#days] })
    local num = dv.NumSpreads
    dv.NumSpreads = function() return 3 end
    dv:ShowSpread(1)
    dv:PaintFoot()
    if not dv.cnext:IsEnabled() then error("the arrow on the first spread of the last day is dimmed, though the day goes on") end
    if #days > 1 and not dv.cprev:IsEnabled() then error("the arrow back on the last day is dimmed") end
    dv:Turn(1)
    if dv.spread ~= 2 or not dv.cnext:IsEnabled() then error("turning on in the day: spread " .. tostring(dv.spread)) end
    dv:Turn(1)
    if dv.spread ~= 3 then error("the third spread is not reached: " .. tostring(dv.spread)) end
    if dv.cnext:IsEnabled() then error("the arrow after the last spread of the last day is not dimmed") end
    if not dv.cprev:IsEnabled() then error("the arrow back on the last spread is dimmed") end
    dv.NumSpreads = num
    -- the first day, first spread: nothing before it
    Rt.Go({ view = "diary", day = days[1] })
    dv:ShowSpread(1)
    dv:PaintFoot()
    if dv.cprev:IsEnabled() then error("the arrow before the first day is not dimmed") end
    -- play test 6.12.: "Day before" opens the day before at its beginning, not at its last leaf (the dog's ear
    -- still turns back to the last leaf, see "reading order")
    if #days > 1 then
        Rt.Go({ view = "diary", day = days[#days] })
        dv.NumSpreads = function() return 3 end
        dv:ShowSpread(1)
        dv.cprev:Click()
        if Rt.cur.day ~= days[#days - 1] then error("the arrow back does not open the day before: " .. tostring(Rt.cur.day)) end
        if dv.spread ~= 1 then error("the arrow back opens the day before at spread " .. tostring(dv.spread) .. ", not at its beginning") end
        dv.NumSpreads = num
    end
end)
-- play test 6.12.: a tooltip of something on the pages stands beside the book, not over the other page
step("tooltips beside the book", function()
    local S = UI.shell
    local f = S.frame
    local gl, gr = f.GetLeft, f.GetRight
    local uw = env.UIParent.GetWidth
    f.GetLeft = function() return 300 end
    f.GetRight = function() return 1220 end
    local dv = UI.ViewInstance("diary")
    UI.Router.Go({ view = "diary" })
    local owner = dv.read.scroll.content
    local function tipAt()
        local pt, rel, rp, x = env.GameTooltip:GetPoint(1)
        return pt, x
    end
    env.UIParent.GetWidth = function() return 1920 end
    UI.Kit.ShowTip(owner, "x", nil, "ANCHOR_LEFT")
    local pt, x = tipAt()
    local tabsR = 1220
    for _, t in ipairs(S.tabs or {}) do if t:IsShown() and t:GetRight() then tabsR = math.max(tabsR, t:GetRight()) end end
    -- (in the measure of the tooltip: the book is scaled as a whole)
    local ue = env.UIParent:GetEffectiveScale()
    local sc = (f:GetEffectiveScale() / ue) * (ue / env.GameTooltip:GetEffectiveScale())
    if pt ~= "TOPLEFT" or not x or x < tabsR * sc then error("a tooltip on the page is not right of the book: " .. tostring(pt) .. " " .. tostring(x)) end
    -- no room on the right: left of the book
    env.UIParent.GetWidth = function() return tabsR * f:GetEffectiveScale() / ue + 100 end
    UI.Kit.ShowTip(owner, "x", nil, "ANCHOR_LEFT")
    pt, x = tipAt()
    if pt ~= "TOPRIGHT" or not x or x > 300 * sc then error("without room on the right the tooltip is not left of the book: " .. tostring(pt) .. " " .. tostring(x)) end
    -- something outside the pages keeps its own anchor
    if UI.TipBeside(S.dogR) then error("the dog's ear tooltip is moved beside the book") end
    f.GetLeft, f.GetRight, env.UIParent.GetWidth = gl, gr, uw
end)
-- play test 6.12.: one notebook for the account; each character brings its pages along once, with its name; empty
-- pages of the default name stay behind; a moving code carries the pages its character wrote
step("notebook of the account", function()
    local S, C = WFD.S, WFD.C
    local saved, savedFrom, savedNb, savedNotes = S.notebook, S.notebookFrom, C.notebook, C.notes
    S.notebook, S.notebookFrom = nil, nil
    C.notebook = { pages = { { id = 1, title = "Reise", text = "Nach Westfall", t = 100 },
        { id = 2, title = WFD.L["Untitled"], text = "  ", t = 200 }, { id = 3, title = "Leer", text = "", t = 300 } }, next = 4 }
    C.notes = { ["group:hunt"] = "Wolfsfelle" }
    local nb = UI.Notebook()
    local titles = {}
    for _, p in ipairs(nb.pages) do titles[p.title] = p end
    if not titles["Reise"] or titles["Reise"].by ~= C.name then error("a page of the character did not come along with its name") end
    if not titles["Leer"] then error("a page with a title of its own but no text was lost") end
    if titles[WFD.L["Untitled"]] then error("an empty page without a name came along") end
    if not titles[WFD.L[UI.NAV_GROUP.hunt.label]] then error("the old note of a group did not come along") end
    local n = #nb.pages
    UI.Notebook()
    if #UI.Notebook().pages ~= n then error("the pages of the character came along twice") end
    if C.notebook.pages[1].title ~= "Reise" then error("the character's own copy of its pages is gone") end
    -- the moving code: the pages this character wrote, taken in elsewhere once
    local mine = UI.NotebookPagesOf(WFD:FamilyKey())
    if #mine ~= n then error("the moving code would carry " .. #mine .. " of " .. n .. " pages") end
    S.notebook = nil
    UI.NotebookTakeIn(mine)
    UI.NotebookTakeIn(mine)
    if #UI.Notebook().pages ~= n then error("pages of a moving code are taken in twice or not at all") end
    -- the page says who wrote it
    UI.Router.Go({ view = "notebook", page = UI.Notebook().pages[1].id })
    local v = UI.ViewInstance("notebook")
    if not (v.byline:GetText() or ""):find(C.name, 1, true) then error("the page does not say who wrote it: " .. tostring(v.byline:GetText())) end
    S.notebook, S.notebookFrom, C.notebook, C.notes = saved, savedFrom, savedNb, savedNotes
end)
-- play test 6.12.: a quest seen taken but without an area takes the heading it stands under in the quest log, and
-- never stands under "Before the diary"; the contents show no wrong leaves, Kolophon in plain letters, the rest
-- under a rubric of its own
step("quest areas and contents", function()
    local C, L = WFD.C, WFD.L
    C.quests[990001] = { title = "Das Gesetz des Solomon", acc = 1700000000 }
    C.quests[990002] = { title = "Ohne alles" }
    C.quests[990003] = { title = "Genommen ohne Ort", acc = 1700000000 }
    local n, t = env.GetNumQuestLogEntries, env.GetQuestLogTitle
    env.GetNumQuestLogEntries = function() return 2, 1 end
    env.GetQuestLogTitle = function(i)
        if i == 1 then return "Rotkammgebirge", 0, nil, true end
        return "Das Gesetz des Solomon", 20, nil, false, nil, nil, nil, 990001
    end
    fire("QUEST_LOG_UPDATE")
    env.GetNumQuestLogEntries, env.GetQuestLogTitle = n, t
    if C.quests[990001].zone ~= "Rotkammgebirge" then error("a quest without an area did not take the heading of the log: " .. tostring(C.quests[990001].zone)) end
    local where = {}
    for _, g in ipairs(UI.QuestGroups({ chip = "all", sort = "area" })) do
        for _, e in ipairs(g.items) do where[e.id] = g.title or g.name or g.label end
    end
    if where[990003] ~= L["Without an area"] then error("a quest taken without an area stands under " .. tostring(where[990003])) end
    if where[990002] ~= L["Before the diary"] then error("a quest from before the diary stands under " .. tostring(where[990002])) end
    C.quests[990001], C.quests[990002], C.quests[990003] = nil, nil, nil
    -- the contents: a part never opened shows no leaves; the colophon in plain letters, under the appendices
    C.leaves = {}
    C.leaves = {}
    UI.Router.Go({ view = "contents" })
    local v = UI.ViewInstance("contents")
    local texts = {}
    local function walk(f)
        for _, c in ipairs({ f:GetChildren() }) do
            if c:IsShown() and c.name and c.name.GetText then texts[#texts + 1] = { c.name:GetText() or "", c.right and c.right:IsShown() and c.right:GetText() or "" } end
            walk(c)
        end
    end
    for _, p in ipairs(v.pages) do walk(p) end
    local seen = {}
    for _, tx in ipairs(texts) do seen[tx[1]] = tx[2] end
    if seen[UI.PartLabel("gallery")] ~= "" and seen[UI.PartLabel("gallery")] ~= nil then error("a part never opened shows leaves: " .. tostring(seen[UI.PartLabel("gallery")])) end
    if not seen[L["Colophon"]] then error("the colophon is not in plain letters in the contents") end
    if not seen[UI.Upper(L["Appendix"], 6)] then error("the notebook, settings and help have no rubric of their own") end
end)
-- play test 6.12. (second): quests of day 10 came in at the moment of the login, without place and giver, with the
-- continent as their map: after a loading screen the log is read as it is (taken earlier) until the world has
-- settled; a quest found later in the log is noted at that time, under the heading it stands under, never with a
-- continent; one that leaves the log for a moment is not given up
step("quests at login and after a loading screen", function()
    -- (the sim runs in the demo, where nothing is written: for this test it writes)
    local demo, paused = WFD.demo, WFD.paused
    WFD.demo, WFD.paused = nil, false
    local C = WFD.C
    local n, t, info, pos = env.GetNumQuestLogEntries, env.GetQuestLogTitle, env.C_Map.GetMapInfo, env.C_Map.GetPlayerMapPosition
    local best = env.C_Map.GetBestMapForUnit
    local log = { 990010 }
    env.GetNumQuestLogEntries = function() return #log + 1, #log end
    env.GetQuestLogTitle = function(i)
        if i == 1 then return "Rotkammgebirge", 0, nil, true end
        return "Quest " .. log[i - 1], 20, nil, false, nil, nil, nil, log[i - 1]
    end
    env.C_Map.GetBestMapForUnit = function() return 1415 end
    env.C_Map.GetMapInfo = function(id) return { mapID = id, name = "Karte", mapType = id == 1415 and 2 or 3 } end
    env.C_Map.GetPlayerMapPosition = function() return { GetXY = function() return 0.4, 0.6 end } end
    local zone = WFD.zoneName
    WFD.zoneName = nil
    fire("PLAYER_ENTERING_WORLD", false, false)
    fire("QUEST_LOG_UPDATE")
    local q = C.quests[990010]
    if not q or q.acc or not q.open then error("a quest found in the log while the world was loading was taken as new") end
    flushTimers()
    WFD.zoneName = nil          -- (the place not known yet, as at the login of day 10)
    log[2] = 990011
    fire("QUEST_LOG_UPDATE")
    q = C.quests[990011]
    if not (q and q.acc and q.accFrom == "log") then error("a quest found in the log later was not noted with the time it was found") end
    if q.zone ~= "Rotkammgebirge" then error("a quest found in the log without a known place has no area: " .. tostring(q.zone)) end
    if q.map then error("a quest kept the continent as its map") end
    -- out of the log for a moment and back: nothing given up
    log[2] = nil
    fire("QUEST_LOG_UPDATE")
    log[2] = 990011
    fire("QUEST_LOG_UPDATE")
    flushTimers()
    if q.abandoned or not q.open then error("a quest out of the log for a moment counted as given up") end
    if not (C.qtrace and #C.qtrace > 0) then error("nothing in the quest trace") end
    env.GetNumQuestLogEntries, env.GetQuestLogTitle, env.C_Map.GetMapInfo, env.C_Map.GetPlayerMapPosition = n, t, info, pos
    env.C_Map.GetBestMapForUnit = best
    WFD.zoneName = zone
    log = {}
    fire("QUEST_LOG_UPDATE")
    flushTimers()
    C.quests[990010], C.quests[990011] = nil, nil
    WFD.demo, WFD.paused = demo, paused
end)
-- play test 6.12.: the strips of tape over the corners of a picture stay inside it (their tips showed at the foot
-- of the leaf before the picture's); the notebook has no cross at the head of its page; the reading ribbon goes up
step("tapes, notebook, reading ribbon", function()
    local p = UI.Painting(UI.holder, 300, 120)
    for _, t in ipairs(p.tape) do
        local _, _, _, _, y = t:GetPoint(1)
        local w, h = t:GetSize()
        local r = 0.62
        local reach = (w * math.sin(r) + h * math.cos(r)) / 2
        if -y - reach < 0 then error("a strip of tape reaches " .. (reach + y) .. " px above its picture") end
    end
    local Rt = UI.Router
    Rt.Go({ view = "notebook" })
    local nb = UI.ViewInstance("notebook")
    -- (a note longer than the page can be scrolled: from 8.12. to 0.5.0 the sheet had no height, 22.12.)
    do
        local eb, high = nb.edit, (nb.sf:GetHeight() or 0) + 500
        eb.GetHeight = function() return high end
        nb:Sheet()
        eb.GetHeight = nil
        if nb.sf.contentH < high then error("a long note cannot be scrolled: the sheet is " .. tostring(nb.sf.contentH) .. " high") end
        if not (nb.rules[1] and nb.rules[1]:IsShown()) then error("the sheet of the notebook is not ruled") end
    end
    -- (the running head of the right page follows the title while it is typed, 22.12.)
    do
        if not nb:Page() then nb.add:Click() end
        local page, old = nb:Page(), nb:Page().title
        nb.title:SetText("A new name")
        nb.title:GetScript("OnTextChanged")(nb.title, true)
        if nb.host.book.headR ~= "A new name" then error("the running head keeps the old title: " .. tostring(nb.host.book.headR)) end
        page.title = old
        nb:FillList()
        nb:FillPage()
    end
    if nb.del:GetParent() ~= nb.left then error("the notebook still has the cross at the head of its page") end
    -- the reading ribbon: in the list of a part to the contents (no overviews any more, 0.5.3), larger to hit
    Rt.Go(UI.PartRoute("milestones"), { nav = true })
    local go, name, list = UI.BackTarget()
    if not go or list or name ~= WFD.L["Contents"] then error("the reading ribbon in a list does not lead to the contents: " .. tostring(name)) end
    go()
    if Rt.cur.view ~= "contents" then error("the reading ribbon did not open the contents") end
    if UI.shell.reading:GetWidth() < 20 or UI.shell.reading.len < 50 then error("the reading ribbon is still a small stub") end
end)
-- play test 6.12.: the contents behind the title page: every book and part a way there, on one spread at 100 %;
-- /wfd inhalt opens them, the reading ribbon on the overview of a book leads there
step("contents", function()
    local Rt = UI.Router
    local K = UI.Kit
    UI.SetFontScale(1)
    for _, w in ipairs({ "inhalt", "contents" }) do
        UI:OpenPart(w)
        if Rt.cur.view ~= "contents" then error("/wfd " .. w .. " does not open the contents: " .. tostring(Rt.cur.view)) end
    end
    local v = UI.ViewInstance("contents")
    if v:NumSpreads() ~= 1 then error("the contents take " .. v:NumSpreads() .. " spreads at 100 %") end
    for _, p in ipairs(v.pages) do
        local found = K.PageAudit(p.scroll)
        if #found > 0 then error("contents: " .. found[1]) end
    end
    -- every part of every book stands there as a line that leads to it
    local names = {}
    local function walk(f)
        for _, c in ipairs({ f:GetChildren() }) do
            if c:IsShown() and c.go and c.name and c.name.GetText then names[#names + 1] = { c.name:GetText() or "", c } end
            walk(c)
        end
    end
    for _, p in ipairs(v.pages) do walk(p) end
    local function lineOf(label)
        for _, n in ipairs(names) do if n[1]:find(label, 1, true) == 1 then return n[2] end end
    end
    for _, lb in ipairs(UI.LIBRI) do
        for _, gk in ipairs(lb.groups) do
            for _, key in ipairs(UI.PartsOf(UI.NAV_GROUP[gk])) do
                -- (a family of parts is one line, 0.5.3)
                local fam = UI.FAMILY_OF[key]
                if not lineOf(fam and WFD.L[fam.label] or UI.PartLabel(key)) then error("the contents have no line for " .. key) end
            end
        end
        local rub = lineOf(UI.Upper(UI.LiberLabel(lb), 6))
        if not (rub and rub.lead:IsShown() and rub.lead:GetText() == lb.roman) then error("the contents have no rubric for " .. UI.LiberName(lb)) end
    end
    for _, label in ipairs({ WFD.L["Settings"], WFD.L["Help"] }) do
        if not lineOf(label) then error("the contents have no line for " .. label) end
    end
    local q = lineOf(UI.PartLabel("quests"))
    q:Click()
    if Rt.cur.view ~= "quests" then error("a line of the contents does not open its part: " .. tostring(Rt.cur.view)) end
    -- (the route of an overview, as old bookmarks and the place kept have it, opens the first part of the book)
    Rt.Go({ view = "group", group = "chronicle" })
    if Rt.cur.view ~= "milestones" then error("an old bookmark of an overview leads to " .. tostring(Rt.cur.view)) end
    -- at 120 % still one spread, and the name of a book never alone at the foot of a page (the lines as tall as in
    -- the game, 1.15 of the size: measured on a picture of the contents, 22.12.2026)
    local flat = FS.GetStringHeight
    FS.GetStringHeight = function(s) return flat(s) * 1.15 end
    UI.SetFontScale(1.2)
    Rt.Go({ view = "start" })
    Rt.Go({ view = "contents" })
    v = UI.ViewInstance("contents")
    if v:NumSpreads() ~= 1 then error("the contents take " .. v:NumSpreads() .. " spreads at 120 %") end
    for _, p in ipairs(v.pages) do
        local found = K.PageAudit(p.scroll)
        if #found > 0 then error("contents at 120 %: " .. found[1]) end
    end
    FS.GetStringHeight = flat
    -- a part with nothing in it says when it fills
    local empty = UI.IsEmptyPart
    UI.IsEmptyPart = function(k) return k == "runs" end
    v:Fill()
    names = {}
    for _, p in ipairs(v.pages) do walk(p) end
    local r = lineOf(UI.PartLabel("runs"))
    UI.IsEmptyPart = empty
    if not (r and r.tip) then error("an empty part does not say when it fills") end
    -- at 150 % the contents may go on on a second spread, but never run over their leaves
    UI.SetFontScale(1.5)
    Rt.Go({ view = "start" })
    Rt.Go({ view = "contents" })
    v = UI.ViewInstance("contents")
    if v:NumSpreads() > 2 then error("the contents take " .. v:NumSpreads() .. " spreads at 150 %") end
    UI.SetFontScale(1)
end)
-- play test 22.12.: a line of one unit is never lower than one point of the screen, also when the book gets smaller
step("fine lines", function()
    local had, k = env.GetPhysicalScreenSize, UI.holder:GetScale()
    env.GetPhysicalScreenSize = function() return 1024, 768 end
    UI.holder:SetScale(1)
    local t = UI.holder:CreateTexture()
    UI.Kit.Thin(t)
    local whole = t:GetHeight()
    UI.holder:SetScale(0.5)
    local half = t:GetHeight()
    env.GetPhysicalScreenSize = had
    UI.holder:SetScale(k)
    if whole ~= 1 or half ~= 2 then error("a fine line is " .. tostring(whole) .. " and " .. tostring(half) .. " high, not 1 and 2") end
end)
-- play test 5.12.: a painted memory shows the land only from the map of a zone, not from the plan of a dungeon or
-- a cave with names written on it
step("painting land only from a zone", function()
    local CM = env.C_Map
    local info, layers, texs = CM.GetMapInfo, CM.GetMapArtLayers, CM.GetMapArtLayerTextures
    CM.GetMapArtLayers = function() return { { layerWidth = 1024, layerHeight = 768, tileWidth = 256, tileHeight = 256 } } end
    CM.GetMapArtLayerTextures = function() local t = {} for i = 1, 12 do t[i] = i end return t end
    local p = UI.Painting(UI.holder, 300, 120)
    local zone = p:Land(1429, 0.5, 0.5, { 1, 1, 1 })
    CM.GetMapInfo = function(id) return { mapID = id, name = "Dungeon", mapType = 4 } end
    local dungeon = p:Land(999, 0.5, 0.5, { 1, 1, 1 })
    -- play test 6.12.: a picture painted again for a moment without a place keeps nothing of the land before (the
    -- tiles of a corner of the map, the first ones never made: the list has gaps)
    CM.GetMapInfo = info
    p:Land(1429, 0.95, 0.95, { 1, 1, 1 })
    local any = false
    for _, t in pairs(p.landTiles) do if t:IsShown() then any = true end end
    if not any or p.landTiles[1] then error("the corner of the map was not painted from its own tiles only: the case is not checked") end
    p:Land(nil, nil, nil, { 1, 1, 1 })
    for idx, t in pairs(p.landTiles) do
        if t:IsShown() then error("tile " .. idx .. " of the land before stays in a picture without a place") end
    end
    CM.GetMapInfo = function(id) return { mapID = id, name = "Dungeon", mapType = 4 } end
    dungeon = p:Land(999, 0.5, 0.5, { 1, 1, 1 }) or dungeon
    CM.GetMapInfo, CM.GetMapArtLayers, CM.GetMapArtLayerTextures = info, layers, texs
    p:Hide()
    if not zone then error("a painted memory no longer shows the land of a zone") end
    if dungeon then error("a painted memory shows the written plan of a dungeon as land") end
    -- /wfd paint tells it: what map, what the game says of it, and why there is no land
    if not (p.landInfo and p.landInfo.why == "not a zone" and p.landInfo.mapType == 4) then error("the painting does not record why it has no land") end
    p:Show()
    p.ev = { s = "Test", k = "boss", map = 999, x = 0.5, y = 0.5 }
    local said = {}
    local print0 = env.print
    env.print = function(...) said[#said + 1] = table.concat({ ... }, " ") end
    local ok, err = pcall(UI.PaintReport, UI)
    env.print = print0
    p:Hide()
    if not ok then error("/wfd paint: " .. tostring(err)) end
    local all = table.concat(said, " | ")
    if not (all:find("Typ") and all:find("not a zone", 1, true)) then error("/wfd paint does not name the map type and why: " .. all) end
end)
-- play test 6.12.: the running head of the right page keeps clear of "fol. 10" and takes a shorter form where the
-- whole one does not fit ("Day 10 - IV. Under the sky over Storm..." cut against the leaf number)
step("running head clear of the leaf number", function()
    local K = UI.Kit
    UI:OpenShell({ view = "diary", day = 1 })
    local book = UI.ViewInstance("diary").book
    if not book.split then error("the diary lies not open on two pages: the head is not checked") end
    local long = "Tag 10  -  IV. " .. string.rep("Unter dem Himmel ", 6)
    book:SetHeads("Liber I", long, nil, { "IV. " .. string.rep("Unter dem Himmel ", 6), "Tag 10  -  IV." })
    local h2 = book.heads[2]
    local pw = (book:GetWidth() or 0) - book.split
    if h2:GetWidth() > pw - 2 * K.HeadClear() + 0.5 then error("the right running head reaches to the leaf number: " .. h2:GetWidth() .. " of " .. pw) end
    local tw = h2:GetStringWidth()
    if tw > h2:GetWidth() then error("the right running head is cut though a shorter form was there: " .. tostring(h2:GetText())) end
    if h2:GetText() ~= "Tag 10  -  IV." then error("the shortest form that fits was not taken: " .. tostring(h2:GetText())) end
    -- a head that fits stays whole
    book:SetHeads("Liber I", "Tag 3", nil, { "x" })
    if h2:GetText() ~= "Tag 3" then error("a head that fits was shortened: " .. tostring(h2:GetText())) end
end)
-- Book controls S3: back to the list or the place before by the reading ribbon at the head of the book (its tip
-- names the way); the running head of the part leads to the list too; no cross on the card in the book
step("controls: reading ribbon and running head", function()
    local Rt = UI.Router
    UI:OpenShell({ view = "start" })
    Rt.Go(UI.PartRoute("quests"))
    local v = UI.ViewInstance("quests")
    local first = v.order and v.order[1]
    if first == nil then error("the quest book of the demo has no quest to open") end
    local rib = UI.shell.reading
    if not (rib and rib:IsShown()) then error("there is no reading ribbon") end
    local pt, _, rel = rib:GetPoint(1)
    if pt ~= "BOTTOM" or rel ~= "TOPLEFT" then error("the reading ribbon does not hang at the head of the book: " .. tostring(pt) .. " " .. tostring(rel)) end
    v:Select(first)
    local go, name, list = UI.BackTarget()
    if not (go and list) then error("the reading ribbon does not lead back to the list beside an open quest") end
    if name ~= UI.PartLabel("quests") then error("the ribbon names a wrong list: " .. tostring(name)) end
    if rib:GetAlpha() ~= 1 then error("the reading ribbon stays pale while it leads somewhere") end
    local tip = rib.tip()
    if tip ~= WFD.L["Back to the list"] then error("the tip of the ribbon does not say where it leads: " .. tostring(tip)) end
    rib:GetScript("OnClick")(rib)
    if v.detail:IsShown() or v.selected ~= nil then error("the reading ribbon did not lead back to the list") end
    if Rt.cur.view ~= "quests" then error("the reading ribbon left the quest book") end
    -- the running head (Questbuch) does the same
    v:Select(first)
    local book = v.host.book or v.book
    local hb = book and book.headBtn2
    if not (hb and hb:IsShown()) then error("the running head of the part cannot be clicked") end
    hb:GetScript("OnClick")(hb)
    if v.detail:IsShown() then error("the running head did not lead to the list") end
    -- at the list itself the ribbon goes up, to the contents (play test 6.12.)
    Rt.cur.linked = nil
    go, name, list = UI.BackTarget()
    if not go or list then error("at the list the ribbon does not lead up") end
    if name ~= WFD.L["Contents"] then error("the ribbon names a wrong place above: " .. tostring(name)) end
    rib:GetScript("OnClick")(rib)
    if Rt.cur.view ~= "contents" then error("the reading ribbon did not go up to the contents: " .. tostring(Rt.cur.view)) end
end)
-- Book controls S5: on every change of place the controls of the place before go; what is visible belongs to the
-- view in sight and stands clear of the dog's ears, above the foot of the page
step("controls: nothing left standing", function()
    local Rt = UI.Router
    local K = UI.Kit
    UI:OpenShell({ view = "start" })
    local function inside(f, host)
        local o = f
        while o do
            if o == host then return true end
            o = o._parent
        end
        return false
    end
    local function audit(where)
        local host = UI.ViewInstance(Rt.cur.view).host
        local seen = 0
        for b in pairs(K.CONTROLS) do
            if b:IsVisible() then
                seen = seen + 1
                if not inside(b, host) then error(where .. ": a control of another place stays visible") end
                local pt, _, _, x, y = b:GetPoint(1)
                if pt and pt:find("BOTTOM") and (math.abs(x or 0) < 34 + 4 or (y or 0) < 4) then
                    error(where .. ": a control lies under the dog's ear or on the foot: " .. tostring(x) .. ", " .. tostring(y))
                end
            end
        end
        return seen
    end
    local quests = UI.ViewInstance("quests")
    Rt.Go(UI.PartRoute("quests"))
    quests:Select(quests.order[1])
    if audit("quest open") < 2 then error("the quest book shows no links from quest to quest") end
    Rt.Go({ view = "diary", day = WFD:NumDays() })
    if audit("diary day") < 2 then error("the diary shows no links from day to day") end
    Rt.Go({ view = "recap", week = 1 })
    if audit("week in review") < 2 then error("the week in review shows no links from week to week") end
    local rv = UI.ViewInstance("recap")
    if rv.cprev:IsShown() ~= rv.cnext:IsShown() then error("a link of the week in review that leads nowhere is taken away, not dimmed") end
    Rt.Go(UI.PartRoute("bestiary"))
    audit("bestiary list")
    Rt.Go({ view = "start" })
    if audit("start") ~= 0 then error("Start shows links of another place") end
    Rt.Back()
    audit("back to the bestiary")
    -- the shell itself takes them away: a control hung outside every view goes at the next change of place
    local stray = K.Control(env.CreateFrame("Button", nil, UI.shell.frame))
    stray:Show()
    Rt.Go({ view = "start" })
    if stray:IsShown() then error("the shell does not take the controls of the place before away") end
    K.CONTROLS[stray] = nil
end)
-- 0.5.3: the line of neighbours over the left page: every part of the open book is one click away, the open one is
-- marked, a family of parts has its filters below; a link offers the way back at the foot, a tab does not; a filter is
-- gone when the book was left
step("line of neighbours, way back", function()
    local Rt = UI.Router
    UI:OpenShell({ view = "start" })
    for _, scale in ipairs({ 1, 1.5, 2 }) do
        UI.SetFontScale(scale)
        for _, lb in ipairs(UI.LIBRI) do
            for _, gk in ipairs(lb.groups) do
                for _, key in ipairs(UI.PartsOf(UI.NAV_GROUP[gk])) do
                    Rt.Go(UI.PartRoute(key), { nav = true })
                    local v = UI.ViewInstance(Rt.cur.view)
                    local book = v.host.book
                    if not (book and book.nav) then error("no line of neighbours over " .. key) end
                    local on, low = 0, 0
                    for i = 1, book.navN do
                        local w = book.navWords[i]
                        if not w:IsShown() then error("a neighbour of " .. key .. " is hidden") end
                        if w.item.on then on = on + 1 end
                        local _, _, _, x, y = w:GetPoint(1)
                        low = math.max(low, -y + w:GetHeight())
                        local right = book.split or book:GetWidth()
                        if x + w:GetWidth() > right + 0.5 then error(w.item.label .. " runs over the page at " .. scale) end
                    end
                    local fam = UI.FAMILY_OF[key]
                    if on ~= (fam and #fam.parts > 1 and 2 or 1) then error(on .. " words are marked open over " .. key) end
                    if low > book:Room() or (book.headRoom and book.headRoom ~= book:Room()) then error("the line of neighbours runs into the page of " .. key .. " at " .. scale) end
                    if book.back:IsShown() then error("a way back though no link led to " .. key) end
                end
            end
        end
    end
    UI.SetFontScale(1)
    -- a word leads to its part
    Rt.Go(UI.PartRoute("bestiary"), { nav = true })
    local book = UI.ViewInstance("bestiary").host.book
    book.navWords[2]:Click()
    if Rt.cur.view == "bestiary" or UI.VIEW_PLACE[Rt.cur.view][1] ~= "hunt" then error("a neighbour did not open: " .. Rt.cur.view) end
    -- a link: the way back at the foot, and it leads there
    Rt.Go({ view = "start" }, { nav = true })
    Rt.Go(UI.PartRoute("bestiary"))
    if not book.back:IsShown() or book.back.name ~= WFD.L["Today"] then error("no way back after a link: " .. tostring(book.back.name)) end
    book.back:Click()
    if Rt.cur.view ~= "start" then error("the way back led to " .. Rt.cur.view) end
    -- a filter is gone after another book was open, but Back brings it again
    Rt.Go({ view = "milestones", chip = "level" }, { nav = true })
    UI.shell.tabs[5]:Click("LeftButton")
    Rt.Back()
    if Rt.cur.chip ~= "level" then error("the way back lost the filter") end
    UI.shell.tabs[5]:Click("LeftButton")
    UI.shell.tabs[3]:Click("LeftButton")
    if Rt.cur.view ~= "milestones" or Rt.cur.chip then error("the tab brought the filter back: " .. tostring(Rt.cur.chip)) end
    Rt.Go({ view = "start" }, { nav = true })
end)
-- F6: behind the last leaf of Liber VII lies the colophon; at the highest level or after a hardcore death it ends
step("colophon", function()
    local Rt = UI.Router
    local parts = UI.PartsOf(UI.NAV_GROUP.keep)
    Rt.Go(UI.PartRoute(parts[#parts]))
    local v = UI.ViewInstance(Rt.cur.view)
    local sf = UI.Kit.MainScroll(v.host, false)
    if sf and sf.paged then sf:PageTo(sf:NumPages()) end
    UI.TurnPage(1)
    if Rt.cur.view ~= "kolophon" then error("turning on from the last leaf of Liber VII did not lead to the colophon: " .. tostring(Rt.cur.view)) end
    local k = UI.ViewInstance("kolophon")
    -- (no realm: the game names none here, 5.12.2026)
    if k.realm then error("the colophon still has a line for the realm") end
    if k.kind ~= "open" or k.finis:GetText() ~= WFD.L["To be continued."] then error("the colophon of a living book is not open") end
    if (k.used or 0) > UI.FOLIO.ph - 104 then error("the colophon runs over its page: " .. tostring(k.used)) end
    WFD.C.obituary = { t = os.time(), level = 12, zone = "Elwynn" }
    k:Refresh()
    if k.kind ~= "fate" or k.finis:GetText() ~= "Finis" or not k.close:GetText():find("Elwynn") then error("a fallen hero's colophon does not end") end
    WFD.C.obituary = nil
    UI.TurnPage(-1)
    if Rt.cur.view == "kolophon" then error("turning back did not leave the colophon") end
end)
step("thumb tabs", function()
    UI:OpenShell({ view = "start" })
    local menu = env.WoWForeverDiaryMenu
    for i, b in ipairs(UI.shell.tabs) do
        if b.liber then
            b:Click("LeftButton")
            if not b.active then error("the tab of Liber " .. b.liber.roman .. " is not lit") end
            UI.Kit.CloseMenu()
            b:Click("RightButton")
            if not (menu and menu:IsShown()) then error("Liber " .. b.liber.roman .. " opened no menu of its parts") end
            menu.rows[#menu.items > 1 and 2 or 1]:Click()
        end
    end
    -- play test 6.12.: the right button on a thumb tab shows the menu and it stays; on a dog's ear it turns nothing
    UI.Kit.CloseMenu()
    UI.shell.tabs[1]:Click("RightButton")
    flushTimers()
    if not (menu and menu:IsShown()) then error("the menu of Liber I does not stay open") end
    UI.Kit.CloseMenu()
    local before = UI.Router.cur
    UI.shell.dogR:Click("RightButton")
    if UI.Router.cur ~= before then error("the right button on a dog's ear turns the leaf") end
    -- the right button on the tab of Liber I: the menu of its parts (the notebook no longer among them)
    UI:OpenShell({ view = "diary" })
    UI.shell.tabs[1]:Click("RightButton")
    local hasNotebook = false
    for _, it in ipairs(menu.items or {}) do if it[1] == "@notebook" then hasNotebook = true end end
    if hasNotebook then error("the menu of Liber I still holds the notebook, which has a tab of its own") end
    -- play test 6.12.: the notebook has a tab of its own, with the quill, below the settings
    local q = UI.shell.quill
    if not q then error("the notebook has no tab of its own") end
    local _, _, _, _, qy = q:GetPoint(1)
    local _, _, _, _, gy = UI.shell.gear:GetPoint(1)
    if not (qy < gy) then error("the tab of the notebook is not below the settings") end
    q:Click()
    if UI.Router.cur.view ~= "notebook" or not q.active then error("the tab of the notebook does not open it, lit") end
    UI.Kit.CloseMenu()
    -- wish of the player 6.12.: the contents have a tab of their own at the top, above Liber I; no tab lies on
    -- another, and all stay on the edge of the book (at 150 % too: the tabs do not grow with the writing)
    UI.SetFontScale(1.5)
    local toc = UI.shell.contentsTab
    if not (toc and toc:IsShown()) then error("the contents have no tab of their own") end
    local _, _, _, _, ty = toc:GetPoint(1)
    local _, _, _, _, ly = UI.shell.tabs[1]:GetPoint(1)
    if not (ty > ly) then error("the tab of the contents is not above Liber I") end
    local tops = {}
    for _, b in ipairs(UI.shell.tabs) do
        local _, _, _, _, y = b:GetPoint(1)
        tops[#tops + 1] = { -y, b }
    end
    table.sort(tops, function(x, y) return x[1] < y[1] end)
    local F = UI.FOLIO
    for k, t in ipairs(tops) do
        if k > 1 and t[1] < tops[k - 1][1] + tops[k - 1][2]:GetHeight() then error("two tabs lie on each other at " .. t[1]) end
        if t[1] < F.border or t[1] + t[2]:GetHeight() > F.h - F.border then error("a tab stands beyond the edge of the book: " .. t[1]) end
    end
    toc:Click("LeftButton")
    if UI.Router.cur.view ~= "contents" or not toc.active then error("the tab of the contents does not open them, lit") end
    if toc.tip() ~= WFD.L["Contents"] then error("the tab of the contents is not called Contents") end
    UI.SetFontScale(1)
    -- the words of /wfd: the notebook, and the settings no longer under "notes"
    for _, w in ipairs({ "notizbuch", "notes", "notebook" }) do
        UI:OpenPart(w)
        if UI.Router.cur.view ~= "notebook" then error("/wfd " .. w .. " does not open the notebook: " .. tostring(UI.Router.cur.view)) end
    end
    UI:OpenShell({ view = "start" })
    -- Liber V: its parts, one of them chosen
    local hunt = UI.shell.tabs[5]
    UI.Kit.CloseMenu()
    UI:OpenStart()
    hunt:Click("LeftButton")
    -- (a tab opens a part at once, 0.5.3; clicked again it stays there and opens no menu)
    local at = UI.Router.cur.view
    if UI.VIEW_PLACE[at][1] ~= "hunt" then error("the tab of Liber V did not open one of its parts: " .. tostring(at)) end
    hunt:Click("LeftButton")
    if UI.Router.cur.view ~= at or menu:IsShown() then error("a second click on the open tab left its part or opened a menu") end
    hunt:Click("RightButton")
    menu.rows[2]:Click()
    if UI.Router.cur.view ~= UI.PartRoute(UI.PartsOf(UI.NAV_GROUP.hunt)[2]).view then error("a part picked in the menu did not open") end
    UI.shell.search:ClearFocus()
    UI:CloseSearch()
    UI.shell.register:Click()
    if not UI.shell.search:IsShown() then error("the register did not open the search") end
    -- one Esc empties and closes the search, the book stays open
    UI.shell.search:SetText("wolf")
    UI.shell.search._scripts.OnEscapePressed(UI.shell.search)
    if UI.shell.search:IsShown() or UI.shell.search:GetText() ~= "" or UI.shell.results:IsShown() then error("Esc did not close the search") end
    if not UI.holder:IsShown() then error("Esc closed the book") end
    -- a menu open on one page closes when another page opens
    UI.shell.tabs[5]:Click("RightButton")
    UI.Router.Go({ view = "settings" })
    if menu:IsShown() then error("a menu stayed open on another page") end
    UI.shell.search:ClearFocus()
    UI:CloseSearch()
    if UI.shell.search:IsShown() then error("the empty search line stayed") end
    -- the book is scaled as a whole and keeps its size
    UI:StepScale(1)
    UI:StepScale(-1)
    local w, h = UI.holder:GetSize()
    if w ~= UI.FOLIO.w or h ~= UI.FOLIO.h then error("the book changed its shape: " .. w .. "x" .. h) end
end)
-- the folio is leafed, not scrolled: an area is cut into pages between its pieces, the leaf turns, the head of the
-- right page carries the number of the leaf
step("page flow", function()
    local K = UI.Kit
    -- an area of its own: pieces of 40 in a page of 100 make pages of 80
    local box = env.CreateFrame("Frame", nil, env.UIParent)
    box:SetSize(200, 100)
    local sf = K.Scroll(box)
    sf:SetAllPoints(box)
    local breaks = {}
    for i = 0, 9 do breaks[#breaks + 1] = i * 40 end
    sf.breaks = breaks
    sf:SetContentHeight(400)
    if sf:NumPages() ~= 5 then error("400 in pages of 100, pieces of 40: " .. sf:NumPages() .. " pages, not 5") end
    if sf.bar:IsShown() or sf.thumb:IsShown() then error("a leafed area shows a scroll bar") end
    if not sf:Turn(1) or sf.page ~= 2 or sf:GetVerticalScroll() ~= 80 then error("the second page does not begin at the third piece") end
    if sf:Turn(-1) and sf:Turn(-1) then error("turned back past the first page") end
    sf:ScrollTo(250)
    if sf.page ~= 4 then error("y 250 is not on the fourth page but on " .. sf.page) end
    sf:PageTo(9, true)
    if sf.content:IsShown() then error("a page past the last one is not empty") end
    sf:PageTo(1)
    -- a long paragraph is set in pieces, a page may end between them
    local box2 = env.CreateFrame("Frame", nil, env.UIParent)
    box2:SetSize(300, 200)
    local rp = K.Report(box2)
    rp:SetAllPoints(box2)
    rp:Begin()
    rp:Title("Title")
    rp:Paragraph(string.rep("word ", 400))
    rp:End()
    if #rp.scroll.breaks < 5 then error("a long paragraph was not set in pieces: " .. #rp.scroll.breaks .. " breaks") end
    -- F6: a leaf that begins right before a heading continues nothing; one inside the section carries its head
    rp:Begin()
    rp:Title("Day")
    rp:Head("Pressed")
    rp:Line({ name = "Peacebloom" })
    local yb = rp.y
    rp:Head("Kept")
    for i = 1, 6 do rp:Line({ name = "thing " .. i }) end
    rp:End()
    if rp.scroll.reserveAt(yb - 2) ~= 0 then error("a leaf that begins at the heading 'Kept' continues 'Pressed'") end
    if rp.scroll.reserveAt(yb + 60) == 0 then error("a leaf inside 'Kept' does not carry its heading") end
    -- play test 5.12. (quest "Zwergenausstatter"): a page may begin right before each of several short sections
    -- one after the other (reward, days, people), not only before the first of them
    rp:Begin()
    rp:Title("Quest")
    rp:Tiles({ { "80", "Experience" }, { "3 min", "Took" } })
    local heads = {}
    for _, name in ipairs({ "Reward", "Days", "People" }) do
        heads[#heads + 1] = rp.y
        rp:Head(name)
        rp:Line({ name = name .. " 1" })
        rp:Line({ name = name .. " 2" })
    end
    rp:End()
    for i, y in ipairs(heads) do
        local ok = false
        for _, b in ipairs(rp.scroll.breaks) do if math.abs(b - (y + 2)) <= 4 or math.abs(b - y) <= 4 then ok = true end end
        if not ok then error("no page may begin before short section " .. i .. " (at " .. y .. "): " .. table.concat(rp.scroll.breaks, ", ")) end
    end
    -- play test 6.12. (day 10): under the story the note button, pasted finds and the tasks follow on the same leaf
    -- where they fit, not all on the next one
    rp:Begin()
    rp:Title("Day 10")
    rp:Paragraph(string.rep("word ", 100), "ink", true)
    local storyEnd = rp.y
    rp:Button("+ note", function() end, "ghost")
    rp:Head("Pressed and pasted in", "2")
    rp:Pressed({ { icon = 1, name = "Linen Cloth", col = { 0.1, 0.5, 0.1 } }, { icon = 2, name = "Copper Ore", col = { 0.1, 0.5, 0.1 } } })
    rp:Head("Tasks of the day", "0 / 3")
    for i = 1, 3 do rp:Line({ name = "task " .. i, wrap = true }) end
    rp:Flourish()
    rp:End()
    -- (a leaf of 620 px: the note, the finds and the first task fit under the story)
    rp.scroll.slot:SetHeight(620)
    rp.scroll.pageList = nil
    local pg = rp.scroll:Pages()
    if pg[1][2] <= storyEnd + 40 then
        error(string.format("the leaf ends under the story (%d of 620 px) though more fits: breaks %s", pg[1][2], table.concat(rp.scroll.breaks, ", ")))
    end
    if #K.PageAudit(rp.scroll) > 0 then error("day 10 case: " .. K.PageAudit(rp.scroll)[1]) end
    -- play test 6.12. (day 10, /wfd pages): the closing ornament after a section that ends just above the foot makes
    -- no leaf of its own with a "(continued)" head over it; it may reach into the foot of the last leaf
    do
        local sf = rp.scroll
        local orn = (sf.contentH or 0) - (sf.tail or 0)          -- (where the ornament begins)
        if (sf.tail or 0) <= 0 then error("the closing ornament of a report is not marked as its tail") end
        for _, b in ipairs(sf.breaks) do if b >= orn - 3 then error("a leaf may begin before the closing ornament: " .. b) end end
        local H = orn + 4          -- (everything up to the ornament fits, the ornament does not)
        sf.slot:SetHeight(H)
        sf.pageList = nil
        local pages = sf:Pages()
        local last = pages[#pages]
        if last[1] >= orn - 3 then error(string.format("the closing ornament makes a leaf of its own (%d-%d on %d px leaves)", last[1], last[2], H)) end
        for _, m in ipairs(K.PageAudit(sf)) do if m:find("ornament") then error("day 10 case: " .. m) end end
        -- the audit names such a leaf where one was cut (as before: a break right before the ornament, no tail)
        local breaks = {}
        for _, b in ipairs(sf.breaks) do breaks[#breaks + 1] = b end
        breaks[#breaks + 1] = orn - 2
        -- (laid by hand: the cut itself now gives such a low last piece back to the leaf before, 10.12.)
        sf.pageList = K.CutPages(breaks, sf.contentH, H, nil, 0)
        local pl = sf.pageList
        if pl[#pl][1] < orn - 2 then pl[#pl][2] = orn - 2 pl[#pl + 1] = { orn - 2, sf.contentH } end
        local named = false
        for _, m in ipairs(K.PageAudit(sf)) do if m:find("ornament") then named = true end end
        if not named then error("a leaf with only the closing ornament is not reported") end
        sf.slot:SetHeight(620)
        sf.pageList = nil
    end
    -- a cut made for leaves of another height (a size changed unseen) is cut again
    rp.scroll.cutH = 400
    rp.scroll:Pages()
    if rp.scroll.cutH ~= 620 then error("a cut for leaves of another height is not cut again") end
    rp.scroll.slot:SetHeight(200)
    rp.scroll.pageList = nil
    -- the audit of the leaves notices a leaf that ends far too early
    local box3 = env.CreateFrame("Frame", nil, env.UIParent)
    box3:SetSize(200, 600)
    local sf3 = K.Scroll(box3)
    sf3:SetAllPoints(box3)
    sf3.breaks = { 0, 160 }
    sf3:SetContentHeight(900)
    if #K.PageAudit(sf3) == 0 then error("a leaf holding 160 of 600 px was not reported") end
    -- and one that ends halfway down while the next piece would have had room (the switches of the settings)
    sf3.breaks = { 0, 280, 700 }
    sf3:SetContentHeight(900)
    if #K.PageAudit(sf3) == 0 then error("a leaf holding 280 of 600 px was not reported") end
    -- play test 5.12.: a last leaf with a mere scrap is a finding where the view fits its leaves (Start), not in a list
    sf3.breaks = { 0, 590 }
    sf3:SetContentHeight(700)
    sf3.pageList = nil
    if #K.PageAudit(sf3) ~= 0 then error("the short last leaf of a list is reported") end
    sf3.noShortTail = true
    sf3.pageList = nil
    if #K.PageAudit(sf3) == 0 then error("a last leaf holding 110 of 600 px in a view that fits its leaves was not reported") end
    sf3.noShortTail = nil
    -- play test 5.12.: a last leaf of no more than a margin is an empty leaf, in every view
    sf3.breaks = { 0, 600 }
    sf3:SetContentHeight(615)
    sf3.pageList = nil
    local empty = false
    for _, m in ipairs(K.PageAudit(sf3)) do if m:find("empty") then empty = true end end
    if not empty then error("an empty last leaf was not reported") end
    -- play test 6.12.: a last leaf with only one line on it (Start fol. 2, a lone link) is reported, by what lies on it
    do
        local c = sf3.content
        local gt = c.GetTop
        c.GetTop = function() return 1000 end
        local function piece(t, b)
            local x = c:CreateTexture()
            x.GetTop, x.GetBottom = function() return t end, function() return b end
            x:Show()
            return x
        end
        local a, l = piece(1000, 420), piece(400, 374)
        sf3.breaks = { 0, 600 }
        sf3:SetContentHeight(630)
        sf3.pageList = nil
        local one = false
        for _, m in ipairs(K.PageAudit(sf3)) do if m:find("one line") then one = true end end
        -- and not where the last leaf holds more
        local b2 = piece(360, 300)
        sf3:SetContentHeight(700)
        sf3.pageList = nil
        local more = false
        for _, m in ipairs(K.PageAudit(sf3)) do if m:find("one line") then more = true end end
        a:Hide() l:Hide() b2:Hide()
        c.GetTop = gt
        if not one then error("a last leaf with a lone link on it was not reported") end
        if more then error("a last leaf with more than one line is reported as one line") end
    end
    -- F5 reading: wider lines make the text longer, plain headings use the text font, an initial stands in its frame
    local function height(gap)
        UI.SetReading("lineGap", gap)
        rp:Begin()
        rp:Paragraph("Once " .. string.rep("word ", 120), "ink", true)
        rp:End()
        return rp.y
    end
    local h0, h1 = height(nil), height("wide")
    UI.SetReading("lineGap", nil)
    if not (h1 > h0) then error("wide lines did not make the text longer: " .. h0 .. " / " .. h1) end
    if not (rp.st and rp.st.capFrame and rp.st.capFrame.list[1] and rp.st.capFrame.list[1]:IsShown()) and not rp.capShown then
        local found
        for _, r in ipairs({ rp.scroll.content:GetRegions() }) do
            if r:IsShown() and tostring(r:GetTexture() or ""):find("foliant\\initial", 1, true) then found = true end
        end
        if not found then error("the initial has no frame") end
    end
    UI.SetReading("plainHeads", true)
    if UI.TypeFont("title") ~= UI.FONT then error("plain headings still use the display font") end
    UI.SetReading("plainHeads", nil)
    if UI.TypeFont("title") ~= UI.HEAD then error("headings lost the display font") end
    -- the diary: the number of the leaf is the day; the dog-ears turn the pages of a day, then the days
    local Rt = UI.Router
    Rt.Go({ view = "diary", day = WFD:NumDays() })
    UI:RefreshFolio()
    local d = UI.ViewInstance("diary")
    -- (17.12.: no "fol. 12" any more; the day stands in the heading, the head of the page names only a further leaf)
    local f1 = UI.shell.folio:GetText() or ""
    if f1:find("fol") or (d:NumSpreads() == 1 and f1 ~= "") then error("the diary leaf says " .. f1) end
    local day = d.day
    d.read.scroll.pageList = { { 0, 100 }, { 100, 200 } }
    UI.shell.dogL:Click("LeftButton")
    if d.day == day then error("the dog-ear did not turn to the day before") end
    if d.spread ~= d:NumSpreads() then error("back to the day before did not open its last spread") end
    -- a long day runs over both pages: the chapters only beside its first page, then left n, right n + 1
    local four = { { 0, 100 }, { 100, 200 }, { 200, 300 }, { 300, 400 } }
    d.read.scroll.pageList = four
    d.leftDay = d.day
    d.readL.scroll.pageList = four
    d:ShowSpread(1)
    if not d.index:IsShown() or d.pageL:IsShown() then error("the first spread of a day does not show the chapters") end
    UI.TurnPage(1)
    if d.spread ~= 2 or d.index:IsShown() or not d.pageL:IsShown() or d.readL.scroll.page ~= 2 or d.read.scroll.page ~= 3 then
        error("the second spread of a day is not pages 2 and 3")
    end
    UI:RefreshFolio()
    if UI.shell.folio:GetText() ~= string.format(WFD.L["Leaf %d of %d"], 2, d:NumSpreads()) then error("the second spread of a day says " .. tostring(UI.shell.folio:GetText())) end
    -- a page never ends right below a heading of a section
    local br = K.BreaksOf({ { 0, 20 }, { 30, 60 }, { 70, 100 } }, 200, { { 0, 20 } })
    for _, b in ipairs(br) do if b == 30 then error("a page may begin right below a heading") end end
    -- a report over both pages: its spreads turn together
    Rt.Go({ view = "yearbook" })
    local y = UI.ViewInstance("yearbook")
    if y.spread ~= 1 then error("a report did not open on its first spread") end
    UI:RefreshFolio()
    -- (a report of one spread shows no number, U3.2; one of more says "Leaf 1 of n")
    local ft = UI.shell.folio:GetText() or ""
    if ft ~= "" and not ft:find("^" .. WFD.L["Leaf %d of %d"]:gsub("%%d", "1", 1):gsub("%%d", "%%d+")) then error("the report leaf says " .. ft) end
    -- F6 Chronik: a report too long for its page runs as one text over both pages (left fol. n, right n + 1), with
    -- no right page left empty beside a full left one
    if not y.flow then error("the year book, longer than its leaf, does not run over both pages") end
    y:ShowSpread(1)
    if y.pages[1].scroll.page ~= 1 or y.pages[2].scroll.page ~= 2 or not y.pages[2].scroll.content:IsShown() then
        error("the first spread of a report in flow is not leaves 1 and 2")
    end
    local nl = y:Leaves()
    if y:NumSpreads() ~= math.ceil(nl / 2) then error("a report of " .. nl .. " leaves has " .. y:NumSpreads() .. " spreads") end
    y.pages[1].scroll.pageList = { { 0, 100 }, { 100, 200 }, { 200, 300 } }
    y.pages[2].scroll.pageList = { { 0, 100 }, { 100, 200 }, { 200, 300 } }
    UI.TurnPage(1)
    if y.spread ~= 2 or y.pages[1].scroll.page ~= 3 then error("the report did not turn to its second spread") end
    if y.pages[2].scroll.content:IsShown() then error("the right page after the last leaf of a report is not empty") end
    -- a report that fits its pages keeps its two parts, one on each page
    Rt.Go({ view = "records" })
    if UI.ViewInstance("records").flow then error("the records, short enough for their pages, run as one text") end
    Rt.Go({ view = "yearbook" })
    -- the bestiary: three cards to a row on the page, also with the biggest writing
    UI.SetFontScale(1.5)
    Rt.Go(UI.PartRoute("bestiary"))
    local b = UI.ViewInstance("bestiary")
    local row, y0 = 0, nil
    for _, it in ipairs(b.list.items) do
        if it.kind == "cell" then
            y0 = y0 or it.y
            if it.y == y0 then row = row + 1 end
        end
    end
    if y0 and row < 3 then error("only " .. row .. " cards to a row in the bestiary with big writing") end
    if not b.list.sf.paged or not b.list.sf.breaks then error("the bestiary list is not leafed") end
    UI.SetFontScale(1)
    -- Einheit-Plan step 3: the list keeps the left page (title, telling, filters, entries), the right page holds the
    -- part at a glance while nothing is chosen and the entry when one is; turning turns the list a leaf at a time
    Rt.Go(UI.PartRoute("bestiary"))
    b = UI.ViewInstance("bestiary")
    if b:Flowing() then error("the bestiary list runs over both pages beside the part at a glance") end
    do
        local four = { { 0, 100 }, { 100, 200 }, { 200, 300 }, { 300, 400 } }
        b.list.sf.pageList, b.list2.sf.pageList = four, four
        b:ShowSpread(1)
        if not b.glance then error("the bestiary has no part at a glance to check") end
        do
            if not b.side:IsShown() or not b.list.sf:IsShown() or b.list2.sf:IsShown() or b.list.sf.page ~= 1 then
                error("the first spread is not the list from its start left, the part at a glance right")
            end
            local p1 = b.side:GetPoint(1)
            if p1 ~= "TOPRIGHT" then error("the part at a glance does not stand on the right page") end
            if b.top:GetParent() ~= b.list.sf.content then error("the filters do not stand over the list on the left page") end
            if not b.ptitle:IsShown() then error("the list has no title over it") end
        end
        UI.TurnPage(1)
        if b.spread ~= 2 or not b.side:IsShown() or b.list.sf.page ~= 2 then
            error("the second spread is not the next leaf of the list beside the part at a glance: " .. tostring(b.spread) .. " " .. tostring(b.list.sf.page))
        end
        UI:RefreshFolio()
        if not (UI.shell.folio:GetText() or ""):find("^" .. WFD.L["Leaf %d of %d"]:gsub("%%d", "2", 1):gsub("%%d", "%%d+")) then error("the second spread of a list says " .. tostring(UI.shell.folio:GetText())) end
    end
    -- a page that begins inside a group carries the group's heading again
    local box3 = env.CreateFrame("Frame", nil, env.UIParent)
    box3:SetSize(300, 200)
    local vl = K.Virtual(box3)
    vl.sf:SetAllPoints(box3)
    vl:SetKinds({ head = { make = function(p) local f = env.CreateFrame("Frame", nil, p) f.t = "" return f end,
        fill = function(f, it) f.t = it.title end },
        row = { make = function(p) return env.CreateFrame("Frame", nil, p) end, fill = function() end } })
    local items = { { kind = "head", x = 0, y = 10, w = 280, h = 36, title = "Dun Morogh" } }
    for i = 0, 9 do items[#items + 1] = { kind = "row", x = 0, y = 56 + i * 40, w = 280, h = 40 } end
    vl:SetItems(items, 460)
    if vl.sf:NumPages() < 2 then error("ten rows of 40 in a page of 200 gave one page") end
    vl.sf:PageTo(2)
    if (vl.sf.pageOff or 0) <= 0 or not (vl.cont and vl.cont:IsShown()) or not vl.cont.t:find("Dun Morogh") then
        error("the second page does not carry the heading of its group again")
    end
    -- a short section (a heading and three lines) stays together; a heading is never alone at the foot of a page
    rp:Begin()
    rp:Title("Title")
    rp:Paragraph("Some words.")
    rp:Head("Tasks of the day")
    rp:Line({ name = "one" })
    rp:Line({ name = "two" })
    rp:Line({ name = "three" })
    rp:End()
    local top = rp.sections[1]
    for _, y in ipairs(rp.scroll.breaks) do
        if y > top + 1 then error("a short section may part at " .. y .. " (it begins at " .. top .. ")") end
    end
end)
-- every place can be bookmarked from the red ribbon, with what was chosen in it; undo takes it away again
-- fol. 1 of Start is never empty: a full left page beside a long right one still ends the first leaf below its cards
step("start first leaf", function()
    local K = UI.Kit
    local multi = 0
    for _, k in ipairs({ 1, 1.5, 1 }) do
        UI.SetFontScale(k)
        UI.Router.Go({ view = "start" })
        flushTimers()
        local v = UI.ViewInstance("start")
        local sf = K.MainScroll(v.host, false)          -- (nil: Start fits on one leaf)
        local pages = sf and sf:Pages() or { { 0, 1e9 } }
        if sf then multi = multi + 1 end
        local H = sf and sf:GetHeight() or 0
        if #pages > 1 and pages[1][2] - pages[1][1] < H * 0.25 then
            error(string.format("fol. 1 of Start holds only %d of %d px (font %s)", pages[1][2] - pages[1][1], H, k))
        end
        local _, _, _, _, y = v.cards.today:GetPoint(1)
        if y and -y > pages[1][2] then error("today's card is not on fol. 1 (font " .. k .. ")") end
        -- play test 5.12.: no second leaf with only the memory on it (it stays away where it fits nowhere on fol. 1)
        -- (at 150 % the tasks of the day ran over the end of fol. 1 beside a full right page: where to go and the
        -- honour almost reached now give way to them there)
        local found = sf and K.PageAudit(sf) or {}
        if #found > 0 then
            local beyond = {}
            for key, c in pairs(v.cards) do
                local _, _, _, cx, cy = c:GetPoint(1)
                if c:IsShown() and cy and -cy + c:GetHeight() > pages[1][2] then beyond[#beyond + 1] = key .. "@" .. (-cy) .. "+" .. c:GetHeight() .. "x" .. cx end
            end
            error("Start (font " .. k .. "): " .. found[1] .. " (" .. table.concat(beyond, ", ") .. "; fol. 1 ends at " .. pages[1][2] .. ")")
        end
        if v.cards.memory:IsShown() then
            local _, _, _, _, my = v.cards.memory:GetPoint(1)
            if my and -my >= pages[1][2] then error("the memory begins a leaf of its own (font " .. k .. ")") end
        end
    end
    -- play test 5.12. (Tag 31): a leaf just too short for the memory under the tasks; it stays away rather than
    -- stand alone on fol. 2
    local v = UI.ViewInstance("start")
    local mem = v.cards.memory
    if mem:IsShown() then
        -- (the leaf ends 20 px below the lowest other card, on either page: room for neither column to take it)
        local low = 0
        for key, c in pairs(v.cards) do
            local _, _, _, _, cy = c:GetPoint(1)
            if c ~= mem and c:IsShown() and cy then low = math.max(low, -cy + c:GetHeight()) end
        end
        local H = low + 20
        -- (and a memory a little taller than the room under the right column: it fits neither page)
        local measure = mem.Measure
        mem.Measure = function() return H end
        v.scroll.slot:SetHeight(H)
        v:Arrange()
        mem.Measure = measure
        v.scroll.pageList = nil
        local found = K.PageAudit(v.scroll)
        if #found > 0 then
            local beyond = {}
            for key, c in pairs(v.cards) do
                local _, _, _, cx, cy = c:GetPoint(1)
                if c:IsShown() and cy then beyond[#beyond + 1] = key .. "@" .. (-cy) .. "+" .. c:GetHeight() .. "x" .. cx end
            end
            error("Start with the memory just too long: " .. found[1] .. " (" .. table.concat(beyond, ", ") .. ")")
        end
        if mem:IsShown() then
            local _, _, _, _, my2 = mem:GetPoint(1)
            if -my2 + mem:GetHeight() > H then error("the memory runs over the end of fol. 1 instead of staying away") end
        end
        v.scroll.slot:SetHeight(644)
        v:Arrange()
    else
        error("the memory of the demo is not shown on Start: the case is not checked")
    end
    -- play test 6.12. (day 10): a leaf just too short for the tasks with their link: the link stays away, rather than
    -- stand alone on fol. 2
    do
        local tasks = v.cards.tasks
        v.cards.memory.off = true
        v.cards.memory:Hide()
        v.scroll.slot:SetHeight(644)
        v:Arrange()
        local _, _, _, tx, ty = tasks:GetPoint(1)
        local full = tasks:GetHeight()
        local cut = tasks.all:GetHeight()
        -- (the leaf ends in the middle of the link; the right page full)
        local H = -ty + full - cut / 2
        local right = v.cards.destination
        local mh = right.Measure
        right.Measure = function(self, w) mh(self, w) return H end
        v.scroll.slot:SetHeight(H)
        v:Arrange()
        right.Measure = mh
        local _, _, _, tx2, ty2 = tasks:GetPoint(1)
        local bottom = -ty2 + tasks:GetHeight()
        local tight, short, shown = tasks.tight, tasks.short, tasks.all:IsShown()
        -- (play test 6.12.: closer together the link stays; only where even so there is no room it goes)
        local H2 = -ty + full - cut - 12
        right.Measure = function(self, w) mh(self, w) return H2 end
        v.scroll.slot:SetHeight(H2)
        v:Arrange()
        right.Measure = mh
        local _, _, _, _, ty3 = tasks:GetPoint(1)
        local bottom2, short2 = -ty3 + tasks:GetHeight(), tasks.short
        v.scroll.slot:SetHeight(644)
        v.cards.memory.off = nil
        v:Refresh()
        if bottom > H then error("the tasks run over fol. 1 (" .. bottom .. " on " .. H .. " px)") end
        if tx2 ~= tx then error("the tasks left the left page") end
        if not (tight and not short and shown) then error("the tasks lose their link where closer together it fits fol. 1") end
        if bottom2 > H2 or not short2 then error("the tasks keep their link where even close together it does not fit") end
        if tasks.tight or tasks.short then error("the tasks stay close together on a leaf of full height") end
    end
    -- play test 5.12. (Spotzi, day 9): cards that end just above the foot of fol. 1 make no empty fol. 2, and the
    -- dog's ear leads on to the days
    do
        UI.Router.Go({ view = "start" })
        local low = 0
        for _, c in pairs(v.cards) do
            local _, _, _, _, cy = c:GetPoint(1)
            if c:IsShown() and cy then low = math.max(low, -cy + c:GetHeight()) end
        end
        v.scroll.slot:SetHeight(low + 8)
        v:Arrange()
        v.scroll.pageList = nil
        if v.scroll:NumPages() ~= 1 then error("cards ending just above the foot make an empty fol. 2 of Start") end
        local to = UI.TurnTarget(1)
        if to ~= UI.PartLabel("prologue") then error("the ear of the only leaf of Start offers " .. tostring(to)) end
        v.scroll.slot:SetHeight(644)
        v:Arrange()
    end
    -- the cut itself: two columns that leave no common place to end a page do not make an empty first page
    print("Start on more than one leaf: " .. multi .. " of 3")
    local pg = K.CutPages and K.CutPages({ 0, 20 }, 900, 600)
    if pg and pg[1][2] < 150 then error("a page with no good place to end stays empty") end
end)
step("bookmark any view", function()
    local Rt = UI.Router
    local menu = env.WoWForeverDiaryMenu
    WFD.C.marks = {}
    UI:OpenShell({ view = "fates", chip = "nemesis" })
    UI.shell.mark:Click()
    menu.rows[1]:Click()
    if #WFD.C.marks ~= 1 or not WFD.C.marks[1].route or WFD.C.marks[1].route.chip ~= "nemesis" then error("the place was not bookmarked") end
    if not UI.shell.mark.active then error("the ribbon does not show the bookmark") end
    UI:OpenShell({ view = "start" })
    UI.shell.mark:Click()
    menu.rows[2]:Click()
    if Rt.cur.view ~= "fates" or Rt.cur.chip ~= "nemesis" then error("the bookmark did not lead back with its chip") end
    UI.shell.mark:Click()
    menu.rows[1]:Click()
    if #WFD.C.marks ~= 0 then error("the second click did not take the bookmark away") end
    UI.shell.notice.act:Click()
    if #WFD.C.marks ~= 1 then error("undo did not bring the bookmark back") end
    WFD.C.marks = {}
    UI:OnMarksChanged()
end)
-- a text cut short shows the whole row as a tooltip, a whole one shows none
step("full text", function()
    local K = UI.Kit
    local a, b = K.Text(UI.holder, "body"), K.Text(UI.holder, "small")
    a:SetText("Ein sehr langer Name")
    b:SetText("Zeile darunter")
    if K.ShowFull(UI.holder, nil, a, b) then error("a whole text showed a tooltip") end
    a.IsTruncated = function() return true end
    if not K.ShowFull(UI.holder, nil, a, b) then error("a text cut short showed no tooltip") end
end)
step("dialog", function()
    UI:Confirm({ title = "Frage", text = "Text", ok = "Ja", onOk = function() end })
    UI.Kit.CloseDialog()
    UI:Ask({ title = "Wert", input = { value = "5", numeric = true }, onOk = function() end })
    UI.Kit.CloseDialog()
end)
-- the side windows: the toasts (more than three at once), the look back, the moving code, the transcript
step("toasts", function()
    for i = 1, 6 do UI:Toast({ k = "level", s = "Level " .. (10 + i) .. "!", t = os.time(), day = 1 }, true) end
    UI:Toast({ k = "honour", honour = "slayer", tier = 1, s = "Honour: Slayer", t = os.time(), day = 1 }, true)
    UI:Toast({ k = "memory", title = "x", when = "y", day = 1, t = os.time() }, true)
    UI:ShowRecap(false)
    UI:ShowRecap(true)
    UI.Router.Go({ view = "recap", week = 2 })
end)
-- F6 Ziele: the albums of the collection and the tasks fit one leaf, at 100 and 150 % (seven albums ran onto a
-- second leaf with one of them on it, the right page unchanged)
step("goals on one leaf", function()
    local K = UI.Kit
    local function check(v, tag)
        local scroll
        for _, r in ipairs(v.rows) do if r:GetParent() ~= v.side:GetParent() then scroll = r:GetParent():GetParent() break end end
        if not scroll then error("no album on the left page (" .. tag .. ")") end
        scroll.pageList = nil
        if scroll:NumPages() > 1 then error("the albums run onto fol. " .. scroll:NumPages() .. " (" .. tag .. ")") end
        local found = K.PageAudit(scroll)
        if #found > 0 then error("collection (" .. tag .. "): " .. found[1]) end
        -- play test 6.12.: what went on to the right page stands under the next steps, never above them
        local glance = v.side.scroll.contentH or 0
        for _, r in ipairs(v.rows) do
            if r:GetParent() == v.side:GetParent() then
                local _, _, _, _, ry = r:GetPoint(1)
                if -ry < glance then error("an album stands over the next steps (" .. tag .. ")") end
            end
        end
        if v.side.scroll:NumPages() > 1 then error("the next steps run onto a second leaf (" .. tag .. ")") end
        return scroll
    end
    local scroll
    for _, k in ipairs({ 1, 1.5 }) do
        UI.SetFontScale(k)
        UI.Router.Go({ view = "collection" })
        local v = UI.ViewInstance("collection")
        v:Refresh()
        scroll = check(v, "font " .. k)
        -- at 100 % the seven albums stay together on the left page, closer where needed
        if k == 1 and #(v.below or {}) > 0 then error("at 100 % an album goes on to the right page") end
    end
    -- a leaf too short even for the albums close together: the rest under the next steps
    UI.SetFontScale(1)
    local v = UI.ViewInstance("collection")
    local h = scroll.slot:GetHeight()
    scroll.slot:SetHeight(420)
    v:Refresh()
    local moved = #(v.below or {})
    local ok, err = pcall(check, v, "short leaf")
    scroll.slot:SetHeight(h)
    v:Refresh()
    if not ok then error(err) end
    if moved == 0 then error("on a short leaf no album goes on to the right page: the case is not checked") end
    -- the tasks: a leaf too short for the day, the week and the month on the left page puts the week and the
    -- month on the right one, over my own goals
    UI.SetFontScale(1)
    UI.Router.Go(UI.PartRoute("tasks"))
    local tv = UI.ViewInstance("tasks")
    local sc
    local function find(f)
        if sc then return end
        if f.paged and f.slot then sc = f return end
        for _, c in ipairs({ f:GetChildren() }) do find(c) end
    end
    find(tv.host)
    if not sc then error("the tasks have no leafed area") end
    local h = sc.slot:GetHeight()
    local function xOf(c) local _, _, _, x = c:GetPoint(1) return x or 0 end
    if xOf(tv.cards.long) > xOf(tv.cards.day) then error("the week and the month are on the right page on a leaf of full height") end
    sc.slot:SetHeight(260)
    tv:Arrange()
    local moved = xOf(tv.cards.long) > xOf(tv.cards.day)
    sc.slot:SetHeight(h)
    tv:Arrange()
    if not moved then error("on a short leaf the week and the month stay under the day on the left page") end
    UI.SetFontScale(1)
end)
step("collection at a glance", function()
    UI.Router.Go({ view = "collection" })
    local v = UI.ViewInstance("collection")
    if v and v.FillSide then v:FillSide() glancesWritten = glancesWritten + 1 end
end)
step("search across characters", function()
    -- a creature only another character slew: found with the name of who it was, and it opens in all characters
    local S = WFD:AccountData()          -- (in the demo its invented characters, never the real ones)
    S.creatures, S.charNames = S.creatures or {}, S.charNames or {}
    S.creatures[987654] = { n = "Simbiest", z = "Simland", by = { ["Sim-Other"] = 3 } }
    S.charNames["Sim-Other"] = "Andersim"
    UI.Search.Forget()
    local hits = UI.Search.Find("Simbiest")
    local hit = hits[1] and (hits[1].e or hits[1])
    assert(hit and hit.text:find("Andersim"), "search across characters: no hit")
    hit.go()
    assert(UI.Router.cur and UI.Router.cur.view == "bestiary" and UI.Router.cur.scope == "account", "search across characters: wrong place")
    S.creatures[987654], S.charNames["Sim-Other"] = nil, nil
    UI.Search.Forget()
end)
step("auction house letters", function()
    -- two letters of the auction house and one plain letter; seen twice, kept once
    local box = {
        { "seller", "Linen Cloth", "Thalor", 14000, 20000, 600, 700, 0, 0, 0, 20, false },
        { "buyer", "Copper Bar", "Brunhild", 3000, 3000, 0, 0, 0, 0, 0, 5, false },
        {},
    }
    env.GetInboxNumItems = function() return #box end
    env.GetInboxInvoiceInfo = function(i) return table.unpack(box[i] or {}) end
    env.GetInboxHeaderInfo = function(i) return nil, nil, "x", "y", 0, 0, 29.5 - i * 0.001 end
    local wasDemo = WFD.demo
    if wasDemo then WFD:ToggleDemo() end
    local C = WFD.C
    local before = #(C.auctions or {})
    -- (the first reading may lack the partner: it is filled in, not counted again)
    box[1][3] = ""
    fire("MAIL_INBOX_UPDATE")
    box[1][3] = "Thalor"
    fire("MAIL_INBOX_UPDATE")
    assert(#C.auctions == before + 2, "auction letters: expected 2 new entries, got " .. (#C.auctions - before))
    assert(WFD.ahMail[1] and not WFD.ahMail[2], "auction letters: the sale letter is not marked")
    assert(C.auctions[#C.auctions - 1].who == "Thalor", "auction letters: the late name is not filled in")
    local s = WFD:AuctionSums(WFD:DayIndex())
    assert(s.sold == 13300 and s.bought == 3000 and s.fees == 700, "auction letters: wrong sums")
    local story = WFD:Narrate(WFD:DayIndex())
    assert(story:find("Linen Cloth", 1, true) and story:find("Copper Bar", 1, true), "auction letters: not in the story")
    UI.Router.Go(UI.PartRoute("ledger"))
    fire("MAIL_CLOSED")
    assert(not WFD.ahMail[1], "auction letters: marks stay after the mailbox closed")
    if wasDemo then WFD:ToggleDemo() end
end)
step("wardrobe", function()
    -- a robe from a quest, then a better one from loot: two pieces in the chest slot, the second told that day
    local wasDemo = WFD.demo
    if wasDemo then WFD:ToggleDemo() end
    local C = WFD.C
    local worn = { [5] = "|cff1eff00|Hitem:9001::::::::12|h[Simrobe]|h|r" }
    env.GetInventoryItemLink = function(_, slot) return worn[slot] end
    C.quests[990001] = { title = "Simquest", done = os.time() - 30, reward = worn[5] }
    fire("PLAYER_EQUIPMENT_CHANGED", 5, true)
    local list = C.wardrobe and C.wardrobe[5]
    assert(list and #list >= 1 and list[#list].id == 9001 and list[#list].src == "quest", "wardrobe: the quest robe is not noted")
    local d = WFD:Day()
    d.loot[9002] = { link = "|cff0070dd|Hitem:9002::::::::12|h[Simgewand]|h|r", n = 1, q = 3, src = "Simwolf" }
    worn[5] = d.loot[9002].link
    fire("PLAYER_EQUIPMENT_CHANGED", 5, true)
    fire("PLAYER_EQUIPMENT_CHANGED", 5, true)
    assert(#list >= 2 and list[#list].id == 9002 and list[#list].src == "loot" and list[#list].who == "Simwolf", "wardrobe: the looted robe is not noted")
    assert(list[#list - 1].id ~= 9002, "wardrobe: the same piece noted twice")
    assert(WFD:WornAt()[5].id == 9002, "wardrobe: not worn now")
    assert(WFD:Narrate(WFD:DayIndex()):find("Simgewand", 1, true), "wardrobe: not in the story")
    UI.Router.Go(UI.PartRoute("wardrobe"))
    -- a piece noted before the game had loaded it has an empty name in its link: the game is asked by its number
    do
        local e = list[#list - 1]
        local link, t = e.link, e.t
        e.t = t - 10
        e.link = "|cffffffff|Hitem:" .. e.id .. "|h[]|h|r"
        local v = UI.ViewInstance("wardrobe")
        v.slot = 5
        v:Refresh()
        if not v.older[1] or v.older[1].name:GetText():find("|cff%x%x%x%x%x%x|r") then error("wardrobe: an earlier piece stands without a name") end
        e.link, e.t = link, t
    end
    -- the places of the weapons stand on the first leaf, in a small book too (0.5.3)
    local v = UI.ViewInstance("wardrobe")
    local real = v.scroll.GetHeight
    for _, k in ipairs({ 1, 1.2, 1.5, 2 }) do
        UI.SetFontScale(k)
        for _, h in ipairs({ real(v.scroll), 480 }) do
            v.scroll.GetHeight = function() return h end
            v:Arrange()
            for slot = 16, 18 do
                local b = v.slots[slot]
                local _, _, _, _, y = b:GetPoint(1)
                if -y + b:GetHeight() > h then error("wardrobe: the weapons do not stand on the first leaf at " .. k .. ", height " .. h) end
            end
            v.scroll.GetHeight = nil
        end
    end
    UI.SetFontScale(1)
    if wasDemo then WFD:ToggleDemo() end
end)
step("note about a companion", function()
    -- the page of a companion takes a note; the list and the search find it; the longest one fits at every size
    local C, ask, opt = WFD.C, UI.Ask, nil
    local keep = C.companions
    C.companions = { ["Simfreund-Stein"] = { name = "Simfreund", surname = "Stein", groups = 2, kills = 5, days = { true }, first = os.time(), last = os.time(), zone = "Westfall" } }
    UI.Ask = function(_, o) opt = o end
    UI.ClearCaches()
    UI.Router.Go({ view = "companions", key = "Simfreund-Stein" })
    local function seen(f, text)
        for _, r in ipairs({ f:GetRegions() }) do
            if r.GetText and r:IsShown() and (r:GetText() or ""):find(text, 1, true) then return f end
        end
        for _, c in ipairs({ f:GetChildren() }) do
            local hit = c:IsShown() and seen(c, text)
            if hit then return hit end
        end
    end
    local host = UI.ViewInstance("companions").host
    local b = seen(host, WFD.L["+ note"])
    if not b then error("no button for a note", 0) end
    b:Click()
    if not opt or opt.input.value ~= "" then error("the button does not ask for the note", 0) end
    opt.onOk("Zwergenkoch")
    if not seen(host, "Zwergenkoch") or not seen(host, WFD.L["edit note"]) then error("the note is not on the page", 0) end
    UI.Search.Forget()
    local hit
    for _, h in ipairs((UI.Search.Find("zwergenkoch", "person"))) do if h.e.kind == "companion" then hit = h.e end end
    if not hit then error("the search does not find the note", 0) end
    hit.go()
    if UI.Router.cur.view ~= "companions" or UI.Router.cur.key ~= "Simfreund-Stein" then error("the hit leads elsewhere", 0) end
    WFD:SetCompanionNote("Simfreund-Stein", ("Langes Wort "):rep(20))
    for _, k in ipairs({ 1, 1.5, 2 }) do
        UI.SetFontScale(k)
        UI.SelectIn("companions", "Simfreund-Stein")
        if not seen(host, "Langes Wort") then error("the long note is not on the page at " .. k, 0) end
    end
    UI.SetFontScale(1)
    UI.Ask, C.companions = ask, keep
    UI.ClearCaches()
    UI.Search.Forget()
end)
step("quick note beside the open window", function()
    -- a note from the chat while the window of the same day is open: saving the window keeps it
    local wasDemo = WFD.demo
    if wasDemo then WFD:ToggleDemo() end
    local C, idx = WFD.C, WFD:DayIndex()
    local keep, ask, opt = C.dayNotes, UI.Ask, nil
    UI.Ask = function(_, o) opt = o end
    C.dayNotes = { [idx] = "Morgens" }
    UI:EditDayNote(idx)
    WFD:AddDayNote("Mittags")
    opt.onOk("Morgens, geändert")
    local is = C.dayNotes[idx]
    if not is:find("^Morgens, geändert\n%d%d:%d%d.*Mittags$") then error("the quick note was lost: " .. tostring(is)) end
    -- (also below a note that ends with empty lines)
    C.dayNotes[idx] = "Morgens \n\n"
    UI:EditDayNote(idx)
    WFD:AddDayNote("Abends")
    opt.onOk("Morgens")
    is = C.dayNotes[idx]
    if not is:find("^Morgens\n%d%d:%d%d.*Abends$") then error("the quick note below empty lines was lost: " .. tostring(is)) end
    UI:EditDayNote(idx)
    opt.onOk("")
    if C.dayNotes[idx] then error("an emptied note stays: " .. tostring(C.dayNotes[idx])) end
    UI.Ask, C.dayNotes = ask, keep
    if wasDemo then WFD:ToggleDemo() end
end)
step("day lines", function()
    -- one line for each day in the list of days: the place, what set the day apart, else its quests or kills
    local keep = WFD.C
    local L, now = WFD.L, os.time()
    local zone = { ["Sehr langer Name eines Gebiets am Ende der Welt"] = 50, Westfall = 900 }
    local link = function(name) return "|cff0070dd|Hitem:9900|h[" .. name .. "]|h|r" end
    local C = { born = now - 9 * 86400, events = {}, mobs = { [1] = { name = "Hogger", rare = true, first = now - 9 * 86400 },
        [2] = { name = "VanCleef", boss = true, first = now }, [3] = { name = "Wolf", first = now } },
        deeds = { { day = 3, k = "elite", foe = "Hogger" }, { day = 4, k = "escape", foe = "Wolf" }, { day = 4, k = "tough", foe = "Wolf" } },
        obituary = { day = 8, by = "Wolf" }, days = {
            { zones = zone, levels = { 23, 24 }, kills = { [1] = 1, [3] = 9 }, killTotal = 10, qd = { 1 }, loot = {} },
            { zones = zone, levels = {}, kills = { [3] = 90 }, killTotal = 90, qd = { 1 }, loot = { [5] = { q = 2, link = link("Tuch"), n = 1 } } },
            { zones = zone, levels = {}, kills = { [1] = 2, [2] = 1 }, killTotal = 3, qd = {}, loot = { [6] = { q = 3, link = link("Klinge"), n = 1 } } },
            { zones = zone, levels = {}, kills = {}, killTotal = 0, qd = { 1, 2, 3 }, loot = { [6] = { q = 4, link = link("Klinge"), n = 1 } } },
            { zones = {}, levels = {}, kills = {}, killTotal = 0, qd = {}, loot = {} },
            { zones = zone, levels = {}, kills = { [3] = 1 }, killTotal = 1, qd = { 1, 2, 3 }, loot = {} },
            { zones = zone, levels = {}, kills = {}, killTotal = 0, qd = {}, loot = {} },
            { zones = zone, levels = { 25 }, kills = { [2] = 1 }, killTotal = 1, qd = {}, loot = {} } } }
    local function beaten(name) return string.format(L["%s defeated"], name) end
    local ok, err = pcall(function()
        WFD.C = C
        local level = string.format(L["Level %d"], 24)
        for day, want in pairs({ "Westfall, " .. level .. ", " .. beaten("Hogger"), "Westfall, " .. WFD:Count("%d kills", 90),
            "Westfall, " .. beaten("VanCleef") .. ", " .. beaten("Hogger"), "Westfall, " .. L["Narrow escape"] .. ", Klinge", false,
            "Westfall, " .. WFD:Count("%d quests", 3), "Westfall",
            "Westfall, " .. string.format(L["Fell, slain by %s"], "Wolf") .. ", " .. beaten("VanCleef") }) do
            local is = WFD:DayLine(day) or false
            if is ~= want then error("day " .. day .. ": " .. tostring(is) .. " instead of " .. tostring(want), 0) end
            if (WFD:DayLine(day) or false) ~= is then error("day " .. day .. ": the kept line is another", 0) end
        end
        if WFD:DayLine(99) then error("a day that is not there has a line", 0) end
        -- today is asked anew
        local d = { zones = { Westfall = 1 }, levels = {}, kills = {}, killTotal = 1, qd = {}, loot = {} }
        C.days[WFD:NumDays()] = d
        local before = WFD:DayLine(WFD:NumDays())
        d.killTotal = 2
        if WFD:DayLine(WFD:NumDays()) == before then error("the line of today stands still", 0) end
    end)
    WFD.C = keep
    if not ok then error("day lines: " .. tostring(err), 0) end
    -- the way back keeps clear of the arrow to the day before and of the number of the day
    for _, k in ipairs({ 1, 1.5, 1.75, 2 }) do
        UI.SetFontScale(k)
        UI.Router.Go({ view = "start" })
        UI.Router.Go({ view = "diary", day = WFD:NumDays() })
        local v = UI.ViewInstance("diary")
        local b = v.book.back
        if b:IsShown() then
            local _, _, _, x = b:GetPoint(1)
            local left, right = x - b:GetWidth() / 2, x + b:GetWidth() / 2
            if v.cprev:IsShown() and left < UI.Kit.CORNER_IN + v.cprev:GetWidth() then error("the way back runs into the day before at " .. k, 0) end
            if not v.book.split and right > v.book:GetWidth() / 2 - v.book.orn[2].text:GetStringWidth() / 2 then
                error("the way back runs into the number of the day at " .. k, 0)
            end
        elseif k == 1 then error("no way back from today to a day", 0) end
    end
    -- in the list: below the day, within the page, at every size
    for _, k in ipairs({ 1, 1.2, 1.5, 2 }) do
        UI.SetFontScale(k)
        UI.Router.Go({ view = "diary" })
        local v = UI.ViewInstance("diary")
        v.indexOpen = true
        v:Refresh()
        local want, seen = WFD:DayLine(v.day), false
        for _, r in ipairs({ v.list.scroll.content:GetChildren() }) do
            if r.sub and r:IsShown() and want and r.sub:GetText() == want then
                seen = true
                local _, _, _, x = r.name:GetPoint(1)
                if x + r.sub:GetWidth() > r:GetWidth() then error("day lines: the line runs over the page at " .. k, 0) end
            end
        end
        if not UI.Kit.TwoPages() then
            local _, _, _, _, y = v.index:GetPoint(1)
            if -y < v.book:Room() then error("the folded list of days lies on the line of the neighbours", 0) end
        end
        if want and not seen then error("day lines: the open day has no line in the list at " .. k, 0) end
        v.indexOpen = nil
    end
    UI.SetFontScale(1)
end)
step("spells and talents", function()
    -- a fake book and tree: first look counts as known, then a spell from the trainer and a talent rank are new that day
    local wasDemo = WFD.demo
    if wasDemo then WFD:ToggleDemo() end
    local C = WFD.C
    env.Enum.SpellBookSpellBank = { Player = 0 }
    local book = { { id = 133, name = "Simball", sub = "Rank 1" } }
    env.C_SpellBook = {
        GetNumSpellBookSkillLines = function() return 1 end,
        GetSpellBookSkillLineInfo = function() return { name = "Fire", itemIndexOffset = 0, numSpellBookItems = #book } end,
        GetSpellBookItemInfo = function(i) return { spellID = book[i].id } end,
        GetSpellBookItemName = function(i) return book[i].name, book[i].sub end,
    }
    local ranks = { [5] = 1 }
    env.C_ClassTalents = { GetActiveConfigID = function() return 7 end }
    env.C_Traits = {
        GetConfigInfo = function() return { treeIDs = { 1 } } end,
        GetTreeNodes = function() return { 5, 6, 9 } end,
        GetNodeInfo = function(_, id)
            local x = ({ [5] = 1000, [6] = 1600, [9] = 5000 })[id]
            return { posX = x, activeRank = ranks[id] or 0, maxRanks = 5, activeEntry = ranks[id] and { entryID = id } or nil }
        end,
        GetEntryInfo = function(_, e) return { definitionID = e } end,
        GetDefinitionInfo = function(d) return { spellID = 11000 + d } end,
    }
    env.C_Spell = env.C_Spell or {}
    env.C_Spell.GetSpellName = function(id) return "Simtalent" .. id end
    C.spellsRead, C.talentsRead = nil, nil
    fire("SPELLS_CHANGED")
    fire("TRAIT_CONFIG_UPDATED")
    assert(C.spells[133] and C.spells[133].seen, "skills: the first book is not marked as known")
    assert(C.talentRanks[5] == 1 and C.talents[#C.talents].seen, "skills: the first tree is not marked as known")
    env.GetTrainerServiceInfo = function() return "Simblast", "Rank 2" end
    env.GetTrainerServiceCost = function() return 180 end
    env.BuyTrainerService("x")
    book[2] = { id = 134, name = "Simblast", sub = "Rank 2" }
    ranks[9] = 2
    fire("SPELLS_CHANGED")
    fire("TRAIT_CONFIG_UPDATED")
    local e = C.spells[134]
    assert(e and not e.seen and e.cost == 180, "skills: the trainer spell is not noted with its price")
    local t = C.talents[#C.talents]
    assert(t.node == 9 and t.rank == 2 and t.tree == 2 and t.name == "Simtalent11009", "skills: the talent rank is wrong")
    local story = WFD:Narrate(WFD:DayIndex())
    assert(story:find("Simblast", 1, true) and story:find("Simtalent11009 2/5", 1, true), "skills: not in the story")
    ranks[5] = nil
    fire("TRAIT_CONFIG_UPDATED")
    assert(C.talents[#C.talents].reset and not C.talentRanks[5], "skills: a reset is not noted")
    local lv, paid = WFD:SkillsByLevel()
    assert(paid >= 180 and lv[1] and #lv[1].rows >= 2, "skills: not grouped by level")
    assert(WFD:TalentTrees()[1].pts == 2, "skills: tree points wrong")
    UI.Router.Go(UI.PartRoute("spells"))
    if wasDemo then WFD:ToggleDemo() end
end)
step("time of day", function()
    -- a day spent mostly at night, the first such day, and a moment at sunrise
    local wasDemo = WFD.demo
    if wasDemo then WFD:ToggleDemo() end
    local C = WFD.C
    local idx = WFD:DayIndex()
    for i = 1, idx - 1 do if C.days[i] then C.days[i].gh = { [12] = 60 } end end
    local d = WFD:Day()
    d.gh = { [23] = 1800, [0] = 1200, [14] = 300 }
    assert(WFD:DayPhase(d) == "night", "time of day: not a night")
    assert(WFD:IsFirstNight(idx), "time of day: not the first night")
    local T = WFD.loc.narrator or {}
    local story = WFD:Narrate(idx)
    assert(story:find("first night", 1, true) or (T.firstNight and story:find(T.firstNight, 1, true)), "time of day: first night not told")
    C.events[#C.events + 1] = { t = os.time(), day = idx, k = "zone", s = "Discovered a new land: Simvale", gh = 5 }
    story = WFD:Narrate(idx)
    local dawn = (T.at and T.at.dawn) or " at sunrise"
    assert(story:find("Simvale", 1, true) and story:find(dawn, 1, true), "time of day: sunrise not told")
    d.gh = { [9] = 2000, [10] = 1500 }
    assert(WFD:DayPhase(d) == "morning", "time of day: not a morning")
    table.remove(C.events)
    if wasDemo then WFD:ToggleDemo() end
end)
step("before the diary", function()
    -- the game knows three quests done, the diary one; /played answers; a prologue is written and exported
    local wasDemo = WFD.demo
    if wasDemo then WFD:ToggleDemo() end
    local C = WFD.C
    C.quests[990101] = { title = "Simdone", done = os.time() }
    env.C_QuestLog = env.C_QuestLog or {}
    env.C_QuestLog.GetAllCompletedQuestIDs = function() return { 990101, 990102, 990103 } end
    env.C_QuestLog.GetTitleForQuestID = function(id) return id == 990102 and "Simforgotten" or nil end
    env.C_QuestLog.RequestLoadQuestByID = function() end
    local u = WFD:UnseenQuests()
    assert(u.n == 2 and u.names[1] == "Simforgotten" and u.waiting == 1, "before the diary: unseen quests wrong")
    fire("TIME_PLAYED_MSG", WFD:DiaryOnline() + 7200, 60)
    local p = WFD:PlayedSplit()
    assert(p and p.without == 7200, "before the diary: time played not split")
    WFD:SetPrologue("Simprolog: I came from the west.")
    assert(WFD:ExportText():find("Simprolog", 1, true), "before the diary: prologue not exported")
    UI.Router.Go(UI.PartRoute("prologue"))
    C.fresh = not C.fresh
    UI.Router.Go(UI.PartRoute("prologue"))
    C.fresh = not C.fresh
    WFD:SetPrologue("")
    assert(C.prologue == nil, "before the diary: empty prologue kept")
    if wasDemo then WFD:ToggleDemo() end
end)
step("in memoriam", function()
    -- a hardcore character falls: the page tells the life, the last hour and the companions, takes an inscription,
    -- the last day closes the diary, the export ends with it, the cover wears the band
    local wasDemo = WFD.demo
    if wasDemo then WFD:ToggleDemo() end
    local C = WFD.C
    local now = os.time()
    C.quests[990201] = { title = "Simlast", acc = now - 600, done = now - 300 }
    C.companions = C.companions or {}
    C.companions["Simfriend"] = { name = "Simfriend", groups = 3, kills = 5, days = {} }
    C.obituary = { t = now, day = WFD:DayIndex(), level = 12, zone = "Elwynn", by = "Simwolf", gh = 23 }
    local eu = WFD:Eulogy()
    assert(#eu >= 2 and eu[#eu]:find("Simwolf", 1, true), "in memoriam: the end is not told")
    local hour = WFD:LastHour(6)
    assert(hour[#hour].last and hour[#hour].s:find("Simwolf", 1, true), "in memoriam: the last hour does not end with the fall")
    local found
    for _, e in ipairs(hour) do if e.s:find("Simlast", 1, true) then found = true end end
    assert(found, "in memoriam: the quest of the last hour is missing")
    assert(WFD:Mourners(5)[1].name == "Simfriend" or #WFD:Mourners(5) > 1, "in memoriam: no companions")
    WFD:SetEpitaph("Simstone:\nalways west")
    assert(C.epitaph == "Simstone: always west", "in memoriam: the inscription keeps a line break")
    assert(WFD:Narrate(C.obituary.day):find(WFD.L["Here my diary ends."], 1, true), "in memoriam: the last day does not close")
    local text = WFD:ExportText()
    assert(text:find("Simstone", 1, true) and text:find("Simwolf", 1, true), "in memoriam: not in the export")
    assert(WFD:ExportJSON():find("\"epitaph\"", 1, true), "in memoriam: no inscription in the JSON")
    UI.Router.Go(UI.PartRoute("memoriam"))
    if UI.Router.cur.view ~= "memoriam" then error("in memoriam: the page does not open: " .. tostring(UI.Router.cur.view)) end
    UI:RefreshCover()
    if UI.cover and UI.cover.band and not UI.cover.band:IsShown() then error("in memoriam: the cover has no band") end
    C.obituary = nil
    UI:RefreshCover()
    if UI.cover and UI.cover.band and UI.cover.band:IsShown() then error("in memoriam: the band stays on a living book") end
    WFD:SetEpitaph("")
    assert(C.epitaph == nil, "in memoriam: empty inscription kept")
    C.quests[990201] = nil
    C.companions["Simfriend"] = nil
    if wasDemo then WFD:ToggleDemo() end
end)
step("deeds", function()
    -- alone against an elite three levels above: a heroic deed with its blows and casts; a potion in the next fight:
    -- an escape; alone and many blows: the hardest fight of the day, kept apart; the last seconds before a death go
    -- with the fate, and a fight that ends in a grave is no escape; the chronicle, the diary and the honours show them
    local wasDemo = WFD.demo
    if wasDemo then WFD:ToggleDemo() end
    local C = WFD.C
    local saved = { C_Container = env.C_Container, C_Item = env.C_Item, C_Spell = env.C_Spell,
        GetSpellName = env.C_Spell and env.C_Spell.GetSpellName, UnitExists = env.UnitExists, UnitCanAttack = env.UnitCanAttack,
        UnitName = env.UnitName, deeds = C.deeds, tough = C.tough, totals = C.deedTotals, firsts = C.firsts }
    local function copy(t) local o = {} for k, v in pairs(t or {}) do o[k] = v end return o end
    C.deeds, C.tough, C.deedTotals, C.firsts = copy(C.deeds), copy(C.tough), copy(C.deedTotals), copy(C.firsts)
    env.C_Spell = env.C_Spell or {}
    env.C_Spell.GetSpellName = function(id) return id == 133 and "Simball" or ("Simspell" .. id) end
    env.C_Container = { GetContainerNumSlots = function(bag) return bag == 0 and 1 or 0 end, GetContainerItemID = function() return 990301 end }
    env.C_Item = setmetatable({ GetItemInfoInstant = function() return 990301, "", "", "", 0, 0, 0 end,
        GetItemSpell = function() return "Simdrink", 441 end, GetItemInfo = function() return "Simpotion" end }, { __index = saved.C_Item })
    fire("BAG_UPDATE_DELAYED")
    -- a creature in the target
    env.UnitExists = function(u) return u == "player" or u == "target" end
    env.UnitCanAttack = function() return true end
    env.UnitName = function(u) if u == "target" then return "Simbear" end return "Tester", "Realm" end
    local before = #C.deeds
    local idx = WFD:DayIndex()
    fire("PLAYER_REGEN_DISABLED")
    for i = 1, 11 do fire("UNIT_COMBAT", "player", "WOUND", i == 5 and "CRITICAL" or "", 10) end
    fire("UNIT_COMBAT", "player", "DODGE", "", 0)
    fire("UNIT_COMBAT", "player", "BLOCK", "", 0)
    fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 133)
    fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 6603)
    fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 3018)
    WFD:Signal("kill", 990302, "Simogre", { level = 15, cls = "elite" })
    fire("PLAYER_REGEN_ENABLED")
    assert(#C.deeds == before + 1, "deeds: the elite is not a deed")
    local e = C.deeds[#C.deeds]
    assert(e.k == "elite" and e.foe == "Simogre" and e.hits == 11 and e.crits == 1 and e.miss == 1 and e.ward == 1, "deeds: the fight is not counted")
    assert(e.casts and e.casts[1][1] == "Simball" and #e.casts == 1, "deeds: the casts are wrong (auto attack counted?)")
    assert(not C.tough[idx], "deeds: the heroic fight became a tough one too")
    assert(WFD:Narrate(idx):find("Simogre", 1, true), "deeds: not in the story")
    -- a potion at the last moment, then the fight ends alive: an escape, even when the next fight begins at once
    fire("PLAYER_REGEN_DISABLED")
    fire("UNIT_COMBAT", "player", "WOUND", "", 10)
    fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 441)
    env.C_Timer.After, saved.After = function(_, fn) saved.later = fn end, env.C_Timer.After
    fire("PLAYER_REGEN_ENABLED")
    env.C_Timer.After = saved.After
    fire("PLAYER_REGEN_DISABLED")
    saved.later()
    e = C.deeds[#C.deeds]
    assert(#C.deeds == before + 2 and e.k == "escape" and e.item == "Simpotion" and e.foe == "Simbear", "deeds: the potion is no escape")
    fire("PLAYER_REGEN_ENABLED")
    assert(WFD:BestDeed(idx).k == "elite", "deeds: the escape beat the elite")
    -- alone, many blows, no potion: the hardest fight of the day, not in the chronicle
    fire("PLAYER_REGEN_DISABLED")
    for _ = 1, 12 do fire("UNIT_COMBAT", "player", "WOUND", "", 10) end
    fire("PLAYER_REGEN_ENABLED")
    assert(#C.deeds == before + 2 and C.tough[idx] and C.tough[idx].hits == 12, "deeds: the tough fight is not kept apart")
    -- in a group nothing is heroic, nothing tough
    env.GetNumGroupMembers = function() return 3 end
    fire("PLAYER_REGEN_DISABLED")
    for _ = 1, 20 do fire("UNIT_COMBAT", "player", "WOUND", "", 10) end
    WFD:Signal("kill", 990302, "Simogre", { level = 15, cls = "elite" })
    fire("PLAYER_REGEN_ENABLED")
    env.GetNumGroupMembers = function() return 0 end
    assert(#C.deeds == before + 2 and C.tough[idx].hits == 12, "deeds: a group fight became a deed")
    -- a death after a potion and many blows: the last seconds go with the fate, and there is no escape
    fire("PLAYER_REGEN_DISABLED")
    for _ = 1, 10 do fire("UNIT_COMBAT", "player", "WOUND", "", 10) end
    fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 441)
    fire("UNIT_COMBAT", "player", "WOUND", "CRITICAL", 10)
    local fates = WFD:Fates()
    local nFates = #fates
    WFD:NoteFate("Simwolf")
    WFD:Signal("death", "Simwolf")
    local f = fates[#fates]
    assert(f.last and #f.last >= 3 and f.last[#f.last].k == "crit", "deeds: the last seconds are not kept")
    local lines = WFD:SceneLines(f.last, f.by)
    assert(lines[#lines].last and not lines[#lines].dt and lines[1].s:find("Simwolf", 1, true), "deeds: the last seconds are not told")
    fire("PLAYER_REGEN_ENABLED")
    assert(#C.deeds == before + 2, "deeds: a fight that ended in a grave became an escape")
    -- a deed from an older version or a broken moving code does not break the diary
    C.deeds[#C.deeds + 1] = { t = 1, day = idx, k = "laterkind" }
    WFD:Narrate(idx)
    table.remove(C.deeds)
    -- the pages, by a key that stays when the list moves on
    UI.Router.Go(UI.PartRoute("deeds"))
    if UI.Router.cur.view ~= "deeds" then error("deeds: the part does not open: " .. tostring(UI.Router.cur.view)) end
    local key = tostring(C.deeds[#C.deeds].t) .. ":escape"
    UI.SelectIn("deeds", key)
    table.insert(C.deeds, 1, { t = 2, day = idx, k = "rare", foe = "Simfox", lv = -1, cls = "rare", my = 12 })
    UI.SelectIn("deeds", key)
    UI.SelectIn("deeds", "2:rare")
    UI.Router.Go({ view = "fates" })
    UI.SelectIn("fates", #fates)
    C.obituary = { t = os.time(), day = idx, level = 12, zone = "Elwynn", by = "Simwolf", last = f.last }
    UI.Router.Go(UI.PartRoute("memoriam"))
    C.obituary = nil
    local _, _, m = WFD:HonourState()
    assert(m.heroElites == 1 and m.goliath == 1 and m.escapes == 1, "deeds: the honours do not count them")
    -- the totals count on when the list lets the oldest go
    C.deeds = {}
    _, _, m = WFD:HonourState()
    assert(m.heroElites == 1 and m.escapes == 1, "deeds: the honours fall back with the list")
    -- leave the book as it was
    while #fates > nFates do table.remove(fates) end
    C.deeds, C.tough, C.deedTotals, C.firsts = saved.deeds, saved.tough, saved.totals, saved.firsts
    WFD.lastScene = nil
    env.C_Container, env.C_Item, env.C_Spell = saved.C_Container, saved.C_Item, saved.C_Spell
    if env.C_Spell then env.C_Spell.GetSpellName = saved.GetSpellName end
    env.UnitExists, env.UnitCanAttack, env.UnitName = saved.UnitExists, saved.UnitCanAttack, saved.UnitName
    if wasDemo then WFD:ToggleDemo() end
end)
step("quest stories", function()
    -- a quest taken where the last was handed in, within two minutes, carries the story on; at a person who gives
    -- two at once only the one with the same title counts; three parts make a story, the closing words end it
    local wasDemo = WFD.demo
    if wasDemo then WFD:ToggleDemo() end
    local C = WFD.C
    local saved, savedNpcs = C.quests, C.npcs
    C.npcs = { [9001] = { name = "Simsven" }, [9002] = { name = "Simeva" }, [9003] = { name = "Simhub" }, o9 = { name = "Simheap", obj = true } }
    local T = os.time() - 86400
    C.quests = {
        [1] = { title = "Sim delivery", turnin = 9001, done = T },
        [2] = { title = "Sim revenge", giver = 9001, acc = T + 30, turnin = "o9", done = T + 600, quote = "Once I worked a farm.", giverName = "Simsven" },
        [3] = { title = "Sim camp", giver = "o9", acc = T + 650, turnin = 9002, done = T + 900, xp = 100 },
        [4] = { title = "Sim shadow", giver = 9002, acc = T + 950, turnin = 9002, done = T + 1200, endQuote = "The truth is out." },
        -- the hub: two quests at once, none of the same title: no link; one taken too late: no link either
        [5] = { title = "Sim hub", turnin = 9003, done = T + 2000 },
        [6] = { title = "Sim mail", giver = 9003, acc = T + 2010, turnin = 9003, done = T + 2500 },
        [7] = { title = "Sim pass", giver = 9003, acc = T + 2020 },
        [8] = { title = "Sim late", giver = 9002, acc = T + 1200 + 600, open = true },
        -- the same title at a hub: that one carries on
        [9] = { title = "Sim militia", turnin = 9003, done = T + 5000 },
        [10] = { title = "Sim militia", giver = 9003, acc = T + 5030, turnin = 9003, done = T + 5400 },
        [11] = { title = "Sim other", giver = 9003, acc = T + 5040 },
        [12] = { title = "Sim militia", giver = 9003, acc = T + 5430, open = true },
    }
    local list = WFD:QuestStories()
    assert(#list == 2, "stories: expected two, got " .. #list)
    local sven, militia = list[2], list[1]
    assert(#sven.parts == 4 and sven.parts[1] == 1 and sven.parts[4] == 4 and sven.done, "stories: the four parts are not linked")
    assert(sven.quote == "Once I worked a farm." and sven.endQuote == "The truth is out." and sven.xp == 100, "stories: words or figures are lost")
    assert(#sven.people == 2, "stories: an object counts as a person")
    assert(#militia.parts == 3 and militia.parts[3] == 12 and not militia.done, "stories: the same title does not carry on")
    -- the cache follows the quest book
    C.quests[4].done, C.quests[4].open = nil, true
    assert(not WFD:QuestStories()[2].done, "stories: the cache does not see the change")
    UI.Router.Go(UI.PartRoute("stories"))
    if UI.Router.cur.view ~= "stories" then error("stories: the part does not open: " .. tostring(UI.Router.cur.view)) end
    UI.SelectIn("stories", "1")
    UI.SelectIn("stories", "9")
    UI.SelectIn("stories", "nope")
    C.quests = {}
    assert(#WFD:QuestStories() == 0, "stories: an empty book has stories")
    UI.Router.Go(UI.PartRoute("stories"))
    C.quests, C.npcs = saved, savedNpcs
    if wasDemo then WFD:ToggleDemo() end
    UI.Router.Go(UI.PartRoute("stories"))
end)
step("azeroth herald", function()
    -- the week as a newspaper: the strongest thing is the headline (three lands in a day beat a level), a week with
    -- nothing in it is a quiet one, the classifieds take the auction house and the finds, the weather the hours
    local wasDemo = WFD.demo
    if wasDemo then WFD:ToggleDemo() end
    local C = WFD.C
    local saved = { events = C.events, auctions = C.auctions, days = C.days, name = C.name }
    -- (a week of its own: in the simulation the diary is only a few days old, the weeks of the calendar are short)
    local from, to = 400, 406
    C.name = "Simhero"
    C.days = {}
    for d = from, to do
        C.days[d] = { online = 3600, killTotal = 2, qd = {}, deaths = d == to and 1 or 0, levels = d == from and { 12 } or {},
            steps = 1000, kills = { [9901] = 2 }, deathBy = d == to and { "Simwolf" } or nil, gh = { [9] = 3600 } }
    end
    C.events = {
        { day = from, k = "level", s = "Level 12" },
        { day = from + 1, k = "zone", s = "New zone: A" }, { day = from + 1, k = "zone", s = "New zone: B" },
        { day = from + 1, k = "zone", s = "New zone: C" }, { day = from + 2, k = "rareitem", s = "Rare find: Simblade", t = 1 },
    }
    C.auctions = { { day = from, k = "bought", item = "Simleg", bid = 425, t = 1 } }
    -- (a narrow escape is no headline: without the tour it would be the level)
    local savedDeeds = C.deeds
    C.deeds = { { t = 1, day = from + 3, k = "escape", foe = "Simrotter", item = "Simbandage" } }
    C.events[2].k, C.events[3].k, C.events[4].k = "x", "x", "x"
    local g = UI.Gazette(from, to)
    assert(not g.head:find("Simrotter", 1, true) and g.head:find("12", 1, true), "herald: an escape made the headline: " .. g.head)
    -- (a boss by its name alone, not the whole sentence of the moment)
    table.insert(C.events, { day = from + 2, k = "boss", s = string.format(WFD.L["First victory over the boss %s!"], "Simboss") })
    g = UI.Gazette(from, to)
    assert(g.head == string.format(WFD.L["%s defeats %s!"], "Simhero", "Simboss"), "herald: the boss in the headline: " .. g.head)
    table.remove(C.events)
    C.events[2].k, C.events[3].k, C.events[4].k = "zone", "zone", "zone"
    C.deeds = savedDeeds
    g = UI.Gazette(from, to)
    assert(g.head:find("3", 1, true) and g.head:find("Simhero", 1, true), "herald: the tour is not the headline: " .. g.head)
    assert(#g.ads == 2 and g.ads[1].k == "bought" and g.ads[2].k == "found", "herald: the classifieds are wrong")
    assert(g.weather and g.weather[1]:find("Morning", 1, true), "herald: the weather does not follow the hours")
    assert(#g.lead >= 3 and table.concat(g.lead, " "):find("Simwolf", 1, true), "herald: the lead lacks the death")
    UI.Router.Go({ view = "recap", week = 1 })
    -- a quiet week: nothing at all
    C.events, C.auctions, C.days = {}, {}, {}
    g = UI.Gazette(from, to)
    assert(g.head:find("Simhero", 1, true) and #g.lead == 1 and not g.weather and #g.ads == 0, "herald: the quiet week is wrong")
    UI.Router.Go({ view = "recap", week = 0 })
    C.events, C.auctions, C.days, C.name = saved.events, saved.auctions, saved.days, saved.name
    if wasDemo then WFD:ToggleDemo() end
    UI.Router.Go({ view = "recap", week = 1 })
end)
step("my journey to share", function()
    -- the whole character in a few sentences, plain and for Discord; the window switches between them, the colophon
    -- opens it too
    local plain, md = WFD:ShareText(false), WFD:ShareText(true)
    assert(not plain:find("**", 1, true) and plain:find("WoW Forever Diary", 1, true), "share: the plain text is wrong")
    assert(md:find("^%*%*") and md:find("\n%-# "), "share: the Markdown lacks the bold name or the foot")
    assert(not plain:find("%%[ds]") and not plain:find("[{}]"), "share: a placeholder was left: " .. plain)
    UI:ShowTranscript("share")
    local pop = UI.transcript
    assert(pop.format:IsShown() and pop.text == WFD:ShareText(WFD.S.shareMd), "share: the window shows something else")
    pop.format.buttons[2]:Click()
    assert(WFD.S.shareMd and pop.text:find("^%*%*"), "share: Discord is not chosen")
    pop.format.buttons[1]:Click()
    UI:ShowTranscript("text")
    assert(not pop.format:IsShown(), "share: the switch stays in the transcript")
    pop:Hide()
    UI.Router.Go({ view = "kolophon" })
end)
step("family pages and news", function()
    -- the page of a living one and of one that is gone (demo), the mark and the way back
    local demo = WFD.demo
    if not demo then WFD:ToggleDemo() end
    local fam = WFD.C.demoFamily
    for _, scale in ipairs({ 1, 1.5, 2 }) do
        UI.SetFontScale(scale)
        for _, key in ipairs({ "Mirelle", "Ansgar" }) do
            UI.Router.Go({ view = "family", key = key })
            audit("family page " .. key .. " " .. scale)
        end
    end
    UI.SetFontScale(1)
    WFD:SetGone("Mirelle", true)
    assert(fam.Mirelle.gone and #WFD:FamilyEulogy(fam.Mirelle) >= 2, "family: Mirelle is not gone")
    UI.Router.Go({ view = "family", key = "Mirelle" })
    -- removed for good: asked first, with a line to tick, and the book opens without it
    local asked, confirm, pagesOf = nil, UI.Confirm, WFD.FamilyPages
    WFD.FamilyPages = function() return 3 end
    UI.Confirm = function(self, opt) if opt.danger then asked = opt end return confirm(self, opt) end
    UI.Router.Go({ view = "family", key = "Ansgar" })
    local function press(f)
        for _, c in ipairs({ f:GetChildren() }) do
            if c.label and c.label.GetText and c.label:GetText() == WFD.L["Remove for good"] and c.onClick and c:IsShown() then c.onClick(c) return true end
            if press(c) then return true end
        end
    end
    for _, p in ipairs(UI.ViewInstance("family").pages) do if press(p) then break end end
    UI.Confirm, WFD.FamilyPages = confirm, pagesOf
    assert(asked and asked.check, "family: removing for good is not asked")
    local ansgar = fam.Ansgar
    asked.onOk(nil, true)
    assert(not fam.Ansgar and UI.Router.cur.view == "family" and not UI.Router.cur.key, "family: Ansgar is still there")
    fam.Ansgar = ansgar
    UI.Kit.CloseDialog()
    WFD:SetGone("Mirelle", false)
    assert(not fam.Mirelle.gone, "family: Mirelle is not back")
    UI.Router.Go({ view = "family" })
    -- two honours in the same second are two entries of the milestones, and turning on leads from one to the other
    local at = os.time()
    for _, s in ipairs({ "One", "Two" }) do table.insert(WFD.C.events, { t = at, day = WFD:NumDays(), k = "honour", s = s }) end
    UI.Router.Go({ view = "milestones" })
    local ms = UI.ViewInstance("milestones")
    ms:Select(at .. ":honour")
    ms:Step(1)
    local a = ms.selected
    ms:Select(at .. ":honour:2")
    assert(a and ms.selected == at .. ":honour:2" and ms.detail:IsShown(), "milestones: two of the same second are one")
    table.remove(WFD.C.events)
    table.remove(WFD.C.events)
    -- a day with pictures
    local day = WFD:NumDays()
    WFD.C.days[day].shots = { { t = os.time(), zone = "Elwynn Forest", sub = "Goldshire", map = 1429, n = 2 }, { t = os.time() } }
    UI.Router.Go({ view = "diary", day = day })
    WFD.C.days[day].shots = nil
    -- the news: only at the first opening at Start after an update, once
    WFD:ToggleDemo()
    WFD.S.newsSeen = ""
    assert(not UI.NewsDue({ view = "diary" }), "news: in the way of a link")
    assert(UI.NewsDue({ view = "vorsatz" }), "news: not shown on the way through the cover")
    UI:Hide()
    UI:OpenShell()
    assert(UI.Router.cur.view == "news", "news: not shown after an update, but " .. tostring(UI.Router.cur.view))
    UI.Router.Back()
    assert(UI.Router.cur.view ~= "news", "news: Back does not lead on")
    UI:Hide()
    UI:OpenShell({ view = "start" })
    assert(UI.Router.cur.view == "start", "news: shown twice")
    for _, edition in ipairs(UI.NEWS) do
        for k = 2, #edition do
            local name, route = edition[k][1]()
            assert(type(name) == "string" and name ~= "", "news: a line without a name")
            if route then UI.Router.Go(route) end
        end
    end
    UI.Router.Go({ view = "news" })
    audit("news")
    if demo then WFD:ToggleDemo() end
end)
step("printed book", function()
    -- the export for Book.html: its kind, chapters with told days, the colophon; the window names the page
    local s = WFD:ExportBook()
    assert(s:find('"kind":"wfd-book"', 1, true) and s:find('"version":1', 1, true), "book: kind or version missing")
    assert(s:find('"chapters":[{', 1, true) and s:find('"story":"', 1, true), "book: no chapter with a told day")
    assert(s:find('"colophon":{', 1, true) and s:find('"labels":{', 1, true), "book: colophon or labels missing")
    -- the pictures of a day: the clock of the computer as in the names of the files, the place, the milestones too
    do
        local C, idx = WFD.C, WFD:DayIndex()
        local d, t = WFD:Day(), os.time({ year = 2026, month = 3, day = 4, hour = 5, min = 6, sec = 7 })
        local keep, events = d.shots, C.events
        d.shots = { { t = t, to = t + 9, n = 2, zone = "Westfall", sub = "Leuchtturm" }, { t = t + 500, zone = "Westfall", sub = "Westfall" }, { zone = "ohne Zeit" } }
        C.events = { { t = t - 60, day = idx, k = "level", s = "Stufe 9", shot = "WoWScrnShot_030426_050507.jpg" }, { t = t, day = idx, k = "level", s = "Stufe 10" } }
        local b = WFD:ExportBook()
        C.events, d.shots = events, keep
        assert(b:find('"date":"' .. os.date("%Y%m%d", WFD:DayTime(idx)) .. '"', 1, true), "book: a day without its date")
        local list = b:match('"shots":(%b[])')
        assert(list, "book: no pictures")
        local _, n = list:gsub('"from"', "")
        assert(n == 3, "book: pictures " .. n .. " " .. list)
        assert(list:find('"20260304050507"', 1, true) < list:find('"20260304050607"', 1, true), "book: the pictures are not in order")
        assert(list:find('"to":"20260304050616"', 1, true) and list:find('"place":"Leuchtturm, Westfall"', 1, true)
            and list:find('"place":"Westfall"', 1, true) and list:find('"place":"Stufe 9"', 1, true), "book: " .. list)
    end
    UI:ShowTranscript("book")
    assert(UI.transcript.text == s and not UI.transcript.format:IsShown(), "book: the window shows something else")
    UI.transcript:Hide()
end)
step("narrator voices", function()
    -- the voices tell the same day in other words, the folk or the class has a line every third day at the end,
    -- and a language without a voice keeps its usual one
    local C = WFD.C
    local day
    for d in pairs(C.days) do if d % 3 == 0 and d ~= WFD:DayIndex() and (not day or d < day) then day = d end end
    assert(day, "voices: no day divisible by three in the demo")
    local saved = C.voice
    C.voice = nil
    local wry = WFD:Narrate(day)
    C.voice = "plain"
    local plain = WFD:Narrate(day)
    C.voice = "heroic"
    local heroic = WFD:Narrate(day)
    assert(wry ~= plain and wry ~= heroic and plain ~= heroic, "voices: the voices tell the day alike")
    assert(#plain < #wry, "voices: the plain voice is not shorter")
    local n = WFD.loc.narrator
    local kin = n and rawget(n, "kin")
    if kin then
        local lines = ((day / 3) % 2 == 1) and kin.race[C.raceFile] or kin.class[C.classFile]
        local found = false
        for _, l in ipairs(lines or {}) do if heroic:find(l, 1, true) then found = true end end
        assert(found, "voices: no line of the folk or the class on day " .. day)
    end
    local voices = WFD.loc.narratorVoices
    WFD.loc.narratorVoices = nil
    if n then assert(WFD:Narrate(day) == (function() C.voice = nil local s = WFD:Narrate(day) C.voice = "heroic" return s end)(),
        "voices: a language without the voice does not keep its usual one") end
    WFD.loc.narratorVoices = voices
    C.voice = saved
    UI.Router.Go({ view = "settings", section = 2 })
end)
-- 0.5.3: a section of the settings lies open on two pages; with big writing it goes on onto further leaves, every
-- switch is on exactly one of them and none reaches over the foot of its page
step("settings on two pages", function()
    local Rt = UI.Router
    local most = {}
    for _, scale in ipairs({ 1, 1.2, 1.5, 1.75, 2 }) do
        UI.SetFontScale(scale)
        for i, sec in ipairs(UI.SettingsSchema()) do
            Rt.Go({ view = "settings", section = i })
            local v = UI.ViewInstance("settings")
            for _, msg in ipairs(v:PageAudit()) do error(sec.key .. " at " .. scale .. ": " .. msg) end
            local seen, n = {}, v:NumSpreads()
            for k = 1, n do
                if v.spread ~= k then error(sec.key .. ": leaf " .. k .. " did not open") end
                for c, ctl in ipairs(v.panes[i].controls) do
                    if ctl.frame:IsShown() then seen[c] = (seen[c] or 0) + 1 end
                end
                if k < n then UI.TurnPage(1) end
            end
            for c = 1, #sec.items do
                if seen[c] ~= 1 then error(sec.key .. " at " .. scale .. ": switch " .. c .. " stands on " .. tostring(seen[c]) .. " leaves") end
            end
            most[#most + 1] = n
        end
    end
    if os.getenv("WFD_LEAVES") then print("settings, leaves: " .. table.concat(most, " ")) end
    UI.SetFontScale(1)
    -- the pages themselves: sides as sorted where they fit, else flowing on
    local at, pages = UI.SettingsPages({ 100, 100, 100 }, 3, 400, 50, true)
    if pages ~= 2 or at[2] ~= 1 or at[3] ~= 2 then error("the right page does not begin where the schema says") end
    at, pages = UI.SettingsPages({ 200, 200, 200 }, 3, 300, 50, true)
    if pages ~= 3 or at[1] ~= 1 or at[2] ~= 2 or at[3] ~= 3 then error("big writing does not flow on from page to page") end
end)
-- 0.5.3: the hint below the map stays on the page, also where big writing breaks it into two lines
step("map hint in big writing", function()
    for _, scale in ipairs({ 1, 1.2, 1.5, 1.75, 2 }) do
        UI.SetFontScale(scale)
        UI.Router.Go({ view = "world" })
        local v = UI.ViewInstance("world")
        local H = (v.fullH or 0) - v.book:Room() - UI.Kit.PAGE_FOOT
        local h = v.hint:GetStringHeight()
        local foot = v.bar:GetHeight() + v.mount:GetHeight() + 6 + h
        if v.mount:GetHeight() > 144 and foot > H then error("at " .. scale .. ": the hint ends at " .. foot .. " of " .. H) end
        if os.getenv("WFD_HINT") then print("hint", scale, h, foot, H) end
    end
    UI.SetFontScale(1)
end)
step("shorter ways", function()
    local C, Rt = WFD.C, UI.Router
    -- the figures of Today lead on
    local function button(view, i)
        UI:OpenStart()
        local v = UI.ViewInstance("start")
        local seen, hit = {}, nil
        local function walk(t, deep)
            if type(t) ~= "table" or seen[t] or deep > 5 or hit then return end
            seen[t] = true
            if rawget(t, "stats") and rawget(t, "jump") and rawget(t, "find") then hit = t return end
            for _, x in pairs(t) do walk(x, deep + 1) end
        end
        walk(v, 0)
        assert(hit, "shorter ways: the card of today was not found")
        hit.stats[i]._scripts.OnEnter(hit.stats[i])
        hit.stats[i]._scripts.OnClick(hit.stats[i])
        assert(Rt.cur.view == view, "shorter ways: figure " .. i .. " leads to " .. tostring(Rt.cur.view))
    end
    button("bestiary", 1) button("quests", 2) button("world", 3)
    -- a number is a day, also a single figure; "day n" too
    local day
    for d in pairs(C.days) do if d >= 1 and d < 10 and (not day or d < day) then day = d end end
    assert(day, "shorter ways: no day below 10")
    UI.Search.Forget()
    for _, q in ipairs({ tostring(day), string.format(WFD.L["Day %d"], day):upper():lower() }) do
        local hits = UI.Search.Find(q)
        assert(hits[1] and hits[1].exact and hits[1].e.day == day, "shorter ways: '" .. q .. "' does not find its day first")
        for i = 2, #hits do assert(not hits[i].exact, "shorter ways: two exact days") end
    end
    assert(#UI.Search.Find("x") == 0, "shorter ways: one letter finds something")
    -- names in a story
    local keep = { C.zones, C.zoneMaps, C.npcs, C.mobs, C.quests, C.companions }
    C.zones = { Westfall = { sub = { ["Westfall Lighthouse"] = 1 } } }
    C.zoneMaps = { Westfall = 52 }
    C.npcs = { a = { name = "Thor", talks = 1 }, b = { name = "Thor", talks = 5 }, c = { name = "Chest", obj = true } }
    C.mobs = { [7] = { name = "Defias Thug", kills = 3 } }
    C.quests = { [1] = { title = "The Killing Fields of Westfall" } }
    C.companions = {}
    UI.Search.Forget()
    local ln = UI.Search.NameLinks()
    local text = "I took \226\128\158The Killing Fields of Westfall\226\128\156 from Thor. Thorin saw a Defias Thug at the Westfall Lighthouse,"
        .. " a Chest and |cffffffffWestfall|r. Westfall's Thor and Westfall."
    local got = {}
    for _, sp in ipairs(ln:Find(text)) do got[#got + 1] = text:sub(sp[1], sp[2]) .. "=" .. ln.routes[sp[3]].view end
    assert(table.concat(got, ";") == "Thor=people;Defias Thug=bestiary;Westfall Lighthouse=world;Westfall=world",
        "shorter ways: names found: " .. table.concat(got, ";"))
    assert(ln.routes[1] and #ln:Find("Westfall and Thor again") == 0, "shorter ways: a name is a link twice")
    for i, r in ipairs(ln.routes) do if r.view == "people" then assert(r.key == "b", "shorter ways: not the person met most") ln:Go(i) end end
    assert(Rt.cur.view == "people", "shorter ways: the name did not open its page")
    -- written on a page: the text without its links is the text (also in pieces and beside the initial)
    local rp = UI.Kit.Report(UI.holder)
    rp:SetSize(300, 400)
    local long = ("Far away in Westfall the wind blows over the fields and Thor waits. "):rep(6) .. "Then a Defias Thug came."
    local shown, links = {}, 0
    local set = W.FontString.SetText
    rp.fill = function(self)
        self:LinkNames(UI.Search.NameLinks())
        W.FontString.SetText = function(fs, t)
            if type(t) == "string" and t:find("|Haddon", 1, true) then
                links = links + 1
                shown[#shown + 1] = (t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h(.-)|h", "%1"))
            end
            return set(fs, t)
        end
        local ok, err = pcall(self.Paragraph, self, long, "ink", true)
        W.FontString.SetText = set
        self:LinkNames(nil)
        if not ok then error(err, 0) end
    end
    rp:Begin() rp.fill(rp) rp:End()
    assert(links >= 1, "shorter ways: no link was written on the page")
    for _, t in ipairs(shown) do assert(long:find(t, 1, true), "shorter ways: a piece changed its words: " .. t) end
    C.zones, C.zoneMaps, C.npcs, C.mobs, C.quests, C.companions = keep[1], keep[2], keep[3], keep[4], keep[5], keep[6]
    UI.Search.Forget()
    -- a part with something new says so in the line of parts, the open one does not
    local counts = UI.NewCounts
    UI.NewCounts = function() return { treasures = 2, bestiary = 1 } end
    local rows = UI.NavRows({ "hunt" }, "hunt", "bestiary")
    UI.NewCounts = counts
    local n = 0
    for _, it in ipairs(rows[1]) do n = n + (it.new or 0) end
    assert(n == 3, "shorter ways: the line of parts does not know what is new: " .. n)
end)
step("side windows", function()
    UI:ShowTranscript("text")
    UI:ShowTranscript("json")
    UI:ShowTranscript("markdown")
    UI:ShowMovingExport()
    UI:ShowMovingImport()
end)
step("slash", function()
    for _, cmd in ipairs({ "bestiarium", "12", "pages", "einstellungen", "pages", "heute", "quatsch", "" }) do env.SlashCmdList.WOWFOREVERDIARY(cmd) end
end)
step("close again", function() UI:Hide() UI:Toggle() end)

------------------------------------------------------------------------ report
-- what was really reached, so a quiet run is not mistaken for a thorough one
local parts = 0
for _, g in ipairs(UI.NAV) do parts = parts + #UI.PartsOf(g) end
print(string.format("Reached: %d parts in the register, demo %s, theme %s, window %dx%d",
    parts, WFD.demo and "on" or "off", tostring(UI.THEME),
    UI.holder and UI.holder:GetWidth() or 0, UI.holder and UI.holder:GetHeight() or 0))
print(string.format("Reports opened beside a list: %d", reportsOpened))
print(string.format("Pages at a glance written: %d", glancesWritten))
print(string.format("Leaves checked for empty pages and lonely headings: %d finding(s)", #auditFound))
for k = 1, math.min(10, #auditFound) do print("  " .. auditFound[k]) end
-- every part of the register has a name of its own, not its key
for _, g in ipairs(UI.NAV) do
    for _, key in ipairs(UI.PartsOf(g)) do
        if UI.PartLabel(key) == key then report("register", "part without a name: " .. key) end
    end
end
local names = {}
for k in pairs(unknown) do names[#names + 1] = k end
table.sort(names)
print("Methods the fake game does not know (" .. #names .. "): " .. table.concat(names, ", "))
if #errors == 0 then
    print("OK: the interface loaded and every view opened without an error")
    os.exit(0)
end
print(#errors .. " error(s):")
for _, e in ipairs(errors) do print("  " .. e) end
os.exit(1)
