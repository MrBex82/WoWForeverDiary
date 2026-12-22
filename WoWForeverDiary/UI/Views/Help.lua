-- Help: every key, every click and every command in one place, behind the "?" of the head bar.
local ADDON, WFD = ...
local UI = WFD.UI
local L = WFD.L

-- { what to press, what it does } (looked up when shown: the language is known only after loading)
local function sections()
    return {
        { L["Keys"], note = L["Keys while the mouse is over the window"], {
            { L["Left / right arrow"], L["turn the leaf"] },
            { L["Up / down arrow, Page up / down"], L["scroll the open page"] },
            { L["Backspace"], L["back"] },
            { L["Alt + left / right arrow"], L["back and forward"] },
            { L["Home"], L["Today"] },
            { L["End"], L["today's entry"] },
            { L["Ctrl + F"], L["search the diary"] },
            { L["Escape"], L["closes what lies on top, then the window"] },
        } },
        { L["Mouse"], {
            { L["Dog's ears at the lower corners"], L["turn the leaf"] },
            { L["Mouse wheel on the pages"], L["turn the leaf"] },
            { L["Links at the foot of a page"], L["to the entry before or after"] },
            { L["Reading ribbon at the head of the book"], L["back to the list or the place before"] },
            { L["Running head of a part"], L["back to its list"] },
            { L["Words above the left page"], L["the other parts of the open book"] },
            { L["Clasp"], L["closes the book"] },
            { L["Mouse buttons 4 and 5"], L["back and forward"] },
            { L["Ctrl + mouse wheel"], L["size of the window"] },
            { L["Corner at the bottom right"], L["drag to change the size of the window"] },
            { L["Leather of the binding"], L["drag to move the window"] },
            { L["Button below a day"], L["bookmark"] },
            { L["Right-click a bookmark in the register"], L["removes it (the note at the foot can undo it)"] },
            { L["Mouse wheel on the companion"], L["size of the companion"] },
            { L["Mouse wheel on a note"], L["size of the notes"] },
            { L["Right-click a note"], L["closes it without opening the diary"] },
        } },
        { L["Commands"], {
            { "/wfd", L["open or close the diary"] },
            { "/wfd bestiary", L["open a part: today, bestiary, honour, ledger, atlas, settings ... or a day number"] },
            { "/wfd note", L["add a line to the notes of today, without text open them"] },
            { "/wfd demo", L["explore with invented data"] },
            { "/wfd companion", L["show or hide the companion"] },
            { "/wfd memory", L["show today's memory again"] },
            { "/wfd recap", L["open the look back at the week"] },
            { "/wfd export", L["moving code of this character"] },
            { "/wfd import", L["read a moving code"] },
            { "/wfd photo", L["take a picture without the interface and without names"] },
            { "/wfd shot", L["screenshots on or off"] },
            { "/wfd minimap", L["minimap button on or off"] },
            { "/wfd resettoast", L["put the notes back at the top of the screen"] },
            { "/wfd restore", L["bring back the diary put aside"] },
            { "/wfd backup", L["bring back the copy from before the last update"] },
            { "/wfd cleanup", L["find strangers from battlegrounds among the companions"] },
            { "/wfd blocked", L["list what the game blocked"] },
            { "/wfd help", L["list the commands in the chat"] },
        } },
    }
end

-- the book as a report over both pages: first how the book is used, in three short paragraphs, then the keys, the
-- mouse and the commands, flowing on from the left page to the right one (Einheit-Plan step 5, 9.12.: the right
-- page stayed empty and the list ran on onto fol. 2 of the left one)
UI.ReportView({
    key = "help", label = "Help", spread = true,
    fill = function(rp)
        WFD.S.helpSeen = true
        rp:Title(L["How to use this book"], "display")
        rp:Text(L["Help"], "soft", "small", 12)
        rp:Link(L["New in this edition"], nil, function() UI.Router.Go({ view = "news" }) end, L["Click to open."])
        rp:Paragraph(L["This book is your diary. It writes itself while you play: every day, every place, every foe."], "ink", true)
        rp:Paragraph(L["Turn the leaves with the dog's ears at the lower corners or the arrow keys. The tabs at the right edge open the seven books; under the mouse they show their names."], "ink")
        rp:Paragraph(L["Links are written in gold and underlined; a line that leads somewhere turns gold under the mouse. Choices stand side by side, the chosen one underlined, or one below the other with a dot before the chosen one. A circle with a tick switches something on or off; a diamond marks a task still open."], "ink")
        for _, sec in ipairs(sections()) do
            -- (a short heading, what it holds below it: the long one was cut, layoutcheck 9.12.)
            rp:Head(sec[1], tostring(#sec[2]))
            if sec.note then rp:Text(sec.note, "soft", "small", 6) end
            for _, r in ipairs(sec[2]) do rp:Line({ name = r[1], sub = r[2] }) end
        end
    end,
})
