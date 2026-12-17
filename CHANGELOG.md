# Changelog – S.O.C. Live (iOS)

*Beta* = eingebaut, aber noch nicht an echter Hardware getestet.

## 0.2.50 – in Arbeit *(Beta)*

**Neu**
- **GPS erneuern**: Auf der Einrichtung (zwei Finger eine Sekunde drücken) schickt der Knopf „GPS erneuern“ den
  Standort des iPhones ans Panel – für Wetter, Uhrzeit und Regeln, wenn kein GPS-Modul im Fahrzeug ist. Optional
  „Beim Öffnen der App automatisch schicken“ (höchstens alle 5 min). Standort nur „Beim Verwenden der App“, nie im
  Hintergrund. Braucht Panel-Firmware ab 0.2.50 (GPS-Quelle „Handy“).
- **Bau auf GitHub**: Jeder Push auf den Zweig `beta` baut die IPA (Vorab-Version „v…-beta“).

## 0.2.31 – 2026-12-06 *(Beta)*

**Geändert**
- Lizenz: statt PolyForm Noncommercial eine eigene Lizenz (DE maßgeblich, EN-Übersetzung) – Quellcode ansehen,
  selbst bauen und beitragen ist erlaubt, eine eigene Veröffentlichung der App (App Store, TestFlight, alternative
  Marktplätze, AltStore-Quellen, IPA weitergeben) nicht.

**Verbessert**
- Ganze Seiten hochkant *(Beta)*: Victron-Übersicht (Reiter fest unten, Inhalt untereinander), Heizungsseite
  (Funktionstasten unter den Werten) und die neue Wasserwaagen-Seite (Draufsicht und Libelle untereinander) füllen
  die Breite, statt als kleines Querbild in der Mitte zu stehen. Die Wasserwaagen-Seite braucht Panel-Firmware 0.2.30.

## 0.2.30 – 2026-12-06 *(Beta)*

**Neu**
- Tailscale in der App eingebaut wie bei Android (soctun, Go/tsnet per gomobile): Anmeldung in Safari oder per
  Auth-Key, Panel im Tailnet suchen und wählen – ohne Tailscale-App, ohne VPN. Nach mehr als einer Minute im
  Hintergrund verbindet die App beim Zurückkommen neu. Bisher nur als „Tailscale-Test“, jetzt in der normalen App;
  dazu `Soctun.xcframework.zip` für den Bau mit Xcode.
- Live-Ansicht hochkant *(Beta)*: Statt das ganze Panel winzig zu verkleinern, stehen die Kacheln in Originalgröße
  untereinander (meist zwei nebeneinander) und lassen sich scrollen; die Seiten-Reiter bleiben oben. Quer bleibt
  alles wie am Panel. Runde und Raster-Displays werden weiter als Ganzes gezeigt. Antippen und langes Drücken wie
  gewohnt; Wischen zum Scrollen schaltet nichts.

## 0.2.29 – erste Version *(Beta)*

**Neu**
- Live-Ansicht des Panels (`http://<panel>/live`) als App, wie die Android-App: Kopfleiste ausgeblendet, quer und
  hochkant, Bildschirm anlassen, Vollbild ohne Statusleiste.
- Begrüßung, Einrichtung (Adresse, Schalter) und Fehlerseite auf Deutsch und Englisch.
- Zugangspasswort wird nach der ersten Anmeldung im Schlüsselbund gemerkt und still verwendet; nur die Seite des
  eingestellten Panels bekommt es.
- Zurück zur Einrichtung: zwei Finger eine Sekunde drücken.
- Fremde Links (Wiki, GitHub) öffnen in Safari; Bestätigungsfragen der Live-Ansicht als iOS-Dialog.
- Lokale Version: direkt im WLAN, von unterwegs über die Tailscale-App. Eingebautes Tailscale wie bei Android
  folgt, sobald diese Version auf dem iPhone läuft.
- Anleitung für Xcode ohne Vorwissen (DE/EN).
- Fertige, unsignierte App-Datei (`.ipa`) per GitHub-Action (nur von Hand gestartet) unter Releases; aufspielen ohne
  Mac mit Sideloadly oder AltStore. Mit kostenloser Apple-ID 7 Tage gültig.
