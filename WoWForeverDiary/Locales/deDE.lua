-- German translation (English phrases are the keys)
local ADDON, WFD = ...
local L, loc = WFD:NewLocale("deDE")

local T = {
    -- chat / log
    ["Diary"] = "Tagebuch",
    ["%d creatures slain in total"] = "Insgesamt %d Kreaturen erlegt",
    ["First victory over the boss %s!"] = "Erster Sieg über den Boss %s!",
    ["Rare creature slain: %s"] = "Seltene Kreatur erlegt: %s",
    ["Boss %s defeated again (%dx)"] = "Boss %s erneut besiegt (%dx)",
    ["Died to %s in %s"] = "Getötet von %s %s",
    ["Died in %s"] = "Gestorben %s",
    ["Met %s (%s)"] = "%s kennengelernt (%s)",
    ["Hearthstone bound to %s"] = "Ruhestein an %s gebunden",
    ["Quest accepted: %s"] = "Quest angenommen: %s",
    ["Quest abandoned: %s"] = "Quest abgebrochen: %s",
    ["Quest completed: %s"] = "Quest abgeschlossen: %s",
    ["First quest completed: %s"] = "Erste Quest abgeschlossen: %s",
    ["%d quests completed"] = "%d Quests abgeschlossen",
    ["Took a flight to %s"] = "Nach %s geflogen",
    ["Wealth reached: %s"] = "Zum ersten Mal %s im Beutel",
    ["Found %s"] = "Gefunden: %s",
    ["Epic find: %s"] = "Epischer Fund: %s",
    ["Rare find: %s"] = "Seltener Fund: %s",
    ["Discovered a new land: %s"] = "Neues Gebiet entdeckt: %s",
    ["Entered %s"] = "%s betreten",
    ["Discovered: %s (%s)"] = "Entdeckt: %s (%s)",
    ["First visit to the dungeon %s"] = "Zum ersten Mal im Dungeon %s",
    ["Entered the dungeon %s"] = "Dungeon %s betreten",
    ["Level %d reached!"] = "Stufe %d erreicht!",
    ["%s increased to %d"] = "%s auf %d gestiegen",
    ["%s mastered up to %d"] = "%s auf %d gebracht",
    ["Used the hearthstone"] = "Ruhestein benutzt",

    -- window
    ["Travel Diary of %s"] = "Reisetagebuch von %s",
    ["Day %d"] = "Tag %d",
    ["Level %d"] = "Stufe %d",
    ["Level %s"] = "Stufe %s",
    ["online"] = "online",
    ["Screenshot:"] = "Screenshot:",
    ["Click to read this day."] = "Klicken, um diesen Tag zu lesen.",
    ["Click to open the diary."] = "Klicken, um das Tagebuch zu öffnen.",
    ["%d kills today"] = "%d {Kill|Kills} heute",
    ["%d quests today"] = "%d {Quest|Quests} heute",
    ["DEMO MODE: invented data"] = "DEMO-MODUS: erfundene Daten",

    -- tabs
    ["Bestiary"] = "Bestiarium",
    ["People"] = "Personen",
    ["Quest Book"] = "Questbuch",

    -- journal
    ["Today"] = "Heute",
    ["Chronicle"] = "Chronik",
    ["Enemies slain"] = "Gegner erlegt",
    ["Quests completed"] = "Quests abgeschlossen",
    ["People spoken to"] = "Gesprächspartner",
    ["Distance travelled"] = "Zurückgelegte Strecke",
    ["Time online"] = "Zeit online",
    ["Deaths"] = "Tode",
    ["Income"] = "Einnahmen",
    ["Expenses"] = "Ausgaben",
    ["Net"] = "Bilanz",
    ["Fallen foes"] = "Gefallene Gegner",
    ["Loot"] = "Beute",

    -- map
    ["Kills"] = "Kills",
    ["Quests"] = "Quests",
    ["No map art available for this area."] = "Für dieses Gebiet gibt es keine Karte.",
    ["Play"] = "Abspielen",
    ["Spoken to %d times"] = "%d-mal angesprochen",
    ["I died here"] = "Hier bin ich gestorben",
    ["Killed by %s"] = "Getötet von %s",
    ["No travels recorded yet."] = "Noch keine Reisen aufgezeichnet.",

    -- bestiary
    ["Boss"] = "Boss",
    ["Rare"] = "Selten",
    ["Elite"] = "Elite",
    ["Normal"] = "Normal",
    ["No portrait"] = "Kein Porträt",

    -- people
    ["First met"] = "Erstes Treffen",
    ["No quests recorded."] = "Keine Quests aufgezeichnet.",
    ["All"] = "Alle",
    ["I have not talked to anyone yet."] = "Ich habe noch mit niemandem gesprochen.",
    ["Conversation"] = "Gespräch",
    ["Vendor"] = "Händler",
    ["Trainer"] = "Lehrer",
    ["Flight master"] = "Flugmeister",
    ["Banker"] = "Bankier",
    ["Stable master"] = "Stallmeister",
    ["Petitions"] = "Gildenurkunden",
    ["Auctioneer"] = "Auktionator",

    -- quests
    ["No quests recorded yet."] = "Noch keine Quests aufgezeichnet.",

    -- statistics
    ["Gold"] = "Gold",
    ["In total: %d kills  |  %d quests  |  %s online  |  %.1f km on foot  |  %d deaths  |  %d jumps"] =
        "Insgesamt: %d Kills  |  %d Quests  |  %s online  |  %.1f km zu Fuß  |  %d Tode  |  %d Sprünge",

    -- money categories
    ["Quest rewards"] = "Questbelohnungen",
    ["Vendor sales"] = "Verkäufe an Händler",
    ["Mail"] = "Post",
    ["Trading"] = "Handel",
    ["Auction house"] = "Auktionshaus",
    ["Repairs"] = "Reparaturen",
    ["Purchases"] = "Einkäufe",
    ["Training"] = "Training",
    ["Flights"] = "Flüge",
    ["Bank"] = "Bank",
    ["Other"] = "Sonstiges",

    -- export / settings
    ["Born:"] = "Geboren:",
    ["Select all"] = "Alles markieren",
    ["Ctrl+C copies the selection."] = "Strg+C kopiert die Auswahl.",
    ["Take a screenshot at milestones"] = "Bei Meilensteinen Screenshot aufnehmen",
    ["Show minimap button"] = "Knopf an der Minikarte anzeigen",
}

for k, v in pairs(T) do L[k] = v end

-- redesigned interface
local T2 = {
    ["Travel Diary"] = "Reisetagebuch",
    ["Experience"] = "Erfahrung",
    ["Conversations"] = "Gespräche",
    ["On foot"] = "Zu Fuß",
    ["Slain"] = "Erlegt",
    ["First kill"] = "Erster Kill",
    ["Last kill"] = "Letzter Kill",
    ["Seen in"] = "Gesehen",
    ["Killed me"] = "Hat mich getötet",
    ["Last met"] = "Zuletzt getroffen",
    ["Received from"] = "Erhalten von",
    ["Took"] = "Dauer",
    ["Richest day"] = "Reichster Tag",
    ["Came from"] = "Woher",
    ["Went to"] = "Wohin",
    ["Transcript"] = "Abschrift",
    ["Settings"] = "Einstellungen",
    ["Demo"] = "Demo",
    ["Start demo mode"] = "Demo-Modus starten",
    ["Leave demo mode"] = "Demo-Modus beenden",
    ["open or close the diary"] = "Tagebuch öffnen oder schließen",
    ["explore with invented data"] = "mit erfundenen Daten erkunden",
    ["screenshots on or off"] = "Screenshots an oder aus",
    ["minimap button on or off"] = "Knopf an der Minikarte an oder aus",
}
for k, v in pairs(T2) do L[k] = v end

L["Travel diary active. Today is |cffffd100day %d|r. |cffffd100/wfd|r opens the diary."] =
    "Reisetagebuch bereit. Heute ist |cffffd100Tag %d|r. Mit |cffffd100/wfd|r schlägst du es auf."

-- dates and diary entries
loc.date = "%d.%m.%Y"
loc.decimal = ","
loc.thousands = "."
loc.listAnd = " und "
loc.nounCase = true   -- nouns keep their capital letter inside a sentence
-- ... but these first words of a moment are no nouns: "Mutter Fang (seltene Kreatur erlegt)"
loc.zoneFix = { Stormwind = "Sturmwind" }   -- the map of this client names the city in English
loc.momentShort ={ ["Sehenswürdigkeit entdeckt"] = "Sehenswürdigkeit", ["Neues Gebiet entdeckt"] = "neues Gebiet", ["Neues Land entdeckt"] = "neues Gebiet" }
loc.lowerFirst ={ Erster = true, Erste = true, Seltene = true, Seltener = true, Epischer = true, Neues = true, Zum = true }
loc.quotes = { "„", "“" }

-- "im Wald von Elwynn", "in der Sengenden Schlucht", "in den Östlichen Pestländern", "nach Westfall":
-- the zone names of the game with the article German wants. m/n = masculine/neuter, f = feminine, p = plural
local ZONES = {
    ["Wald von Elwynn"] = "m", ["Dämmerwald"] = "m", ["Silberwald"] = "m", ["Teufelswald"] = "m",
    ["Krater von Un'Goro"] = "m", ["Gebirgspass der Totenwinde"] = "m",
    ["Rotkammgebirge"] = "n", ["Alteracgebirge"] = "n", ["Steinkrallengebirge"] = "n", ["Arathihochland"] = "n",
    ["Ödland"] = "n", ["Sumpfland"] = "n", ["Hinterland"] = "n", ["Brachland"] = "n", ["Schlingendorntal"] = "n",
    ["Eschental"] = "n", ["Vorgebirge des Hügellands"] = "n",
    ["Sengende Schlucht"] = "f", ["Brennende Steppe"] = "f", ["Dunkelküste"] = "f", ["Mondlichtung"] = "f",
    ["Unterstadt"] = "f", ["Tiefenbahn"] = "f",
    ["Verwüstete Lande"] = "p", ["Westliche Pestländer"] = "p", ["Östliche Pestländer"] = "p",
    ["Sümpfe des Elends"] = "p", ["Düstermarschen"] = "p", ["Tausend Nadeln"] = "p",
}
local SUFFIX = {
    { "wald$", "m" }, { "krater$", "m" }, { "pass$", "m" }, { "forst$", "m" },
    { "gebirge$", "n" }, { "hochland$", "n" }, { "land$", "n" }, { "tal$", "n" }, { "moor$", "n" },
    { "schlucht$", "f" }, { "steppe$", "f" }, { "küste$", "f" }, { "lichtung$", "f" }, { "stadt$", "f" }, { "bahn$", "f" },
    { "lande$", "p" }, { "länder$", "p" }, { "marschen$", "p" }, { "sümpfe", "p" },
}
local PREP = {
    ["in"]   = { m = "im", n = "im", f = "in der", p = "in den", x = "in" },
    ["to"]   = { m = "in den", n = "ins", f = "in die", p = "in die", x = "nach" },
    ["over"] = { m = "über dem", n = "über dem", f = "über der", p = "über den", x = "über" },
}
-- plural zones: after "in den / über den" (dative) and after "in die" (accusative)
local PLURAL = {
    ["Verwüstete Lande"] = { "Verwüsteten Landen", "Verwüsteten Lande" },
    ["Westliche Pestländer"] = { "Westlichen Pestländern", "Westlichen Pestländer" },
    ["Östliche Pestländer"] = { "Östlichen Pestländern", "Östlichen Pestländer" },
    ["Sümpfe des Elends"] = { "Sümpfen des Elends", "Sümpfe des Elends" },
}
-- an adjective before the noun takes an ending after the article: "in der Sengenden Schlucht",
-- "im Scharlachroten Kloster", "in den Geschmolzenen Kern" (but "in die Sengende Schlucht", "ins Scharlachrote Kloster")
local function decline(name, g, case)
    if g == "p" then
        local forms = PLURAL[name]
        return forms and forms[case == "to" and 2 or 1] or name
    end
    if g == "m" or ((g == "f" or g == "n") and case ~= "to") then
        -- only an adjective: the noun follows it at once ("Vorgebirge des Hügellands" begins with the noun itself)
        local second = name:match("^%S+e (%S+)")
        if second and second ~= "von" and second ~= "des" and second ~= "der" then return (name:gsub("^(%S+e) ", "%1n ")) end
    end
    return name
end
-- a name that brings its own article tells its gender with it ("Das Verlies", "Der Tempel von Atal'Hakkar")
local ARTICLE = { Der = "m", Das = "n", Die = "f" }
function loc.place(name, case)
    if name == "unbekanntes Land" then return case == "to" and "in unbekanntes Land" or "in unbekanntem Land" end
    local art = ARTICLE[name:match("^(%a+) ") or ""]
    local bare = art and name:sub(5) or name
    local g = ZONES[bare]
    if not g then
        local head = bare:match("^(%S+) von ") or bare:match("^(%S+) des ") or bare:match("^(%S+) der ") or bare
        head = head:lower()
        for _, s in ipairs(SUFFIX) do
            if head:find(s[1]) then g = s[2] break end
        end
        -- "Die Todesminen", "Die Höhlen des Wehklagens": "die" before a noun on -en is a plural
        if not g and art == "f" and head:find("en$") then g = "p" end
    end
    g = g or art or "x"
    local p = PREP[case] or PREP["in"]
    return p[g] .. " " .. decline(bare, g, case)
end
loc.dayMonth = "%d.%m."
loc.weekdays = { "Sonntag", "Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag" }
loc.months = { "Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember" }
function loc.longDate(d)
    return string.format("%s, %d. %s %d", loc.weekdays[d.wday], d.day, loc.months[d.month], d.year)
end

loc.narrator = {
    birth = {
        "Tag 1. Ich bin %s und %s und bin heute %s aufgewacht. Was jetzt kommt? Keine Ahnung.",
        "Tag 1. Ich bin %s und %s, gerade erst %s angekommen. Mal sehen, wohin das führt.",
    },
    begin = {
        "Tag 1. Ab heute schreibe ich auf, was mir unterwegs so passiert.",
    },
    open = {
        "Tag %d, %s.",
        "Tag %d. Heute ging es <in> weiter.",
        "Tag %d. Wieder unterwegs, diesmal vor allem <in>.",
    },
    far = "unbekanntes Land",
    walk = {
        "Bin heute etwa %s Kilometer gelaufen%s.",
        "Meine Füße sagen: gut %s Kilometer%s.",
        "Rund %s Kilometer zu Fuß%s, und das merke ich in den Beinen.",
    },
    via = " (%s)",
    fly = " Den Rest bin ich geflogen.",
    kills = {
        "{Einen Gegner|%d Gegner} erledigt.",
        "Ich habe %d {Kreatur|Kreaturen} erledigt.",
        "{Ein Gegner|%d Gegner} weniger auf der Welt.",
    },
    top = {
        "Die meisten davon: %s (%dx).",
        "%s ist mir dabei am häufigsten über den Weg gelaufen (%dx).",
    },
    special = "Das merke ich mir: %s.",
    deaths = {
        "Gestorben bin ich {einmal|%d-mal}.%s",
        "{Einmal|%d-mal} lag ich heute im Dreck.%s",
    },
    deathBy = " Zuletzt hat mich %s erwischt.",
    noDeath = {
        "Heute bin ich kein einziges Mal gestorben.",
        "Kein einziger Tod heute. Läuft.",
    },
    questDone = {
        "{Eine Quest erledigt|%d Quests erledigt}: %s.",
        "Von meiner Liste gestrichen: %s.",
    },
    questAcc = {
        "Dafür {ist eine neue dazugekommen|sind %d neue dazugekommen}.",
        "Und schon {wartet die nächste Aufgabe|warten %d neue Aufgaben}.",
    },
    questAccOnly = {
        "{Eine neue Aufgabe angenommen, aber noch nicht erledigt.|%d neue Aufgaben angenommen, erledigt ist noch keine.}",
    },
    more = "und noch ein paar",
    quote = {
        "%s meinte: %s",
        "O-Ton %s: %s",
    },
    quoteAnon = "Ein Satz ist hängen geblieben: %s",
    npcs = {
        "{Geredet habe ich nur mit %s.|Ich habe mit %d Leuten geredet, unter anderem mit %s.}",
        "{Ein Gespräch, und zwar mit %s.|%d Gespräche, zum Beispiel mit %s.}",
    },
    gain = {
        "Mein Beutel ist um %s schwerer.",
        "Unterm Strich %s mehr in der Tasche.",
    },
    loss = {
        "Mein Beutel ist um %s leichter.",
        "Unterm Strich hat mich der Tag %s gekostet.",
    },
    src = " Am meisten brachte %s ein (%s).",
    spent = " Das meiste ging für %s drauf (%s).",
    ahSold = "Im Auktionshaus habe ich %s für %s verkauft.",
    ahSoldMany = "Im Auktionshaus habe ich %d {Posten|Posten} für %s verkauft, darunter %s.",
    ahBought = "Im Auktionshaus habe ich %s für %s gekauft.",
    ahBoughtMany = "Im Auktionshaus habe ich %d {Posten|Posten} für %s gekauft, darunter %s.",
    wear = "Neu am Leib: %s.",
    learn = "Gelernt: %s.",
    talent = "In meinen Talenten: %s.",
    phase = {
        night = { "Das meiste geschah bei Nacht.", "Heute war die Nacht meine Begleiterin." },
        morning = { "Ich war vor allem am Morgen unterwegs.", "Das meiste im Morgenlicht." },
        afternoon = { "Das meiste unter der Nachmittagssonne.", "Ich war vor allem am Nachmittag unterwegs." },
        evening = { "Das meiste in den Abendstunden.", "Ich war vor allem am Abend unterwegs." },
    },
    heroElite = {
        "Allein stand ich gegen %s, eine Elite %d {Stufe|Stufen} über mir, und behielt die Oberhand.",
        "%s, eine Elite %d {Stufe|Stufen} über mir, fiel durch meine Hand allein.",
    },
    heroRare = {
        "Allein habe ich %s zur Strecke gebracht, einen seltenen Gegner über meiner Stufe.",
        "%s, selten und stärker als ich, fiel durch meine Hand allein.",
    },
    escape = {
        "Gegen %s half am Ende nur noch %s, aber ich kam davon.",
        "%s hätte mich fast erwischt, doch %s hat mich gerettet.",
    },
    escapeAnon = "Am Ende half nur noch %s, aber ich kam davon.",
    tough = "%s traf mich %d-mal, und trotzdem blieb ich stehen.",
    firstNight = "Meine erste Nacht draußen in der Welt.",
    at = { night = " bei Nacht", dawn = " bei Sonnenaufgang", dusk = " in der Abenddämmerung" },
    item = {
        "Bester Fund: %s.",
        "Fund des Tages: %s.",
    },
    levels = {
        "Stufe %s erreicht.",
        "Aufgestiegen auf Stufe %s.",
        "Und dann: Stufe %s!",
    },
    quiet = {
        "Ruhiger Tag. Viel zu erzählen gibt es nicht.",
        "Heute ist nicht viel passiert.",
    },
    begun = {
        "Der Tag hat gerade erst begonnen.",
        "Der Tag ist noch jung.",
        "Der neue Tag fängt gerade erst an.",
    },
    ongoing = {
        "Der Tag ist noch nicht vorbei.",
        "Fortsetzung folgt …",
        "Mal sehen, was der Tag noch bringt.",
    },
    close = {
        "Feierabend.",
        "Genug für heute. Morgen geht's weiter.",
        "Jetzt erst mal Pause.",
        "Mal sehen, was morgen kommt.",
    },
    closeLong = {
        "%s unterwegs gewesen. Jetzt reicht's.",
        "Nach %s bin ich ziemlich platt.",
        "Alles in allem %s auf den Beinen. Morgen geht's weiter.",
    },
    none = "Für diesen Tag gibt es keinen Eintrag.",
}

-- book interface
L["Begun on %s"] = "Begonnen am %s"
L["Bookmark"] = "Lesezeichen"
L["Click to open today's entry."] = "Klicken, um den heutigen Eintrag zu öffnen."
L["Click to open"] = "Zum Öffnen klicken"
L["Notes"] = "Notizen"
L["of"] = "von"

-- book pages (diary, appendix)
L["Arrival in %s"] = "Ankunft %s"
L["Days in %s"] = "Tage %s"
L["Shadows over %s"] = "Schatten %s"
L["The roads of %s"] = "Unterwegs %s"
L["Under the skies of %s"] = "Unter dem Himmel %s"
L["Awakening in %s"] = "Erwachen %s"
L["Return to %s"] = "Rückkehr %s"
L["Chapter"] = "Kapitel"
L["Level %d-%d"] = "Stufe %d-%d"
L["Days %d-%d"] = "Tage %d-%d"
L["Level %d!"] = "Stufe %d!"
L["%d kills"] = "%d {Kill|Kills}"
L["%d quests"] = "%d {Quest|Quests}"
L["died %dx"] = "%dx gestorben"
L["Kept as a memory"] = "Als Andenken eingeklebt"
L["The pages are still empty. Go and live an adventure!"] = "Die Seiten sind noch leer. Zeit für ein Abenteuer!"
L["Milestones"] = "Meilensteine"
L["The great moments of a life"] = "Die großen Momente eines Lebens"
L["No milestones yet."] = "Noch keine Meilensteine."
L["Maps"] = "Karten"
L["%s spent here"] = "%s hier verbracht"
L["Route"] = "Route"
L["Kill sites"] = "Kampfplätze"
L["First visit"] = "Erster Besuch"
L["Time spent"] = "Verbrachte Zeit"
L["Acquaintances here"] = "Bekannte hier"
L["Slain %d times"] = "%d-mal erlegt"
L["Everyone I met on my way"] = "Alle, die mir unterwegs begegnet sind"
L["Every coin, in and out"] = "Jede Münze, rein wie raus"
L["Balance"] = "Saldo"
L["Day"] = "Tag"
L["Tasks taken and done"] = "Angenommene und erledigte Aufgaben"
L["Copy the diary as text"] = "Tagebuch als Text kopieren"
L["Copy the diary as JSON"] = "Tagebuch als JSON kopieren"
L["Ledger"] = "Kassenbuch"

-- own notes
L["Click here to write your own notes ..."] = "Hier klicken, um eigene Notizen zu schreiben …"
L["My own thoughts:"] = "Eigene Gedanken:"
L["+ note"] = "+ Notiz"
L["edit note"] = "Notiz bearbeiten"
L["Save"] = "Speichern"
L["Cancel"] = "Abbrechen"

-- cards
L["Acquaintance"] = "Bekanntschaft"
L["Click for the wanted poster."] = "Klicken für den Steckbrief."
L["Click for the portrait."] = "Klicken für das Porträt."

-- collector's album
L["Bronze"] = "Bronze"
L["Silver"] = "Silber"
L["Mithril"] = "Mithril"
L["Legend"] = "Legende"
L["Collect %d kinds of creatures."] = "Sammle %d Kreaturenarten."
L["Bosses"] = "Bosse"
L["%d kinds"] = "%d Arten"
L["Lv %s"] = "St. %s"
L["NEW"] = "NEU"
L["not yet found"] = "noch nicht gefunden"

-- language switch
L["Language"] = "Sprache"
L["Game language (%s)"] = "Spielsprache (%s)"
L["German"] = "Deutsch"
L["English"] = "Englisch"
L["French"] = "Französisch"
L["Spanish"] = "Spanisch"
L["Portuguese"] = "Portugiesisch"
L["Russian"] = "Russisch"
L["Korean"] = "Koreanisch"
L["Chinese (traditional)"] = "Chinesisch (traditionell)"
L["The diary will reload the interface to switch the language."] = "Zum Wechseln der Sprache lädt das Tagebuch die Oberfläche neu."
L["Korean and Chinese text needs a game client with those fonts."] = "Koreanisch und Chinesisch brauchen einen Spielclient mit diesen Schriften."

-- map spreads
L["Places of note"] = "Besondere Orte"
L["Grave"] = "Grab"
L["Visits"] = "Besuche"
L["Deaths here"] = "Tode hier"
L["Most hunted here"] = "Hier am häufigsten gejagt"
L["Places discovered"] = "Entdeckte Orte"

-- companions, honours, treasures, memories, obituary
L["%d days of life, %d creatures slain, %d quests completed"] = "%d {Lebenstag|Lebenstage}, %d {Kreatur|Kreaturen} erlegt, %d {Quest|Quests} erledigt"
L["%d days"] = "%d {Tag|Tage}"
L["%d enemies fell that day."] = "An diesem Tag {fiel|fielen} %d Gegner."
L["%d kills together"] = "%d {gemeinsamer Kill|gemeinsame Kills}"
L["%d times grouped"] = "%d-mal gemeinsam unterwegs"
L["%d treasures collected"] = "%d {Schatz|Schätze} gesammelt"
L["%dx traded"] = "%dx gehandelt"
L["A painted memory"] = "Ein gemaltes Andenken"
L["Book of honour"] = "Ehrenbuch"
L["Companions"] = "Gefährten"
L["Copy for forum or Discord (Markdown)"] = "Für Forum oder Discord kopieren (Markdown)"
L["Quickest to the level"] = "Am schnellsten auf der Stufe"
L["Fell in %s"] = "Gefallen in %s"
L["Fellow adventurers"] = "Weggefährten"
L["Grouped with %s"] = "Gemeinsam unterwegs mit %s"
L["In memoriam"] = "In memoriam"
L["No trades yet."] = "Noch kein Handel."
L["No treasures found yet."] = "Noch keine Schätze gefunden."
L["Rested here"] = "Hier gerastet"
L["Slain by %s"] = "Getötet von %s"
L["The last moment"] = "Der letzte Augenblick"
L["Times rested here"] = "Hier gerastet"
L["Today, %d days ago"] = "Heute vor %d Tagen"
L["Trading partners"] = "Handelspartner"
L["Treasures"] = "Schätze"
L["Who walked beside me"] = "Wer mit mir unterwegs war"
L["I have not grouped with anyone yet."] = "Ich war noch mit niemandem in einer Gruppe."
L["I was in %s."] = "Da war ich %s."
L["earned"] = "erreicht"
L["first met %s"] = "kennengelernt am %s"
L["early in the morning"] = "früh am Morgen"
L["in the morning"] = "am Vormittag"
L["around noon"] = "um die Mittagszeit"
L["in the afternoon"] = "am Nachmittag"
L["in the evening"] = "am Abend"
L["late at night"] = "spät in der Nacht"
L["\"Here the journey ends, but not the story.\""] = "„Hier endet die Reise, aber nicht die Geschichte.“"
-- honours
L["Hunter"] = "Jäger"
L["Slayer"] = "Schlächter"
L["Specialist"] = "Spezialist"
L["Naturalist"] = "Naturkundler"
L["Giant Slayer"] = "Riesentöter"
L["Defeat a boss."] = "Besiege einen Boss."
L["Rare Hunter"] = "Raritätenjäger"
L["Helping Hand"] = "Helfende Hand"
L["Explorer"] = "Entdecker"
L["Wanderer"] = "Wanderer"
L["Pathfinder"] = "Pfadfinder"
L["Frequent Flyer"] = "Vielflieger"
L["Into the Depths"] = "In die Tiefe"
L["Enter a dungeon."] = "Betritt einen Dungeon."
L["Treasure Hunter"] = "Schatzsucher"
L["Thrifty"] = "Sparsam"
L["Sociable"] = "Gesellig"
L["Fellowship"] = "Gemeinschaft"
L["Untouchable"] = "Unantastbar"
L["Seasoned"] = "Erfahren"
L["Faithful Chronicler"] = "Treuer Chronist"
L["Bouncy"] = "Springinsfeld"

-- keepsake captions
L["Level up"] = "Stufenaufstieg"
L["Epic find"] = "Epischer Fund"
L["Rare find"] = "Seltener Fund"
L["Death"] = "Tod"
L["New land"] = "Neues Land"
L["Dungeon"] = "Dungeon"
L["Quest"] = "Quest"
L["Wealth"] = "Vermögen"
L["Skill"] = "Fertigkeit"
L["Hunt"] = "Jagd"
L["Moment"] = "Moment"

-- book of honour: tiers, categories, secrets, landmarks
L["Combat"] = "Kampf"
L["Exploration"] = "Entdeckung"
L["Encounters"] = "Begegnungen"
L["Adventure"] = "Abenteuer"
L["Fortune and craft"] = "Glück und Handwerk"
L["Curiosities"] = "Kuriositäten"
L["Honour points"] = "Ehrenpunkte"
L["Almost there"] = "Fast geschafft"
L["Complete!"] = "Vollendet!"
L["A secret honour. Keep exploring!"] = "Noch geheim. Such weiter!"
L["%d tiers earned"] = "%d {Stufe|Stufen} erreicht"
L["Honour earned: %s"] = "Ehrung erhalten: %s"
L["Honour earned: %s (%s)"] = "Ehrung erhalten: %s (%s)"
L["Landmark discovered: %s"] = "Sehenswürdigkeit entdeckt: %s"
L["Landmarks"] = "Sehenswürdigkeiten"
L["This game client knows none of the landmarks."] = "Dieser Spielclient kennt keine der Sehenswürdigkeiten."
L["Honour"] = "Ehre"
L["Landmark"] = "Sehenswürdigkeit"
L["Capitals"] = "Hauptstädte"
L["Towns of the Eastern Kingdoms"] = "Orte der Östlichen Königreiche"
L["Towns of Kalimdor"] = "Orte Kalimdors"
L["Dungeons"] = "Dungeons"
L["Raids"] = "Schlachtzüge"
L["Elite Slayer"] = "Elitejäger"
L["Bloodbath"] = "Blutbad"
L["Sightseer"] = "Ausflügler"
L["Capital Tourist"] = "Hauptstadttourist"
L["Wings of the World"] = "Schwingen der Welt"
L["Haggler"] = "Feilscher"
L["Eager Student"] = "Wissbegierig"
L["Barterer"] = "Tauschhändler"
L["Busy Bee"] = "Fleißiges Bienchen"
L["Devoted"] = "Hingebungsvoll"
L["Phoenix"] = "Phönix"
L["Epic Fortune"] = "Episches Glück"
L["Hoarder"] = "Hamsterer"
L["Master of a Craft"] = "Meister eines Handwerks"
L["Night Owl"] = "Nachteule"
L["Early Bird"] = "Frühaufsteher"
L["Regular"] = "Stammgast"
L["Homesick"] = "Heimweh"
L["Bad Day"] = "Rabenschwarzer Tag"
L["Marathon"] = "Marathon"
L["Well Rested"] = "Ausgeschlafen"
L["Globetrotter's Day"] = "Weltenbummlertag"
L["Slay %d creatures."] = "Erlege %d Kreaturen."
L["Slay %d of a single kind."] = "Erlege %d Kreaturen derselben Art."
L["Defeat %d bosses."] = "Besiege %d Bosse."
L["Slay %d rare creatures."] = "Erlege %d seltene Kreaturen."
L["Slay %d elite creatures."] = "Erlege %d Elitekreaturen."
L["Slay %d creatures in a single day."] = "Erlege %d Kreaturen an einem einzigen Tag."
L["Play %d days in a row without dying."] = "Spiele %d Tage am Stück, ohne zu sterben."
L["Visit %d regions."] = "Besuche %d Regionen."
L["Discover %d places."] = "Entdecke %d Orte."
L["Find %d landmarks."] = "Finde %d Sehenswürdigkeiten."
L["Visit %d capital cities."] = "Besuche %d Hauptstädte."
L["Enter %d dungeons."] = "Betritt %d Dungeons."
L["Walk %d kilometres."] = "Lauf %d Kilometer."
L["Take %d flights."] = "Flieg %d-mal."
L["Meet %d people."] = "Triff %d Personen."
L["Group with %d other adventurers."] = "Sei mit %d verschiedenen Abenteurern in einer Gruppe."
L["Do business with %d merchants."] = "Mach mit %d Händlern Geschäfte."
L["Visit %d trainers."] = "Besuche %d Lehrer."
L["Trade with %d players."] = "Handle mit %d Spielern."
L["Complete %d quests."] = "Schließe %d Quests ab."
L["Complete %d quests in a single day."] = "Schließe %d Quests an einem einzigen Tag ab."
L["Reach level %d."] = "Erreiche Stufe %d."
L["Keep this diary for %d days."] = "Führe dieses Tagebuch %d Tage lang."
L["Spend %d hours in the world."] = "Verbringe %d Stunden in der Welt."
L["Die %d times and rise again."] = "Stirb %d-mal und steh jedes Mal wieder auf."
L["Own %d gold."] = "Besitze %d Gold."
L["Find %d rare items."] = "Finde %d seltene Gegenstände."
L["Find %d epic items."] = "Finde %d epische Gegenstände."
L["Loot %d items."] = "Sammle %d Gegenstände ein."
L["Raise a skill to %d."] = "Bring eine Fertigkeit auf %d."
L["Jump %d times."] = "Springe %d-mal."
L["Be on the road between midnight and four o'clock."] = "Sei zwischen Mitternacht und vier Uhr unterwegs."
L["Be on the road before seven in the morning."] = "Sei vor sieben Uhr morgens unterwegs."
L["Talk to the same person %d times."] = "Sprich %d-mal mit derselben Person."
L["Use the hearthstone %d times."] = "Benutze den Ruhestein %d-mal."
L["Die %d times in a single day."] = "Stirb %d-mal an einem einzigen Tag."
L["Spend %d hours in the world on a single day."] = "Verbringe an einem einzigen Tag %d Stunden in der Welt."
L["Rest at %d places."] = "Raste an %d Orten."
L["Visit %d regions in a single day."] = "Besuche %d Regionen an einem einzigen Tag."
L["Up, up and away ..."] = "Hoch hinaus …"
L["When the moon stands highest ..."] = "Wenn der Mond am höchsten steht …"
L["The early bird catches the worm ..."] = "Der frühe Vogel fängt den Wurm …"
L["A familiar face ..."] = "Ein vertrautes Gesicht …"
L["There is no place like home ..."] = "Daheim ist es doch am schönsten …"
L["Not every day is a good day ..."] = "Nicht jeder Tag ist ein guter Tag …"
L["Just one more quest ..."] = "Nur noch eine Quest …"
L["Every journey needs a pause ..."] = "Jede Reise braucht eine Pause …"
L["So many roads, so little time ..."] = "So viele Wege, so wenig Zeit …"

-- ledger, quest book, collection, atlas
L["done"] = "erledigt"
L["open"] = "offen"
L["given up"] = "abgebrochen"
L["Collection"] = "Sammelalbum"
L["What is left to discover"] = "Was es noch zu entdecken gibt"
L["%d honour points"] = "%d Ehrenpunkte"
L["Famous places of Azeroth"] = "Berühmte Orte Azeroths"
L["Atlas"] = "Atlas"
L["Regions explored"] = "Erkundete Regionen"
L["Next rank: %s"] = "Nächster Rang: %s"
L["Dark places, rich rewards"] = "Finstere Orte, reiche Beute"
L["Secrets"] = "Geheimnisse"
L["Some honours stay hidden until I find them."] = "Manche Ehrungen bleiben verborgen, bis ich sie finde."
L["Click to open this part of the book."] = "Klicken, um diesen Teil des Buches aufzuschlagen."
L["Destination of the day"] = "Reiseziel des Tages"
L["I have not seen this place yet."] = "Diesen Ort habe ich noch nicht gesehen."
L["Click for all landmarks."] = "Klicken für alle Sehenswürdigkeiten."
L["I have seen every landmark. Remarkable!"] = "Ich habe wirklich alles gesehen. Respekt!"
L["%d of %d regions explored"] = "%d von %d Regionen erkundet"
L["Not yet explored"] = "Noch nicht erkundet"
L["Explored"] = "Erkundet"
L["Mouse wheel: zoom, drag: move, right click: reset"] = "Mausrad: zoomen, ziehen: verschieben, Rechtsklick: zurücksetzen"
L["Where I have been"] = "Wo ich schon war"
L["Click for the map of this region."] = "Klicken für die Karte dieser Region."

-- people register, companions
L["kills"] = "Kills"
L["days"] = "Tage"

-- treasure album, wanted posters
L["WANTED"] = "GESUCHT"
L["of %d kinds"] = "von %d Arten"
L["Next mark: %d slain"] = "Nächste Marke: %d erlegt"
L["Every mark reached"] = "Alle Marken erreicht"
L["Uncommon"] = "Ungewöhnlich"
L["Epic"] = "Episch"
L["Legendary"] = "Legendär"

-- tasks of the day, pop-ups, week in review
L["Slay %d creatures today."] = "Erlege heute %d Kreaturen."
L["Complete %d quests today."] = "Schließe heute %d Quests ab."
L["Meet %d new people."] = "Lerne %d neue Leute kennen."
L["Discover %d new places."] = "Entdecke %d neue Orte."
L["Walk %d kilometres today."] = "Lauf heute %d Kilometer."
L["Find an uncommon or better item."] = "Finde einen grünen Gegenstand oder etwas Besseres."
L["Visit the landmark %s."] = "Besuche die Sehenswürdigkeit %s."
L["Set foot in %s."] = "Reise %s."
L["Task of the day done: %s"] = "Tagesaufgabe erfüllt: %s"
L["All tasks of the day done! %d days in a row."] = "Alle Tagesaufgaben erfüllt! %d Tage in Folge."
L["All tasks of the day done!"] = "Alle Tagesaufgaben erfüllt!"
L["Tasks of the day"] = "Aufgaben des Tages"
L["Task of the day"] = "Tagesaufgabe"
L["Dungeon Crawler"] = "Dungeonläufer"
L["Finish %d dungeon runs."] = "Schließe %d Dungeondurchläufe ab."
L["Diligent"] = "Fleißig"
L["Do all tasks of the day on %d days."] = "Erfülle an %d Tagen alle Tagesaufgaben."
L["Dutiful"] = "Pflichtbewusst"
L["Do all tasks of the day %d days in a row."] = "Erfülle %d Tage in Folge alle Tagesaufgaben."
L["Open the diary"] = "Tagebuch aufschlagen"
L["Close"] = "Schließen"
L["Levels"] = "Stufen"
L["Kilometres"] = "Kilometer"
L["New places"] = "Neue Orte"
L["Honours"] = "Ehrungen"
L["Best day"] = "Bester Tag"
L["The book waits for new stories."] = "Das Buch wartet auf neue Geschichten."
L["Show a note for new discoveries"] = "Hinweis bei neuen Entdeckungen zeigen"
L["Weekly look back at login"] = "Wochenrückblick beim Einloggen"
L["Show when an item was first found in its tooltip"] = "Erstfund in der Gegenstandsinfo zeigen"
L["In the diary: first found on %s"] = "Im Tagebuch: zuerst gefunden am %s"
L["from %s"] = "von %s"

-- records, level timeline, gallery, nemeses, dungeon reports
L["Records"] = "Rekordbuch"
L["The best and the worst of days"] = "Die besten und die schlimmsten Tage"
L["Most creatures slain in a day"] = "Meiste Kills an einem Tag"
L["Most quests in a day"] = "Meiste Quests an einem Tag"
L["Most experience in a day"] = "Meiste Erfahrung an einem Tag"
L["Longest day in the world"] = "Längster Spieltag"
L["Longest walk in a day"] = "Weiteste Wanderung an einem Tag"
L["Most places discovered in a day"] = "Meiste neue Orte an einem Tag"
L["Most new faces in a day"] = "Meiste neue Gesichter an einem Tag"
L["Fastest level"] = "Schnellste Stufe"
L["Slowest level"] = "Langsamste Stufe"
L["Longest run without dying"] = "Längste Serie ohne Tod"
L["Darkest day"] = "Schwärzester Tag"
L["Level timeline"] = "Stufen-Zeitstrahl"
L["How long each level took"] = "Wie lange jede Stufe gedauert hat"
L["Played for these levels"] = "Spielzeit dafür"
L["Per level"] = "Pro Stufe"
L["No level-ups recorded yet."] = "Noch kein Stufenaufstieg aufgezeichnet."
L["Still on the way."] = "Noch unterwegs."
L["Reached the next level on day %d."] = "Nächste Stufe am Tag %d erreicht."
L["Gallery"] = "Galerie"
L["Moments, painted in the gear of their day"] = "Große Momente, gemalt in der Ausrüstung von damals"
L["The first painting waits for my first great moment."] = "Das erste Gemälde wartet auf meinen ersten großen Moment."
L["Nemeses"] = "Erzfeinde"
L["Nemesis number one"] = "Erzfeind Nummer eins"
L["Nobody has defeated me yet. Long may it last!"] = "Noch hat mich niemand erwischt. Hoffentlich bleibt das so!"
L["Killed me %d times"] = "Hat mich %d-mal getötet"
L["Revenge taken"] = "Rache vollzogen"
L["Score unsettled"] = "Rechnung offen"
L["I slew them %d times."] = "Ich habe sie %d-mal erlegt."
L["Dungeon reports"] = "Dungeon-Berichte"
L["No dungeon visited yet. The depths are waiting."] = "Noch keinen Dungeon von innen gesehen. Die Tiefen warten."
L["Duration"] = "Dauer"
L["Fallen"] = "Gefallen"
L["The group"] = "Die Gruppe"
L["Me"] = "Ich"
L["Nobody fell."] = "Niemand ist gefallen."

-- blocked functions
L["This game client does not allow addons to take screenshots. Screenshots at milestones are now switched off."] = "Dieser Spielclient erlaubt Addons keine Bildschirmfotos. Fotos bei Meilensteinen sind jetzt abgeschaltet."
L["The game blocked the function %s. Please tell the author."] = "Das Spiel hat die Funktion %s gesperrt. Sag dem Autor bitte Bescheid."

-- achievement pop-up
L["Honour earned"] = "Neue Ehrung"
L["Landmark discovered"] = "Sehenswürdigkeit entdeckt"
L["Next tier:"] = "Nächste Stufe:"
L["Every tier earned!"] = "Alle Stufen geschafft!"

-- ledger figures

-- durations
L["%dh %02dm"] = "%d Std. %02d Min."
L["%dm"] = "%d Min."

-- first times, family book, time capsule, gatherer's map, task of the week, search, the binding
L["First times"] = "Premieren"
L["First time"] = "Premiere"
L["Click for all first times."] = "Klicken für alle Premieren."
L["First creature slain"] = "Erste erlegte Kreatur"
L["First quest completed"] = "Erste erledigte Quest"
L["First level up"] = "Erster Stufenaufstieg"
L["First uncommon item"] = "Erster grüner Gegenstand"
L["First death"] = "Erster Tod"
L["First group"] = "Erste Gruppe"
L["First elite slain"] = "Erster Elitegegner"
L["First trade"] = "Erster Handel"
L["First hearthstone"] = "Erster Ruhestein"
L["First landmark"] = "Erste Sehenswürdigkeit"
L["First honour"] = "Erste Ehrung"
L["First rare item"] = "Erster blauer Gegenstand"
L["First rare creature"] = "Erste seltene Kreatur"
L["First flight"] = "Erster Flug"
L["First gold coin"] = "Erste Goldmünze"
L["First dungeon"] = "Erster Dungeon"
L["First boss"] = "Erster Boss"
L["First skill at 75"] = "Erste Fertigkeit auf 75"
L["First mount"] = "Erstes Reittier"
L["First epic item"] = "Erster epischer Gegenstand"

L["Family book"] = "Familienbuch"
L["%d characters on this account"] = "%d {Charakter|Charaktere} auf diesem Account"
L["me"] = "ich"
L["Last seen %s"] = "Zuletzt gesehen am %s"
L["Who got there first?"] = "Wer war zuerst da?"
L["Once I log in with my other characters, they will appear here."] = "Sobald ich mich mit meinen anderen Charakteren einlogge, tauchen sie hier auf."

L["Time capsule"] = "Zeitkapsel"
L["Letters to my future self"] = "Briefe an mein zukünftiges Ich"
L["Dear me, when you read this ..."] = "Liebes Ich, wenn du das hier liest …"
L["Seal the letter and open it ..."] = "Versiegeln und öffnen …"
L["in a week"] = "in einer Woche"
L["in a month"] = "in einem Monat"
L["at level %d"] = "auf Stufe %d"
L["Until then the letter stays sealed. Not even I can read it."] = "Bis dahin bleibt der Brief zu. Nicht mal ich kann ihn lesen."
L["No letters yet."] = "Noch keine Briefe."
L["Written on day %d, at level %d"] = "Geschrieben am Tag %d, auf Stufe %d"
L["Opened on %s"] = "Geöffnet am %s"
L["Sealed, opens on day %d"] = "Versiegelt, geht am Tag %d auf"
L["Sealed, opens at level %d"] = "Versiegelt, geht auf Stufe %d auf"
L["in %d days"] = "in %d {Tag|Tagen}"
L["A letter for later was sealed."] = "Einen Brief für später versiegelt."
L["A letter from the past has opened."] = "Ein Brief aus der Vergangenheit hat sich geöffnet."
L["Click to read the letter."] = "Klicken, um den Brief zu lesen."

L["Gatherer's map"] = "Fundorte"
L["Herbalism"] = "Kräuterkunde"
L["Mining"] = "Bergbau"
L["Skinning"] = "Kürschnerei"
L["Fishing"] = "Angeln"

L["Task of the week"] = "Wochenaufgabe"
L["Task of the week done: %s"] = "Wochenaufgabe erfüllt: %s"
L["Click for the next goals."] = "Klicken für die nächsten Ziele."
L["Slay %d creatures this week."] = "Erlege diese Woche %d Kreaturen."
L["Complete %d quests this week."] = "Schließe diese Woche %d Quests ab."
L["Walk %d kilometres this week."] = "Lauf diese Woche %d Kilometer."
L["Meet %d new people this week."] = "Lerne diese Woche %d neue Leute kennen."
L["Visit %d different regions this week."] = "Besuche diese Woche %d verschiedene Regionen."
L["Earn %d honour tiers this week."] = "Erreiche diese Woche %d Ehrungsstufen."
L["Finish a dungeon run this week."] = "Bring diese Woche einen Dungeon zu Ende."
L["Find %d new landmarks this week."] = "Finde diese Woche %d neue Sehenswürdigkeiten."
L["Week by Week"] = "Woche für Woche"
L["Complete %d tasks of the week."] = "Erfülle %d Wochenaufgaben."

L["Search the diary"] = "Tagebuch durchsuchen"

L["The binding"] = "Der Einband"
L["Gold marks on the spine"] = "Goldprägungen am Rücken"
L["One for every ten levels."] = "Eine für je zehn Stufen."

-- the bookplate on the endpaper
L["FROM THE LIBRARY OF"] = "AUS DER BIBLIOTHEK VON"

-- sayings of the day (start page)
L["Whoever wanders, gathers stories."] = "Wer wandert, sammelt Geschichten."
L["Every road starts at your own door."] = "Jeder Weg beginnt vor der eigenen Tür."
L["A full pack is light when the heart is lighter."] = "Ein voller Rucksack ist leicht, wenn das Herz noch leichter ist."
L["Maps show the way, but only feet know it."] = "Karten zeigen den Weg, aber kennen tun ihn nur die Füße."
L["The longest journey is the one you never write down."] = "Die längste Reise ist die, die man nie aufschreibt."
L["Ink fades slower than memory."] = "Tinte verblasst langsamer als Erinnerung."
L["A good campfire turns strangers into companions."] = "Ein gutes Lagerfeuer macht aus Fremden Gefährten."
L["The mountain does not care how tired you are. Just keep going."] = "Dem Berg ist egal, wie müde du bist. Hauptsache, du gehst weiter."
L["Today's detour is tomorrow's best story."] = "Der Umweg von heute ist die beste Geschichte von morgen."
L["Gold comes and goes, the story stays."] = "Gold kommt und geht, die Geschichte bleibt."
L["Count the days by friends, not by miles."] = "Zähl die Tage nach Freunden, nicht nach Meilen."
L["Even the smallest kobold guards a candle for someone."] = "Auch der kleinste Kobold hütet für irgendwen eine Kerze."
L["Resting is part of the road."] = "Rasten gehört zum Weg."
L["Fear is a map with too many blank spots."] = "Angst ist eine Karte mit zu vielen weißen Flecken."
L["Every scar has a page in this book."] = "Jede Narbe hat eine Seite in diesem Buch."
L["Look back now and then. The view is part of the journey."] = "Schau ab und zu zurück. Die Aussicht gehört zur Reise."
L["The wise traveller asks the innkeeper first."] = "Der kluge Reisende fragt zuerst den Wirt."
L["Rain on the road, sunshine in the story."] = "Regen auf dem Weg, Sonne in der Geschichte."
L["Whoever never falls never learns to get up."] = "Wer nie fällt, lernt nie aufzustehen."
L["A quest half done is still a step forward."] = "Eine halbe Quest ist immer noch ein Schritt nach vorn."
L["The horizon travels with you, which is why it never gets dull."] = "Der Horizont wandert mit, darum wird es nie langweilig."
L["Write it down, or it never happened."] = "Schreib es auf, sonst ist es nie passiert."
L["Old boots know more than new maps."] = "Alte Stiefel wissen mehr als neue Karten."
L["Courage is being afraid and saddling up anyway."] = "Mut heißt, Angst zu haben und trotzdem aufzusatteln."
L["Tomorrow the road will still be there. Tonight the fire is warm."] = "Morgen ist der Weg noch da. Heute Nacht ist das Feuer warm."
L["A traveller's purse is light, a traveller's diary is heavy."] = "Leicht ist der Beutel des Reisenden, schwer sein Tagebuch."
L["The best places are on no map."] = "Die schönsten Orte stehen auf keiner Karte."
L["Every hero once did not know the way."] = "Jeder Held kannte einmal den Weg nicht."
L["Share your bread, and the road shares its secrets."] = "Teil dein Brot, und der Weg teilt seine Geheimnisse."
L["The story is not over while a page is still blank."] = "Die Geschichte ist nicht zu Ende, solange noch eine Seite leer ist."

-- covered cards in the bestiary: kinds your other characters know
L["Not yet discovered"] = "Noch nicht entdeckt"
L["Known to %s"] = "%s kennt das schon"
L["%d to discover"] = "%d zu entdecken"
L["in the east"] = "im Osten"
L["in the south-east"] = "im Südosten"
L["in the south"] = "im Süden"
L["in the south-west"] = "im Südwesten"
L["in the west"] = "im Westen"
L["in the north-west"] = "im Nordwesten"
L["in the north"] = "im Norden"
L["in the north-east"] = "im Nordosten"
L["in the middle"] = "in der Mitte"
L["Screenshots at milestones: on"] = "Screenshots bei Meilensteinen: an"
L["Screenshots at milestones: off"] = "Screenshots bei Meilensteinen: aus"
L["Demo mode is off."] = "Demo-Modus ist aus."
L["Demo mode is on. Nothing you do now is written into your diary. Type /wfd demo again to leave."] = "Demo-Modus ist an. Was du jetzt tust, landet nicht in deinem Tagebuch. Mit /wfd demo kommst du wieder heraus."
L["I have died, but who did it slipped past the diary."] = "Gestorben bin ich schon, aber wer es war, ist dem Tagebuch entgangen."
L["Angler"] = "Angler"
L["Raise Fishing to %d."] = "Bring Angeln auf %d."
L["Big Catch"] = "Petri Heil"
L["Catch %d fish."] = "Fang %d Fische."
L["Field Medic"] = "Feldsanitäter"
L["Raise First Aid to %d."] = "Bring Erste Hilfe auf %d."
L["Camp Cook"] = "Lagerkoch"
L["Raise Cooking to %d."] = "Bring Kochkunst auf %d."
L["Sighted, not yet slain"] = "Gesichtet, noch nicht erlegt"
L["perhaps %s"] = "vielleicht %s"
L["I have been %s of this area least of all. Something may still be waiting there."] = "Am seltensten war ich hier %s unterwegs. Vielleicht wartet dort noch etwas."
L["Slay a rare creature."] = "Erlege eine seltene Kreatur."
L["Slay an elite creature."] = "Erlege eine Elite-Kreatur."
L["Visit a capital city."] = "Besuche eine Hauptstadt."
L["Take a flight."] = "Flieg einmal."
L["Group with another adventurer."] = "Geh mit jemandem in eine Gruppe."
L["Visit a trainer."] = "Besuche einen Lehrer."
L["Trade with another player."] = "Handle mit einem Spieler."
L["Complete a quest."] = "Schließe eine Quest ab."
L["Die once and rise again."] = "Stirb einmal und steh wieder auf."
L["Finish a dungeon run."] = "Schließe einen Dungeondurchlauf ab."
L["Do all tasks of the day on one day."] = "Erfülle an einem Tag alle Tagesaufgaben."
L["Complete a task of the week."] = "Erfülle eine Wochenaufgabe."
L["Find a rare item."] = "Finde einen seltenen Gegenstand."
L["Find an epic item."] = "Finde einen epischen Gegenstand."
L["Dear me, if you are reading this, you made it through the first week. Did you ever find out who was stealing the candles in the mine?"] = "Liebes Ich, wenn du das liest, hast du die erste Woche überstanden. Hast du je herausgefunden, wer die Kerzen in der Mine gestohlen hat?"
L["Marker set on the map: %s (%d, %d)"] = "Markierung auf der Karte gesetzt: %s (%d, %d)"
L["No marker can be set on this map."] = "Auf dieser Karte lässt sich keine Markierung setzen."
L["Click to set a marker on the map."] = "Klicken, um eine Markierung auf der Karte zu setzen."
L["Right-click for the map of this region."] = "Rechtsklick für die Karte dieser Region."
L["1 kind"] = "1 Art"
L["Discover a new place."] = "Entdecke einen neuen Ort."
L["Walk one kilometre today."] = "Lauf heute einen Kilometer."
L["Just play, I'll write along. Every day you play becomes a page in this book."] = "Spiel einfach los, ich schreibe mit. Aus jedem Tag, den du spielst, wird eine Seite in diesem Buch."
L["Discover %d flight paths."] = "Entdecke %d Flugrouten."
L["%d more and I am a connoisseur."] = "Noch %d, dann bin ich Kenner."
L["Connoisseur of this kind"] = "Kenner dieser Art"
L["First slain on day %d"] = "Zum ersten Mal erlegt am Tag %d"
L["Best loot"] = "Beste Beute"
L["Got me once."] = "Hat mich einmal erwischt."
L["Got me %d times."] = "Hat mich %d-mal erwischt."
L["Connoisseur"] = "Kenner"
L["Right-click to close."] = "Rechtsklick schließt."
L["bookmark"] = "Lesezeichen"
L["Goals and honour"] = "Ziele & Ruhm"
L["The world"] = "Die Welt"
L["Hunt and loot"] = "Jagd & Beute"
L["People and money"] = "Leute & Geld"
L["Keepsakes"] = "Andenken"
L["Best find for every slot"] = "Bester Fund für jeden Platz"
L["worn right now"] = "gerade angelegt"
L["Click to show only these."] = "Klicken, um nur diese zu zeigen."
L["Click to show all again."] = "Klicken, um wieder alle zu zeigen."
L["Ctrl-click to set or remove a bookmark here."] = "Strg-Klick setzt hier ein Lesezeichen oder nimmt es weg."
L["Click to open, right-click to remove."] = "Klicken zum Aufschlagen, Rechtsklick zum Entfernen."
L["I am here."] = "Hier bin ich."
L["Click for the hunting grounds of this area."] = "Klicken für die Jagdgründe dieses Gebiets."
L["%d more, then a connoisseur"] = "noch %d, dann Kenner"
L["%d kinds, %d slain"] = "%d {Art|Arten}, %d erlegt"
L["Hunting grounds"] = "Jagdgründe"
L["Versatile Hunter"] = "Vielseitiger Jäger"
L["Slay creatures of %d different types."] = "Erlege Kreaturen von %d verschiedenen Typen."
L["Slay 50 of each of %d kinds."] = "Erlege von %d Arten je 50."
L["Slay 50 of one kind."] = "Erlege 50 Kreaturen einer Art."
L["Quick on its feet, but it never looks back."] = "Flink auf den Beinen, aber es schaut nie zurück."
L["Its pelt would fetch a fair price in town."] = "Sein Fell brächte in der Stadt einen guten Preis."
L["Talks big, fights small."] = "Große Klappe, wenig dahinter."
L["Carried more coins than sense."] = "Hatte mehr Münzen als Verstand dabei."
L["Smells worse than it fights."] = "Riecht schlimmer, als es kämpft."
L["Dead once already. Twice is a habit."] = "Schon einmal tot gewesen. Zweimal ist Gewohnheit."
L["Burning eyes, burning temper."] = "Glühende Augen, glühendes Gemüt."
L["Whoever summoned this one owes me an apology."] = "Wer den beschworen hat, schuldet mir eine Entschuldigung."
L["Not alive, not dead, simply angry."] = "Nicht lebendig, nicht tot, einfach wütend."
L["Left nothing behind but a puddle of fury."] = "Hinterließ nichts als eine Pfütze voller Zorn."
L["Scales like armour. Mind the tail."] = "Schuppen wie eine Rüstung. Vorsicht vor dem Schwanz."
L["One day I will face its big brothers."] = "Eines Tages stelle ich mich seinen großen Brüdern."
L["The ground shook long after it fell."] = "Der Boden bebte noch lange, nachdem er gefallen war."
L["Big enough to have its own weather."] = "Groß genug für ein eigenes Wetter."
L["Gnomish work, no doubt. Loud and leaky."] = "Gnomenarbeit, ohne Zweifel. Laut und undicht."
L["It sparked, it whirred, it stopped."] = "Es funkte, es surrte, es blieb stehen."
L["It never stood a chance."] = "Es hatte nie eine Chance."
L["Small, harmless and now a footnote."] = "Klein, harmlos und jetzt eine Fußnote."
L["A strange creature. I made a note, just in case."] = "Ein seltsames Wesen. Ich habe es mir notiert, nur für den Fall."
L["Worth remembering, or at least worth writing down."] = "Einer Erinnerung wert, oder wenigstens einer Notiz."
L["Back"] = "Zurück"
L["Size: %d%%"] = "Größe: %d%%"
L["Next"] = "Weiter"
L["Keys"] = "Tasten"
L["Notifications"] = "Meldungen"
L["Important only"] = "Nur Wichtiges"
L["Quiet"] = "Still"
L["Important: levels, bosses, rare creatures and finds, dungeons, honours and letters."] = "Wichtig: Stufen, Bosse, seltene Kreaturen und Funde, Dungeons, Ehrungen und Briefe."
L["Home"] = "Pos1"
L["End"] = "Ende"
L["today's entry"] = "heutiger Tag"
L["Backspace"] = "Rücktaste"
L["back"] = "zurück"
L["Ctrl + mouse wheel"] = "Strg + Mausrad"
L["Ctrl + F"] = "Strg + F"
L["A key to open the book can be set in the game's key bindings, under AddOns."] = "Eine Taste zum Öffnen des Buches kannst du in der Tastaturbelegung des Spiels unter AddOns festlegen."
L["Right-click to go to a page."] = "Rechtsklick, um zu einer Seite zu springen."
L["%d new since I last read"] = "%d neu seit dem letzten Lesen"
L["Right-click for the settings."] = "Rechtsklick für die Einstellungen."
L["Drag to move this button."] = "Ziehen, um diesen Knopf zu verschieben."
L["Click to open."] = "Klicken zum Öffnen."
L["Moving code"] = "Umzugs-Code"
L["This code holds the whole diary of this character. Copy it with Ctrl+C and keep it somewhere safe, for example in a text file. On the other computer, open the same window with \"Read a moving code\" and paste it there."] = "Dieser Code enthält das ganze Tagebuch dieses Charakters. Kopiere ihn mit Strg+C und bewahre ihn sicher auf, zum Beispiel in einer Textdatei. Auf dem anderen PC öffnest du mit „Umzugs-Code einlesen“ das passende Fenster und fügst ihn dort ein."
L["The code could not be made."] = "Der Code konnte nicht erstellt werden."
L["%d days, %d characters. Now press Ctrl+C."] = "%d Tage, %d Zeichen. Jetzt Strg+C drücken."
L["Read a moving code"] = "Umzugs-Code einlesen"
L["Paste the moving code of this character with Ctrl+V. The diary written on this computer is then replaced by the one from the code, and the interface is reloaded."] = "Füge den Umzugs-Code dieses Charakters mit Strg+V ein. Das Tagebuch auf diesem PC wird dann durch das aus dem Code ersetzt und die Oberfläche neu geladen."
L["Waiting for a code ..."] = "Warte auf einen Code …"
L["Replace the diary and reload"] = "Tagebuch ersetzen und neu laden"
L["This is not a moving code of the diary."] = "Das ist kein Umzugs-Code des Tagebuchs."
L["The code is damaged or incomplete. Copy it again, all of it."] = "Der Code ist beschädigt oder unvollständig. Kopiere ihn noch einmal, und zwar ganz."
L["Diary of %s (%s), %d days, %d kinds of creatures, %d people."] = "Tagebuch von %s (%s), %d Tage, %d Kreaturenarten, %d Leute."
L["Careful: this code belongs to %s, but you are playing %s."] = "Achtung: Dieser Code gehört zu %s, du spielst aber %s."
L["The diary of this character on this computer will be replaced."] = "Das Tagebuch dieses Charakters auf diesem PC wird ersetzt."
L["Leave demo mode first."] = "Verlasse zuerst den Demo-Modus."
L["moving code of this character"] = "Umzugs-Code dieses Charakters"
L["read a moving code"] = "Umzugs-Code einlesen"
L["Moving to another computer"] = "Umzug auf einen anderen PC"
L["Make a moving code"] = "Umzugs-Code erstellen"
L["Or simply take the WTF folder of the game with you: it holds the diaries of all characters."] = "Oder nimm einfach den Ordner WTF aus dem Spielordner mit: Darin stecken die Tagebücher aller Charaktere."
L["A small window with today's figures, the tasks and the honours closest to their next tier. Drag it by its title, fold it with the minus."] = "Ein kleines Fenster mit den Zahlen von heute, den Aufgaben und den Ehrungen, die kurz vor der nächsten Stufe stehen. Am Titel verschieben, mit dem Minus einklappen."
L["Appearance"] = "Aussehen"
L["Click to open the diary there."] = "Klicken, um das Tagebuch dort aufzuschlagen."
L["Fold in or out"] = "Ein- oder ausklappen"
L["Leather and gold"] = "Leder und Gold"
L["Modern"] = "Modern"
L["Next honours"] = "Nächste Ehrungen"
L["Online"] = "Online"
L["Show the companion beside the game"] = "Begleitfenster neben dem Spiel zeigen"
L["If you enjoy the diary, you can support its development:"] = "Wenn dir das Tagebuch gefällt, kannst du die Entwicklung unterstützen:"
L["Support"] = "Unterstützung"
L["Size of the writing"] = "Schriftgröße"
L["Strong contrast"] = "Starker Kontrast"
L["Style of the book"] = "Stil des Buches"
L["The companion can be shown again in the settings or with /wfd companion."] = "Das Begleitfenster lässt sich in den Einstellungen oder mit /wfd companion wieder einblenden."
L["km"] = "km"
L["show or hide the companion"] = "Begleitfenster ein- oder ausblenden"
L["The diary found here belonged to an earlier character of the same name. It has been put aside and a new diary has been started for you. |cffffd100/wfd restore|r brings it back."] = "Das vorhandene Tagebuch gehörte einem früheren Charakter mit demselben Namen. Es wurde beiseitegelegt und für dich ein neues begonnen. |cffffd100/wfd restore|r holt es zurück."
L["bring back the diary put aside"] = "das beiseitegelegte Tagebuch zurückholen"
L["No diary has been put aside."] = "Es wurde kein Tagebuch beiseitegelegt."
L["The diary put aside is back. The interface is reloaded."] = "Das beiseitegelegte Tagebuch ist zurück. Die Oberfläche wird neu geladen."

-- Angler's log
L["Angler's log"] = "Anglerbuch"
L["Land %d different catches."] = "Zieh %d verschiedene Fänge an Land."
L["Casts"] = "Würfe"
L["Fish"] = "Fisch"
L["Treasure"] = "Schatz"
L["Junk"] = "Plunder"
L["Odds and ends"] = "Allerlei"
L["Nothing has bitten yet."] = "Noch hat nichts angebissen."
L["Waters and tackle"] = "Gewässer und Angelzeug"
L["Where it bites, and what I fished with"] = "Wo es beißt, und womit ich geangelt habe"
L["Waters"] = "Gewässer"
L["%d caught in %d casts"] = "%d gefangen in %d {Wurf|Würfen}"
L["Tackle"] = "Angelzeug"
L["%d casts"] = "%d {Wurf|Würfe}"
L["No fishing pole seen yet."] = "Noch keine Angelrute gesehen."
L["Casts with a lure"] = "Würfe mit Köder"
L["Casts in all"] = "Würfe insgesamt"
L["CAUGHT"] = "GEFANGEN"
L["Caught"] = "Gefangen"
L["Of all catches"] = "Anteil aller Fänge"
L["First catch"] = "Erster Fang"
L["Last catch"] = "Letzter Fang"
L["On a lure"] = "Mit Köder"
L["WHERE IT BIT"] = "WO ES ANBISS"
L["Next mark: %d caught"] = "Nächste Marke: %d gefangen"
L["New catch: %s"] = "Neuer Fang: %s"
L["Catch"] = "Fang"
L["Fish Lore"] = "Fischkunde"
L["Fishing pole"] = "Angelrute"
L["Lure"] = "Köder"
L["Fishing gear"] = "Angelkleidung"

-- 0.1.11: the today page, group pages, dog-ears, search filters, the companion's offer
L["Click to go to a page."] = "Klicken, um zu einer Seite zu springen."
L["Right-click for the contents."] = "Rechtsklick für das Inhaltsverzeichnis."
L["Click to set a bookmark here."] = "Klicken, um hier ein Lesezeichen zu setzen."
L["Click to remove the bookmark."] = "Klicken, um das Lesezeichen zu entfernen."
L["All %d bookmarks are in use. Remove one first."] = "Alle %d Lesezeichen sind belegt. Entferne zuerst eines."
L["Before the diary"] = "Vor dem Tagebuch"
L["open a part: today, bestiary, honour, ledger, atlas, settings ... or a day number"] = "einen Teil öffnen: heute, bestiarium, ehrenbuch, kassenbuch, atlas, einstellungen … oder eine Tagesnummer"
L["Parchment"] = "Pergament"
L["Parchment is bright, like old quest paper."] = "Pergament ist hell, wie altes Questpapier."
L["General"] = "Allgemein"
L["Tasks"] = "Aufgaben"
L["Day, week and month"] = "Tag, Woche und Monat"
L["Task of the month"] = "Monatsaufgabe"
L["Task of the month done: %s"] = "Monatsaufgabe erfüllt: %s"
L["Slay %d creatures this month."] = "Erlege diesen Monat %d Kreaturen."
L["Complete %d quests this month."] = "Schließe diesen Monat %d Quests ab."
L["Walk %d kilometres this month."] = "Lauf diesen Monat %d Kilometer."
L["Meet %d new people this month."] = "Lerne diesen Monat %d neue Leute kennen."
L["Visit %d different regions this month."] = "Besuche diesen Monat %d verschiedene Regionen."
L["Earn %d honour tiers this month."] = "Erreiche diesen Monat %d Ehrungsstufen."
L["Finish %d dungeon runs this month."] = "Bring diesen Monat %d Dungeons zu Ende."
L["Find %d new landmarks this month."] = "Finde diesen Monat %d neue Sehenswürdigkeiten."
L["Waypoint set: %s"] = "Wegpunkt gesetzt: %s"
L["Map controls"] = "Kartensteuerung"
L["Mouse wheel: zoom"] = "Mausrad: zoomen"
L["Drag: move the map"] = "Ziehen: Karte verschieben"
L["Right click: reset"] = "Rechtsklick: zurücksetzen"
L["New since I last read"] = "Neu seit dem letzten Lesen"
L["Fills as soon as there is something to tell."] = "Füllt sich, sobald es etwas zu erzählen gibt."
L["%d new moments"] = "%d neue Momente"
L["Names from the game (places, creatures, items) stay in the language of the game client."] = "Namen aus dem Spiel (Orte, Kreaturen, Gegenstände) bleiben in der Sprache des Spielclients."

L["%d days, %d kills, %d quests"] = "%d {Tag|Tage}, %d {Kill|Kills}, %d {Quest|Quests}"

-- memories and anniversaries
L["A memory"] = "Erinnerung"
L["Read that day (day %d)"] = "Diesen Tag lesen (Tag %d)"
L["The diary's birthday"] = "Geburtstag des Tagebuchs"
L["%d hours in the world"] = "%d Stunden in der Welt"
L["Anniversary"] = "Jubiläum"
L["Nothing from earlier days to remember today."] = "Für heute gibt es noch keine Erinnerung an frühere Tage."
L["A memory as a note at login"] = "Erinnerung als Notiz beim Einloggen"
L["show today's memory again"] = "die Erinnerung von heute noch einmal zeigen"
loc.narrator.memory = {
    years = "{Heute vor einem Jahr|Heute vor %d Jahren}",
    days = "Vor %d Tagen",
    intro = {
        "%s war ich <in>.",
        "%s war ich <in> unterwegs.",
    },
    first = "Und eine Premiere: %s.",
}
loc.narrator.jubilee = {
    born = "Es ist {ein Jahr|%d Jahre} her, dass ich die erste Seite dieses Tagebuchs geschrieben habe.",
    hours = "Schon %d Stunden in der Welt unterwegs. Da kommt einiges an Weg zusammen.",
    level = "Es ist {ein Jahr|%d Jahre} her, dass ich Stufe %d erreicht habe.",
}

-- fate: every death
L["Fate"] = "Schicksal"
L["Every fall on the way"] = "Jeder Sturz unterwegs"
L["Places of death"] = "Orte des Todes"
L["Last death"] = "Letzter Tod"
L["Every death"] = "Alle Tode"
L["Cause unknown"] = "Ursache unbekannt"
L["Group: %d"] = "Gruppe: %d"
L["Stubborn"] = "Hartnäckig"
L["Defeat a foe that has defeated me three times."] = "Besiege einen Gegner, der mich dreimal besiegt hat."

-- the journey replayed on the atlas
L["My journey, day by day"] = "Meine Reise, Tag für Tag"
L["Day by day, from the first step to today."] = "Tag für Tag, vom ersten Schritt bis heute."
L["Pause"] = "Pause"
L["Keep the picture"] = "Bild festhalten"
L["Drag to go to a day."] = "Ziehen, um zu einem Tag zu springen."
L["Esc ends the replay."] = "Esc beendet die Wiedergabe."
L["This game client does not allow addons to take screenshots."] = "Dieser Spielclient erlaubt Addons keine Screenshots."
L["kill"] = "Kill"
L["day"] = "Tag"
L["Nothing slain here yet."] = "Hier noch nichts erlegt."
L["No places discovered here yet."] = "Hier noch keine Orte entdeckt."
L["Every first, with its day and place"] = "Jede Premiere, mit Tag und Ort"
L["Leather and gold is the classic book. Modern is flat and calm, strong contrast makes all writing brighter."] = "Leder und Gold ist das klassische Buch. Modern ist schlicht und ruhig, starker Kontrast macht alle Schrift heller."
L["Still to come"] = "Noch offen"
L["%d still to find"] = "noch %d zu entdecken"
L["No nemesis yet: nobody has defeated me so far."] = "Noch kein Erzfeind: bisher hat mich niemand besiegt."
L["Data"] = "Daten"
L["Library"] = "Bibliothek"
L["Books I read along the way"] = "Bücher, die ich unterwegs gelesen habe"
L["Book"] = "Buch"
L["Note"] = "Notiz"
L["%d books on the shelf"] = "%d {Buch|Bücher} im Regal"
L["To read later"] = "Zum späteren Lesen"
L["The shelf is empty. Every book, note and plaque I read will stand here."] = "Das Regal ist leer. Jedes Buch, jede Notiz und jede Tafel, die ich lese, steht bald hier."
L["Pages are missing: read the rest to complete this book."] = "Es fehlen Seiten: lies den Rest, um das Buch zu vervollständigen."
L["Read by %s on %s"] = "Gelesen von %s am %s"
L["Read later"] = "Später lesen"
L["Bookworm"] = "Bücherwurm"
L["Read %d books, notes and plaques."] = "Lies %d Bücher, Notizen und Tafeln."
L["Read a book, a note or a plaque."] = "Lies ein Buch, eine Notiz oder eine Tafel."
L["Scholar"] = "Gelehrter"
L["Read %d books to the last page."] = "Lies %d Bücher bis zur letzten Seite."
L["Read a book to the last page."] = "Lies ein Buch bis zur letzten Seite."
L["My title"] = "Mein Titel"
L["In the showcase"] = "In der Vitrine"
L["Showcase"] = "Vitrine"
L["Click to make this my title."] = "Klicken, um dies zu meinem Titel zu machen."
L["Click to give up this title."] = "Klicken, um diesen Titel abzulegen."
L["Right-click to put it in the showcase."] = "Rechtsklick, um sie in die Vitrine zu stellen."
L["Right-click to take it out of the showcase."] = "Rechtsklick, um sie aus der Vitrine zu nehmen."
L["Steel sharpened, name written down."] = "Der Stahl ist geschliffen, der Name steht im Buch."
L["The road is longer, and so is the map."] = "Der Weg wird länger, und die Karte auch."
L["Strangers become faces in the book."] = "Aus Fremden werden Gesichter im Buch."
L["Another line in the story of this life."] = "Eine weitere Zeile in der Geschichte dieses Lebens."
L["Not every treasure shines at first."] = "Nicht jeder Schatz glänzt gleich."
L["Some pages only open for the curious."] = "Manche Seiten öffnen sich nur den Neugierigen."
L["Hall of fame"] = "Ruhmeshalle"
L["Set a savings goal"] = "Sparziel setzen"
L["Click to change the goal."] = "Klick, um das Ziel zu ändern."
L["Right-click to take the goal away."] = "Rechtsklick nimmt das Ziel weg."
L["My own goals"] = "Meine eigenen Ziele"
L["Remove this goal"] = "Dieses Ziel entfernen"
L["What I want to do next goes here, ticked off when it is done."] = "Was ich als Nächstes vorhabe, kommt hierher und wird abgehakt, wenn es erledigt ist."
L["Add a goal"] = "Ziel hinzufügen"
L["What do I want to do next?"] = "Was will ich als Nächstes tun?"
L["%d days with entries"] = "%d {Tag|Tage} mit Einträgen"
L["%d levels gained"] = "%d {Stufe|Stufen} gewonnen"
L["A year of travel in figures"] = "Ein Reisejahr in Zahlen"
L["Best month: %s with %d kills"] = "Bester Monat: %s mit %d Kills"
L["Busiest day: %s with %d kills"] = "Fleißigster Tag: %s mit %d Kills"
L["Days"] = "Tage"
L["Month by month"] = "Monat für Monat"
L["The first year is still being written."] = "Das erste Jahr wird noch geschrieben."
L["Time online: %s"] = "Online: %s"
L["Year %d"] = "Jahr %d"
L["Year book"] = "Jahrbuch"
L["%d mounts"] = "%d {Reittier|Reittiere}"
L["%d rides"] = "%d {Ritt|Ritte}"
L["%d factions"] = "%d {Fraktion|Fraktionen}"
L["%d years ago today, %s brought me down in %s."] = "Vor %d {Jahr|Jahren} an diesem Tag hat mich %s in %s niedergestreckt."
L["%d years ago today I fell in %s."] = "Vor %d {Jahr|Jahren} an diesem Tag bin ich in %s gefallen."
L["First ridden on day %d"] = "Zum ersten Mal geritten am Tag %d"
L["Into the chat"] = "In den Chat"
L["Most days were: %s (%d)"] = "Am häufigsten: %s, an %d Tagen"
L["Mounts"] = "Reittiere"
L["My week: %d kills, %d quests, %s km, %d levels, %d new places."] = "Meine Woche: %d Kills, %d Quests, %s km, %d Stufen, %d neue Orte."
L["Narrow down the days: z:region  lv:20-30  d:30 (the last 30 days)"] = "Tage eingrenzen: z:Region  lv:20-30  d:30 (die letzten 30 Tage)"
L["Last %d days"] = "Letzte %d Tage"
L["Only days:"] = "Nur Tage:"
L["yesterday %s"] = "gestern %s"
L["Reputation"] = "Ruf"
L["Reputation steps up: %d"] = "Rufstufen gestiegen: %d"
L["Seen on day %d as %s"] = "Gesehen am Tag %d als %s"
L["The copy from before the update to version %s is back. The interface is reloaded."] = "Die Kopie von vor dem Update auf Version %s ist zurück. Die Oberfläche wird neu geladen."
L["The first ride is still to come."] = "Der erste Ritt steht noch aus."
L["There is no copy from before an update."] = "Es gibt keine Kopie von vor einem Update."
L["A day of battle"] = "Ein Tag der Schlacht"
L["A day on the road"] = "Ein Tag auf der Straße"
L["A day of quests"] = "Ein Tag der Quests"
L["A day of fortune"] = "Ein Glückstag"
L["A quiet day"] = "Ein ruhiger Tag"
L["A day of mourning"] = "Ein Trauertag"
L["Every mount, and the day it was first ridden"] = "Jedes Reittier und der Tag, an dem es zum ersten Mal geritten wurde"
L["How the factions came to see me"] = "Wie die Fraktionen mich kennenlernten"
L["bring back the copy from before the last update"] = "die Kopie von vor dem letzten Update zurückholen"
L["Drag to move."] = "Zum Verschieben ziehen."
L["The notes are back at the top of the screen."] = "Die Meldungen erscheinen wieder oben am Bildschirm."
L["put the notes back at the top of the screen"] = "die Meldungen wieder an den oberen Bildschirmrand setzen"
L["Show a note to move it"] = "Meldung zum Verschieben zeigen"
L["Put the notes back at the top"] = "Meldungen wieder nach oben setzen"
L["Pop-up notes"] = "Hinweise"
L["Mouse wheel changes the size."] = "Das Mausrad ändert die Größe."
L["All landmarks"] = "Alle Sehenswürdigkeiten"
L["All tasks and own goals"] = "Alle Aufgaben und eigenen Ziele"
L["Bookmarks"] = "Lesezeichen"
L["Change the language?"] = "Sprache wechseln?"
L["Commands"] = "Befehle"
L["Continue reading: %s"] = "Weiterlesen: %s"
L["Corner at the bottom right"] = "Ecke unten rechts"
L["Ctrl + mouse wheel changes the size of everything."] = "Strg + Mausrad ändert die Größe von allem."
L["Drag to change the size of the window."] = "Ziehen, um die Größe des Fensters zu ändern."
L["Escape"] = "Escape"
L["Every honour is at its highest tier."] = "Jede Ehrung ist auf ihrer höchsten Stufe."
L["Every landmark seen"] = "Alle Sehenswürdigkeiten gesehen"
L["Gold today"] = "Gold heute"
L["Help"] = "Hilfe"
L["It can no longer be moved or resized by mistake."] = "Dann lässt es sich nicht mehr aus Versehen verschieben oder in der Größe ändern."
L["Keys while the mouse is over the window"] = "Tasten, solange die Maus über dem Fenster ist"
L["Keys, mouse and commands"] = "Tasten, Maus und Befehle"
L["Lock the window"] = "Fenster sperren"
L["Mouse"] = "Maus"
L["No tasks today."] = "Heute gibt es keine Aufgaben."
L["Nothing to remember on this day yet. In a year, this card tells what happened today."] = "Für diesen Tag gibt es noch keine Erinnerung. In einem Jahr steht hier, was heute passiert ist."
L["Open the settings"] = "Einstellungen öffnen"
L["Read today's entry"] = "Heutigen Eintrag lesen"
L["Reload now"] = "Jetzt neu laden"
L["Reset the position and size"] = "Position und Größe zurücksetzen"
L["Right-click a bookmark in the register"] = "Rechtsklick auf ein Lesezeichen im Register"
L["Set a waypoint"] = "Wegpunkt setzen"
L["Show all keys and commands"] = "Alle Tasten und Befehle zeigen"
L["Size of the window"] = "Größe des Fensters"
L["Style, size of the writing, language and data are in the settings of the diary."] = "Stil, Schriftgröße, Sprache und Daten stehen in den Einstellungen des Tagebuchs."
L["The window"] = "Das Fenster"
L["closes what lies on top, then the window"] = "schließt, was obenauf liegt, dann das Fenster"
L["drag to change the size of the window"] = "ziehen, um die Größe des Fensters zu ändern"
L["drag to move the window"] = "ziehen, um das Fenster zu verschieben"
L["list the commands in the chat"] = "die Befehle im Chat auflisten"
L["size of the window"] = "Größe des Fensters"
L["By area"] = "Nach Gebiet"
L["By kind"] = "Nach Art"
L["By water"] = "Nach Gewässer"
L["Closest to the next card"] = "Nächste Karte zuerst"
L["Connoisseurs"] = "Kenner"
L["Filter by name"] = "Nach Namen filtern"
L["Kinds"] = "Arten"
L["Last slain"] = "Zuletzt erlegt"
L["Most caught"] = "Am häufigsten gefangen"
L["Most slain"] = "Am häufigsten erlegt"
L["Newest first"] = "Neueste zuerst"
L["Nothing here yet."] = "Hier ist noch nichts."
L["Nothing matches this choice."] = "Nichts passt zu dieser Auswahl."
L["Previous"] = "Vorherige"
L["Rare and bosses"] = "Selten und Bosse"
L["Still to find"] = "Noch zu finden"
L["To discover"] = "Zu entdecken"
L["Where the line was cast, and with what"] = "Wo die Angel ausgeworfen wurde, und womit"
L["A to Z"] = "A bis Z"
L["Done"] = "Erledigt"
L["Flight masters"] = "Flugmeister"
L["Given up"] = "Abgebrochen"
L["Merchants"] = "Händler"
L["Met last"] = "Zuletzt getroffen"
L["Most spoken to"] = "Am häufigsten gesprochen"
L["Open"] = "Offen"
L["Quest givers"] = "Questgeber"
L["Regulars"] = "Stammgäste"
L["Trainers"] = "Lehrer"
L["Best first"] = "Beste zuerst"
L["Best per slot"] = "Bestes je Platz"
L["By category"] = "Nach Kategorie"
L["By slot"] = "Nach Platz"
L["Closest to the next tier"] = "Nächste Stufe zuerst"
L["Earned"] = "Errungen"
L["In progress"] = "In Arbeit"
L["Secret"] = "Geheim"
L["Tiers"] = "Stufen"
L["Title"] = "Titel"
L["Worn now"] = "Gerade getragen"
L["%d goals at most: tick one off or remove it first."] = "Höchstens %d Ziele: erst eines abhaken oder entfernen."
L["%d new"] = "%d neu"
L["%d parts"] = "%d Teile"
L["Reload the interface"] = "Oberfläche neu laden"
L["Type /reload to finish."] = "Zum Abschluss /reload eingeben."
L["%d bosses"] = "%d {Boss|Bosse}"
L["%d fallen"] = "%d gefallen"
L["By dungeon"] = "Nach Dungeon"
L["By foe"] = "Nach Gegner"
L["By level"] = "Nach Stufe"
L["Creatures"] = "Kreaturen"
L["Dungeons, cities and other places of their own"] = "Dungeons, Städte und andere Orte mit eigener Karte"
L["Fastest first"] = "Schnellste zuerst"
L["Finds"] = "Fundorte"
L["First ridden"] = "Nach erstem Ritt"
L["First ride"] = "Erster Ritt"
L["Graves"] = "Gräber"
L["Highest standing"] = "Höchster Ruf zuerst"
L["Most kills"] = "Meiste Kills"
L["Most rides"] = "Meiste Ritte"
L["Most together"] = "Am meisten gemeinsam"
L["Nobody fell"] = "Niemand gefallen"
L["Other places"] = "Andere Orte"
L["Remove"] = "Entfernen"
L["Resting places"] = "Rastplätze"
L["Rides"] = "Ritte"
L["Show all %d days"] = "Alle %d Tage zeigen"
L["Show fewer"] = "Weniger zeigen"
L["Show on the world map"] = "Auf der Weltkarte zeigen"
L["With fallen"] = "Mit Gefallenen"
L["World map"] = "Weltkarte"
L["Chapters"] = "Kapitel"
L["Day %d of %d"] = "Tag %d von %d"
L["Day after"] = "Tag danach"
L["Day before"] = "Tag davor"
L["Go to day"] = "Gehe zu Tag"
L["Remove the bookmark"] = "Lesezeichen entfernen"
L["Set a bookmark"] = "Lesezeichen setzen"
L["Bosses and rares"] = "Bosse und Seltene"
L["Experienced"] = "Erlebt"
L["Oldest first"] = "Älteste zuerst"
L["Places"] = "Orte"
L["Books"] = "Bücher"
L["Found"] = "Gefunden"
L["Pages are missing"] = "Seiten fehlen"
L["Plaques"] = "Tafeln"
L["Button below a day"] = "Knopf unter einem Tag"
L["search the diary"] = "im Tagebuch suchen"
L["Change the letter"] = "Brief ändern"
L["Write a letter"] = "Brief schreiben"
L["Click to read the week."] = "Klicken, um die Woche zu lesen."
L["Week after"] = "Woche danach"
L["Week before"] = "Woche davor"
L["%d companions removed."] = "%d Gefährten entfernt."
L["%d companions would be removed (strangers from battlegrounds): %s"] = "%d Gefährten würden entfernt (Fremde aus Schlachtfeldern): %s"
L["Choose a style that suits you"] = "Einen passenden Stil wählen"
L["First steps"] = "Erste Schritte"
L["Lock the companion in place"] = "Begleiter festsetzen"
L["Lock the minimap button"] = "Knopf an der Minikarte festsetzen"
L["No companions to remove."] = "Keine Gefährten zum Entfernen gefunden."
L["Put the card away"] = "Karte weglegen"
L["Read a day in the diary"] = "Einen Tag im Tagebuch lesen"
L["Search the diary (Ctrl + F)"] = "Im Tagebuch suchen (Strg + F)"
L["Set a bookmark below a day"] = "Ein Lesezeichen unter einem Tag setzen"
L["The mouse wheel over its title changes its size."] = "Das Mausrad über seinem Titel ändert seine Größe."
L["Type /wfd cleanup yes to remove them."] = "Mit /wfd cleanup yes werden sie entfernt."
L["find strangers from battlegrounds among the companions"] = "Fremde aus Schlachtfeldern unter den Gefährten finden"
L["list what the game blocked"] = "zeigen, was das Spiel blockiert hat"
L["open the look back at the week"] = "den Wochenrückblick öffnen"
L["Change the goal"] = "Ziel ändern"
L["In this place the game keeps secret what the creatures look like."] = "An diesem Ort hält das Spiel geheim, wie die Kreaturen aussehen."
L["Place discovered"] = "Ort entdeckt"
L["%s already found this place."] = "%s hat diesen Ort schon gefunden."
L["Parts"] = "Teile"
L["Nothing found under %s."] = "Nichts gefunden unter %s."
L["Search everywhere (%d)"] = "Überall suchen (%d)"
L["No day fits these filters."] = "Kein Tag passt zu diesen Filtern."
L["Nothing found. Try a shorter word, or a name the way the diary writes it."] = "Nichts gefunden. Versuch ein kürzeres Wort oder einen Namen so, wie das Tagebuch ihn schreibt."
L["Undo"] = "Rückgängig"
L["Bookmark removed: %s"] = "Lesezeichen entfernt: %s"
L["Bookmark set: %s"] = "Lesezeichen gesetzt: %s"
L["The diary does not know \"%s\"."] = "Das Tagebuch kennt \"%s\" nicht."
L["Left / right arrow"] = "Pfeil links / rechts"
L["Up / down arrow, Page up / down"] = "Pfeil hoch / runter, Bild auf / ab"
L["scroll the open page"] = "scrollt die offene Seite"
L["Alt + left / right arrow"] = "Alt + Pfeil links / rechts"
L["back and forward"] = "zurück und vor"
L["Mouse buttons 4 and 5"] = "Maustasten 4 und 5"
L["removes it (the note at the foot can undo it)"] = "entfernt es (der Hinweis unten kann es rückgängig machen)"
L["Mouse wheel on the companion"] = "Mausrad auf dem Begleiter"
L["size of the companion"] = "Größe des Begleiters"
L["Mouse wheel on a note"] = "Mausrad auf einer Meldung"
L["size of the notes"] = "Größe der Meldungen"
L["Right-click a note"] = "Rechtsklick auf eine Meldung"
L["closes it without opening the diary"] = "schließt sie, ohne das Tagebuch zu öffnen"
L["Reset filter"] = "Filter zurücksetzen"
L["No first time yet. They come by themselves while I play."] = "Noch kein erstes Mal. Sie kommen beim Spielen von selbst."
L["When the window opens"] = "Beim Öffnen des Fensters"
L["Where I left it"] = "Wo ich aufgehört habe"
L["Back always leads to where the window was left, also after /reload."] = "Zurück führt immer dorthin, wo das Fenster verlassen wurde, auch nach /reload."
L["The cover"] = "Der Einband"
L["Never"] = "Nie"
L["Only the very first time"] = "Nur beim allerersten Mal"
L["After every login"] = "Nach jedem Einloggen"
L["Switched off, no note comes at all; the diary still writes everything down."] = "Ausgeschaltet kommt gar keine Meldung; das Tagebuch schreibt trotzdem alles auf."
L["Place of the notes"] = "Ort der Meldungen"
L["Place and size"] = "Ort und Größe"
L["The companion"] = "Der Begleiter"
L["Backups and tidying up"] = "Sicherungen und Aufräumen"
L["Bring back the diary put aside"] = "Beiseitegelegtes Tagebuch zurückholen"
L["Bring back the copy from before the update"] = "Kopie von vor dem Update zurückholen"
L["Remove strangers from battlegrounds"] = "Fremde aus Schlachtfeldern entfernen"
L["A diary is put aside when another character's diary was found here; a copy is kept for 30 days when an update changes how the diary is stored."] = "Ein Tagebuch wird beiseitegelegt, wenn hier das Tagebuch eines anderen Charakters gefunden wurde; eine Kopie bleibt 30 Tage, wenn ein Update ändert, wie das Tagebuch gespeichert wird."
L["Bring back"] = "Zurückholen"
L["The diary written now is put aside in its place. The interface is reloaded."] = "Das jetzt geschriebene Tagebuch wird an seiner Stelle beiseitegelegt. Die Oberfläche wird neu geladen."
L["%d more"] = "%d weitere"
L["Accepted"] = "Angenommen"
L["Click for the calling card."] = "Klicken für die Visitenkarte."
L["Click: the report. Right-click: the day."] = "Klicken: Bericht. Rechtsklick: der Tag."
L["Days together"] = "Gemeinsame Tage"
L["Given"] = "Gegeben"
L["Grouped"] = "In Gruppe"
L["Handed in"] = "Abgegeben"
L["Handed in to"] = "Abgegeben bei"
L["It is written down by itself the first time it happens."] = "Es wird von selbst aufgeschrieben, wenn es zum ersten Mal geschieht."
L["Last trade"] = "Letzter Handel"
L["Received"] = "Erhalten"
L["Reward"] = "Belohnung"
L["Steps"] = "Stufen"
L["Trades"] = "Handel"
L["All %d quests"] = "Alle %d Quests"
L["Click to read the first day of this month."] = "Klicken, um den ersten Tag dieses Monats zu lesen."
L["Click: the report."] = "Klicken: Bericht."
L["Click to edit."] = "Klicken zum Bearbeiten."
L["Click: %s"] = "Klicken: %s"
L["Edit the goal"] = "Ziel bearbeiten"
L["Goal removed: %s"] = "Ziel entfernt: %s"
L["Tick off"] = "Abhaken"
L["%d still to come"] = "noch %d zu erleben"
L["A faction is noted as soon as my standing with it changes, and its steps appear here."] = "Eine Fraktion wird notiert, sobald sich mein Ruf bei ihr ändert, und ihre Stufen erscheinen hier."
L["Every quest I take is written down here: who gave it, where, and what it brought."] = "Jede Quest, die ich annehme, steht hier: wer sie mir gab, wo und was sie einbrachte."
L["Click to show them one by one."] = "Klicken zeigt sie einzeln."
L["Every coin I earn or spend is drawn here, day by day."] = "Jede Münze, die ich verdiene oder ausgebe, wird hier Tag für Tag gezeichnet."
L["Every creature I slay gets its card here: where it lives, how often it fell, what it left behind."] = "Jede Kreatur, die ich erlege, bekommt hier ihre Karte: wo sie lebt, wie oft sie fiel, was sie zurückließ."
L["Every find of uncommon quality or better is kept here, with its day and who dropped it."] = "Jeder Fund ab ungewöhnlicher Qualität wird hier verwahrt, mit seinem Tag und wer ihn fallen ließ."
L["Every visit to a dungeon gets its report: the group, the bosses, the loot, who fell."] = "Jeder Besuch in einem Dungeon bekommt seinen Bericht: die Gruppe, die Bosse, die Beute, wer fiel."
L["Fish with a rod anywhere: every new catch gets its card here."] = "Angle irgendwo mit einer Angel: Jeder neue Fang bekommt hier seine Karte."
L["No boss fell this time."] = "Diesmal fiel kein Boss."
L["Not set yet"] = "Noch offen"
L["Nothing worth keeping this time."] = "Diesmal nichts, was sich aufzuheben lohnt."
L["Everyone I speak to gets a calling card here: merchants, trainers, quest givers."] = "Jeder, mit dem ich spreche, bekommt hier eine Visitenkarte: Händler, Lehrer, Questgeber."
L["The diary writes itself while I play: every day gets its page, told as a story."] = "Das Tagebuch schreibt sich beim Spielen von selbst: Jeder Tag bekommt seine Seite, als Geschichte erzählt."
L["No longer read later"] = "Nicht mehr später lesen"
L["Size of the notes"] = "Größe der Meldungen"
L["Turn the leaves visibly"] = "Seiten sichtbar umblättern"
L["Notebook"] = "Notizbuch"
L["New page"] = "Neue Seite"
L["Untitled"] = "Ohne Titel"
L["Remove this page"] = "Diese Seite entfernen"
L["Page removed."] = "Seite entfernt."
L["Changed %s"] = "Geändert %s"
L["Write here ..."] = "Hier schreiben ..."
L["Pages"] = "Seiten"
L["%d {fish|fish} of %d {kind|kinds} have gone onto my hook so far."] = "Bisher hingen %d {Fisch|Fische} in %d {Art|Arten} an meinem Haken."
L["I have met %d {person|people} on my way. I talked to %s most often."] = "Unterwegs habe ich %d {Person|Leute} getroffen. Am meisten sprach ich mit %s."
L["I have finished %d {quest|quests} so far, and %d {is|are} still waiting."] = "Bisher habe ich %d {Quest|Quests} abgeschlossen, %d {wartet|warten} noch."
L["My diary holds %d {milestone|milestones} from %d {day|days}."] = "Mein Tagebuch hält %d {Meilenstein|Meilensteine} aus %d {Tag|Tagen} fest."
L["%d of %d first times are behind me."] = "%d von %d ersten Malen liegen hinter mir."
L["%d great {moment hangs|moments hang} in my gallery."] = "In meiner Galerie {hängt|hängen} %d große {Moment|Momente}."
L["I have found %d of %d landmarks."] = "Ich habe %d von %d Sehenswürdigkeiten gefunden."
L["%d {book, note or plaque stands|books, notes and plaques stand} on my shelf."] = "In meinem Regal {steht|stehen} %d {Buch, Notiz oder Tafel|Bücher, Notizen und Tafeln}."
L["I have travelled with %d {companion|companions}."] = "Ich war mit %d {Gefährten|Gefährten} unterwegs."
L["%d {mount has|mounts have} carried me so far."] = "Bisher {hat|haben} mich %d {Reittier|Reittiere} getragen."
L["%d {faction knows|factions know} my name."] = "%d {Fraktion kennt|Fraktionen kennen} meinen Namen."
L["I went into dungeons %d {time|times}, into %d different {one|ones}."] = "Ich war %d-mal in Dungeons, in %d {verschiedenem|verschiedenen}."
L["I have died %d {time|times}. %s got me most often."] = "Ich bin %d-mal gestorben. Am häufigsten erwischte mich %s."
L["%d {treasure has|treasures have} found {its|their} way into my bags."] = "%d {Schatz hat|Schätze haben} den Weg in meine Taschen gefunden."
L["I have earned %d of %d tiers of honour."] = "Ich habe %d von %d Ehrenstufen errungen."
L["%d of %d"] = "%d von %d"
L["Order and search"] = "Ordnen und suchen"
L["All characters"] = "Alle Charaktere"
L["Slain by my characters"] = "Von meinen Charakteren erlegt"
L["Caught by my characters"] = "Von meinen Charakteren gefangen"
L["My other characters count once they have been logged in with this version."] = "Meine anderen Charaktere zählen mit, sobald sie mit dieser Version einmal eingeloggt waren."
L["My own card"] = "Meine eigene Karte"
L["At a glance"] = "Auf einen Blick"
L["The road ahead"] = "Der Weg vor mir"
L["My way: %s"] = "Mein Weg: %s"

-- 0.4.1: errors noted quietly, the creature tooltip, the menu of the minimap button
L["Something went wrong and was noted. /wfd errors shows it."] = "Etwas ist schiefgegangen und wurde notiert. /wfd errors zeigt es."
L["The list of errors is empty again."] = "Die Fehlerliste ist wieder leer."
L["No errors noted."] = "Keine Fehler notiert."
L["Show in a creature's tooltip how often it fell"] = "Im Tooltip einer Kreatur zeigen, wie oft sie fiel"
L["A note for today"] = "Eine Notiz für heute"
L["Right-click for a menu."] = "Rechtsklick für ein Menü."
L["Click to open. Right-click: its parts."] = "Klicken zum Öffnen. Rechtsklick: die Teile."
L["The whole book grows or shrinks: with Ctrl + mouse wheel, or drag its corner at the bottom right."] = "Das ganze Buch wird größer oder kleiner: mit Strg + Mausrad oder durch Ziehen an seiner Ecke unten rechts."
L["(continued)"] = "(Forts.)"
L["THE TRAVEL DIARY OF"] = "DAS REISETAGEBUCH VON"
L["To the contents"] = "Zum Inhalt"
L["%s on the road"] = "%s unterwegs"
L["Every time"] = "Jedes Mal"
L["Space between the lines"] = "Zeilenabstand"
L["Tight"] = "Eng"
L["Wide"] = "Weit"
L["For the diary and the reports: more space makes long text easier to follow."] = "Für Tagebuch und Berichte: mehr Abstand macht lange Texte leichter lesbar."
L["Plain headings"] = "Schlichte Überschriften"
L["Headings in the clear text font instead of the old book letters. Always so in Modern and strong contrast."] = "Überschriften in der klaren Textschrift statt in den alten Buchlettern. Bei Modern und starkem Kontrast immer so."
L["Close the book in a fight"] = "Im Kampf zuklappen"
L["Afterwards it opens again on the same page."] = "Danach öffnet es sich wieder auf derselben Seite."
L["COLOPHON"] = "KOLOPHON"
L["Here ends for now"] = "Hier endet vorerst"
L["Here ends"] = "Hier endet"
L["the travel diary of"] = "das Reisetagebuch von"
L["begun on %s"] = "begonnen am %s"
L["in %s,"] = "in %s,"
L["who fell on %s in %s at level %d."] = "gefallen am %s in %s auf Stufe %d."
L["who reached level %d on %s."] = "Stufe %d erreicht am %s."
L["who reached level %d."] = "Stufe %d erreicht."
L["To be continued."] = "Fortsetzung folgt."
L["Set and kept by WoW Forever Diary"] = "Gesetzt und verwahrt von WoW Forever Diary"
L["Pressed and pasted in"] = "Gepresst und eingeklebt"
L["Pressed on the day it was first picked."] = "Gepresst am Tag, an dem es zum ersten Mal gepflückt wurde."
L["Pasted in: the first of its kind."] = "Eingeklebt: das erste seiner Art."
L["Lost from sight"] = "Aus den Augen verloren"
L["lost from sight"] = "aus den Augen verloren"
L["Back to the list"] = "Zurück zur Liste"
L["turn the leaf"] = "umblättern"
L["Dog's ears at the lower corners"] = "Eselsohren in den unteren Ecken"
L["Mouse wheel on the pages"] = "Mausrad auf den Seiten"
L["Links at the foot of a page"] = "Verweise unten auf der Seite"
L["to the entry before or after"] = "zum Eintrag davor oder danach"
L["Reading ribbon at the head of the book"] = "Lesebändchen oben am Buch"
L["back to the list or the place before"] = "zurück zur Liste oder zum Ort davor"
L["Running head of a part"] = "Kolumnentitel eines Teils"
L["back to its list"] = "zurück zu seiner Liste"
L["Clasp"] = "Schließe"
L["closes the book"] = "schließt das Buch"
L["Leather of the binding"] = "Leder des Einbands"
L["Screenshot - click to open."] = "Bildschirmfoto - Klicken zum Öffnen"
L["Back to %s"] = "Zurück zu %s"
L["Contents"] = "Inhalt"
L["by %s, %s"] = "von %s, %s"
L["Pages of my own, for all my characters"] = "Eigene Seiten, für alle meine Charaktere"
L["Appendix"] = "Anhang"
L["Colophon"] = "Nachwort"
L["Without an area"] = "Ohne Gebiet"
L["%d quests in the log or without an area"] = "%d Quests im Log oder ohne Gebiet"
L["Quest trace, last %d lines:"] = "Questmitschnitt, letzte %d Zeilen:"
L["Performance measuring is off: /wfd perf on"] = "Leistungsmessung ist aus: /wfd perf on"
L["Performance measuring is on, read it with /wfd perf"] = "Leistungsmessung läuft, ablesen mit /wfd perf"
L["Measured for %.0f s"] = "Gemessen über %.0f s"
L["Memory %.0f KB"] = "Speicher %.0f KB"
L["Saved:"] = "Gespeichert:"
L["No target"] = "Kein Ziel"
L["No model scene actor"] = "Kein Modelldarsteller"
L["Kill trace on"] = "Kampfmitschnitt an"
L["Kill trace off"] = "Kampfmitschnitt aus"
L["The seven books and their parts, with their leaves"] = "Die sieben Bücher und ihre Teile, mit ihren Blättern"
L["I went into %d {dungeon|dungeons}."] = "Ich war in %d {Dungeon|Dungeons}."
L["I went into the same dungeon %d times."] = "Ich war %d-mal im selben Dungeon."
L["{2} {2:visit|visits} since {5}, {1} in all. Here {3} {3:kill|kills}, {4} {4:quest|quests}, {6} {6:acquaintance|acquaintances}, {7} {7:rest|rests} and {8} {8:death|deaths}."] = "{2} {2:Besuch|Besuche} seit {5}, zusammen {1}. Hier {3} {3:Kill|Kills}, {4} {4:Quest|Quests}, {6} {6:Bekannter|Bekannte}, {7} {7:Rast|Rasten} und {8} {8:Tod|Tode}."
L["{1} inside: {2} {2:kill|kills}, {3} {3:boss|bosses} and {4} fallen."] = "{1} drinnen: {2} {2:Kill|Kills}, {3} {3:Boss|Bosse} und {4} {4:Gefallener|Gefallene}."
L["It killed me {1} {1:time|times}, last on {4} in {3}. I slew it {2} {2:time|times}."] = "Es hat mich {1} Mal getötet, zuletzt am {4} in {3}. Ich habe es {2} Mal erschlagen."
L["{2} {2:level|levels} in {1}, {3} per level on average."] = "{2} {2:Stufe|Stufen} in {1}, im Schnitt {3} je Stufe."
L["{1} {1:day|days} with entries, {2} {2:kill|kills} and {3} {3:quest|quests}, {4} km on foot, {5} earned and {6} {6:death|deaths}."] = "{1} {1:Tag|Tage} mit Einträgen, {2} {2:Kill|Kills} und {3} {3:Quest|Quests}, {4} km zu Fuß, {5} verdient und {6} {6:Tod|Tode}."
L["{1} {1:dungeon|dungeons}, {2} {2:boss|bosses} slain, {3} inside in all."] = "{1} {1:Dungeon|Dungeons}, {2} {2:Boss|Bosse} besiegt, zusammen {3} drinnen."
L["{1} {1:visit|visits} to {2} {2:dungeon|dungeons}, {3} {3:boss|bosses} slain, {4} inside in all."] = "{1} {1:Besuch|Besuche} in {2} {2:Dungeon|Dungeons}, {3} {3:Boss|Bosse} besiegt, zusammen {4} drinnen."
L["{1} {1:mount|mounts}, {2} {2:ride|rides}, the first on {3}."] = "{1} {1:Reittier|Reittiere}, {2} {2:Ritt|Ritte}, der erste am {3}."
L["{2} of them {2:sees|see} me as %s or better."] = "{2} davon {2:sieht|sehen} mich als %s oder besser."
L["since %s"] = "seit %s"
L["{2} of them {2:waits|wait} to be read later."] = "{2} davon {2:wartet|warten} darauf, später gelesen zu werden."
L["I died in {2} {2:place|places}, the last time on {4}."] = "Gestorben bin ich an {2} {2:Ort|Orten}, zuletzt am {4}."
L["I gave up {3} {3:quest|quests} and lost {4} from sight."] = "{3} {3:Quest|Quests} habe ich abgebrochen, {4} aus den Augen verloren."
L["I gave up {3} {3:quest|quests}."] = "{3} {3:Quest|Quests} habe ich abgebrochen."
L["I know {3} {3:kind|kinds} well, {4} rare ones and bosses, and {5} still to discover."] = "{3} {3:Art kenne|Arten kenne} ich genau, dazu {4} Seltene und Bosse; {5} warten noch auf mich."
L["Level %d to %d!"] = "Stufe %d bis %d!"
L["{1} {1:kill|kills}, {2} {2:quest|quests}, {3} on foot and {4} today."] = "{1} {1:Kill|Kills}, {2} {2:Quest|Quests}, {3} zu Fuß und {4} heute."
L["{1} {1:week|weeks} and {2} {2:month|months} done."] = "{1} {1:Woche|Wochen} und {2} {2:Monat|Monate} geschafft."
L["{3} {3:cast|casts}, and {4} still to discover."] = "{3} {3:Wurf|Würfe}, {4} noch zu entdecken."
L["{3} {3:task|tasks} done, {1} perfect {1:day|days}, the longest run {2} {2:day|days}."] = "{3} {3:Aufgabe|Aufgaben} erledigt, {1} perfekte {1:Tag|Tage}, die längste Serie {2} {2:Tag|Tage}."
L["Sorted:"] = "Geordnet:"
L["See also:"] = "Siehe auch:"
L["Showing:"] = "Zeige:"
L["Slain {1} {1:time|times}, {2} of %d kinds, and it killed me {3} {3:time|times}."] = "{1}-mal erlegt, {2} von %d Arten, und {3}-mal hat sie mich getötet."
L["Caught {1} {1:time|times}, {2} of all catches, in {3} {3:water|waters}."] = "{1}-mal gefangen, {2} aller Fänge, in {3} {3:Gewässer|Gewässern}."
L["{1} {1:cast|casts} in all, {2} of them with a lure."] = "{1} {1:Wurf|Würfe} insgesamt, {2} davon mit Köder."
L["{1} {1:trade|trades}, {2} received and {3} given."] = "{1} {1:Handel|Handel}, {2} erhalten und {3} gegeben."
L["In a group {1} {1:time|times}, {2} {2:kill|kills} on {3} {3:day|days} together."] = "{1}-mal in einer Gruppe, {2} {2:Kill|Kills} an {3} {3:Tag|Tagen} zusammen."
L["{1} {1:conversation|conversations} and {2} {2:quest|quests}, first met on {3}."] = "{1} {1:Gespräch|Gespräche} und {2} {2:Quest|Quests}, kennengelernt am {3}."
L["Found {1} {1:time|times} on {2} {2:day|days}."] = "{1}-mal gefunden an {2} {2:Tag|Tagen}."
L["Goals"] = "Ziele"
L["World"] = "Welt"
L["How to use this book"] = "So benutzt du dieses Buch"
L["This book is your diary. It writes itself while you play: every day, every place, every foe."] = "Dieses Buch ist dein Tagebuch. Es schreibt sich, während du spielst: jeder Tag, jeder Ort, jeder Gegner."
L["Turn the leaves with the dog's ears at the lower corners or the arrow keys. The tabs at the right edge open the seven books; under the mouse they show their names."] = "Umblättern mit den Eselsohren in den unteren Ecken oder den Pfeiltasten. Die Reiter am rechten Rand öffnen die sieben Bücher; unter der Maus zeigen sie ihren Namen."
L["Links are written in gold and underlined; a line that leads somewhere turns gold under the mouse. Choices stand side by side, the chosen one underlined, or one below the other with a dot before the chosen one. A circle with a tick switches something on or off; a diamond marks a task still open."] = "Links stehen in Gold und sind unterstrichen; eine Zeile, die irgendwohin führt, wird unter der Maus golden. Eine Auswahl steht nebeneinander, die gewählte unterstrichen, oder untereinander mit einem Punkt vor der gewählten. Ein Kreis mit Haken schaltet etwas an oder aus, eine Raute steht vor einer offenen Aufgabe."
L["Binding in the colours of my faction"] = "Einband in den Farben meiner Fraktion"
L["Sounds of the book"] = "Klänge des Buches"
L["Best sale: {1} for {2}."] = "Bester Verkauf: {1} für {2}."
L["Every sale and purchase is noted here once I open its letter at the mailbox."] = "Jeder Verkauf und Kauf steht hier, sobald ich seinen Brief im Briefkasten öffne."
L["sold to %s"] = "verkauft an %s"
L["bought from %s"] = "gekauft von %s"
L["Wardrobe"] = "Kleiderpuppe"
L["What I wore, and since when"] = "Was ich trug, und seit wann"
L["Loot from %s."] = "Beute von %s."
L["Loot."] = "Beute."
L["Quest reward: %s."] = "Questbelohnung: %s."
L["Bought at the auction house from %s for %s."] = "Im Auktionshaus von %s für %s ersteigert."
L["Bought at the auction house for %s."] = "Im Auktionshaus für %s ersteigert."
L["Bought from %s."] = "Bei %s gekauft."
L["Bought from a vendor."] = "Beim Händler gekauft."
L["Made by my own hands."] = "Mit eigenen Händen gemacht."
L["Where it came from is not known."] = "Woher es stammt, weiß ich nicht mehr."
L["Worn by day %d at the latest, level %d."] = "Spätestens seit Tag %d getragen, Stufe %d."
L["Since day %d, level %d."] = "Seit Tag %d, Stufe %d."
L["Drag to turn."] = "Ziehen zum Drehen."
L["Before this"] = "Was hier vorher war"
L["Today: level %d, day %d"] = "Heute: Stufe %d, Tag %d"
L["Level %d, day %d"] = "Stufe %d, Tag %d"
L["Drag the figure to turn it. A click on a slot tells its story."] = "Die Figur lässt sich mit der Maus drehen. Ein Klick auf einen Platz erzählt seine Geschichte."
L["Empty"] = "Leer"
L["Nothing worn in this place yet."] = "An diesem Platz trage ich noch nichts."
L["Nothing changed here yet: the first piece in this place."] = "Hier hat sich noch nichts geändert: das erste Teil an diesem Platz."
L["‹ earlier"] = "‹ früher"
L["later ›"] = "später ›"
L["Spells and talents"] = "Zauber und Talente"
L["What I learned, level by level"] = "Was ich gelernt habe, Stufe für Stufe"
L["Nothing learned since the diary began. New spells and talent points show here with day, level and price."] = "Seit Beginn des Tagebuchs nichts Neues gelernt. Neue Zauber und Talentpunkte erscheinen hier mit Tag, Stufe und Preis."
L["Talent"] = "Talent"
L["from %s, %s"] = "bei %s, %s"
L[" and %d more."] = " und %d weitere."
L["Spent at trainers: %s"] = "Beim Lehrer ausgegeben: %s"
L["Hide the older ones"] = "Ältere ausblenden"
L["Known before: %d spells"] = "Schon gekonnt: %d Zauber"
L["Talents, %d points"] = "Talente, %d Punkte"
L["Tree %d"] = "Baum %d"
L["%s, %d points"] = "%s, %d Punkte"
L["No point set in this tree yet."] = "In diesen Baum habe ich noch keinen Punkt gesetzt."
L["Set by day %d at the latest, level %d."] = "Spätestens an Tag %d gesetzt, Stufe %d."
L["Rank %d on day %d, level %d."] = "Rang %d an Tag %d, Stufe %d."
L["Every spell and talent, with day and price"] = "Jeder Zauber und jedes Talent, mit Tag und Preis"
L["What the diary did not see"] = "Was das Tagebuch nicht sah"
L["What the game still knows"] = "Was das Spiel noch weiß"
L["Ask the game"] = "Beim Spiel nachfragen"
L["Prologue, in my own words"] = "Prolog, in eigenen Worten"
L["The diary began with me at level 1 in %s. Some things still happened while it was closed."] = "Das Tagebuch begann mit mir auf Stufe 1 %s. Manches geschah trotzdem, während es zu war."
L["The diary began with me at level 1. Some things still happened while it was closed."] = "Das Tagebuch begann mit mir auf Stufe 1. Manches geschah trotzdem, während es zu war."
L["When the diary began on %s, I was already level %d. What came before, only the game still knows."] = "Als das Tagebuch am %s begann, war ich schon Stufe %d. Was davor geschah, weiß nur noch das Spiel."
L["Time played as the game told it on day %d."] = "Spielzeit, wie das Spiel sie an Tag %d nannte."
L["The game tells the time played when asked (in the chat)."] = "Das Spiel nennt die Spielzeit, wenn man fragt (im Chat)."
L["Quests without the diary, %d"] = "Quests ohne das Tagebuch, %d"
L["Quests before the diary, %d"] = "Quests vor dem Tagebuch, %d"
L["The game knows no quest the diary did not see."] = "Das Spiel kennt keine Quest, die das Tagebuch nicht sah."
L["The game is still looking up the names ..."] = "Das Spiel sucht die Namen noch heraus ..."
L["and %d more. When they were done, the game does not say."] = "und %d weitere. Wann sie erledigt wurden, sagt das Spiel nicht."
L["When they were done, the game does not say."] = "Wann sie erledigt wurden, sagt das Spiel nicht."
L["Already there when I began:"] = "Schon da, als ich begann:"
L["%d spells"] = "%d Zauber"
L["%d pieces worn"] = "%d getragene Teile"
L["Who was I before these pages began? Where did I come from, what drove me out? What stands here is mine alone."] = "Wer war ich, bevor diese Seiten begannen? Woher kam ich, was trieb mich hinaus? Was hier steht, gehört nur mir."
L["Kept as you write. It stands before day 1 in the export."] = "Wird gespeichert, während du schreibst. Im Export steht es vor Tag 1."
L["What came before the first page"] = "Was vor der ersten Seite war"
L["%s hrs"] = "%s Std."
L["Quest taken: %s"] = "Quest angenommen: %s"
L["Quest done: %s"] = "Quest abgeschlossen: %s"
L["Learned: %s"] = "Gelernt: %s"
L["Put on: %s"] = "Angelegt: %s"
L["Fell, slain by %s"] = "Gefallen, bezwungen von %s"
L["Fell"] = "Gefallen"
L["%s came into the world in %s and lived %d days."] = "%s kam %s zur Welt und lebte %d {Tag|Tage}."
L["%s began this diary at level %d and kept it for %d days."] = "%s begann dieses Tagebuch auf Stufe %d und führte es %d {Tag|Tage} lang."
L["The road led through %d areas, the longest stay was in %s."] = "Der Weg führte durch %d {Gebiet|Gebiete}, am längsten blieb es %s."
L["Level %d came on day %d."] = "Stufe %d kam an Tag %d."
L["The last thing learned was %s."] = "Zuletzt gelernt: %s."
L["Most often in company with %s, %d times."] = "Am häufigsten in Gesellschaft von %s, %d {Mal|Mal}."
L["%s was worn from day %d to the end."] = "%s, getragen von Tag %d bis zuletzt."
L["%d creatures slain, %d quests completed."] = "%d {Kreatur|Kreaturen} erlegt, %d {Quest|Quests} erledigt."
L["On day %d, %s fell%s in %s, slain by %s."] = "An Tag %d fiel %s%s %s, bezwungen von %s."
L["On day %d, %s fell%s in %s."] = "An Tag %d fiel %s%s %s."
L["No foe was near."] = "Kein Gegner war in der Nähe."
L["%s in the diary"] = "%s im Tagebuch"
L["Inscription, in my own words"] = "Inschrift, in eigenen Worten"
L["A line for the stone ..."] = "Eine Zeile für den Stein ..."
L["A life"] = "Ein Leben"
L["The last hour"] = "Die letzte Stunde"
L["Remembered by"] = "Es gedenken"
L["%s, %d times together"] = "%s, %d {Mal|Mal} gemeinsam"
L["Read the last day"] = "Den letzten Tag lesen"
L["Here my diary ends."] = "Hier endet mein Tagebuch."
L["%d lots sold"] = "%d {Posten|Posten} verkauft"
L["%d lots bought"] = "%d {Posten|Posten} gekauft"
L["%s a day on average"] = "im Schnitt %s am Tag"
L["A click on a line opens the day."] = "Ein Klick auf eine Zeile öffnet den Tag."
L["Bottom line: %s"] = "Unterm Strich: %s"
L["In the purse on day %d"] = "Im Beutel, Tag %d"
L["Savings goal %s: %d %%"] = "Sparziel %s: %d %%"
L["Savings goal in gold (0 removes it):"] = "Sparziel in Gold (0 entfernt es):"
L["Savings goal of %s reached"] = "Sparziel %s erreicht"
L["Sum"] = "Summe"
L["Where from and where to"] = "Woher und wohin"
L["best"] = "bester"
L["kept as fees"] = "blieb als Gebühr"
L["worst"] = "schlechtester"
L["The stable is still empty"] = "Der Stall ist noch leer"
L["Every mount I ride gets a page here: the day and the place of the first ride and how often it carried me."] = "Jedes Reittier, das ich reite, bekommt hier eine Seite: Tag und Ort des ersten Ritts und wie oft es mich getragen hat."
L["The diary notices a ride by itself as soon as I sit in the saddle. Flights with the flight master do not count."] = "Das Tagebuch bemerkt einen Ritt von selbst, sobald ich im Sattel sitze. Flüge beim Flugmeister zählen nicht."
L["Nobody has traded with me yet"] = "Noch hat niemand mit mir gehandelt"
L["Everyone I trade with gets a line here: how often we traded, the gold that changed hands and where it was last."] = "Jeder, mit dem ich handle, bekommt hier eine Zeile: wie oft wir gehandelt haben, welches Gold den Besitzer wechselte und wo es zuletzt war."
L["The diary notes it by itself as soon as the trade window opens."] = "Das Tagebuch hält es von selbst fest, sobald sich das Handelsfenster öffnet."
L["Nobody has walked beside me yet"] = "Noch ist niemand neben mir gegangen"
L["Everyone I group with gets a page here: the day we met, how often we went together and how many foes fell at our side."] = "Jeder, mit dem ich in einer Gruppe bin, bekommt hier eine Seite: der Tag, an dem wir uns trafen, wie oft wir zusammen unterwegs waren und wie viele Gegner an unserer Seite fielen."
L["The diary notes it by itself as soon as someone joins my group."] = "Das Tagebuch hält es von selbst fest, sobald jemand meiner Gruppe beitritt."
L["{1} {1:person|people}, {2} {2:regular|regulars} and {3} {3:conversation|conversations}."] = "{1} {1:Person|Personen}, {2} {2:Stammgast|Stammgäste} und {3} {3:Gespräch|Gespräche}."
L["{1} {1:fellow adventurer|fellow adventurers}, {2} {2:kill|kills} together and {3} {3:trading partner|trading partners}."] = "{1} {1:Weggefährte|Weggefährten}, {2} gemeinsame {2:Kill|Kills} und {3} {3:Handelspartner|Handelspartner}."
L["Copy of a plaque"] = "Abschrift einer Tafel"
L["My shelf"] = "Mein Regal"
L["The thickest is {1} with {2} {2:page|pages}."] = "Das dickste ist {1} mit {2} {2:Seite|Seiten}."
L["%d more {stands|stand} in the list on the left."] = "%d weitere {steht|stehen} links in der Liste."
L["%d {page|pages}"] = "%d {Seite|Seiten}"
L["Copies"] = "Abschriften"
L["Hover over a spine; a click takes the book out."] = "Fahr über einen Rücken, ein Klick zieht das Buch heraus."
L["Put the book back"] = "Buch zurückstellen"
L["The shelf stands on the page again."] = "Das Regal steht wieder auf der Seite."
L["Put back"] = "Zurückstellen"
L["A click on the ribbon."] = "Ein Klick aufs Bändchen."
L["Marked to read later. A click on the ribbon takes it out."] = "Vorgemerkt zum späteren Lesen. Ein Klick aufs Bändchen nimmt es heraus."
L["A click on the ribbon marks it to read later."] = "Ein Klick aufs Bändchen merkt es zum späteren Lesen vor."
L["Click: back to %s"] = "Klick: zurück zu %s"
L["Right-click: all its parts"] = "Rechtsklick: alle Teile"
L["Leaf %d of %d"] = "Blatt %d von %d"
L["Search"] = "Suche"
L["This week"] = "Diese Woche"
L["Last week"] = "Letzte Woche"
L["%d weeks ago"] = "Vor %d Wochen"
L["Right-click a line to read its day."] = "Rechtsklick auf eine Zeile schlägt ihren Tag auf."
L["All %d hits in the register"] = "Alle %d Treffer im Register"
L["Back to where I was"] = "Zurück, wo ich war"
L["%d hits for \"%s\""] = "%d Treffer für „%s“"
L["%d creatures"] = "%d {Kreatur|Kreaturen}"
L["Volume I, begun on %s"] = "Band I, begonnen am %s"
L["Volume I"] = "Band I"
L["From the diary"] = "Aus dem Tagebuch"
L["Open day %d"] = "Tag %d aufschlagen"
L["Click anywhere to close."] = "Klick irgendwo schließt das Bild."
L["Click: enlarge. Right-click: the day."] = "Klick: vergrößern. Rechtsklick: der Tag."
L["{1} {1:person|people} and {2} {2:conversation|conversations}."] = "{1} {1:Person|Personen} und {2} {2:Gespräch|Gespräche}."
L["Since day %d"] = "Seit Tag %d"
L["Further in the book"] = "Weiter im Buch"
L["So far I have slain %d {creature|creatures} of %d {kind|kinds}."] = "Bisher habe ich %d {Kreatur|Kreaturen} in %d {Art|Arten} erlegt."
L["{5} {5:kind still waits|kinds still wait} for me."] = "{5} {5:Art wartet|Arten warten} noch auf mich."
L["Read it over both pages"] = "Über beide Seiten lesen"
L["Back to the shelf"] = "Zurück zum Regal"
L["Level %d: not in the diary."] = "Stufe %d: nicht im Tagebuch."
L["Levels %d to %d: not in the diary."] = "Stufen %d bis %d: nicht im Tagebuch."
L["Days with entries"] = "Tage mit Einträgen"
L["The game says I have played {1}, {2} of it in the diary and {3} without it."] = "Das Spiel sagt, ich habe {1} gespielt, davon {2} im Tagebuch und {3} ohne."
L["Without the diary I played {1} and did {2} {2:quest|quests}; at my first look into it I was level {3}."] = "Ohne das Tagebuch habe ich {1} gespielt und {2} {2:Quest|Quests} erledigt; beim ersten Blick hinein war ich Stufe {3}."
L["%s more to %s"] = "noch %s bis %s"
L["Regular customers"] = "Stammkunden"
L["%dx bought from me"] = "%d-mal bei mir gekauft"
L["{1} {1:purchase|purchases} from me, {2} for me in all."] = "{1} {1:Kauf|Käufe} bei mir, zusammen {2} für mich."
L["Bought from me"] = "Bei mir gekauft"
L["No regular customers yet"] = "Noch keine Stammkunden"
L["Whoever buys my auctions more than once gets a line here: how often, what and for how much."] = "Wer meine Auktionen mehr als einmal kauft, bekommt hier eine Zeile: wie oft, was und für wie viel."
L["Explored to the last of %d places."] = "Bis zum letzten von %d Orten erkundet."
L["Explored to the last place: the last of the %d places came on day %d."] = "Ganz erkundet: der letzte der %d Orte kam an Tag %d dazu."
L["Saying of the day"] = "Spruch des Tages"
L["Begun in %s"] = "Begonnen: %s"
L["on %s"] = "am %s"
L["last in %s"] = "zuletzt: %s"
L["A hearthstone takes you home, but the road made you who you are."] = "Ein Ruhestein bringt dich nach Hause, aber die Straße hat dich zu dem gemacht, was du bist."
L["Every map of Azeroth was drawn by someone who got lost first."] = "Jede Karte von Azeroth hat jemand gezeichnet, der sich zuerst verlaufen hat."
L["The innkeeper knows more of the world than any king."] = "Der Gastwirt weiß mehr von der Welt als jeder König."
L["Read the quest twice and walk the road once."] = "Lies die Quest zweimal und geh den Weg einmal."
L["The spirit healer is not the end of the journey, only a long walk back."] = "Der Geistheiler ist nicht das Ende der Reise, nur ein langer Weg zurück."
L["Bags fill up, coins vanish, stories remain."] = "Taschen füllen sich, Münzen verschwinden, Geschichten bleiben."
L["Ask the flight master where to go. Ask your heart where to stay."] = "Frag den Flugmeister, wohin. Frag dein Herz, wo du bleibst."
L["The sea between the continents is only one voyage wide."] = "Das Meer zwischen den Kontinenten ist nur eine Schiffsfahrt breit."
L["Every dungeon has two doors: in, and wiser."] = "Jeder Dungeon hat zwei Türen: hinein und klüger."
L["The murloc does not care about your plans."] = "Der Murloc schert sich nicht um deine Pläne."
L["Every level is a hill. The view gets better."] = "Jede Stufe ist ein Hügel. Die Aussicht wird besser."
L["Whoever rests at an inn wakes up wiser."] = "Wer im Gasthaus rastet, wacht klüger auf."
L["When the ship comes in, every journey begins anew."] = "Wenn das Schiff anlegt, beginnt jede Reise von vorn."
L["A full quest log is a promise to the world."] = "Ein volles Questlog ist ein Versprechen an die Welt."
L["Rare finds come to those who wait, and to those who walk."] = "Seltenes findet, wer wartet, und wer weitergeht."
L["A good trade feeds you, a good road teaches you."] = "Ein gutes Handwerk nährt dich, eine gute Straße lehrt dich."
L["The first steps in %s are the ones you remember longest."] = "%s: Die ersten Schritte dort vergisst man am wenigsten."
L["The gates of %s stand open for all who come home."] = "Die Tore von %s stehen allen offen, die heimkehren."
L["In %s the forge never sleeps, and neither does wanderlust."] = "In %s schläft die Esse nie, und das Fernweh auch nicht."
L["From %s to the peaks of %s: one world, many roads."] = "Von %s bis zu den Gipfeln von %s: eine Welt, viele Wege."
L["A gryphon knows the way, but not the stories below."] = "Ein Greif kennt den Weg, aber nicht die Geschichten darunter."
L["In %s every field tells of those who stayed."] = "In %s erzählt jeder Acker von denen, die blieben."
L["In %s the sun is harsh, in %s the fires are warm."] = "In %s brennt die Sonne, in %s wärmen die Feuer."
L["On the heights of %s you see far and dream farther."] = "Auf den Höhen von %s sieht man weit und träumt weiter."
L["Even in %s someone keeps a lantern for the lost."] = "Selbst in %s hält jemand eine Laterne für die Verirrten."
L["The way through %s is long, but every road ends somewhere."] = "Der Weg durch %s ist lang, aber jede Straße endet irgendwo."
L["A wind rider knows the way, but not the stories below."] = "Ein Windreiter kennt den Weg, aber nicht die Geschichten darunter."
L["Whoever rides the zeppelin learns that the world is round and the purse is empty."] = "Wer mit dem Zeppelin fährt, lernt: Die Welt ist rund und die Börse leer."
L["Heroic deeds"] = "Heldentaten"
L["Narrow escapes"] = "Knapp entkommen"
L["Narrow escape"] = "Knapp entkommen"
L["Heroic deed"] = "Heldentat"
L["What I stood alone, and where I got away"] = "Was ich allein bestand, und wo ich davonkam"
L["%d {heroic deed|heroic deeds} and %d narrow {escape|escapes}."] = "%d {Heldentat|Heldentaten} und %d-mal knapp entkommen."
L["Elite, level ??"] = "Elite, Stufe ??"
L["Rare elite"] = "Selten, Elite"
L["Foe"] = "Gegner"
L["Fight"] = "Kampf"
L["Blows"] = "Treffer"
L["Cast"] = "Gewirkt"
L["What saved me"] = "Was mich rettete"
L["Potion"] = "Trank"
L["none"] = "keiner"
L["%d {blow|blows} taken"] = "%d Treffer eingesteckt"
L["%d critical"] = "%d kritisch"
L["%d dodged"] = "%d ausgewichen"
L["No deed yet. An elite well above me, a rare foe, a potion at the last moment: they come by themselves."] = "Noch keine Heldentat. Eine Elite weit über mir, ein seltener Gegner, ein Trank im letzten Moment: Das kommt von selbst."
L["The last seconds"] = "Die letzten Sekunden"
L["-%d s"] = "-%d s"
L["%s hit me %d {time|times}."] = "%s traf mich {einmal|%d-mal}."
L["I was hit %d {time|times}."] = "Ich wurde {einmal|%d-mal} getroffen."
L["Then a critical blow."] = "Dann ein kritischer Schlag."
L["I dodged %d {blow|blows}."] = "Ich wich {einem Schlag|%d Schlägen} aus."
L["I was healed."] = "Ich wurde geheilt."
L["I cast %s %d times."] = "Ich wirkte %s, %d-mal."
L["I cast %s."] = "Ich wirkte %s."
L["I used %s."] = "Ich nahm %s."
L["Then everything went dark."] = "Dann wurde es dunkel."
L["With a Whole Skin"] = "Mit heiler Haut"
L["Escape by a hair %d times."] = "Entkomme %d-mal knapp."
L["Above My Level"] = "Über meiner Stufe"
L["Slay %d elites alone that were two levels or more above me."] = "Besiege allein %d Eliten, die mindestens zwei Stufen über mir waren."
L["David and Goliath"] = "David gegen Goliath"
L["Slay an elite alone that was three levels or more above me."] = "Besiege allein eine Elite, die mindestens drei Stufen über mir war."
L["Slay an elite alone that was two levels or more above me."] = "Besiege allein eine Elite, die mindestens zwei Stufen über mir war."
L["Rare, level ??"] = "Selten, Stufe ??"
L["%d warded off"] = "%d abgewehrt"
L["I warded off %d {blow|blows}."] = "Ich wehrte {einen Schlag|%d Schläge} ab."
L["Quest stories"] = "Questgeschichten"
L["Quests that hung together, told as one"] = "Was über mehrere Aufträge zusammenhing"
L["%d {story|stories} told in %d quests."] = "%d {Geschichte|Geschichten} in %d Aufträgen."
L["The longest: %s, %d parts."] = "Die längste: %s, %d Teile."
L["%s to %s"] = "%s bis %s"
L["Finished"] = "Abgeschlossen"
L["Not finished yet"] = "Noch nicht zu Ende"
L["Quest story"] = "Questgeschichte"
L["The way"] = "Der Weg"
L["Click for the quest."] = "Klicken für die Quest."
L["No story yet. When one quest leads to the next and the next, the chronicle tells them as one."] = "Noch keine Geschichte. Führt ein Auftrag zum nächsten und zum übernächsten, erzählt die Chronik sie als eine."
L["The Azeroth Herald"] = "Der Azerothbote"
L["The week, as the newspaper tells it"] = "Die Woche, wie die Zeitung sie erzählt"
L["Issue %d"] = "Ausgabe %d"
L["%s sees %d new lands in a single day"] = "%s betritt %d neue Gebiete an einem Tag"
L["%s defeats %s!"] = "%s bezwingt %s!"
L["%s stands alone against %s"] = "%s stellt sich allein gegen %s"
L["%s reaches level %d!"] = "%s erreicht Stufe %d!"
L["%s brings down a rare foe: %s"] = "%s erlegt einen seltenen Gegner: %s"
L["A rare find: %s now carries %s"] = "Seltener Fund: %s trägt jetzt %s"
L["%s brings a long tale to its end: %s"] = "%s bringt eine lange Geschichte zu Ende: %s"
L["%s explores %s"] = "%s erkundet %s"
L["%s fell %d {time|times} this week and got up every time"] = "%s fiel diese Woche %d-mal und stand jedes Mal wieder auf"
L["Quiet days: %s keeps the newsroom waiting"] = "Ruhige Tage: %s lässt die Redaktion warten"
L["%s was on the road on %d {day|days}, walked %s km and finished %d {quest|quests}."] = "%s war an %d {Tag|Tagen} unterwegs, legte %s km zurück und schloss %d {Quest|Quests} ab."
L["%s set foot in %d new {land|lands}, among them %s."] = "%s betrat %d {neues Gebiet|neue Gebiete}, darunter %s."
L["On the way: %s."] = "Unterwegs: %s."
L["%s rose %d {level|levels}, to level %d."] = "%s stieg um %d {Stufe|Stufen} auf, bis Stufe %d."
L["Level %d was reached."] = "Stufe %d wurde erreicht."
L["Not every day went well: %s fell %d {time|times}, last at the hands of %s."] = "Nicht jeder Tag lief gut: %s fiel %d-mal, zuletzt durch %s."
L["Not every day went well: %s fell %d {time|times}."] = "Nicht jeder Tag lief gut: %s fiel %d-mal."
L["The busiest day was day %d, with %d {kill|kills}."] = "Der geschäftigste Tag war Tag %d, mit %d {Kill|Kills}."
L["Little happened this week. The newsroom waits."] = "Diese Woche geschah wenig. Die Redaktion wartet."
L["%d new {land|lands}"] = "%d {neues Gebiet|neue Gebiete}"
L["%d {landmark|landmarks}"] = "%d {Sehenswürdigkeit|Sehenswürdigkeiten}"
L["%d {honour|honours}"] = "%d {Ehrung|Ehrungen}"
L["From all over the world"] = "Aus aller Welt"
L["Classifieds"] = "Kleinanzeigen"
L["Obituaries"] = "Todesanzeigen"
L["Fell %d {time|times}. Came back every time."] = "Fiel %d-mal. Kam jedes Mal zurück."
L["Weather"] = "Wetter"
L["Sold"] = "Verkauft"
L["Bought"] = "Gekauft"
L["Morning mist over the fields, clearing towards noon."] = "Morgennebel über den Feldern, gegen Mittag aufklarend."
L["%s was out mostly in the morning."] = "%s war vor allem am Vormittag unterwegs."
L["Warm sun and a few clouds, a fine afternoon on the roads."] = "Warme Sonne und ein paar Wolken, ein schöner Nachmittag auf den Straßen."
L["%s was out mostly in the afternoon."] = "%s war vor allem am Nachmittag unterwegs."
L["A red sky at dusk, campfires to be expected."] = "Abendrot am Himmel, Lagerfeuer sind zu erwarten."
L["%s was out mostly in the evening."] = "%s war vor allem am Abend unterwegs."
L["Mostly dark, with moonlight and wolves."] = "Überwiegend dunkel, mit Mondschein und Wölfen."
L["%s was out mostly at night."] = "%s war vor allem nachts unterwegs."
L["Price: %s"] = "Preis: %s"
L["Figures of the week"] = "Kurszettel der Woche"
L["%s, level %d, %s %s"] = "%s, Stufe %d, %s %s"
L["I came into the world in %s and have been on the road for %d {day|days}."] = "Ich kam %s zur Welt und bin seit %d {Tag|Tagen} unterwegs."
L["I began this diary at level %d and have kept it for %d {day|days}."] = "Ich begann dieses Tagebuch auf Stufe %d und führe es seit %d {Tag|Tagen}."
L["My road led through %d {area|areas}, I stayed longest in %s."] = "Mein Weg führte durch %d {Gebiet|Gebiete}, am längsten blieb ich %s."
L["The longest tale was %s, %d {quest|quests} long."] = "Die längste Geschichte war %s, %d {Auftrag|Aufträge} lang."
L["I defeated %d {boss|bosses}, the last was %s."] = "Ich bezwang %d {Boss|Bosse}, zuletzt %s."
L["I stood alone against a stronger foe %d {time|times}."] = "%d-mal stellte ich mich allein einem stärkeren Gegner."
L["I brought down %d rare {foe|foes}."] = "Ich erlegte %d {seltenen Gegner|seltene Gegner}."
L["I died %d {time|times}, last at the hands of %s."] = "Ich bin %d-mal gestorben, zuletzt durch %s."
L["I died %d {time|times}."] = "Ich bin %d-mal gestorben."
L["I have never died."] = "Gestorben bin ich noch nie."
L["I travelled most often with %s, %d {time|times}."] = "Am häufigsten war ich mit %s unterwegs, %d-mal."
L["%s foes slain  |  %s quests  |  %s km on foot"] = "%s Gegner besiegt  |  %s Quests  |  %s km zu Fuß"
L["From my travel diary, kept with WoW Forever Diary"] = "Aus meinem Reisetagebuch, geführt mit WoW Forever Diary"
L["Plain text"] = "Schlichter Text"
L["Discord (Markdown)"] = "Discord (Markdown)"
L["My journey so far"] = "Mein Weg bisher"
L["My journey so far, to share"] = "Mein Weg bisher, zum Teilen"
L["Share my journey"] = "Meinen Weg teilen"
L["I defeated the boss %s."] = "Ich bezwang den Boss %s."
L["For the printed book"] = "Für das gedruckte Buch"
L["Ctrl+C copies. Then open Book.html in the addon folder and paste it there."] = "Strg+C kopiert. Dann Book.html im Addon-Ordner öffnen und dort einfügen."
L["Copy for the printed book"] = "Für das gedruckte Buch kopieren"

-- N6: the voices of the narrator and the lines of a folk or a class (every third day at the end)
loc.narratorVoices = {
    plain = {
        birth = { "Tag 1. %s, %s. Aufgewacht %s." },
        begin = { "Tag 1. Tagebuch begonnen." },
        open = { "Tag %d. %s." },
        walk = { "%s km zu Fuß%s." },
        fly = " Rest geflogen.",
        kills = { "%d {Gegner|Gegner} besiegt." },
        top = { "Am häufigsten: %s (%dx)." },
        deaths = { "Tode: %d.%s" },
        deathBy = " Zuletzt durch %s.",
        noDeath = { "Keine Tode." },
        questDone = { "Quests erledigt: %s." },
        questAcc = { "Neue Quests: %d." },
        quote = { "%s: %s" },
        npcs = { "{Gesprochen mit %s.|Gesprochen mit %d Leuten, darunter %s.}" },
        gain = { "Beutel: %s mehr." },
        loss = { "Beutel: %s weniger." },
        item = { "Bester Fund: %s." },
        levels = { "Stufe %s erreicht." },
        quiet = { "Ruhiger Tag." },
        close = { "Ende des Eintrags." },
        closeLong = { "Zeit unterwegs: %s." },
    },
    heroic = {
        birth = { "Tag 1. Ich, %s und %s, erwachte %s, und so beginnt meine Geschichte." },
        begin = { "Tag 1. Von diesem Tag an sollen meine Taten aufgeschrieben werden." },
        open = { "Tag %d. Mein Weg ging <in> weiter, und ich folgte ihm.", "Tag %d. Erneut rief der Weg, und ich folgte ihm, diesmal <in>." },
        walk = { "Meine Füße trugen mich gut %s Kilometer weit%s.", "%s Kilometer Weg lagen hinter mir%s." },
        fly = " Den Rest überwand ich auf Schwingen.",
        kills = { "{Ein Feind fiel|%d Feinde fielen} vor mir.", "{Ein Gegner fand|%d Gegner fanden} durch meine Hand ihr Ende." },
        top = { "Vor allem %s fiel mir zum Opfer (%dx).", "Vor allem %s lernte mich fürchten (%dx)." },
        deaths = { "{Einmal|%d-mal} fiel ich und stand wieder auf.%s" },
        deathBy = " Zuletzt streckte mich %s nieder.",
        noDeath = { "Keine Klinge, keine Klaue konnte mich heute fällen.", "Der Tod ging heute an mir vorüber." },
        questDone = { "{Eine Tat ist vollbracht|%d Taten sind vollbracht}: %s.", "Erfüllt, wie versprochen: %s." },
        questAcc = { "Und schon {wartet ein neuer Ruf|warten %d neue Rufe} auf mich." },
        quote = { "So sprach %s: %s", "Die Worte von %s klingen noch in mir nach: %s" },
        npcs = { "{Ich hielt Rat mit %s.|Ich hielt Rat mit %d Seelen, darunter %s.}" },
        gain = { "Mein Beutel wurde um %s reicher.", "Das Glück lächelte: %s mehr im Beutel." },
        loss = { "Der Tag kostete mich %s, ein Preis, der sich lohnte.", "Mein Beutel wurde um %s leichter." },
        item = { "Die schönste Beute des Tages: %s.", "Das Glück schenkte mir %s." },
        levels = { "Und meine Kraft wuchs: Stufe %s!", "Stufe %s. Der Weg macht mich stärker." },
        quiet = { "Ein ruhiger Tag, die Stille vor dem Sturm.", "Heute hielt die Welt den Atem an." },
        close = { "Nun ruhe ich. Morgen ruft der Weg erneut.", "So endet dieser Tag. Die Geschichte geht weiter." },
        closeLong = { "Nach %s unterwegs ruhe ich, bereit für den nächsten Morgen.", "%s Reise liegen hinter mir. Morgen geht es weiter." },
    },
}
loc.narrator.kin = {
    race = {
        Human = { "Irgendwie findet ein Mensch immer einen Weg.", "Ein warmes Bett in Sturmwind wäre jetzt genau das Richtige." },
        Dwarf = { "Ein Krug Dunkelbräu würde den Tag schön abrunden.", "Mein Bart hat schon schlimmere Tage gesehen." },
        NightElf = { "Die Sterne haben über mich gewacht, wie immer.", "In tausend Jahren werde ich mich noch an diesen Tag erinnern." },
        Gnome = { "Für die Hälfte davon hätte ich ein Gerät bauen können.", "Klein, ja. Aber schnell und schlau." },
        Draenei = { "Das Licht war mit mir, wie immer.", "So weit weg von zu Hause, und noch immer geht der Weg weiter." },
        Orc = { "Stärke und Ehre. Das war ein guter Tag.", "Für die Horde, und heute Abend ein warmes Essen." },
        Scourge = { "Kein Herzschlag, aber noch reichlich Groll.", "Die Lebenden starren. Sollen sie doch." },
        Tauren = { "Die Erdenmutter ging heute neben mir.", "Auf den Ebenen wäre es ruhiger gewesen." },
        Troll = { "Die Loa waren mir heute gnädig.", "Die Geister waren mit mir. Meistens sind sie das." },
        BloodElf = { "Nicht elegant, aber wirkungsvoll.", "In Silbermond würde mir niemand glauben, was ich erlebt habe." },
    },
    class = {
        WARRIOR = { "Mein Schild hat neue Beulen vorzuweisen.", "Ein neuer Tag, eine frisch geschärfte Klinge." },
        PALADIN = { "Das Licht hat mich getragen.", "Mein Hammer und ich brauchen beide eine Pause." },
        HUNTER = { "Mein Begleiter hat heute das beste Stück Fleisch verdient.", "Ich habe sie gesehen, bevor sie mich sahen." },
        ROGUE = { "Niemand hat mich gesehen. So soll es sein.", "Meine Taschen sind etwas voller, als sie sein sollten." },
        PRIEST = { "Ich habe gebetet, und der Tag hielt.", "Andere zu heilen ist anstrengende Arbeit." },
        SHAMAN = { "Die Elemente sprachen, und ich hörte zu.", "Meine Totems und ich waren heute ein gutes Team." },
        MAGE = { "Mein Mana hat gerade so gereicht.", "Schon wieder herbeigezaubertes Wasser. Irgendwann richtiges Essen." },
        WARLOCK = { "Mein Dämon hat wieder gemeckert.", "Manche nennen es dunkle Magie. Ich nenne es Werkzeug." },
        DRUID = { "Bär, Katze oder ich selbst: heute war ich alles davon.", "Der Wald hat seine Geheimnisse bewahrt, und meine." },
    },
}
L["Voice of the narrator"] = "Stimme des Erzählers"
L["Wry"] = "Augenzwinkernd"
L["Plain"] = "Schlicht"
L["Heroic"] = "Heldenhaft"
L["For this character. Every day of the diary is told anew in it."] = "Für diesen Charakter. Jeder Tag des Tagebuchs wird darin neu erzählt."
L["Copy a report of errors"] = "Fehlerbericht kopieren"
L["Report of errors"] = "Fehlerbericht"
L["Ctrl+C copies. Paste it into a comment on the addon's page."] = "Mit Strg+C kopieren. Dann in einen Kommentar auf der Seite des Addons einfügen."
L["Bold writing"] = "Kräftige Schrift"
L["Thicker letters in every size. No line breaks elsewhere."] = "Dickere Buchstaben in jeder Größe. Keine Zeile bricht dadurch anders um."
L["From 175% on the book opens as one broad sheet instead of two pages."] = "Ab 175% liegt das Buch als ein breites Blatt offen statt mit zwei Seiten."
L["This character"] = "Dieser Charakter"
L["Together my characters have slain %d {creature|creatures} of %d {kind|kinds}."] = "Zusammen haben meine Charaktere %d {Kreatur|Kreaturen} in %d {Art|Arten} erlegt."
L["Together my characters have landed %d {fish|fish} of %d {kind|kinds}."] = "Zusammen haben meine Charaktere %d {Fisch|Fische} in %d {Art|Arten} geangelt."
L["The longest stay was in %s."] = "Am längsten blieb es %s."
L["No foe won more often than %s, %d {time|times}."] = "Kein Feind siegte öfter als %s, %d {Mal|Mal}."
L["Slain most often: %s, %d {time|times}."] = "Am häufigsten erlegt: %s, %d {Mal|Mal}."
L["Caught most often: %s, %d {time|times}."] = "Am häufigsten gefangen: %s, %d {Mal|Mal}."
L["The last entry is from %s, at level %d."] = "Der letzte Eintrag stammt vom %s, auf Stufe %d."
L["This character is gone"] = "Diesen Charakter gibt es nicht mehr"
L["Is %s gone?"] = "Gibt es %s nicht mehr?"
L["The character gets a page in memoriam in the family book. Nothing is deleted, and it can be taken back at any time. If the character is played again, the page goes by itself."] = "Der Charakter bekommt im Familienbuch ein Gedenkblatt. Es wird nichts gelöscht, und es lässt sich jederzeit zurücknehmen. Wird der Charakter wieder gespielt, verschwindet das Blatt von selbst."
L["Write the page"] = "Blatt schreiben"
L["Another character bears this name now."] = "Diesen Namen trägt jetzt ein anderer Charakter."
L["Still there"] = "Gibt es noch"
L["Back among the living"] = "Zurück unter die Lebenden"
L["Click for the page of this character."] = "Klicken für das Blatt dieses Charakters."
L["Pictures taken"] = "Bilder"
L["%d {picture|pictures} taken here"] = "%d {Bild|Bilder} hier entstanden"
L["New in this edition"] = "Neu in dieser Ausgabe"
L["What the diary has learned. A line in gold leads to its place."] = "Was das Tagebuch dazugelernt hat. Eine goldene Zeile führt an ihren Ort."
L["From the edition before"] = "Aus der Ausgabe davor"
L["Larger writing"] = "Größere Schrift"
L["Up to 200%. From 175% on the book is one broad sheet, and there is bold writing."] = "Bis 200%. Ab 175% ist das Buch ein breites Blatt, und es gibt eine kräftige Schrift."
L["The bestiary and the angler's log count this character or all of them."] = "Bestiarium und Anglerbuch zählen diesen Charakter oder alle."
L["A page in memoriam for characters that are gone. Two of the same name are kept apart."] = "Ein Gedenkblatt für Charaktere, die es nicht mehr gibt. Zwei mit gleichem Namen bleiben getrennt."
L["A screenshot leaves the place and the hour in the diary of that day."] = "Ein Bildschirmfoto hinterlässt Ort und Uhrzeit im Tagebuch dieses Tages."
L["Several words in the search"] = "Mehrere Wörter in der Suche"
L["In any order, and each one is marked."] = "In beliebiger Reihenfolge, und jedes wird markiert."
L["The contents have page numbers, and several characters fit into one volume."] = "Der Inhalt hat Seitenzahlen, und mehrere Charaktere passen in einen Band."
L["Copies what went wrong, ready to paste into a comment."] = "Kopiert, was schiefging, fertig zum Einfügen in einen Kommentar."
L["Remove for good"] = "Endgültig entfernen"
L["Remove %s for good?"] = "%s endgültig entfernen?"
L["The page in memoriam goes, and with it this character's kills and catches in the lists of all characters. This cannot be taken back."] = "Das Gedenkblatt verschwindet, dazu die Kills und Fänge dieses Charakters in den Listen aller Charaktere. Das lässt sich nicht zurücknehmen."
L["The saved diary itself lies in the game's folder, where no addon can delete it: WTF, Account, your account, the realm, %s. You can delete that folder while the game is closed. It also holds this character's settings of other addons."] = "Das gespeicherte Tagebuch selbst liegt im Ordner des Spiels, dort kann kein Addon etwas löschen: WTF, Account, dein Account, der Realm, %s. Diesen Ordner kannst du bei geschlossenem Spiel selbst löschen. Darin liegen auch die Einstellungen anderer Addons für diesen Charakter."
L["Delete the notebook pages of this character too (%d)"] = "Auch die Notizbuchseiten dieses Charakters löschen (%d)"
L["%s is no longer in the family book."] = "%s steht nicht mehr im Familienbuch."
L["Several characters bear this name. Log in once with each one you still play, then it is clear whose kills and catches these are."] = "Mehrere Charaktere tragen diesen Namen. Logge dich einmal mit jedem ein, den du noch spielst, dann ist klar, wem diese Kills und Fänge gehören."
L["Delete the diary put aside"] = "Beiseitegelegtes Tagebuch löschen"
L["The diary of %s put aside here (days: %d) is deleted. This cannot be taken back. The diary written now stays as it is."] = "Das hier beiseitegelegte Tagebuch von %s (Tage: %d) wird gelöscht. Das lässt sich nicht zurücknehmen. Das jetzige Tagebuch bleibt, wie es ist."
L["The diary put aside is deleted."] = "Das beiseitegelegte Tagebuch ist gelöscht."
L["Back: %s"] = "Zurück: %s"
L["Before"] = "Vorher"
L["Looking back"] = "Rückblick"
L["My path"] = "Werdegang"
L["Stories"] = "Geschichten"
L["Today after logging in"] = "Heute nach dem Einloggen"
L["Words above the left page"] = "Wörter über der linken Seite"
L["the other parts of the open book"] = "die anderen Teile des offenen Buchs"
L["A memory on the page of today"] = "Eine Erinnerung auf der Heute-Seite"
L["Click to see them all."] = "Klicken, um alles zu sehen."
L["Click for the page of today."] = "Klicken für die Heute-Seite."
L["To the page of today"] = "Zur Heute-Seite"
L["%d more in the contents"] = "%d weitere im Inhalt"
L["%s defeated"] = "%s besiegt"
L["add a line to the notes of today, without text open them"] = "eine Zeile zur Notiz von heute schreiben, ohne Text das Fenster dafür öffnen"
L["Noted: %s"] = "Notiert: %s"
L["The notes of today are full (%d letters). Not noted: %s"] = "Die Notiz von heute ist voll (%d Zeichen). Nicht notiert: %s"
L["last on %s in %s"] = "zuletzt am %s in %s"
L["last on %s"] = "zuletzt am %s"
L["Show in a companion's tooltip when we last travelled, and my note"] = "Im Tooltip von Gefährten die letzte Reise und meine Notiz zeigen"
L["take a picture without the interface and without names"] = "ein Bild ohne Oberfläche und ohne Namen aufnehmen"
L["The picture follows right after the fight."] = "Das Bild folgt direkt nach dem Kampf."
L["Milestone screenshots without the interface and without names"] = "Screenshots bei Meilensteinen ohne Oberfläche und Namen"
L["Shorter ways"] = "Kürzere Wege"
L["A tab opens the part you read last, and its neighbours stand above the left page."] = "Ein Reiter öffnet den Teil, den du zuletzt gelesen hast, und seine Nachbarn stehen über der linken Seite."
L["What is new, by name, and what comes next."] = "Was neu ist, beim Namen genannt, und was als Nächstes kommt."
L["Below each day stands in one line what set it apart."] = "Unter jedem Tag steht in einer Zeile, was ihn besonders gemacht hat."
L["A quick note"] = "Schnelle Notiz"
L["/wfd note and a few words add a line to the notes of today."] = "/wfd notiz und ein paar Worte schreiben eine Zeile zur Notiz von heute."
L["Write a note about each of them. Their tooltip tells when you last travelled together."] = "Schreib zu jedem eine Notiz. Der Tooltip sagt, wann ihr zuletzt zusammen unterwegs wart."
L["Pictures of the world alone"] = "Bilder nur von der Welt"
L["/wfd photo or a key takes one without interface, chat and names. Pictures at milestones are taken the same way."] = "/wfd foto oder eine Taste macht eines ohne Oberfläche, Chat und Namen. Bilder bei Meilensteinen entstehen genauso."
L["Your own screenshots find their day in it. Chat and names can be covered."] = "Deine eigenen Screenshots finden darin ihren Tag. Chat und Namen lassen sich abdecken."
L["A new look"] = "Ein neues Aussehen"
L["Titles in colour, larger writing, and the figures of a page on cards."] = "Farbige Titel, größere Schrift und die Zahlen einer Seite auf Karten."
L["Names in the story of a day"] = "Namen in der Erzählung eines Tages"
L["Places, people and creatures lead to their pages."] = "Orte, Personen und Kreaturen führen zu ihren Seiten."
