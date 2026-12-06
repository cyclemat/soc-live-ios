# S.O.C. Live aufs iPhone bringen – Schritt für Schritt (ohne Vorwissen)

Diese Anleitung bringt die App **S.O.C. Live** mit **Xcode** auf dein eigenes iPhone oder iPad. Du brauchst dafür
**kein** kostenpflichtiges Apple-Entwicklerkonto – eine normale Apple-ID reicht.

**Zwei Wege:**

- **Ohne Mac – fertige App mit Sideloadly oder AltStore** (Windows-PC oder Mac): siehe
  [Weg B](#weg-b-ohne-mac--fertige-app-mit-sideloadly-oder-altstore) unten.
- **Mit Mac und Xcode** selbst bauen: Weg A, die Schritte 1–7 gleich hier.

> ⚠️ **Mit kostenloser Apple-ID läuft die App auf beiden Wegen nur 7 Tage.** Danach startet sie nicht mehr und muss
> neu aufgespielt werden (Einstellungen und Passwort bleiben erhalten). Ohne diese Grenze geht es erst mit einem
> Apple-Entwicklerkonto (99 € im Jahr) über TestFlight.

# Weg A: mit Mac und Xcode

> **Beta:** Die iPhone-App ist neu und noch kaum an echten Geräten getestet. Rückmeldungen bitte als Issue bei
> [simple-open-camper](https://github.com/cyclemat/simple-open-camper/issues) (Fehlermeldung von Xcode oder
> Bildschirmfoto dazu).

## Was du brauchst

- Einen **Mac** mit aktuellem macOS (das Xcode aus dem App Store braucht meist ein aktuelles macOS; Xcode 16 läuft ab macOS 14 „Sonoma“).
- **Xcode 16 oder neuer** – kostenlos im Mac App Store (groß, rund 10 GB; der Download dauert).
- Dein **iPhone/iPad** ab iOS 16 und ein **USB-Kabel** (beim ersten Mal nötig).
- Eine **Apple-ID** (die, mit der du auch im App Store einkaufst).

## 1. Code herunterladen

- Auf der GitHub-Seite dieses Projekts oben auf **„Code“ → „Download ZIP“** klicken.
- Die ZIP-Datei im Finder doppelklicken – es entsteht ein Ordner `soc-live-ios-main`.
- (Wer Git kennt: `git clone https://github.com/cyclemat/soc-live-ios.git`)
- **Tailscale-Baustein:** zusätzlich aus der neuesten Vorab-Version unter **Releases** die Datei **`Soctun.xcframework.zip`** laden und im Projektordner in einen Ordner **`Frameworks`** entpacken
  (danach liegt dort `Frameworks/Soctun.xcframework`). Ohne ihn baut die App nicht (ab 0.2.30).

## 2. Projekt öffnen

- Im Ordner die Datei **`SOCLive.xcodeproj`** doppelklicken. Xcode öffnet sich.
- Fragt Xcode, ob du dem Projekt vertraust: **„Trust and Open“**.
- Links siehst du den Ordner `SOCLive` mit den Dateien der App.

## 3. Apple-ID in Xcode eintragen (einmalig)

- Oben im Menü **Xcode → Settings…** (bzw. „Einstellungen…“) → Reiter **Accounts**.
- Unten links auf **„+“** → **Apple ID** → mit deiner Apple-ID anmelden.
- Fenster schließen.

## 4. Signieren einstellen

- Links ganz oben auf das blaue Projektsymbol **SOCLive** klicken.
- In der Mitte unter **TARGETS** auf **SOCLive**, dann oben den Reiter **„Signing & Capabilities“**.
- **„Automatically manage signing“** muss angehakt sein.
- Bei **Team** deinen Namen mit **„(Personal Team)“** auswählen.
- Bei **Bundle Identifier** steht `de.simpleopencamper.live`. **Hänge etwas Eigenes an**, z. B.
  `de.simpleopencamper.live.maik` – jede Kennung darf es bei Apple nur einmal geben. Erscheint eine rote Meldung
  „Failed to register bundle identifier“, ist die Kennung schon vergeben: einfach eine andere Endung nehmen.

## 5. iPhone vorbereiten

1. iPhone per Kabel an den Mac anschließen und entsperren. Fragt es **„Diesem Computer vertrauen?“** → **Vertrauen**
   und Code eingeben.
2. **Entwicklermodus** einschalten (ab iOS 16 nötig): iPhone-**Einstellungen → Datenschutz & Sicherheit →
   Entwicklermodus** → an → iPhone startet neu → nach dem Neustart „Einschalten“ bestätigen.
   Erscheint der Punkt nicht, erst Schritt 6 einmal versuchen – danach taucht er auf.

## 6. App aufs iPhone bringen

- Oben in der Mitte von Xcode steht das Ziel (z. B. „Any iOS Device“ oder ein Simulator). Draufklicken und **dein
  iPhone** auswählen.
- Links oben auf den **▶-Knopf** (Run) klicken. Xcode baut die App (beim ersten Mal 1–2 Minuten) und spielt sie auf.
- Beim ersten Mal kommt am iPhone **„Nicht vertrauenswürdiger Entwickler“**: iPhone-**Einstellungen → Allgemein →
  VPN und Geräteverwaltung** → deine Apple-ID antippen → **Vertrauen**. Dann in Xcode noch einmal **▶**.
- Die App **S.O.C. Live** mit dem Wohnwagen-Symbol liegt jetzt auf dem Home-Bildschirm.

## 7. Erster Start

1. „Gelesen und einverstanden“ antippen → **Weiter**.
2. **Adresse des Panels** eintragen (steht am Panel unter Einstellungen → Netzwerk, im Panel-WLAN `192.168.4.1`) →
   **Verbinden**.
3. iOS fragt **„S.O.C. Live möchte Geräte im lokalen Netzwerk finden“** → **Erlauben** (sonst erreicht die App das
   Panel nicht).
4. Das **Zugangspasswort** des Panels eingeben – die App merkt es sich.
5. **Zurück zur Einrichtung:** mit **zwei Fingern eine Sekunde** auf den Bildschirm drücken.

**Von unterwegs:** Tailscale ist in der App eingebaut (ab 0.2.30, die Tailscale-App wird nicht gebraucht). In der
Einrichtung „Über Tailscale verbinden“ einschalten, mit demselben Tailscale-Konto anmelden wie das Panel (Wiki-Seite
„Tailscale“) und das Panel suchen lassen oder seine 100.x-Adresse bzw. seinen Namen im Tailnet eintragen.

## Gut zu wissen

- **7 Tage:** Mit kostenloser Apple-ID läuft die App 7 Tage, danach startet sie nicht mehr. Dann einfach iPhone
  anschließen und in Xcode wieder **▶** drücken – Einstellungen und Passwort bleiben erhalten.
- Ohne Bezahlkonto gehen höchstens **3 eigene Apps** gleichzeitig auf ein Gerät.
- Mit einem **Apple-Entwicklerkonto (99 € im Jahr)** läuft die App ein Jahr und kann über **TestFlight** an andere
  verteilt werden – ohne Mac beim Empfänger.
- **Neue Version:** neuen Code herunterladen (Schritt 1), öffnen, Team und Bundle Identifier wie in Schritt 4
  einstellen, **▶**.

## Wenn etwas nicht klappt

| Meldung / Problem | Lösung |
|---|---|
| „Failed to register bundle identifier“ | Bundle Identifier in Schritt 4 ändern (andere Endung). |
| „Signing for SOCLive requires a development team“ | Team in Schritt 4 auswählen. |
| „Developer Mode disabled“ | Entwicklermodus einschalten (Schritt 5.2). |
| „Untrusted Developer“ / App startet nicht | Einstellungen → Allgemein → VPN und Geräteverwaltung → Vertrauen. |
| Projekt lässt sich nicht öffnen („future Xcode project file format“) | Xcode zu alt – auf Version 16 oder neuer aktualisieren. |
| „Panel nicht erreichbar“ | Gleiches WLAN? Lokales Netzwerk erlaubt (iPhone-Einstellungen → Datenschutz & Sicherheit → Lokales Netzwerk)? Unterwegs: „Über Tailscale verbinden“ an, am Panel Tailscale an? |
| iPhone erscheint nicht in der Liste | Kabel prüfen, iPhone entsperren, „Vertrauen“ bestätigen; Xcode → Window → Devices and Simulators. |

**Fehlersuche für Fortgeschrittene:** Am Mac in Safari unter **Einstellungen → Erweitert** „Funktionen für
Webentwickler anzeigen“ einschalten. Bei laufender App: Safari → **Entwickler → [dein iPhone] → Seite** – zeigt die
Konsole der Live-Ansicht (Fehlermeldungen bitte ins Issue kopieren).

---

# Weg B: ohne Mac – fertige App mit Sideloadly oder AltStore

Die fertige App-Datei (**`.ipa`**) baut GitHub. Sie ist **nicht signiert** – das erledigt beim Aufspielen
**Sideloadly** oder **AltStore** mit deiner eigenen, kostenlosen Apple-ID. Beide sind Programme von Dritten (nicht von
Apple) und laufen unter **Windows und macOS**.

> ⚠️ **Die App läuft nur 7 Tage**, dann startet sie nicht mehr. Danach einfach neu aufspielen – Einstellungen und
> Passwort bleiben erhalten. AltStore kann das automatisch erneuern (siehe unten).

**App-Datei holen:** Auf der GitHub-Seite dieses Projekts rechts unter **„Releases“** die neueste Version öffnen und
**`SOCLive-….ipa`** herunterladen.

**iPhone vorbereiten** (wie bei Weg A): per Kabel anschließen, „Diesem Computer vertrauen“ → **Vertrauen**, und
**Entwicklermodus** einschalten (Einstellungen → Datenschutz & Sicherheit → Entwicklermodus; erscheint evtl. erst
nach dem ersten Aufspielen).

### Mit Sideloadly (am einfachsten)

1. Sideloadly von der offiziellen Seite **sideloadly.io** herunterladen und installieren. Unter Windows braucht es
   zusätzlich **iTunes und iCloud** – Sideloadly erklärt auf seiner Seite, welche Fassung (die von der Apple-Website,
   nicht aus dem Microsoft Store).
2. iPhone per Kabel anschließen und entsperren. Es erscheint oben in Sideloadly.
3. Die **`.ipa`-Datei** in das Sideloadly-Fenster ziehen.
4. Bei **Apple ID** deine Apple-ID eintragen → **Start**. Passwort und ggf. den Bestätigungscode eingeben.
5. Am iPhone: **Einstellungen → Allgemein → VPN und Geräteverwaltung** → deine Apple-ID → **Vertrauen**.
6. **S.O.C. Live** starten – weiter wie in Schritt 7 oben („Erster Start“).

**Nach 7 Tagen:** Schritte 2–4 wiederholen.

### Mit AltStore (erneuert automatisch)

1. **AltServer** von der offiziellen Seite **altstore.io** auf dem PC oder Mac installieren (unter Windows ebenfalls
   iTunes und iCloud von der Apple-Website).
2. Mit AltServer **AltStore aufs iPhone** bringen (AltServer-Symbol in der Taskleiste/Menüleiste → „Install AltStore“
   → iPhone wählen → Apple-ID eingeben) und am iPhone wie oben **vertrauen**.
3. Die **`.ipa`-Datei** aufs iPhone bringen (z. B. in Safari herunterladen → landet in „Dateien“).
4. In **AltStore → „My Apps“ → „+“** die `.ipa` auswählen.
5. **Erneuern:** AltStore erneuert die App von selbst, solange der PC/Mac mit laufendem AltServer im selben WLAN ist
   (in AltStore unter „My Apps“ siehst du die verbleibenden Tage).

**Tipp:** Wer seine Haupt-Apple-ID nicht in ein Fremdprogramm eingeben möchte, legt dafür eine zweite, kostenlose
Apple-ID an. Mit kostenloser Apple-ID gehen höchstens **3 eigene Apps** gleichzeitig aufs Gerät.
