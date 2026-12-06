<p align="center">
  <img src="assets/banner.jpg" alt="Simple Open Camper – S.O.C. Live für iPhone und iPad" width="100%">
</p>

<p align="center">
  <a href="https://github.com/cyclemat/soc-live-ios/releases"><img src="https://img.shields.io/badge/%F0%9F%93%B2_App_herunterladen_%28.ipa%29-F3A43B?style=for-the-badge&logoColor=1E1206&labelColor=F3A43B" alt="📲 App herunterladen (.ipa)" height="48"></a>
  &nbsp;
  <a href="docs/Anleitung-Xcode.md"><img src="https://img.shields.io/badge/%F0%9F%93%96_Anleitung-3C8DFF?style=for-the-badge" alt="📖 Anleitung" height="48"></a>
</p>
<p align="center">Fertige App mit Sideloadly oder AltStore aufspielen (Windows oder Mac) – oder selbst mit Xcode bauen.</p>

<h1 align="center"><img src="assets/van-right.svg" height="36" alt=""> S.O.C. Live für iPhone <img src="assets/van-left.svg" height="36" alt=""></h1>
<h3 align="center">Dein Simple-Open-Camper-Panel auf dem iPhone und iPad – Kacheln wie am Panel, antippen schaltet</h3>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-16%2B-000000?logo=apple&logoColor=white" alt="iOS 16+">
  <img src="https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white" alt="Swift 5">
  <img src="https://img.shields.io/badge/Xcode-16%2B-147EFB?logo=xcode&logoColor=white" alt="Xcode 16+">
  <img src="https://img.shields.io/badge/Cloud-keine-brightgreen" alt="Ohne Cloud">
  <img src="https://img.shields.io/badge/Lizenz-PolyForm%20Noncommercial-blue" alt="Lizenz PolyForm Noncommercial">
  <img src="https://img.shields.io/badge/Status-Beta%20%2F%20Testing-yellow" alt="Status">
</p>

<p align="center">
  <strong>🇩🇪 Deutsch</strong> · <a href="README_EN.md">🇬🇧 English</a>
</p>

<p align="center">
  <a href="https://discord.gg/wvPvU5Mc6G"><img src="https://img.shields.io/badge/Discord-beitreten-5865F2?logo=discord&logoColor=white" alt="Discord beitreten"></a>
</p>

> **Licht, Heizung, Akku, Gas und Wasser deines Campers – vom iPhone aus, so wie am Panel.**

💬 **Fragen, Hilfe, Austausch: [Discord-Server](https://discord.gg/wvPvU5Mc6G)** – auf Deutsch in `#hilfe`.

---

## 🚀 Worum geht es?

**S.O.C. Live** ist die iPhone- und iPad-App zu **[Simple Open Camper](https://github.com/cyclemat/simple-open-camper)**,
dem Touch-Panel für Wohnmobil und Wohnwagen. Die App zeigt die **Live-Ansicht des Panels** – genau so, wie das Panel
sie berechnet: Werte, Farben, Füllstände. Antippen schaltet, lange drücken öffnet die Regler. Wie die Android-App
„S.O.C. Live“, nur fürs iPhone.

- 🏠 Verbindet sich **direkt mit deinem Panel** – keine Cloud, kein Konto, keine Werbung
- 🔒 Passwort sicher im **Schlüsselbund** des iPhones, es bekommt nur dein Panel
- 🌍 Deutsch und Englisch

## ✨ Was sie kann – kurz

- 📊 **Live-Ansicht** aller Seiten und Kacheln des Panels, quer und hochkant, iPhone und iPad
- 🔥 **Heizung, Victron-Übersicht, Wasserwaage** als ganze Seiten wie am Panel (Firmware ab 0.2.29)
- 🔑 **Anmeldung merken:** das Zugangspasswort wird einmal abgefragt, danach automatisch
- 💡 **Bildschirm anlassen** und **Vollbild** ohne Statusleiste – gut für ein festes iPad im Camper
- ⚙️ **Einrichtung:** jederzeit mit **zwei Fingern eine Sekunde** auf den Bildschirm drücken
- 🌐 **Von unterwegs** über die Tailscale-App (eingebautes Tailscale wie bei Android folgt)

## 📦 Loslegen

**Weg B – ohne Mac (am einfachsten):**

1. Unter **[Releases](https://github.com/cyclemat/soc-live-ios/releases)** die neueste **`SOCLive-….ipa`** herunterladen.
2. Mit **Sideloadly** oder **AltStore** (Windows oder Mac) und deiner kostenlosen Apple-ID aufs iPhone spielen –
   Schritt für Schritt: **[Anleitung, Weg B](docs/Anleitung-Xcode.md#weg-b-ohne-mac--fertige-app-mit-sideloadly-oder-altstore)**.

**Weg A – mit Mac und Xcode:** selbst bauen, kostenlos mit normaler Apple-ID –
**[Anleitung, Weg A](docs/Anleitung-Xcode.md)**.

> ⚠️ **Mit kostenloser Apple-ID läuft die App nur 7 Tage**, dann muss sie neu aufgespielt werden (Einstellungen und
> Passwort bleiben). AltStore kann das automatisch erneuern. Ohne diese Grenze geht es erst über TestFlight bzw. den
> App Store.

Danach: Adresse des Panels eintragen (am Panel unter Einstellungen → Netzwerk, im Panel-WLAN `192.168.4.1`), den
Zugriff aufs lokale Netzwerk erlauben und das Zugangspasswort eingeben.

**Ganz ohne App:** Die Live-Ansicht lässt sich auch in Safari auf den Home-Bildschirm legen –
[Wiki-Seite iPhone](https://github.com/cyclemat/simple-open-camper/wiki/iPhone).

## 🚧 Beta – Tester willkommen

Diese App ist **die lokale Version**: Sie verbindet sich direkt mit dem Panel im WLAN (oder über die Tailscale-App).
**Tailscale wird wie bei Android in die App eingebaut, sobald diese Version auf dem iPhone sauber läuft.** Gebaut wird
sie auf GitHub ohne Fehler – auf einem echten iPhone ist sie aber noch kaum getestet. Rückmeldungen sind sehr
willkommen:

- 💬 **[Discord](https://discord.gg/wvPvU5Mc6G)** – Hilfe auf Deutsch in `#hilfe`, Austausch, Beta-Tests
- 🐞 Fehler als **[GitHub-Issue im Hauptprojekt](https://github.com/cyclemat/simple-open-camper/issues)** – mit
  Fehlermeldung aus Xcode bzw. Sideloadly oder einem Bildschirmfoto
- 📝 Änderungen von Version zu Version: **[CHANGELOG.md](CHANGELOG.md)**

---

## ❤ Support & Spenden

Das Projekt entsteht in der Freizeit. Wenn es dir hilft, freue ich mich über einen Kaffee:

**[☕ PayPal – CycleMat unterstützen](https://paypal.me/cyclemat)**

**Hardware hilft genauso:** Neue Panels, Sensoren und Victron-Geräte kann ich nur einbauen und testen, wenn ich sie hier habe. Wer das Projekt so unterstützen möchte: **[🎁 Meine Wunschliste bei Amazon](https://www.amazon.de/hz/wishlist/ls/V9DTDQH5OGB7)**

Kein Druck, keine Werbung, keine Bezahlschranke – einfach Open Source mit Leidenschaft ❤

---
<a id="lizenz"></a>

## 📜 Lizenz

**[PolyForm Noncommercial 1.0.0](LICENSE)** – Copyright © 2026 cyclemat.

- ✅ **Erlaubt:** die App für sich selbst bauen, auf eigene Geräte aufspielen, testen und verändern – ohne
  kommerziellen Zweck.
- ❌ **Nicht erlaubt ohne gesonderte Lizenz:** die App verkaufen, sie unter eigenem Namen im App Store, über TestFlight
  oder auf anderen Wegen veröffentlichen, sie in kommerzielle Produkte oder Dienstleistungen einbauen.
  **Kommerzielle Lizenzen vergibt nur der Urheber** – bei Interesse bitte ein Issue eröffnen.

---

## 📄 Markenhinweis

**Privates, von der Community getragenes Hobbyprojekt.**

- Nicht verbunden mit Apple, Tailscale, Sideloadly, AltStore oder den Herstellern der Geräte, die das Panel anbindet.
- „Apple“, „iPhone“, „iPad“, „iOS“, „Xcode“, „TestFlight“ und „App Store“ sind Marken der Apple Inc.; „Tailscale“ ist
  eine Marke der Tailscale Inc. Alle Namen werden nur zur Beschreibung genannt.
- Die App verbindet sich nur mit deinem eigenen Panel.
- Nutzung auf eigene Gefahr – besonders beim Schalten von Heizung und Verbrauchern aus der Ferne.

---

<p align="center"><strong>CycleMat · Your lights. Your heating. Your panel.</strong></p>
