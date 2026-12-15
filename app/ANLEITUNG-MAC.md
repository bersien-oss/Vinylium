# iNyl als iPhone-App bauen (Mac)

Die iPhone-App lädt die bekannte iNyl-Seite und ergänzt zwei Dinge, die nur eine echte App kann:

- **Handy-Lautstärke** am großen Regler (Plattenspieler quer → MIXER): zeigt die echte Lautstärke an und regelt sie – für Lautsprecher, Kopfhörer, Bluetooth und AirPlay (HomePod).
- **Apple Music**: Einstellungen → „Apple Music verbinden“, danach startet iNyl die Alben über die Musik-App.

Updates an der Web-App kommen automatisch auch in der iPhone-App an. Neu bauen musst du nur, wenn sich hier im Ordner `app` etwas ändert.

## Einmalig vorbereiten

1. **macOS aktualisieren** (Systemeinstellungen → Allgemein → Softwareupdate).
2. **Xcode** aus dem Mac App Store laden, einmal öffnen, die Lizenz bestätigen und beim Nachfragen **iOS** mit installieren.
3. **Node.js 24** (LTS) von nodejs.org laden und installieren.
4. In Xcode → Einstellungen → **Accounts** → „+“ → deine Apple-ID hinzufügen.

## Projekt holen und öffnen

Programm **Terminal** öffnen und nacheinander eingeben:

```
git clone https://github.com/bersien-oss/iNyl.git
cd iNyl/app
npm install
npx cap sync ios
npx cap open ios
```

Xcode öffnet sich mit dem Projekt **App**. Beim ersten Mal lädt Xcode noch Pakete nach (unten links „Resolving Package Graph“) – kurz warten.

## In Xcode einstellen

1. Links ganz oben auf **App** klicken → Ziel **App** → Reiter **Signing & Capabilities**.
2. Bei **Team** deine Apple-ID (bzw. dein Entwicklerkonto) wählen.
3. Meldet Xcode, die **Bundle Identifier** sei vergeben: hinten etwas anhängen, z. B. `io.github.bersienoss.inyl.damian`.

## Aufs iPhone spielen

1. iPhone per Kabel an den Mac, entsperren, „Vertrauen“ tippen.
2. Auf dem iPhone: Einstellungen → Datenschutz & Sicherheit → **Entwicklermodus** einschalten (iPhone startet neu).
3. In Xcode oben in der Mitte dein iPhone als Ziel wählen und auf **▶** klicken.
4. Beim ersten Start ohne bezahltes Konto: iPhone → Einstellungen → Allgemein → VPN & Geräteverwaltung → deine Apple-ID → **Vertrauen**.

## In der App

- Die iPhone-App hat **einen eigenen Speicher**. Deine Platten holst du so herüber: in der bisherigen iNyl (Home-Bildschirm) → Menü → **Jetzt sichern**, dann in der neuen App → Einstellungen → Sicherung **wiederherstellen**.
- **Spotify** einmal neu verbinden (Einstellungen → Spotify), gleiche Client ID wie bisher.
- **Apple Music**: Einstellungen → „Apple Music verbinden“ → erlauben. Bei „Abspielen mit“ wählst du Spotify oder Apple Music.

## Gut zu wissen

- **Kostenlose Apple-ID**: Die App läuft 7 Tage, dann in Xcode erneut auf ▶ klicken. Apple Music braucht das **bezahlte Entwicklerkonto**: auf developer.apple.com → Certificates, IDs & Profiles → Identifiers → deine App → Reiter **App Services** → **MusicKit** anhaken.
- **Lars / TestFlight** (bezahltes Konto): in Xcode → Product → **Archive** → Distribute App → TestFlight. Danach in App Store Connect Lars als Tester einladen.
- **Spotify** erlaubt bei privaten Entwickler-Apps höchstens 5 freigeschaltete Nutzer (Spotify-Dashboard → User Management).

## Wenn etwas hakt

- Fehlermeldung in Xcode: Screenshot schicken.
- Nach Änderungen im Ordner `app`: im Terminal in `iNyl/app` erst `git pull`, dann `npm install` und `npx cap sync ios`, danach wieder ▶.
