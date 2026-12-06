# Changelog – S.O.C. Live (iOS)

*Beta* = eingebaut, aber noch nicht an echter Hardware getestet.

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
