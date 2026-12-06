<p align="center">
  <img src="assets/banner.jpg" alt="Simple Open Camper – S.O.C. Live for iPhone and iPad" width="100%">
</p>

<p align="center">
  <a href="https://github.com/cyclemat/soc-live-ios/releases"><img src="https://img.shields.io/badge/%F0%9F%93%B2_Download_app_%28.ipa%29-F3A43B?style=for-the-badge&logoColor=1E1206&labelColor=F3A43B" alt="📲 Download app (.ipa)" height="48"></a>
  &nbsp;
  <a href="docs/Guide-Xcode-EN.md"><img src="https://img.shields.io/badge/%F0%9F%93%96_Guide-3C8DFF?style=for-the-badge" alt="📖 Guide" height="48"></a>
</p>
<p align="center">Install the ready-made app with Sideloadly or AltStore (Windows or Mac) – or build it yourself with Xcode.</p>

<h1 align="center"><img src="assets/van-right.svg" height="36" alt=""> S.O.C. Live for iPhone <img src="assets/van-left.svg" height="36" alt=""></h1>
<h3 align="center">Your Simple Open Camper panel on iPhone and iPad – tiles as on the panel, tap to switch</h3>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-16%2B-000000?logo=apple&logoColor=white" alt="iOS 16+">
  <img src="https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white" alt="Swift 5">
  <img src="https://img.shields.io/badge/Xcode-16%2B-147EFB?logo=xcode&logoColor=white" alt="Xcode 16+">
  <img src="https://img.shields.io/badge/Cloud-none-brightgreen" alt="No cloud">
  <img src="https://img.shields.io/badge/Licence-no%20self--publishing-red" alt="Licence: no self-publishing">
  <img src="https://img.shields.io/badge/Status-Beta%20%2F%20Testing-yellow" alt="Status">
</p>

<p align="center">
  <a href="README.md">🇩🇪 Deutsch</a> · <strong>🇬🇧 English</strong>
</p>

<p align="center">
  <a href="https://discord.gg/wvPvU5Mc6G"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&logoColor=white" alt="Join Discord"></a>
</p>

> **Lights, heating, battery, gas and water of your camper – from your iPhone, just like on the panel.**

💬 **Questions, help, chat: [Discord server](https://discord.gg/wvPvU5Mc6G)**.

---

## 🚀 What is it?

**S.O.C. Live** is the iPhone and iPad app for **[Simple Open Camper](https://github.com/cyclemat/simple-open-camper)**,
the touch panel for motorhomes and caravans. The app shows the panel's **live view** – exactly as the panel computes
it: values, colours, levels. Tap to switch, long press opens the controls. Like the Android app "S.O.C. Live", just
for the iPhone.

- 🏠 Connects **directly to your panel** – no cloud, no account, no ads
- 🔒 Password kept safe in the iPhone's **keychain**, only your panel gets it
- 🌍 German and English

## ✨ What it does – in short

- 📊 **Live view** of all panel pages and tiles, landscape like the panel, portrait with full-size tiles to scroll, iPhone and iPad
- 🔥 **Heater, Victron overview, spirit level** as whole pages like on the panel (firmware 0.2.29 or later)
- 🔑 **Remembers the login:** the access password is asked once, then used automatically
- 💡 **Keep screen on** and **full screen** without status bar – good for a fixed iPad in the camper
- ⚙️ **Setup:** press the screen with **two fingers for one second** at any time
- 🌐 **When away** with built-in Tailscale like on Android – no Tailscale app needed

## 📦 Getting started

**Way B – without a Mac (easiest):**

1. Download the latest **`SOCLive-….ipa`** under **[Releases](https://github.com/cyclemat/soc-live-ios/releases)**.
2. Install it on the iPhone with **Sideloadly** or **AltStore** (Windows or Mac) and your free Apple ID – step by
   step: **[guide, way B](docs/Guide-Xcode-EN.md#way-b-without-a-mac--ready-made-app-with-sideloadly-or-altstore)**.

**Way A – with a Mac and Xcode:** build it yourself, free with a normal Apple ID –
**[guide, way A](docs/Guide-Xcode-EN.md)**.

> ⚠️ **With a free Apple ID the app runs for 7 days only**, then it has to be re-installed (settings and password are
> kept). AltStore can renew it automatically. Without this limit only via TestFlight or the App Store.

Then: enter the panel's address (on the panel under Settings → Network, on the panel Wi-Fi `192.168.4.1`), allow
local network access and enter the access password.

**No app at all:** you can also add the live view to the home screen in Safari –
[wiki page iPhone](https://github.com/cyclemat/simple-open-camper/wiki/EN-iPhone).

## 🚧 Beta – testers welcome

The app connects directly to the panel on the Wi-Fi, and when away via the **built-in Tailscale** (like on Android,
from 0.2.30). It builds on
GitHub without errors – but it has hardly been tested on a real iPhone yet. Feedback is very welcome:

- 💬 **[Discord](https://discord.gg/wvPvU5Mc6G)** – help, chat, beta tests
- 🐞 Bugs as a **[GitHub issue in the main project](https://github.com/cyclemat/simple-open-camper/issues)** – with the
  error message from Xcode or Sideloadly, or a screenshot
- 📝 Changes from version to version: **[CHANGELOG.md](CHANGELOG.md)**

---

## ❤ Support & donations

This project is built in my spare time. If it helps you, I'd be happy about a coffee:

**[☕ PayPal – support CycleMat](https://paypal.me/cyclemat)**

**Hardware helps just as much:** I can only add and test new panels, sensors and Victron devices when I have them here. If you'd like to support the project that way: **[🎁 My wish list on Amazon](https://www.amazon.de/hz/wishlist/ls/V9DTDQH5OGB7)**

No pressure, no ads, no paywalls – just open source and passion ❤

---

<a id="licence"></a>

## 📜 Licence

**[Custom licence](LICENSE)** – Copyright © 2026 cyclemat. The source code is publicly viewable but **not open-source
software**.

- ✅ **Permitted (non-commercial):** reading the code, building the app for yourself or installing the official `.ipa`
  on your own devices with your Apple ID, modifying it for yourself, contributing fixes and improvements here as an
  issue or pull request.
- ❌ **Not permitted:** **publishing the app** or a modified version **yourself** – free or paid, under your own name
  or anyone else's (App Store, TestFlight, alternative marketplaces, AltStore sources, download sites, forums, cloud
  links, messenger groups) –, passing on built or signed IPAs, selling the app or using it commercially, using the
  names "S.O.C." / "S.O.C. Live" and the logo for your own apps.
- 🔗 Linking to the official app is explicitly welcome.
- Further rights are granted only by the author – please open an issue if you are interested.

Third-party parts: Tailscale (`tailscale.com`) and `golang.org/x/mobile` are BSD-3-Clause, other Go libraries are
under their own licences (see [`soctun/go.mod`](soctun/go.mod)).

---

## 📄 Trademark notice

**Private, community-driven hobby project.**

- Not affiliated with Apple, Tailscale, Sideloadly, AltStore or the makers of the devices the panel connects to.
- "Apple", "iPhone", "iPad", "iOS", "Xcode", "TestFlight" and "App Store" are trademarks of Apple Inc.; "Tailscale" is a
  trademark of Tailscale Inc. All names are only mentioned for description.
- The app only connects to your own panel.
- Use at your own risk – especially when switching heating and loads remotely.

---

<p align="center"><strong>CycleMat · Your lights. Your heating. Your panel.</strong></p>
