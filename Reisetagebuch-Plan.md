# Plan: Reisetagebuch zurück, Bedienung bleibt (klassisch + modern)

## Kontext

Mit 0.4.0 liegt das Buch in einem App-Fenster: Ledereinband außen, darin ein heller "Schreibtisch" (`leaf`),
eine dunkle Kopfleiste wie ein Browser und eine dunkle Register-Leiste wie eine App-Seitenleiste; das Buch selbst
ist nur ein Teil davon. Der Inhalt ist seit den Phasen 1 bis 12 buchartig (Tinte, Randzahlen, Kolumnentitel), aber der
**Rahmen** und die **Seitenköpfe** sind es nicht mehr. In 0.3.x war das Buch das Fenster und jede Seite hatte einen
großen Titel in der Mitte (Aufnahmen `screenshots/0.3.0/02_today.png`, `04_bestiary_shiny.png`, `10_atlas.png`).

**Entscheidungen des Nutzers (26.11.2026):**
- Zurück vom Klassischen: **das Buch füllt das Fenster** und **Seitentitel mittig** (Titel, Unterzeile, Zierstrich).
- Vom Modernen bleibt: **Suche (Strg+F)**, **Zurück/Vor**, **Namen sichtbar**, **Fenster frei skalierbar** (Schrift bis 150 %).
- **Register bleibt links**, wird aber Teil des Ledereinbands (keine dunkle App-Leiste, kein eigener Kasten).
- Weiter gültig (19.11.): nur Spielschriften; Modern und Starker Kontrast bleiben sachlicher (Knöpfe bleiben Knöpfe).

**Recherche, die den Plan stützt:**
- NN/g: Flache Oberflächen sind nicht das Problem, sondern **schwache Signifier**; Links, die wie normaler Text
  aussehen, kosten Nutzer Zeit ([Flat UI elements attract less attention](https://nngroup.com/articles/flat-ui-less-attention-cause-uncertainty),
  [Clickable elements](https://www.nngroup.com/articles/clickable-elements/)). Folge für uns: Tintenlinks brauchen
  ein sichtbares Zeichen (Unterstreichung oder Pfeil) auch ohne Maus darüber.
- Hybrid ist die übliche Empfehlung: flache, klare Ordnung als Basis, gegenständliche Hinweise nur dort, wo sie
  Bedienung erklären ([IU UX](https://ux.iu.edu/articles/skeuomorphic-flat-design/index.html),
  [ZURB Skeuminimalism](https://helio.zurb.com/definitions/skeuminimalism/)).
- Reisetagebücher: Kopf mit Datum und Ort, eingeklebte Fundstücke mit Klebeband, Karten, Stempel
  ([Caran d'Ache](https://carandache.com/ch/de/guide-to-creating-a-travel-journal),
  [viel-unterwegs.de](https://viel-unterwegs.de/reisetagebuch-gestalten/)). Nur als optionale Phase 4, weil nicht gewählt.

## Entwurf (Leder und Gold, Bestiarium)

```
┌─ Leder, Naht ringsum ───────────────────────────────────────────────────────┐
│ ‹ ›  (Leder, zum Ziehen)                     [Suchen (Strg+F)]  ⚑ ⚙ ? ✕     │
│─────────────────────────────────────────────────────────────────────────────│
│ Start          ┌───────────────────────────┐┃┌───────────────────────────┐ │
│ Tagebuch       │      JAGD UND BEUTE       │┃│        BESTIARIUM         │ │ <- Kolumnentitel (wie jetzt)
│ Notizbuch      │        Bestiarium         │┃│        Junger Wolf        │ │ <- NEU: Titel mittig, MORPHEUS
│ Chronik        │ 361 KREATUREN IN 46 ARTEN │┃│ WALD VON ELWYNN - STUFE 2 │ │ <- NEU: Unterzeile
│ Ziele und Ruhm │        ──·◆·──            │┃│        ──·◆·──            │ │ <- NEU: Zierstrich
│ Die Welt       │ Einleitungssatz ...       │┃│ Bericht wie jetzt ...     │ │
│▌Jagd und Beute │ Alle  Selten  Bosse       │┃│                           │ │
│   ◆ Bestiarium │ ▸ Junger Wolf ...... 117  │┃│                           │ │
│     Anglerbuch │   Waldwolf ......... 81   │┃│                           │ │
│ Leute und Geld │ ◄                         │┃│     ~ 12 von 46 ~       ► │ │ <- Eckpfeile, Seitenzahl mit Tilden
│ Andenken       └───────────────────────────┘┃└───────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────────────┘
```
(Die eingeklebte Bildecke im gezeichneten Entwurf gehört zur optionalen Phase 4.)

Kein heller Schreibtisch mehr, keine dunkle Kopf- und Registerleiste: alles außerhalb der Seiten ist Einband.

## Phasen (je ein Commit, danach Spieltest durch den Nutzer in Leder, Pergament, Modern; 100 und 150 %)

### Phase 1: Das Buch ist das Fenster (Rahmen)
Datei: `UI/Shell/Shell.lua` (`UI:BuildShell` ab Zeile 664, `layout`/`contentSize` 640-662), `UI/Design/Kit.lua`.
- `S.inner` (Material `leaf`, Zeile 675) entfällt als sichtbare Fläche: Kopfbereich, Register und Seiten liegen
  direkt auf dem Leder (`K.Material(f, "leather")` bleibt). Rahmen-Abstand 7 px bleibt als Rand.
- Kopfleiste `S.top` (Zeile 683ff.): Material `dark` weg, bleibt als unsichtbare Zugfläche; Zurück/Vor,
  Suchfeld, Lesezeichen, Zahnrad, Hilfe, Schließen bleiben an ihrem Platz. Der `K.GoldRule` darunter bleibt als
  geprägte Linie auf dem Leder.
- Register `S.rail` (Zeile 742ff.): Material `dark` und die Goldlinie am rechten Rand weg; Zeilen, Zähler,
  Lesezeichen, Einklappen, schmale Form (54 px) bleiben unverändert. Die `rail*`-Farben sind schon für dunklen
  Grund gemacht (`Tokens.lua:77-80`), Kontrast auf `binding.tga` mit `tools/contrast.py` prüfen.
- `K.BookHost` (`Kit.lua:1553`): Abstände 10/8/16/14 zum Schreibtisch neu, das Buch füllt den Platz rechts vom
  Register bis auf den Schatten. Gleiches für die direkten `K.Spread`-Nutzer (`Report.lua:607`, `Views/Diary.lua:179`).
- Naht ringsum am Einband wie in 0.3.x (Vorlage: `git show v0.3.6:WoWForeverDiary/UI/Book.lua`, Zeilen 1279-1281).
- Modern und Kontrast: gleiche Ordnung, flaches "Leder" ihres Stils, keine Naht.
- Größe bleibt frei (760x520 Minimum, `NARROW_AT`), Deckblatt (`UI/Book.lua` `buildCover`) unverändert.

### Phase 2: Seitentitel mittig
- Neuer Baustein `K.PageTitle(page, title, sub)` in `Kit.lua`, portiert aus `UI.PageTitle`
  (`git show v0.3.6:WoWForeverDiary/UI/PagesFront.lua`, Zeilen 35-58): Titel in `UI.HEAD` (MORPHEUS) Größe 32
  mal Schriftfaktor, Farbe `rubric`, `UI.FitText` (Widgets.lua:312) verkleinert lange Titel bis 18; Unterzeile
  in Großbuchstaben (`UI.Upper`), `muted`; darunter der Zierstrich aus `UI.PageDivider` (`UI/PagesFront.lua:49`,
  heute ungenutzt), umgestellt auf Tokens statt fester Goldwerte. Liefert die Höhe zurück, darunter beginnt der Inhalt.
- In allen vier Stilen (0.3.x hatte ihn auch in Modern, `screenshots/0.3.0/13_modern_today.png`).
- Inhalt der Titel: links der Teil (Unterzeile: die Zahl aus dem Einleitungssatz oder Gebiet), rechts der
  geöffnete Eintrag (Unterzeile: Ort, Stufe). Die bisherigen Überschriften oben auf der Seite, die dasselbe sagen,
  fallen weg (keine doppelten Titel). Vor dem Umbau je Ansicht festhalten, was heute oben steht.
- Reihenfolge: `Design/Collection.lua` und `Design/Report.lua` (damit alle 16 Listen), dann `Views/Diary.lua`
  (Kapitel links, Tag rechts mit Datum als Titel), `Start.lua`, `Group.lua`, `World.lua`, `Goals.lua`,
  `People.lua`, `Chronicle.lua`, `Notebook.lua`, `Settings.lua`, `Help.lua`.
- Neue Texte (Unterzeilen) in allen neun Sprachen, ohne Gedankenstriche (`tools/loc_add.py`, `check_locales.py`).

### Phase 3: Fuß und Blättern wie in 0.3.x
- Seitenzahl im Fuß (`b:SetFolio`, `Kit.lua:1496`) in Leder und Pergament mit Tilden: "~ 12 von 46 ~",
  "~ Tag 9 von 15 ~"; Inhalt bleibt die Stelle im Teil (Entscheidung aus dem Buch-und-Fenster-Plan).
- Eckpfeile unten links und rechts (`UI.PageArrow`, `Widgets.lua:711`, heute ungenutzt) dort, wo es eine Folge
  gibt: Listen = vorheriger/nächster Eintrag (Reihenfolge `self.order` in `Collection.lua:356`), Tagebuch =
  Tag davor/danach (ersetzt die Tintenlinks im Fuß, Tooltip mit dem Wort). Mausrad bleibt Scrollen.
- Tintenlinks bekommen ein Zeichen auch ohne Maus (dauerhaft unterstrichen oder "›"), nach NN/g.

### Phase 4 (optional, nur wenn gewünscht): Reisespuren
- `stains.tga` (heute ungenutzt) leise auf den Pergamentseiten wie in 0.3.x.
- Bilder und Andenken "eingeklebt" (leichte Drehung, Klebestreifen) in Galerie und Tagebuch-Andenken.
- Kopf eines Tages als Reisetagebuch-Kopf: Datum, Ort, unterwegs von ... nach ...

### Phase 5: Abschluss
- `/wfd layoutcheck` bei 100, 120, 150 % in allen vier Stilen, 760x520 bis groß; `tools/check_all.sh`,
  `tools/contrast.py`, `tools/ui_sim.lua`.
- Neue Aufnahmen (vorher/nachher), Changelog in allen Sprachen anpassen ("Links ein Register ..." stimmt weiter,
  "Fenster" durch "Buch" ersetzen), README/CurseForge-Bilder.

## Prüfen (jede Phase)
1. `tools/check_all.sh` (Lua-Syntax, Sprachen, ungenutzte Schlüssel, darin auch `ui_sim.lua`: jede Ansicht öffnet).
2. Im Spiel durch den Nutzer: `/reload` nur über den SecureActionButton; ich starte das Spiel nie selbst.
   Rundgang Start, Tagebuch, Bestiarium, Weltkarte, Einstellungen in Leder, Pergament, Modern; dann `/wfd layoutcheck`.
3. Schmal (Register 54 px) und groß; Strg+Mausrad; Suche, Zurück/Vor, Lesezeichen funktionieren.

## Offen
- Versionsnummer: ob 0.4.0 schon auf CurseForge hochgeladen ist (Tag und ZIP liegen vor). Wenn ja, wird das 0.4.1.
- Phase 4 ja oder nein, nach Phase 3 entscheiden.
