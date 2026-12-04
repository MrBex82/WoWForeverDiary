-- luacheck for the WoW addon. The Blizzard API is global and huge, so undefined reads (W113) are
-- not reported; we check our own globals, unused variables and typos in assignments.
std = "lua51"
max_line_length = false
exclude_files = { "WoWForeverDiary/Modules/PlaceData.lua" }
globals = { "WFDiaryDB", "WFDiaryChar", "SLASH_WOWFOREVERDIARY1", "SLASH_WOWFOREVERDIARY2",
            "SLASH_WOWFOREVERDIARY3", "SlashCmdList" }
ignore = {
    "113",          -- undefined global read: the game's own API
    "211/ADDON",    -- the addon name every file receives and may not need
    "212",          -- unused arguments (callback signatures)
    "213",          -- unused loop variables
    "43[1-2]",      -- shadowing upvalues, a deliberate habit here
    "421", "422",   -- shadowing locals
    "542",          -- empty branches that explain themselves in a comment
}
