# WoW Forever Diary

Ein Reisetagebuch-Addon für WoW Classic Era. Ab dem ersten Login schreibt es mit, was deinem Charakter passiert:
Gespräche, Quests, Kills, Seltene und Bosse, Tode, Gold nach Herkunft, Beute, Stufen, Zonen, Dungeons, Berufe,
Flüge, Fußspuren, Strecke und Spielzeit. Aus jedem Tag wird ein kurzer Eintrag in ganz normalen Sätzen.

## Installation

Den Ordner `WoWForeverDiary` nach `World of Warcraft\_forever_\Interface\AddOns\` kopieren (bei WoW Classic Era
nach `World of Warcraft\_classic_era_\Interface\AddOns\`) und das Spiel starten (oder im Spiel `/reload`, falls es
schon läuft).

## Bedienung

| Befehl | Wirkung |
|---|---|
| `/wfd` (oder `/diary`, `/tagebuch`) | Tagebuch öffnen oder schließen, auch über den Minimap-Button |
| `/wfd bestiarium`, `/wfd ehrenbuch`, `/wfd kassenbuch`, `/wfd einstellungen` ... | Das Buch gleich an diesem Teil öffnen (englisch geht auch: `bestiary`, `honour`, `ledger`, `settings`; `/wfd schicksal` oder `fate` für die Tode) |
| `/wfd 12` | Das Buch am Tag 12 öffnen |
| `/wfd note Text` (oder `/wfd notiz Text`) | Eine Zeile mit Uhrzeit und Ort zur Notiz von heute schreiben, ohne Text das Fenster dafür öffnen |
| `/wfd demo` | Beispieldaten nur im Speicher, zum Anschauen der Oberfläche |
| `/wfd photo` (oder `foto`, auch als Taste in der Tastaturbelegung) | Ein Bild nur von der Welt: ohne Oberfläche, Chat und Namen. Im Kampf kommt es direkt danach |
| `/wfd shot` | Screenshots bei Meilensteinen an oder aus |
| `/wfd minimap` | Minimap-Button ein- oder ausblenden |
| `/wfd recap` | Wochenrückblick öffnen (die Kalenderwoche, mit Woche davor und danach) |
| `/wfd help` | Befehle im Chat auflisten |
| `/wfd companion` | Begleitfenster neben dem Spiel ein- oder ausblenden |
| `/wfd erinnerung` (oder `memory`) | Die Erinnerung von heute noch einmal als Notiz zeigen |
| `/wfd export`, `/wfd import` | Umzugs-Code für einen anderen Rechner erstellen oder einlesen |
| `/wfd restore` | Ein beiseitegelegtes Tagebuch zurückholen |
| `/wfd backup` | Die Kopie von vor dem letzten Update zurückholen (wird beim ersten Start nach einer neuen Version angelegt und nach 30 Tagen verworfen) |
| `/wfd cleanup` | Zeigt, welche Gefährten aus Schlachtfeldern oder Einmal-Gruppen entfernt würden. Mit `/wfd cleanup yes` werden sie entfernt. Wer eine Notiz hat, bleibt |

Das Tagebuch öffnet sich als aufgeschlagenes Buch, dessen Größe du an der Ecke unten rechts ziehen kannst (Strg + Mausrad ändert die Größe von allem). Oben auf dem Einband stehen Zurück und Vor, die Suche, das „?“ mit allen Tasten und Befehlen und das Zahnrad für die Einstellungen. Links auf dem Leder steht das Register mit den Gruppen; ein Klick öffnet den zuletzt gelesenen Teil, seine Nachbarn stehen oben auf der linken Seite, Neues hat eine kleine Zahl und steht beim Öffnen oben in der Liste noch einmal. Darunter stehen deine Lesezeichen. Ist das Fenster schmal, zeigt das Register nur die Symbole. Jede Seite trägt ihren Titel in der Mitte und unten ihre Zahl; in Leder und Pergament blättern die Pfeile in den Ecken zum Eintrag oder Tag davor und danach.

- **Heute:** beim ersten Mal die Karte „Erste Schritte“ (Tag lesen, Lesezeichen setzen, suchen, Stil wählen, Begleiter zeigen), der Tag bis jetzt in Zahlen und ein paar Zeilen, die Aufgaben, Neues seit dem letzten Lesen, eine Erinnerung an diesen Tag in einem früheren Jahr, das Reiseziel des Tages, die Ehrung, die du fast hast, und wie weit deine Sammlungen sind
- **Tagebuch:** ein Tag auf einer Seite zum Lesen, mit Kapitel und Datum, den Zahlen des Tages, der Erzählung, deiner eigenen Notiz, einem gemalten Moment, den Andenken und den Aufgaben; links Kapitel und Tage, „Gehe zu Tag“; Questbuch (offen, erledigt, abgebrochen; nach Gebiet oder neueste zuerst)
- **Chronik:** Meilensteine als Zeitstrahl nach Tagen (mit Premieren, Heldentaten und Rekorden als Filter), Geschichten, Werdegang (Stufen, Zauber), Rückblick (Woche, Jahrbuch, Galerie)
- **Ziele & Ruhm:** Aufgaben (Tag, Woche, Monat, eigene Ziele zum Abhaken), Sammlung, Ehrenbuch (Titel und Vitrine über eigene Knöpfe)
- **Die Welt:** eine Weltkarte für die ganze Reise: Kontinent und Gebiet, mit Ebenen zum Zuschalten (Route, Kampfplätze, Personen, Gräber, Rastplätze, Fundorte, Kreaturen), dem Zeitraffer und daneben der Gebietschronik; Sehenswürdigkeiten; Dungeon-Berichte als Liste mit dem ganzen Bericht daneben (die ganze Gruppe, jeder Boss, jede Beute)
- **Jagd & Beute:** Bestiarium und Anglerbuch als Sammelkarten-Alben (nach Gebiet, Art oder Menge, mit Filtern wie Selten, Kenner oder Noch zu finden; der Steckbrief liegt rechts daneben), Gewässer und Angelzeug, Schätze (nach Platz, Qualität, Bestes je Platz, gerade getragen), Schicksal (jeder Tod nach Zeit, Gebiet, Gegner oder Stufe, die Erzfeinde mit Rache-Stand)
- **Leute & Geld:** Personen (nach A bis Z, Gebiet oder Gesprächen, Filter nach Rolle; die Visitenkarte liegt rechts daneben), Gefährten (mit eigener Notiz; ihr Tooltip im Spiel zeigt, wann ihr zuletzt zusammen unterwegs wart, abschaltbar) und Handelspartner, Reittiere (erster Ritt, Anzahl der Ritte), Ruf (wann welche Stufe erreicht wurde), Kassenbuch als Übersicht (Einnahmen, Ausgaben, Sparziel, Herkunft und Verbleib des Geldes, Geldbeutel über die Tage, jeder Tag)
- **Andenken:** Bibliothek (Bücher, Notizen, Tafeln; der Text öffnet sich rechts daneben), Familienbuch, Zeitkapsel (Brief schreiben, versiegeln, später öffnen)
- **Einstellungen** (Zahnrad): Allgemein, Aussehen, Bedienung, Daten. Stil und Schriftgröße wechseln sofort; das Fenster lässt sich sperren.

Die Suche oben (oder Strg + F) durchsucht alles, mit Filtern nach Art (Tage, Personen, Kreaturen, Orte ...). Tage lassen sich zusätzlich eingrenzen: `z:Elwynn` (Gebiet), `lv:20-30` (Stufe), `d:30` (die letzten 30 Tage), auch zusammen mit Suchtext. Der Wochenrückblick steht in der Chronik; einmal pro Woche meldet ein Hinweis beim Einloggen, dass er bereit ist. „In den Chat“ schreibt eine Zeile ins Eingabefeld, abgeschickt wird sie erst mit Enter. Meldungen erscheinen als kleine Karten (bis zu drei übereinander, mit X zum Schließen); kommen viele auf einmal, fasst eine Karte sie zusammen und führt zur Heute-Seite. Das Begleitfenster zeigt den Tag in Kacheln; das Mausrad über seinem Titel ändert die Größe, in den Einstellungen lässt es sich festsetzen, ebenso der Minimap-Knopf. Der Knopf „Lesezeichen setzen“ unter einem Tag merkt ihn dir (bis zu zwölf Lesezeichen, sie stehen im Register). Solange die Maus über dem Fenster ist, blättern die Pfeiltasten im Tagebuch von Tag zu Tag; Pos1 führt zu Start, Ende zum heutigen Eintrag, die Rücktaste zurück.

Stile: Leder und Gold, Pergament, Modern, Starker Kontrast. Sprachen: Deutsch, Englisch, Französisch, Spanisch, Portugiesisch, Russisch, Koreanisch und Traditionelles Chinesisch.

## Daten

Gespeichert werden auch die Namen von Gruppenmitgliedern und Handelspartnern. Sie stehen nur in deinen eigenen Dateien und im Umzugs-Code, den du selbst erzeugst.

Alles bleibt auf deinem Rechner, in den SavedVariables des Spiels:
`WTF\Account\<Account>\<Server>\<Charakter>\SavedVariables\WoWForeverDiary.lua` (pro Charakter) und
`WTF\Account\<Account>\SavedVariables\WoWForeverDiary.lua` (Einstellungen, Familienbuch).

## Hinweis

WoW Forever Diary ist ein inoffizielles Addon von Fans. Es steht in keiner Verbindung zu Blizzard Entertainment und wird von dort nicht unterstützt. World of Warcraft® und Warcraft sind Marken oder eingetragene Marken von Blizzard Entertainment, Inc., in den USA und/oder anderen Ländern.
