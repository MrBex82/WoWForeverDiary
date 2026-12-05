-- Looks of the book: the dark codex (leather and gold), a modern one (flat slate, blue accent) and one with
-- strong contrast. The palette is changed in place, before anything is drawn, so every page follows it.
-- The size of the writing can be raised as well. Both take effect after reloading the interface.
local ADDON, WFD = ...
local UI = WFD.UI
local c = UI.c

-- UI.c keeps the colours of the binding (leather, paper, gold of the old frames) and the fixed hues of kinds.
-- The colours of writing come from the design tokens (UI.TOKENS), the one place where each style is set.
local INK_FROM_TOKENS = { ink = "ink", inkSoft = "soft", inkFaint = "muted", redInk = "rubric", bad = "neg", good = "pos" }

local PALETTES = {
    modern = {
        paper = { 0.105, 0.115, 0.135 }, paperDk = { 0.22, 0.24, 0.28 }, paperBurn = { 0, 0, 0 },
        leather = { 0.075, 0.08, 0.095 }, leatherHi = { 0.15, 0.16, 0.19 }, leatherLo = { 0.03, 0.03, 0.04 },
        gold = { 0.62, 0.80, 1.00 }, goldDk = { 0.36, 0.52, 0.72 }, cream = { 0.95, 0.96, 0.98 },
        black = { 0.05, 0.055, 0.065 },
    },
    -- light quest parchment inside the dark leather binding: dark ink, the gold stays on the binding
    parchment = {
        paper = { 0.885, 0.775, 0.570 }, paperDk = { 0.55, 0.40, 0.22 }, paperBurn = { 0.30, 0.17, 0.06 },
    },
    contrast = {
        paper = { 0.06, 0.045, 0.03 }, paperDk = { 0.28, 0.21, 0.14 },
    },
}

-- the colours of the dark codex as Widgets.lua set them: a switch back to it (without reloading) starts from here
local BASE = {}
for key, col in pairs(c) do BASE[key] = { col[1], col[2], col[3], col[4] } end

function UI.ApplyTheme(name)
    local p = PALETTES[name]
    UI.THEME = p and name or "codex"
    for key, col in pairs(BASE) do
        local t = c[key]
        t[1], t[2], t[3], t[4] = col[1], col[2], col[3], col[4]
    end
    local tok = UI.TOKENS and UI.TOKENS[UI.THEME]
    if tok then
        for key, role in pairs(INK_FROM_TOKENS) do
            local t, col = c[key], tok[role]
            if t and col then t[1], t[2], t[3] = col[1], col[2], col[3] end
        end
    end
    if not p then return end
    for key, col in pairs(p) do
        local t = c[key]
        if t then t[1], t[2], t[3] = col[1], col[2], col[3] end
    end
end

-- a size in points, scaled by the chosen size of the writing. Nothing is set smaller than 11 points:
-- captions in 8 to 10 points were hard to read on the dark leather.
function UI.FS(size)
    if size < 11 then size = 11 end
    local k = UI.FONT_SCALE or 1
    if k == 1 then return size end
    return math.floor(size * k + 0.5)
end

WFD:On("ADDON_LOADED", function(_, name)
    if name ~= ADDON or not WFD.S then return end
    -- a check in every style that was broken off: back to the style and the writing chosen before it
    local back = WFD.S.styleBack
    if type(back) == "table" then
        WFD.S.theme = (back.theme and back.theme ~= "codex") and back.theme or nil
        WFD.S.fontScale = (back.scale and back.scale ~= 1) and back.scale or nil
        WFD.S.styleBack = nil
    end
    UI.ApplyTheme(WFD.S.theme)
    UI.FONT_SCALE = WFD.S.fontScale or 1
end)
