# iNyl

Eine eigenständige App für die eigene Schallplattensammlung – läuft direkt auf iPhone und Android, ohne Claude und ohne App Store.

## Was die App kann

- **Foto von der Platte**: Cover oder Rückseite fotografieren – iNyl sucht im Bild zuerst einen Barcode, sonst erkennt Claude das Cover (eigener Anthropic-API-Schlüssel nötig). Die Daten kommen dann von [Discogs](https://www.discogs.com): Interpret, Titel, **Erscheinungsjahr der Erstveröffentlichung**, Label, Katalognummer, Genre, Titelliste, Cover.
- **Foto vom Barcode hochladen** (aus der Mediathek oder neu aufgenommen, auch schräg oder gedreht), Barcode live mit der Kamera scannen oder nach Interpret und Titel suchen.
- **Bedienung komplett mit dem Rad**, wie bei einem klassischen MP3-Player ohne Touchscreen: Die Schallplatte unten ist das Drehrad. Drehen = zum nächsten Eintrag, Button oder Feld; Mitte = auswählen; MENU = eine Ebene zurück; ⏮ ⏭ = Rubrik bzw. Platte wechseln. Das gilt für alle Menüs und Unterseiten, auch für Auswahllisten (eigene Liste statt iOS-Auswahlrad) und Schieberegler (Mitte drücken, dann drehen). Lange Seiten scrollt das Rad durch. Antippen geht natürlich trotzdem; nur zum Tippen von Text braucht es die Tastatur.
- **Drei Ansichten** (MENU → Ansicht): Liste, Raster mit Covern und **Vollbild** – ein großes Cover pro Seite, mit dem Rad blättern, die Mitte öffnet das Album.
- Von Hand eintragen.
- Rubriken **Sammlung** und **Wunschliste** (mit Links zu Discogs, eBay, Kleinanzeigen, Amazon), Spotify-Link zum Anhören, auch auf der Wunschliste zum Probehören vor dem Kauf. Auf der Wunschliste zeigt **Neuerscheinungen** Vinyl-Veröffentlichungen dieses und des letzten Jahres aus Discogs, passend zu den gewählten Interessen (Genre, Land der Veröffentlichung), mit Kauflinks. Partner-Kennungen (Affiliate) für die Shops trägt man zentral in `AFF` in `index.html` ein. Unter **Sortieren** stehen in einer Liste die Abschnitte SORTIEREN (auch „Nach Land“, gruppiert), GENRE und LAND (Filter mit Anzahl); die Auswahl wird gemerkt und steht in der Titelleiste. ⏮ ⏭ blättern von Land zu Land. Das Herkunftsland (des Interpreten bzw. der Band) lässt sich beim Bearbeiten wählen, polnische Platten werden automatisch erkannt (Land Polen, polnisches Label, polnische Buchstaben), und mit Claude-Schlüssel ergänzt Claude es für neue Platten automatisch und auf Knopfdruck für die ganze Sammlung.
- **Entstehungsgeschichte** des Albums und Infos zu Interpreten aus Wikipedia – immer mit Quellenangabe.
- Rote, pulsierende Warnung, wenn eine Platte schon vorhanden ist.
- Suche, Filter nach Genre, Sortierung, Bewertung.
- Sicherung als Datei speichern und wieder laden (inkl. Einstellungen und eigener Farben), CSV-Export.
- **Gehäusefarben** (Einstellungen → Aussehen): alle Farben der iPhones 16, 16 Plus, 16 Pro/Pro Max, 16e, 17, 17 Pro/Pro Max, 17e, Air und 18 Pro/Pro Max; dazu unter **Special** Gold, Kupfer und **Eigene Farbe** mit Farbton, Sättigung, Helligkeit, optionalem Farbverlauf, Lichtreflexen und gebürsteter Metall-Struktur. Eigene Farben lassen sich unter einem Namen speichern. Die **Bildschirmecken** passen sich automatisch der Rundung des jeweiligen iPhones an oder lassen sich pro Modell bzw. frei einstellen. Die iPhone-Farbtöne sind nach Fotos nachempfunden, Apple veröffentlicht keine exakten Werte.

Alle Daten bleiben auf dem Gerät (IndexedDB). Es gibt keinen Server und kein Konto.

## Sprachen

Deutsch, Englisch, Polnisch, Spanisch, Italienisch, Französisch, Portugiesisch und Ukrainisch. Die Sprache stellst du unter **Einstellungen → Aussehen → Sprache · Language** ein. „Automatisch“ folgt der Sprache des Telefons. Ländernamen werden in der gewählten Sprache angezeigt. Wikipedia-Geschichten kommen zuerst aus der Wikipedia der gewählten Sprache, sonst aus der englischen oder deutschen. Schon gespeicherte Texte wie Geschichten oder Genres bleiben, wie sie sind. Die Übersetzungen stehen in `i18n.js`; ihr Schlüssel ist jeweils der deutsche Text.

## Installieren

**iPhone:**

1. Die App-Adresse in **Safari** öffnen (siehe unten, GitHub Pages).
2. Teilen-Symbol → **Zum Home-Bildschirm**.
3. iNyl vom Home-Bildschirm starten – sie läuft dann wie eine normale App, auch ohne Internet (nur die Suche braucht Netz).

**Android:** Die App-Adresse in **Chrome** öffnen → Menü **⋮** → **„App installieren“** (oder „Zum Startbildschirm hinzufügen“). iNyl zeigt dafür auch einen Button „Jetzt installieren“. Die Zurück-Taste bzw. -Geste wirkt wie MENU; auf der Startseite verlässt sie die App. Das Rad gibt beim Drehen ein kurzes Vibrations-Feedback (mit dem Klickgeräusch abschaltbar). „Sicherung speichern“ öffnet das Teilen-Menü, z. B. **„In Drive speichern“** (die Datei heißt dort `iNyl-Sicherung.txt`, weil Chrome keine .json-Dateien teilt; „Sicherung laden“ nimmt beide). Klappt das Teilen nicht, landet sie im Ordner **Downloads**.

Wichtig: Die installierte App hat ihren eigenen Speicher, getrennt vom Safari-Tab. Platten also in der App vom Home-Bildschirm eintragen.

**Updates** kommen von selbst: App ganz schließen und neu öffnen. Die aktuelle Version steht unten in den Einstellungen.

**Neues App-Icon**: Ein schon installiertes Symbol behält sein altes Bild. Für ein neues Icon die App neu zum Home-Bildschirm hinzufügen – vorher sichern, denn beim Entfernen löscht iOS auch die Daten der App (siehe Sicherung).

## Discogs-Zugang (einmalig, kostenlos)

Für Barcode und Suche braucht die App einen persönlichen Discogs-Token:

1. Bei discogs.com kostenlos registrieren.
2. Einstellungen → Entwickler (https://www.discogs.com/settings/developers) → **Neuen Token erstellen**.
3. Token kopieren und in iNyl unter **Einstellungen** einfügen.

Der Token wird nur auf dem Gerät gespeichert.

## Cover-Erkennung mit Claude

Mit einem eigenen API-Schlüssel von https://console.anthropic.com kann die App eine Platte am Cover-Foto erkennen. Der Schlüssel bleibt auf dem Gerät; jede Erkennung kostet ein paar Cent über das eigene Anthropic-Konto. Ohne Schlüssel funktioniert alles andere ganz normal.

## Sicherung

Unter **Einstellungen → Sicherung speichern** (oder MENU → **Jetzt sichern**) öffnet sich das Teilen-Menü: **„In Dateien sichern“** wählen, z. B. iCloud Drive. Die Datei heißt immer `iNyl-Sicherung.json` – die alte einfach ersetzen. iNyl erinnert in der Liste an eine neue Sicherung (nach 7 Tagen oder 10 Änderungen). Ganz automatisch geht es nicht: iOS erlaubt Web-Apps nicht, selbstständig in iCloud zu schreiben. Mit **Sicherung laden** kommen die Platten zurück (vorhandene werden nicht doppelt angelegt).

Die Sicherung enthält Platten mit Covern und Geschichten, die Einstellungen (Gehäusefarbe, eigene Farben, Ansicht, Klickgeräusch) und – nur wenn **„Discogs-Token und Claude-Schlüssel mitsichern“** angehakt ist – auch die beiden Zugangsschlüssel. Die Datei mit Schlüsseln bitte nur privat ablegen und nicht weitergeben.

**Neu installieren ohne Datenverlust:** Häkchen für die Schlüssel setzen → sichern → App entfernen → neu zum Home-Bildschirm hinzufügen → **Sicherung laden**. Danach ist alles wieder wie vorher.

## Veröffentlichen mit GitHub Pages

Repository → **Settings → Pages** → Source: *Deploy from a branch* → Branch **main**, Ordner **/ (root)** → Save.
Nach ein bis zwei Minuten ist die App unter `https://<benutzername>.github.io/iNyl/` erreichbar.

## Lizenzen

- Barcode-Erkennung: [ZXing for JS](https://github.com/zxing-js/library), Apache License 2.0 (`vendor/zxing-LICENSE.txt`).
- Texte aus Wikipedia stehen unter CC BY-SA 4.0; die App zeigt jeweils den Quellartikel an.
- Daten von Discogs gemäß den Discogs-API-Bedingungen.
