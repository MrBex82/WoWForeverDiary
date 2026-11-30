# GUI-Umbau: jede Ansicht ist eine Doppelseite

Stand 26.11.2026. Grundlage: Rundgang mit `/wfd tour` (45 Aufnahmen, Leder und Gold, 120 %, schmales Register),
die Rückmeldung des Nutzers zu Zeitkapsel und Familienbuch, Recherche (Quellen unten). Ersetzt Phase 5b und die
Punkte „Seitenkopf“ aus Phase 7 im Prüfungsplan.

## Befund aus dem Rundgang

Das Buch füllt das Fenster, aber die Ansichten nutzen es auf **drei verschiedene Arten**. Das macht den Eindruck
„seltsam“, nicht ein einzelner Fehler:

| Form | Ansichten | Wirkung |
|---|---|---|
| **A: Doppelseite** (links und rechts verschieden) | Start, Tagebuch, Notizbuch, Weltkarte, Einstellungen | wirkt wie ein Buch, gut |
| **B: eine breite Seite** über das ganze Buch | alle Listen ohne gewählten Eintrag (Questbuch, Meilensteine, Premieren, Galerie, Ehrenbuch, Sehenswürdigkeiten, Dungeon-Berichte, Bestiarium, Anglerbuch, Schätze, Schicksal, Personen, Gefährten, Reittiere, Ruf, Bibliothek), Gruppen-Übersichten, Hilfe | Zeilen bis 120 Zeichen lang, kein Falz, wirkt wie eine Webseite |
| **C: schmales Blatt mitten im Leder** | Rekordbuch, Stufen-Zeitstrahl, Jahrbuch, Wochenrückblick, Gewässer und Angelzeug, Familienbuch, Zeitkapsel (`UI.ReportView`, fest höchstens 760 Punkte) | schwebt, Leder links und rechts, wirkt unfertig |

Dazu, Ansicht für Ansicht gesehen:
- **Gruppen-Übersichten** (Chronik, Ziele und Ruhm, Die Welt, Jagd und Beute, Leute und Geld, Andenken): 3 bis 7
  Karten oben, darunter die halbe Seite leer. Die Karten sagen „Füllt sich, sobald …“, die Seite bietet sonst nichts.
- **Leere Teile** (Reittiere, Ruf, Zeitkapsel): drei verschiedene Arten, „leer“ zu sagen (nur Satz; Bild plus Titel
  plus Satz; Knopf plus „Noch keine Briefe“).
- **Galerie**: alle sechs sichtbaren Bilder zeigen dieselbe Figur vor demselben Grund. Der Erinnerungswert fehlt.
- **Gut und behalten**: Start (Heute, Aufgaben, Neu seit dem letzten Lesen, Reiseziel), Tagebuch-Doppelseite,
  Weltkarte mit Liste, Kassenbuch mit Verlauf, Anglerbuch- und Bestiarium-Karten, Einstellungen mit Register links.

Nicht aufgenommen: Pergament, Modern, Kontrast, 100 und 150 %, breites Register. Die Formen sind in allen Stilen
gleich (dieselben Bausteine); geprüft wird das in Phase G7.

## Was die Recherche dazu sagt

- **Liste und Detail nebeneinander** ist das Muster der Spielebücher selbst (Abenteuerführer: Liste, Begegnung,
  Detail) und die Empfehlung für große Flächen: die Liste bleibt sichtbar, rechts der Inhalt. Ein leerer
  Detailbereich ist eine verschenkte Fläche, dort gehört eine Zusammenfassung hin.
- **Progressive Offenlegung**: zuerst das Wichtigste (Zahlen, das Neue, das Beste), Einzelheiten auf Wunsch.
- **Lesespalte** 50 bis 75 Zeichen (Baymard). Eine Buchseite ist genau so breit; eine breite Seite (Form B) nicht.
- **Leere Zustände**: sagen, was hier entsteht, und wie man dahin kommt (NN/g).
- **Reisetagebuch-Apps** (Polarsteps): geschätzt werden die Zusammenfassung vorn (Karte, Strecke, Tage, Länder)
  und Höhepunkte; bemängelt wurde die versteckte Karte und dass man eine Reise nicht in Abschnitte teilen kann.
  Für uns: jedes Kapitel und jede Gruppe bekommt eine Zusammenfassungsseite.
- **„An diesem Tag“**: von Tagebuch-Nutzern geschätzt. Haben wir schon (`Modules/Anniversary.lua`, `WFD:OnThisDay`,
  Erinnerung auf Start). Nicht neu bauen, nur sichtbarer machen, wo es passt.
- **Mitbewerber auf CurseForge** (gelesen 26.11.): Wayfarer Journal (12,7 Tsd. Downloads) und Forever Journal
  (13,7 Tsd.) setzen klar auf **Buch mit Kapiteln** und Themen; Hearthtale und Yonder auf **Liste links, Lesefläche
  rechts**; Deedlog und Journey Log auf Zahlen. Die zwei erfolgreichsten sind die buchartigsten. Unser Unterschied:
  wir sammeln viel mehr (Bestiarium, Angeln, Ehren, Leute, Geld). Das Ziel ist also, die Menge **lesbar wie ein
  Buch** zu machen, nicht noch mehr Zahlen.
- **Barrierefreiheit** (Game Accessibility Guidelines): Text 4,5:1, starker Kontrast 7:1, Größe ohne Scrollen in
  zwei Richtungen. Bleibt Prüfpunkt in jeder Phase (`tools/contrast.py`, Layoutcheck).

## Leitlinie

**Jede Ansicht ist eine aufgeschlagene Doppelseite.** Links steht, *wo ich bin und was es gibt* (Kopf, Zahlen,
Zungen, Liste). Rechts steht, *was ich gerade lese* (der gewählte Eintrag), und wenn nichts gewählt ist, **die
Zusammenfassung des Teils** (das Beste, das Neue, ein kleines Bild in Zahlen). Die rechte Seite ist nie leer.

Im schmalen Fenster (`NARROW_AT`) bleibt es wie heute: eine Seite, Auswahl öffnet die rechte Seite an ihrer Stelle,
Zurück führt zur Liste.

```
┌ Leder ─────────────────────────────────────────────────────────────────┐
│ ‹ ›                               [Tagebuch durchsuchen]   ? ⚙ ✕       │
│ ◉ ┌──────────────────────────────┐┃┌──────────────────────────────┐   │
│ ◉ │   JAGD UND BEUTE             │┃│   BESTIARIUM                 │   │
│ ◉ │      Bestiarium              │┃│   Das Wichtigste             │   │
│ ◉ │  153 Arten, 842 erlegt       │┃│        ──·◆·──               │   │
│ ◉ │       ──·◆·──                │┃│ NEU SEIT DEM LETZTEN LESEN   │   │
│ ◉ │ Alle Selten Kenner Skizzen.. │┃│  [Karte] [Karte]             │   │
│ ◉ │ ▸ Junger Wolf ........ 117   │┃│ AM HÄUFIGSTEN                │   │
│   │   Waldwolf ............ 81   │┃│  Erntebehüter 54, Wolf 47 .. │   │
│   │   Distelbär ........... 40   │┃│ SELTENSTER FUND              │   │
│   │   ...                        │┃│  Gnoll-Hauptmann, Tag 12     │   │
│   │ ◄        ~ 1 von 9 ~       ► │┃│ ◄                          ► │   │
│   └──────────────────────────────┘┃└──────────────────────────────┘   │
└────────────────────────────────────────────────────────────────────────┘
  Klick auf einen Eintrag: rechts steht der Eintrag (wie heute), Zurück zeigt wieder die Zusammenfassung.
```

## Phasen (je ein Commit; danach `tools/check_all.sh`, `/wfd layoutcheck` und `/wfd tour`, Blick durch den Nutzer)

### G1: Berichte als Doppelseite (Form C weg)
Nutzen: die sieben schwebenden Blätter werden Buchseiten; Zahlen links, Einzelheiten rechts, weniger Scrollen.
- `UI.ReportView` (`UI/Design/Report.lua:672`) bekommt das Buch wie die Listen (`K.BookHost`) und zwei Berichte:
  `def.left(rp)` und `def.right(rp)`, jede Seite mit eigenem Seitenkopf. Ohne `left`/`right` bleibt `fill`
  (Rückfall), damit nichts auf einmal umgebaut werden muss. Schmal: links, darunter rechts.
- Aufteilung (aus Phase 5b übernommen):

| Ansicht | links | rechts |
|---|---|---|
| Zeitkapsel | Brief schreiben (Entwurf, Versiegeln bis …) | Briefe an mein zukünftiges Ich |
| Familienbuch | die Charaktere | Wer war zuerst da?, am schnellsten zur Stufe |
| Wochenrückblick | die Woche in Zahlen, bester Tag, Woche davor/danach | neue Gebiete, Sehenswürdigkeiten, Ehrungen |
| Gewässer und Angelzeug | Gewässer | Angelzeug |
| Jahrbuch | das Jahr in Zahlen, fleißigster Tag | Monat für Monat |
| Stufen-Zeitstrahl | Kennzahlen, schnellste und langsamste Stufe | die Stufen |
| Rekordbuch | die besten Tage | die schlimmsten Tage (heute in einer Liste gemischt; nachsehen, wie sie gruppiert sind) |
| In Memoriam | Gedenkbild und Spruch | die letzten Tage, Link zum Tag |

- Reihenfolge: Rahmen, dann Zeitkapsel und Familienbuch (die beiden aus der Rückmeldung), dann die übrigen.
- **Erledigt (26.11.):** `def.spread` und `rp:Turn()` in `UI.ReportView`; alle acht umgestellt (Rekordbuch: Tage
  links, Stufen, Serie und dunkelster Tag rechts). Im Spiel angesehen (Leder, 120 %, 1080x700), Layoutcheck 0 Funde.
  Offen: schmales Fenster (eine Seite) und Pergament/Modern im Spiel ansehen, In Memoriam (nur nach dem Tod sichtbar).

### G2: Listen mit Zusammenfassung rechts (Form B weg)
Nutzen: wer einen Teil öffnet, sieht sofort das Wichtigste, ohne zu suchen; die Lesespalte wird buchbreit statt
bildschirmbreit.
- `UI.CollectionView` (`UI/Design/Collection.lua`): die Liste steht immer links; rechts der gewählte Eintrag
  (wie heute) oder, ohne Wahl, `def.summary(rp)`. Ohne `summary` zeigt rechts ein gemeinsamer Rückfall:
  „Neu seit dem letzten Lesen“ (heute schon über der Liste, `def.newAt`) und die drei obersten Einträge.
- Je Teil eine Zusammenfassung aus Daten, die es schon gibt (vor dem Bau je Teil nachsehen, welche Felder da sind):
  Bestiarium (häufigste Arten, seltenster Fund, Erzfeind), Anglerbuch (bester Fang, liebstes Gewässer),
  Questbuch (Gebiet mit den meisten Quests, zuletzt erledigt), Meilensteine (letzter Tag mit Meilensteinen),
  Ehrenbuch (fast geschafft, wie auf Start), Personen (am meisten gesprochen, Stammgäste), Gefährten
  (meiste gemeinsame Kills), Schicksal (häufigste Todesursache, gefährlichstes Gebiet), Schätze (bester Fund je
  Platz), Bibliothek (zuletzt gelesen, zum späteren Lesen), Sehenswürdigkeiten (nächste in der Nähe, wie das
  Reiseziel auf Start), Dungeon-Berichte (schnellster Lauf), Premieren (die nächste offene), Galerie (siehe G5).
- Die Zahlenzeile unter dem Einleitungssatz wandert nach rechts in die Zusammenfassung; links bleiben Satz,
  Zungen und Liste (weniger Kopf, mehr Liste).
- **Teil 1 erledigt (26.11.):** rechte Seite „Auf einen Blick“ (`V.side`, `V:FillGlance`) mit den Zahlen aus
  `def.summary`, Platz für `def.overview(rp, V)`; nur wenn das Buch breit genug ist (780 x Schriftfaktor). Im Spiel
  angesehen (Bestiarium, Bibliothek), Layoutcheck 0 Funde. **Offen:** `def.overview` je Teil (Liste oben).
- **Teil 2 (30.11.):** `def.glance` = kurze Listen aus den eigenen Sortierungen und Zungen eines Teils (die ersten
  drei, Überschrift = Name der Sortierung, Klick öffnet den Eintrag); Zeile aus der Listenzeile oder `def.glanceLine`.
  Bestiarium (am häufigsten, zuletzt), Anglerbuch (am meisten, neueste), Meilensteine (älteste), Bibliothek (später
  lesen), Gefährten, Reittiere, Ruf, Personen, Questbuch, Dungeon-Berichte (schnellste, meiste Kills), Schicksal
  (Erzfeinde), Schätze (beste, neueste), Ehrenbuch (fast geschafft). Ohne: Premieren, Galerie, Sehenswürdigkeiten.
  `ui_sim` schreibt jede Seite einmal. Im Spiel angesehen (Bestiarium, Personen, Ehrenbuch, Schätze), Layoutcheck
  0 Funde. Gleiche Liste zweimal hintereinander wird nur einmal gezeigt; Teile ohne Schlüssel (Ehrenbuch) zeigen
  Zeilen ohne Klick.

### G3: Gruppen-Übersichten als Kapitelanfang
Nutzen: die heute halb leere Seite wird der Einstieg in ein Kapitel des Buches: was ist neu, was ist das Beste.
- Links: Gruppentitel, Karten der Teile (wie heute, als Inhaltsverzeichnis mit Zahl und „neu“).
- Rechts: „Neu in diesem Kapitel“ (aus den `newAt` der Teile), ein Höhepunkt je Teil (aus G2), bei Leute und Geld
  der Geldverlauf klein, bei Die Welt die Karte klein mit Klick auf die Weltkarte.
- `UI/Views/Group.lua`.
- **Erledigt (30.11.):** breites Buch: links Wappen, Titel und Karten (eine Spalte, scrollt), rechts „Auf einen
  Blick“: „Neu seit dem letzten Lesen“ je Teil, dann je Liste der erste Eintrag ihrer ersten kurzen Liste (Klick
  öffnet ihn). Die Bausteine dazu (`UI.GlanceList`, `UI.COLLECTION`) liegen in `Collection.lua`. Im Spiel angesehen
  (Jagd und Beute, Leute und Geld), Layoutcheck 0 Funde. **Offen:** Kassenbuch-Verlauf und Weltkarte klein auf der
  rechten Seite (Teile, die keine Listen sind).

### G4: Leere Seiten einheitlich
Nutzen: Neue Spieler verstehen, was entsteht und wie; weniger „ist das kaputt?“.
- Ein Baustein `rp:Empty(icon, title, text, action)`: Bild, Titel, ein Satz, was hier entstehen wird, und wenn es
  einen Weg gibt, ein Tintenlink dahin (Zeitkapsel: „Brief schreiben“, Notizbuch: „Neue Seite“).
- Einsetzen in Reittiere, Ruf, Zeitkapsel, leere Filter („Keine Treffer für …“ mit „Filter zurücksetzen“), Karten
  der Gruppen-Übersicht mit 0.

- **Erledigt (30.11.):** ohne neuen Baustein: Listen, deren `def.empty` nur einen Satz sagt, zeigen ihn jetzt wie die
  übrigen als leere Seite mit Bild des Teils (`UI.PartIcon`), „Hier ist noch nichts.“ und dem Satz; ein ganz leerer
  Teil hat keine Zahlenzeile und keine rechte Seite; Zeitkapsel rechts mit Bild und „Noch keine Briefe“ (der Knopf
  bleibt links). Filter ohne Treffer bleiben Satz plus „Filter zurücksetzen“. Im Spiel angesehen (Reittiere,
  Zeitkapsel), Layoutcheck 0 Funde.

### G5: Erinnerungswert der Bilder
Nutzen: Galerie und Andenken werden das, was Reisetagebücher ausmacht: eingeklebte Momente, die sich unterscheiden.
- Heute zeigt `UI.Painting` (`UI/Components.lua`) fast immer den eigenen Helden. Vorher nachsehen (nicht raten),
  welche Ereignisse Ort, Gegner, Stufe oder Art mitbringen, und daraus wählen: Gegner bei Boss und Selten,
  Gebietsbild (Karte des Gebiets, wie auf der Weltkarte) bei Orten und neuen Gebieten, Stufenzahl als Stempel bei
  Stufen. Erst eine Probe mit drei Ereignisarten im Spiel, dann entscheiden.
- Bisher Phase 8 „Gemalte Andenken abwechslungsreicher“ im Prüfungsplan.
- **Erledigt (30.11.):** nachgesehen in den SavedVariables (Cylinsis, Spotzi): Stufen, Orte, Wochenaufgaben und
  Seltene haben `map`, `x`, `y`; Bosse und Seltene oft `npc`; Dungeons und Premieren keinen Ort. `UI.Painting`
  zeigt jetzt den Ausschnitt der Gebietskarte um die Stelle (2,4-fach, Kartenkunst wie die Weltkarte, abgeschnitten
  am Rahmen) im Licht der Art (Stufe golden, Boss/Selten rötlich, Ort hell, Aufgaben bläulich, Dungeon Stein),
  ohne Ort nur Himmel in diesen Farben. Galerie: ein Moment mit Gegner oder an einem anderen Ort bekommt immer ein
  Bild (vorher fiel der Seltene weg, weil die Ausrüstung gleich war). Im Spiel angesehen, Layoutcheck 0 Funde.

### G6: Blättern und Ränder wie im Buch
Nutzen: das Buch fühlt sich an wie eins, ohne Bedienung zu verlieren.
- Seitenkopf für Notizbuch, Kartenseite der Weltkarte und rechte Seite von Start (bisher Phase 7).
- Eckpfeile auch in Berichten mit Folge (Woche davor/danach, Jahr davor/danach).
- Mausrad über dem Rand blättert (bisher Phase 7), nur wenn der Test im Spiel zeigt, dass es verständlich ist.

- **Erledigt (30.11.):** Seitenkopf „Der Weg vor mir“ auf der rechten Startseite (neuer Text in allen Sprachen),
  „Notizbuch“ über den Seiten links; die Weltkarte bleibt ohne (ihre rechte Seite hat den Kopf, die Karte braucht den
  Platz). Berichte mit Folge bekommen Eckpfeile (`def.step` in `UI.ReportView`), zuerst der Wochenrückblick (Woche
  davor/danach, rechts nur, wenn es eine Woche danach gibt). Im Spiel angesehen und geklickt, Layoutcheck 0 Funde.
  **Nicht gebaut:** Mausrad am Rand blättert. Grund: das Mausrad scrollt heute überall, ein Rand, der anders
  reagiert, ist ohne sichtbares Zeichen schwer zu entdecken (NN/g Signifier). **Entschieden (30.11.):** das Mausrad
  bleibt beim Scrollen.

### G7: Prüfen und Aufnehmen
- `/wfd layoutcheck` in 4 Stilen x 100/120/150 %, schmal und breit; `tools/contrast.py`; `tools/ui_sim.lua`
  bekommt je Ansicht den Schritt „rechte Seite nicht leer“.
- `/wfd tour` in allen vier Stilen, vorher/nachher nebeneinander; daraus die Bilder für README und CurseForge.
- Changelog 0.4.0 in allen Sprachen.

- **Erledigt (30.11.):** `/wfd layoutcheck all` (4 Stile x 100/120/150 %) und `/wfd tour all` (4 Stile) gebaut und
  gelaufen: 12 x 45 Ansichten, 0 Funde, 0 Fehler; `contrast.py` 0 Paare unter dem Ziel; 180 Aufnahmen angesehen.
  Behoben: Familienbuch zeigte bei leerem Realm ein „-“ am Ende. Ergänzt: Premieren („Noch offen“) und Galerie
  („Bosse und Seltene“) auf einen Blick. Changelog 0.4.0 (Englisch, Deutsch) ergänzt, auch um „Alle Charaktere“.
  Offen: neue Aufnahmen für README und CurseForge (erst vor der Veröffentlichung).

## Ideen aus dem Rundgang (30.11.): 1, 2, 3, 4 und 6 umgesetzt
Kacheln nehmen weniger Spalten statt umzubrechen (6); Aufgaben und Sammelalbum als Doppelseite (1); Gruppenseiten
rechts mit Gebieten, Kassenbuch und Familie (2); Kapitel ab zwei Tagen beginnen mit ihrer Zusammenfassung (3); der
Tag schreibt seinen Weg durch die Gebiete mit, „Mein Weg: A › B › C“ im Tageskopf, erst für Tage ab dieser Version
(4). Im Spiel angesehen, `/wfd layoutcheck all` 0 Funde. 5 (Suche über alle Charaktere): Kreaturen und Fänge,
die nur andere Charaktere haben, stehen mit deren Namen im Suchindex und öffnen ihre Karte in „Alle Charaktere“;
`ui_sim` prüft es, im Spiel angesehen (Flusspfoten, öffnet „Alle Charaktere“).

Die ursprüngliche Liste:
1. **Ziele und Ruhm als Doppelseite:** Aufgaben und Sammelalbum sind noch eine breite Seite (Aufgaben: Tag, Woche,
   Monat links, eigene Ziele rechts; Sammelalbum: Alben links, „fast geschafft“ rechts).
2. **Gruppen-Übersicht mit Berichten:** Die Welt und Andenken zeigen rechts oft nur „nichts Neues“. Dazu passen
   die kleine Weltkarte, der Geldverlauf (Leute und Geld), das Familienbuch (wer zuletzt gespielt hat).
3. **Kapitel-Zusammenfassung im Tagebuch** (wie Polarsteps: Reise vorn zusammengefasst): ein Klick auf ein Kapitel
   zeigt rechts Tage, Kilometer, Gebiete, besten Tag und die Route klein.
4. **„Unterwegs von ... nach ...“** im Tageskopf (Prüfungsplan Phase 8, braucht neue Daten).
5. **Suche über alle Charaktere** (Prüfungsplan Phase 9).
6. Kleinigkeit: Stufen-Zeitstrahl, Kachel „12 Std. 21 Min.“ bricht bei 120 % um.

## Was nicht geändert wird
Register links, Suche, Zurück/Vor, Lesezeichen, Stile, Schriftgröße, Fenstergröße, Start und Tagebuch (schon
Doppelseite), Weltkarte, Einstellungen. Keine neuen Daten außer dort, wo eine Phase es ausdrücklich nennt.

## Offen (Entscheidung des Nutzers)
1. Reihenfolge: G1 zuerst (behebt die Rückmeldung) oder G2 zuerst (größter Nutzen, betrifft 16 Listen)?
2. Soll rechts beim Öffnen eines Teils die Zusammenfassung stehen (Vorschlag), oder gleich der erste Eintrag?
3. Gilt der Umbau noch für 0.4.0 oder wird er 0.5.0 (0.4.0 dann zuerst veröffentlichen)?

## Quellen
- Rundgang: `/wfd tour`, 45 Aufnahmen vom 26.11.2026 in `_forever_/Screenshots` (WoWScrnShot_112626_1425* bis 142646).
- NN/g, Empty states: https://www.nngroup.com/articles/empty-state-interface-design/
- NN/g, Progressive disclosure: https://www.nngroup.com/articles/progressive-disclosure/
- Baymard, Zeilenlänge: https://baymard.com/blog/line-length-readability
- Game Accessibility Guidelines: https://gameaccessibilityguidelines.com/
- Polarsteps (Nutzerstimmen und Funktionen, gelesen 26.11.)
- CurseForge (gelesen 26.11.): forever-journal, wayfarer-journal, forever-journey-log, explorers-field-journal (Yonder),
  hearthtale, deedlog, spoonards-journal-character-chronicle
