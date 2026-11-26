# Plan: Prüfung, Bereinigung und die offenen Ideen

Stand 26.11.2026, `main` ab `adc65af` (nicht gepusht). Grundlage: der Code, die Aufnahmen und Läufe im Spiel von
heute, die API-Doku und Blizzards Regeln für Addons (Quellen am Ende). Was nicht nachgesehen werden konnte, steht als
„nachsehen“ in der Phase, nicht als Annahme.

## Vorab: Ko-fi-Link im Spiel (entschieden)

**Spendenaufruf im Spiel.** In den Einstellungen unter Daten steht „Unterstützung“ mit
`https://ko-fi.com/mrbex` und dem Satz „If you enjoy the diary, you can support its development“
(`UI/Views/Settings.lua:211`). Das veröffentlichte 0.3.6 hat ihn ebenfalls (`UI/Comfort.lua:1151`,
`UI/PagesAppendix.lua:2264` im Tag `v0.3.6`).

Blizzards Regel 5 der UI Add-On Development Policy: Addons dürfen nicht um Spenden bitten, solche Bitten gehören auf
die Webseite oder die Seite, auf der das Addon verteilt wird, nicht ins Spiel.

**Entscheidung des Nutzers (26.11.2026):** Der Link bleibt, weil nicht aktiv geworben wird und nichts hinter einer
Bezahlschranke liegt. Festgehalten: Regel 5 ist eine eigene Regel neben 1 (kostenlos) und 4 (keine Werbung) und
nennt Spendenbitten im Spiel ausdrücklich. Das Risiko trägt der Nutzer bewusst; in Phase 4 steht der Punkt als
„entschieden, bleibt“.

## Phasen (je ein Commit, danach `tools/check_all.sh` und, wo die Oberfläche betroffen ist, Spieltest)

### Phase 1: Prüfwerkzeuge schärfen (zuerst, damit alles Weitere geprüft werden kann)
- **Layoutcheck meldet abgekürzten Text.** `FontString:IsTruncated()` gibt es im Client: das Addon nutzt es schon
  (`UI/Design/Kit.lua:179` in `K.ShowFull`, `UI/Components.lua:41`). Korrektur nach dem Lesen: `UI/LayoutCheck.lua`
  prüfte abgekürzten Text schon, aber nur bei umbrechendem Text ohne Zeilenlimit; einzeilige Texte wie die
  Gold-Kachel fielen durch. Erledigt (74232b0): auch einzeilig gekürzte Schrift ist ein Fund („gekürzt“), Ausnahmen
  sind Punktlinien und Texte mit vollem Text im Tooltip (`fs.mayCut`). Im Spiel noch nicht gelaufen.
- **Simulation für „Alle Charaktere“.** `tools/ui_sim.lua` bekommt zwei erfundene Charaktere im Konto
  (`S.creatures[id].by`, `S.catches[id].by`) und prüft: Summe der Kills, eigene Zahl gewinnt über die gespeicherte,
  Steckbrief listet beide, Filter und Suche, Demo-Modus zeigt nur eigene Daten. Erledigt (74232b0), schlägt bei
  falscher Erwartung an (gegengeprüft).
- Danach Layoutcheck im Spiel in allen vier Stilen bei 100, 120, 150 % und im kleinsten Fenster.
  Funde gehen in Phase 6.

### Phase 2: Code-Review (Richtigkeit)
Umfang: alles seit `v0.3.6`, Schwerpunkt auf dem, was heute neu kam. Vorgehen je Modul, Funde als Liste mit Datei und
Zeile, behoben in eigenen Commits.
- **Gespeicherte Daten:** Umzüge alter Daten (Namen statt Nummern bei Kreaturen in `Modules/Tracker_Kills.lua`,
  `creaturesShared`), Wachstum von `WFDiaryDB` durch `by` je Charakter, Verhalten beim Löschen eines Charakters.
- **Ereignisse und Leistung:** was bei jedem Kill, Schritt und Fang läuft (Tracker, `NoteCreature`), `OnUpdate`-Skripte,
  Neuaufbau der Listen (`K.Virtual`), Kosten von `newAt` im Ehrenbuch (läuft über alle Ereignisse je Eintrag).
- **Kampf:** was im Kampf gesperrt ist (der Knopf mit `SecureActionButtonTemplate` in `UI/Design/Kit.lua:1016`),
  Öffnen und Größenänderung des Fensters im Kampf. Nachsehen im Spiel, nicht annehmen.
- **Taint:** die Hooks auf Spielfunktionen (`hooksecurefunc` auf `TakeTaxiNode`, `RepairAllItems`, `GetQuestReward`,
  `JumpOrAscendStart` in `Modules/Firsts.lua`, `Tracker_Money.lua`, `Tracker_Quests.lua`, `Tracker_Path.lua`):
  nur lesen, nichts verändern. In der Doku zu `hooksecurefunc` nachsehen, was das für Taint heißt.
- Werkzeug: `/code-review` auf den Stand seit `v0.3.6`, Funde von Hand nachprüfen.
- Erledigt (26.11., 8912444): Review der heutigen Änderungen und der riskanten Stellen (nicht alle 16.000 Zeilen seit
  0.3.6 einzeln). 5 Funde, alle behoben: Ehrenbuch-Zeitpunkte zwischengespeichert; Kontozahlen an der GUID statt an
  Realm und Name (Umbenennung, sofern die GUID bleibt; Quellen sind dazu nicht sicher, im Spiel nicht prüfbar; ein
  gelöschter oder übertragener Charakter zählt weiter mit seinem Namen); Arten ohne Zahlen als verdeckte Karte;
  Umzugs-Code prüft Kreatureneinträge; kleines Wort ohne Titel linksbündig.

### Phase 3: Sicherheitsprüfung
Bereits nachgesehen: kein `loadstring`, `RunScript`, `setfenv` im Addon; kein `SendChatMessage`, `SendAddonMessage`,
`BNSend*` (das Addon sendet nichts an andere). In den Chat geht nur, was der Spieler selbst abschickt:
`ChatFrame_OpenChat` füllt das Eingabefeld (`UI/Views/Chronicle.lua:614`), `ChatEdit_InsertLink` bei Umschalt-Klick
(`UI/Design/Report.lua:173`).
- **Umzugs-Code** (`Modules/Transfer.lua`, `/wfd import`): fremder Text wird eingelesen. Prüfen: Größengrenzen,
  Typprüfung jedes Feldes, was überschrieben werden darf, Verhalten bei kaputtem oder bösartigem Code.
  Mit erfundenen kaputten Codes in `ui_sim` testen.
- **Neuladen-Knopf:** `SecureActionButtonTemplate` mit `macrotext = "/reload"` (`UI/Design/Kit.lua:1016-1019`):
  festhalten, dass der Text fest ist und von nichts außen kommt.
- **Gespeicherte Daten anderer Spieler:** Namen von Gruppenmitgliedern und Handelspartnern, Texte gelesener Bücher.
  Prüfen, was in Export (Text, JSON, Markdown) und Umzugs-Code landet, und ob der Hinweis im Disclaimer stimmt.
- **Bildschirmfotos:** `Screenshot()` in `Core.lua:440` nur bei Meilensteinen und nur mit der Einstellung.
- **Ergebnis (26.11.):**
  - Umzugs-Code: liest nur ein eigenes Textformat (kein Code), Tiefe höchstens 40, Größe höchstens 16 MB und 1:200,
    Prüfsumme, Bild- und Linkcodes in Texten werden entfernt; geprüft wird die Form der obersten Teile, nicht jedes
    Feld darin (ein manipulierter Code kann nur das eigene Tagebuch stören, `/wfd restore` holt das alte zurück).
    Neu: Namen der Charaktere zu den Kontozahlen reisen mit; `ui_sim` prüft beschädigte, gekürzte, zu große, zu tiefe
    und erfundene Codes.
  - **Fund Neuladen-Knopf:** Ein Knopf mit `SecureActionButtonTemplate` macht seine Eltern und den Rahmen, an dem er
    hängt, geschützt (warcraft.wiki.gg, IsProtected und SecureActionButtonTemplate). Er lag im gemeinsamen Dialog:
    nach einem abgebrochenen Neuladen-Dialog konnte im Kampf kein Dialog des Tagebuchs mehr erscheinen. Behoben: der
    Knopf ist ein eigener Rahmen auf UIParent, liegt per Koordinaten über OK, nur außerhalb des Kampfes sichtbar, bei
    Kampfbeginn versteckt. Text fest `/reload`. Im Spiel geprüft außerhalb des Kampfes: Abbrechen, danach normaler
    Dialog (OK lädt nicht neu), dann „Jetzt neu laden“ lädt neu. Der Fall im Kampf ist nicht geprüft.
  - Bildschirmfotos nur mit Einstellung; Tooltip-Zeile über `TooltipDataProcessor` bzw. `HookScript`, nur lesend;
    Export (Text, JSON, Markdown) enthält NPCs, keine Gruppenmitglieder; der Umzugs-Code enthält das ganze Tagebuch
    samt Notizbuch und Gruppenmitgliedern (gewollt, er ist für den eigenen Umzug).

### Phase 4: Blizzards Regeln (UI Add-On Development Policy, 8 Punkte, dazu Terms of Use und EULA)
| Regel | Stand | Zu tun |
|---|---|---|
| 1 kostenlos | CurseForge, frei | nichts |
| 2 Code sichtbar, nicht verschleiert | Lua im Klartext | nachsehen, ob Daten-Dateien (z. B. `Modules/PlaceData.lua`) verschlüsselt oder gepackt wirken |
| 3 keine Last für Realms und Spieler | sendet nichts, Chat nur lokal | Plattenzugriff und Bildrate messen (große `WFDiaryDB`, lange Tagebücher) |
| 4 keine Werbung | nichts gefunden | nichts |
| 5 keine Spendenbitte im Spiel | Ko-fi in den Einstellungen | entschieden: bleibt (siehe oben) |
| 6 Inhalte ESRB „T“ | Flecken „Blut, Schweiß, Tränen“, Tode, Erzfeinde | einmal alle Texte und Bilder darauf lesen |
| 7 Terms of Use und EULA | Hooks lesen nur, keine Automatik | aktuelle Fassung lesen, Punkte zu Automatisierung und Daten anderer Spieler abgleichen |
| 8 Blizzard darf Funktionen abschalten | gilt | nichts |
- **Name:** Das Addon heißt „WoW Forever Diary“, das Spiel offiziell „World of Warcraft: Forever“ (seit 4.11.2026).
  Nachsehen, was Blizzard und CurseForge zu Produktnamen in Addon-Namen sagen; der Disclaimer der Beschreibung
  nennt Blizzard schon als Markeninhaber.

- **Ergebnis (26.11.):**
  - Regel 2: Code im Klartext; die größte Daten-Datei `Modules/PlaceData.lua` (7 KB) ist eine lesbare Tabelle mit
    Herkunftsangabe; längste Zeilen sind Übersetzungen (unter 620 Zeichen). Nichts verschleiert.
  - Regel 3: kein Senden an andere, Chat nur lokal. Laufende Arbeit: Wegspur alle 2 s, Prüfungen alle 5 bis 300 s,
    Fenster-Hilfen nur bei offenem Fenster. Größte Tagebuchdatei 938 KB nach 22 Tagen (Cylinsis), Kontodatei 87 KB.
    Offen: Kosten der Ehrungsprüfung alle 12 s im Spiel messen (`debugprofilestop`), Wachstum der Datei beobachten.
  - Regel 5: entschieden, bleibt.
  - Regel 6: keine groben Wörter in Code und Übersetzungen; Tod, Erzfeinde und Blutflecken entsprechen „T“.
  - Regel 7 (EULA, Stand 21.3.2024, Abschnitt 1.C): Bots, Hacks und „Data Mining“ sind verboten, Blizzard erlaubt aber
    ausdrücklich „certain third-party user interfaces“; das Addon nutzt nur die Addon-Schnittstelle, die Hooks lesen
    nur, nichts steuert den Charakter (der einzige gesicherte Knopf lädt auf Klick neu).
  - Name: Blizzards Markenrichtlinien regeln Addon-Namen nicht ausdrücklich; sie verbieten aber, eine Marke mit dem
    eigenen Namen zu verbinden („Acme Warcraft“) und eine Nähe zu Blizzard nahezulegen, und verlangen die Markenzeile.
    CurseForge hat keine Namensregel. Markenzeile in README und Beschreibung übernommen. Ob „WoW Forever Diary“ als
    Name bleibt, ist eine Entscheidung des Nutzers.

### Phase 5: Code-Bereinigung
Vorher Sicherung: Tag `backup-vor-bereinigung` und Kopie wie am 19.11.
- **Reste des alten Buchs:** Die Dateien von 0.3.x laden noch (`UI/Book.lua`, `UI/Widgets.lua`, `UI/Pages*.lua`,
  `UI/Cards.lua`, `UI/Components.lua`, `UI/Themes.lua`). Gefunden: `UI.PageDivider` und `UI.ProgressBar`
  (`UI/PagesFront.lua`) und `UI.Page` (`UI/Widgets.lua:439`) werden nirgends mehr gerufen; `Media/marble.tga` wird
  nicht genutzt. Ein Skript listet alle Funktionen ohne Aufruf; jede wird einzeln nachgesehen, bevor sie geht.
- **Doppelte Farbsysteme:** `UI.c` (`UI/Themes.lua`) neben `UI.TOKENS` (`UI/Design/Tokens.lua`): nachsehen, wer `UI.c`
  noch braucht (Deckblatt, Meldungen), und auf Tokens umstellen, wo es sicher geht.
- Ungenutzte Sprachschlüssel (`tools/unused_keys.py`), tote Einstellungen in `WFDiaryDB`.
- In kleinen Commits, nach jedem `check_all.sh`, am Ende Layoutcheck im Spiel.
- **Ergebnis (26.11., 3829c64):** Sicherung als Tag `backup-vor-bereinigung` und Bundle
  `D:\Git\WoW_Forever_Diary_Backup\stand-vor-bereinigung-20261126.bundle`. Gesucht mit einer Erreichbarkeitsanalyse
  (was vom heutigen Code, `Bindings.xml` und `ui_sim` aus noch aufgerufen wird). Entfernt (etwa 300 Zeilen und 768 KB):
  `UI.Page` samt Seitenzeichnung, `Pool:Check` und `UI.TextW`, `UI/PagesFront.lua` (Leaderzeile, Fortschrittsbalken,
  Seitentrenner), `K.FullTip`, `UI:ShellBack`, `UI:GoToDay`, `Media/marble.tga` mit `tools/gen_marble.lua`, zwei
  verwaiste Übersetzungen in allen Sprachen. `tools/unused_keys.py --remove` bewusst nicht benutzt: es hält die
  Grammatiktabelle der deutschen Gebietsnamen (`deDE.lua:183`) für ungenutzt und würde sie beschädigen.
- **Bewusst gelassen:** das alte Farbsystem `UI.c` wird noch in 6 Dateien genutzt (Deckblatt, Meldungen, Karten,
  Bequemlichkeiten). Umstellen auf Tokens ändert sichtbar Farben in allen Stilen und braucht einen eigenen Rundgang
  im Spiel; eigener Schritt, wenn gewünscht.

### Phase 5b: aufgegangen im GUI-Umbau
Siehe `GUI-Umbau-Plan.md` (Phase G1, dazu Seitenköpfe aus Phase 7 und Bilder aus Phase 8).

### Phase 6: Kleinigkeiten aus dem Rundgang
- Randzeile weglassen, wenn eine Liste nur eine Zahl hat und der Einleitungssatz sie schon nennt (Galerie: „39 Galerie“).
- Kapitelverzeichnis: Zahl der Kapitel zurück in den Seitenkopf („8 Kapitel, Tage 1-22“).
- Doppelte Titel in Rekorden, Jahrbuch, Wochenrückblick (Kolumnentitel und Seitentitel gleich): Entscheidung nötig,
  ob der Kolumnentitel dort die Gruppe statt des Teils zeigt.
- Nachsehen: Zunge „Alle“ im Bestiarium war auf einer Aufnahme nicht unterstrichen.
- Funde des schärferen Layoutchecks aus Phase 1 (Lauf 26.11., 4 Stile x 100/120/150 %, Fenster 1430x736, 44 Ansichten,
  ausgewertet aus `WFDiaryDB.layoutCheck`; 0 Fehler, 4 verschiedene Funde):
  - Suchfeld oben: Hinweis „Tagebuch durchsuchen (Strg + F)“ gekürzt bei 120 und 150 % in jeder Ansicht und jedem Stil.
  - Gefährten in Modern und Kontrast (alle Größen): „Am meisten gemeinsam“ gekürzt (vermutlich das Sortiermenü; nachsehen).
  - Start in Modern und Kontrast bei 120 %: Gold heute „-37 56“ gekürzt, trotz der Umstellung auf zwei Kacheln je Reihe
    (24bf06b). Nachsehen, ob `UI.MeasureWidth` die Münzbilder im Text mitmisst.
  - Galerie bei 120 und 150 %: „Lauf diese Woche 28 Kilometer …“ gekürzt. Woher die Zeile in der Galerie kommt, nachsehen.
  - Erledigt (26.11.): Suchfeld wächst mit der Schrift, sonst nur „Tagebuch durchsuchen“ und Tasten im Tooltip;
    Sortierauswahl mindestens so breit wie ihre längste Wahl; Gold heute misst am eigenen Text (es fehlte 1 Punkt);
    Galerie: der Titel unter einem Bild ist gewollt gekürzt, der Tooltip zeigt ihn ganz. Zweiter Lauf: 0 Funde in allen
    12 Kombinationen.

### Phase 7: Buchgefühl
- **Mausrad blättert**, wie in 0.3.x (dort `UI:Flip` am Buch). Heute scrollt es nur, Strg + Mausrad skaliert
  (`UI/Shell/Shell.lua:819`). Vorschlag: über Listen und Berichten scrollt es wie bisher, über Rand, Fuß und Leder
  blättert es (Tag im Tagebuch, Eintrag in Listen). Im Spiel prüfen, ob das verständlich ist.
- **Seitenkopf** für Notizbuch, Kartenseite der Weltkarte und rechte Seite von Start.

### Phase 8: Reisetagebuch-Daten
- **„Unterwegs von … nach …“:** Heute speichert ein Tag nur Zeit je Gebiet (`d.zones`), keine Reihenfolge. Neu: beim
  Gebietswechsel (`Modules/Tracker_Progress.lua`, Stelle mit `lastZone`) die Folge der Gebiete des Tages mitschreiben,
  ohne Wiederholung hintereinander, mit Obergrenze. Der Tageskopf zeigt sie für Tage ab dieser Version.
- **Gemalte Andenken abwechslungsreicher:** `UI.Painting` (`UI/Components.lua:1385`) zeigt den eigenen Helden, einen
  Gegner nur bei Ereignissen mit `ev.npc`. Nachsehen, welche Ereignisse welche Daten haben (Ort, Stufe, Art), und
  daraus Hintergrund oder Haltung wählen.

### Phase 9: Kontoweit ausbauen
- Suche (Strg + F) findet auch Kreaturen und Fänge der anderen Charaktere (Ergebnis führt in „Alle Charaktere“).
- Schätze: „Alle Charaktere“ braucht eigene Kontodaten (heute nur je Charakter in `days[].loot`); erst nachsehen, wie
  groß das würde.
- Changelog 0.4.0 um „Alle Charaktere“ ergänzen.

### Phase 10: Abschluss und Veröffentlichung
- Layoutcheck, `contrast.py`, `ui_sim`, Spielrundgang in drei Stilen.
- Changelog und Beschreibungen, Antwort an den Kommentator auf CurseForge.
- Push, Tag `v0.4.0` neu, ZIP neu: nur nach ausdrücklichem Ja.

## Reihenfolge für heute
Phasen 1 bis 5 (Werkzeuge, Review, Sicherheit, Regeln, Bereinigung). Die Ideen (6 bis 9) danach.

## Quellen
- UI Add-On Development Policy (Blizzard, 8 Regeln): https://us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534
- FontString:IsTruncated: https://warcraft.wiki.gg/wiki/API:FontString_IsTruncated
- World of Warcraft: Forever: https://warcraft.wiki.gg/wiki/WoW_Forever, https://worldofwarcraft.blizzard.com/en-us/news/24302093
