-- New in this edition: opened once by itself after an update (and from the help), what the diary has learned, each
-- line the way to its place. A new reader does not see it by itself (WFDiaryDB.newsSeen is "all" then).
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L

local GENERAL, LOOK, DATA = 1, 2, 4          -- (sections of the settings)
local function part(key) return function() return UI.PartLabel(key), UI.PartRoute(key) end end
local function settings(name, section) return function() return name, { view = "settings", section = section } end end

-- the editions, newest first: { version, { name and route, what is new } ... }; only the first two are shown
-- L["Larger writing"] L["For the printed book"] L["Report of errors"]
-- L["Pictures taken"] L["Several words in the search"] L["Shorter ways"] L["A quick note"] L["Pictures of the world alone"]
UI.NEWS = {
    { "0.5.3",
        { settings("A new look", LOOK), "Titles in colour, larger writing, and the figures of a page on cards." },
        { function() return "Shorter ways" end, "A tab opens the part you read last, and its neighbours stand above the left page." },
        { function() return "Today", { view = "start" } end, "What is new, by name, and what comes next." },
        { part("diary"), "Below each day stands in one line what set it apart." },
        { function() return "Names in the story of a day" end, "Places, people and creatures lead to their pages." },
        { function() return "A quick note" end, "/wfd note and a few words add a line to the notes of today." },
        { part("companions"), "Write a note about each of them. Their tooltip tells when you last travelled together." },
        { settings("Pictures of the world alone", GENERAL), "/wfd photo or a key takes one without interface, chat and names. Pictures at milestones are taken the same way." },
        { settings("For the printed book", DATA), "Your own screenshots find their day in it. Chat and names can be covered." },
    },
    { "0.5.1",
        { settings("Larger writing", LOOK), "Up to 200%. From 175% on the book is one broad sheet, and there is bold writing." },
        { part("bestiary"), "The bestiary and the angler's log count this character or all of them." },
        { part("family"), "A page in memoriam for characters that are gone. Two of the same name are kept apart." },
        { function() return "Pictures taken", UI.PartRoute("diary") end, "A screenshot leaves the place and the hour in the diary of that day." },
        { function() return "Several words in the search" end, "In any order, and each one is marked." },
        { settings("For the printed book", DATA), "The contents have page numbers, and several characters fit into one volume." },
        { settings("Report of errors", DATA), "Copies what went wrong, ready to paste into a comment." },
    },
}
-- L["A new look"] L["Names in the story of a day"]
-- L["Titles in colour, larger writing, and the figures of a page on cards."]
-- L["Places, people and creatures lead to their pages."]
-- L["A tab opens the part you read last, and its neighbours stand above the left page."]
-- L["What is new, by name, and what comes next."]
-- L["Below each day stands in one line what set it apart."]
-- L["/wfd note and a few words add a line to the notes of today."]
-- L["Write a note about each of them. Their tooltip tells when you last travelled together."]
-- L["/wfd photo or a key takes one without interface, chat and names. Pictures at milestones are taken the same way."]
-- L["Your own screenshots find their day in it. Chat and names can be covered."]
-- L["Up to 200%. From 175% on the book is one broad sheet, and there is bold writing."]
-- L["The bestiary and the angler's log count this character or all of them."]
-- L["A page in memoriam for characters that are gone. Two of the same name are kept apart."]
-- L["A screenshot leaves the place and the hour in the diary of that day."]
-- L["In any order, and each one is marked."]
-- L["The contents have page numbers, and several characters fit into one volume."]
-- L["Copies what went wrong, ready to paste into a comment."]

-- asked: the place the window was asked to open at (nil: none); the news are never in the way of a link or a command.
-- "vorsatz" is the way through the cover, no wish for that page
function UI.NewsDue(asked)
    local S = WFD.S
    if not S or WFD.demo then return false end
    local newest = UI.NEWS[1][1]
    if S.newsSeen == "all" then S.newsSeen = newest end
    return S.newsSeen ~= newest and (not asked or asked.view == "start" or asked.view == "vorsatz")
end

UI.ReportView({
    key = "news", label = "New in this edition", spread = true,
    fill = function(rp)
        if WFD.S and not WFD.demo then WFD.S.newsSeen = UI.NEWS[1][1] end
        rp:Title(L["New in this edition"], "display")
        rp:Text(L["What the diary has learned. A line in gold leads to its place."], "soft", "small", 12)
        for i = 1, 2 do
            local edition = UI.NEWS[i]
            if i == 2 then
                rp:Turn()
                rp:Head(L["From the edition before"], edition[1])
            else
                rp:Head(edition[1])
            end
            for k = 2, #edition do
                local name, route = edition[k][1]()
                -- (a line of its own instead of rp:Link: the explanation wraps, it was cut off in the game)
                rp:Line({ name = L[name], sub = L[edition[k][2]], wrap = true, bare = route ~= nil, asLink = route ~= nil,
                    go = route and function() UI.Router.Go(route) end or nil })
            end
        end
    end,
})
