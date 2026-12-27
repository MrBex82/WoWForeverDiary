-- What every part is known by: its picture, and the words in the tooltip of one that is still empty. (The overview
-- pages of the groups that stood here are gone, 0.5.3: a tab opens a part, its neighbours stand over the page.)
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L

local VIEW_ICON = { bestiary = "beast", fishbook = "fish", treasures = "loot", honour = "honour", tasks = "task",
    collection = "album", people = "people", quests = "quests", atlas = "atlas", runs = "runs", fates = "skull",
    companions = "party", stable = "mount", standing = "banner", ledger = "stats", milestones = "level", firsts = "first", deeds = "deed", stories = "quests",
    records = "records", levels = "level", yearbook = "journal", recap = "time", gallery = "gallery", landmarks = "sight", fishwaters = "fish", wardrobe = "loot", spells = "level", prologue = "quill",
    library = "journal", family = "kin", capsule = "capsule", memoriam = "skull", diary = "quill" }

-- what stands in the tooltip of an empty part (nil: it holds something, or one writes it oneself: the time capsule does
-- not fill by itself, 11.12.)
local SELF_WRITTEN = { capsule = true }
function UI.EmptyHint(key)
    if UI.IsEmptyPart(key) and not SELF_WRITTEN[key] then return L["Fills as soon as there is something to tell."] end
end

-- Where to go from a part that is still empty: the words of the button and the way (nothing for a part that is better
-- left empty, as the deaths). A part that would be empty as well gives way to the tasks, there is always one of those.
local NEXT_STEP = { diary = "tasks", quests = "tasks", people = "tasks", atlas = "tasks", levels = "tasks", milestones = "tasks",
    firsts = "tasks", deeds = "tasks", stories = "quests", gallery = "milestones", companions = "runs", treasures = "bestiary",
    standing = "quests", library = "landmarks" }
function UI.EmptyStep(key)
    local to = NEXT_STEP[key or ""]
    if to and UI.IsEmptyPart(to) then to = "tasks" end
    if not to or not (UI.PART_VIEW and UI.PART_VIEW[to]) then return end
    return UI.PartLabel(to), function() UI.Router.Go(UI.PartRoute(to)) end
end

-- the picture of a part (its empty page shows it too)
function UI.PartIcon(key) return UI.Icon(VIEW_ICON[key] or "journal") end
