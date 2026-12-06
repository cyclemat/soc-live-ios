# Putting S.O.C. Live on your iPhone – step by step (no prior knowledge)

This guide puts the **S.O.C. Live** app on your own iPhone or iPad using **Xcode**. You do **not** need a paid Apple
developer account – a normal Apple ID is enough.

**Two ways:**

- **Without a Mac – ready-made app with Sideloadly or AltStore** (Windows PC or Mac): see
  [way B](#way-b-without-a-mac--ready-made-app-with-sideloadly-or-altstore) below.
- **With a Mac and Xcode**, building it yourself: way A, steps 1–7 right here.

> ⚠️ **With a free Apple ID the app runs for 7 days only, on both ways.** After that it won't start and has to be
> re-installed (settings and password are kept). Without this limit only with an Apple developer account
> (99 € / year) via TestFlight.

# Way A: with a Mac and Xcode

> **Beta:** The iPhone app is new and has hardly been tested on real devices. Please report back as an issue at
> [simple-open-camper](https://github.com/cyclemat/simple-open-camper/issues) (with the Xcode error message or a
> screenshot).

## What you need

- A **Mac** with a current macOS (the Xcode from the App Store usually needs a recent macOS; Xcode 16 runs from macOS 14 "Sonoma").
- **Xcode 16 or later** – free in the Mac App Store (large, about 10 GB; the download takes a while).
- Your **iPhone/iPad** with iOS 16 or later and a **USB cable** (needed the first time).
- An **Apple ID** (the one you use for the App Store).

## 1. Download the code

- On this project's GitHub page click **"Code" → "Download ZIP"** at the top.
- Double-click the ZIP file in Finder – you get a folder `soc-live-ios-main`.
- (If you know Git: `git clone https://github.com/cyclemat/soc-live-ios.git`)
- **Tailscale component:** also download **`Soctun.xcframework.zip`** from the latest
  pre-release under **Releases** and unzip it into a folder **`Frameworks`** in the project folder (you then have
  `Frameworks/Soctun.xcframework`). The app doesn't build without it (from 0.2.30).

## 2. Open the project

- Double-click **`SOCLive.xcodeproj`** in the folder. Xcode opens.
- If Xcode asks whether you trust the project: **"Trust and Open"**.
- On the left you see the `SOCLive` folder with the app's files.

## 3. Add your Apple ID to Xcode (once)

- Menu **Xcode → Settings…** → tab **Accounts**.
- Bottom left **"+"** → **Apple ID** → sign in with your Apple ID.
- Close the window.

## 4. Set up signing

- Click the blue project icon **SOCLive** at the top left.
- In the middle under **TARGETS** click **SOCLive**, then the tab **"Signing & Capabilities"** at the top.
- **"Automatically manage signing"** must be ticked.
- For **Team** choose your name with **"(Personal Team)"**.
- **Bundle Identifier** says `de.simpleopencamper.live`. **Append something of your own**, e.g.
  `de.simpleopencamper.live.maik` – every identifier can exist only once at Apple. If a red message "Failed to
  register bundle identifier" appears, the identifier is taken: just use another ending.

## 5. Prepare the iPhone

1. Connect the iPhone to the Mac with the cable and unlock it. If it asks **"Trust This Computer?"** → **Trust** and
   enter your passcode.
2. Switch on **Developer Mode** (needed since iOS 16): iPhone **Settings → Privacy & Security → Developer Mode** → on
   → the iPhone restarts → confirm "Turn On" after the restart.
   If the item doesn't show up, try step 6 once first – it appears afterwards.

## 6. Put the app on the iPhone

- At the top centre of Xcode you see the run destination (e.g. "Any iOS Device" or a simulator). Click it and choose
  **your iPhone**.
- Click the **▶ button** (Run) at the top left. Xcode builds the app (1–2 minutes the first time) and installs it.
- The first time the iPhone says **"Untrusted Developer"**: iPhone **Settings → General → VPN & Device Management** →
  tap your Apple ID → **Trust**. Then press **▶** in Xcode again.
- The **S.O.C. Live** app with the caravan icon is now on your home screen.

## 7. First start

1. Tick "Read and accepted" → **Continue**.
2. Enter the **panel address** (shown on the panel under Settings → Network; on the panel Wi-Fi `192.168.4.1`) →
   **Connect**.
3. iOS asks **"S.O.C. Live would like to find devices on your local network"** → **Allow** (otherwise the app can't
   reach the panel).
4. Enter the panel's **access password** – the app remembers it.
5. **Back to setup:** press the screen with **two fingers for one second**.

**When away:** Tailscale is built into the app (from 0.2.30, the Tailscale app is not needed). In the setup, enable
"Connect via Tailscale", sign in with the same Tailscale account as the panel (wiki page "Tailscale") and let it
search for the panel or enter its 100.x address or tailnet name.

## Good to know

- **7 days:** With a free Apple ID the app runs for 7 days, then it won't start any more. Just connect the iPhone and
  press **▶** in Xcode again – settings and password are kept.
- Without a paid account, at most **3 own apps** can be on a device at the same time.
- With an **Apple developer account (99 € / year)** the app runs for a year and can be shared via **TestFlight** –
  the recipients don't need a Mac.
- **New version:** download the new code (step 1), open it, set team and bundle identifier as in step 4, **▶**.

## If something goes wrong

| Message / problem | Fix |
|---|---|
| "Failed to register bundle identifier" | Change the bundle identifier in step 4 (different ending). |
| "Signing for SOCLive requires a development team" | Choose the team in step 4. |
| "Developer Mode disabled" | Switch on Developer Mode (step 5.2). |
| "Untrusted Developer" / app doesn't start | Settings → General → VPN & Device Management → Trust. |
| Project won't open ("future Xcode project file format") | Xcode too old – update to version 16 or later. |
| "Panel not reachable" | Same Wi-Fi? Local network allowed (iPhone Settings → Privacy & Security → Local Network)? Away: "Connect via Tailscale" on, Tailscale on at the panel? |
| iPhone not in the list | Check the cable, unlock the iPhone, confirm "Trust"; Xcode → Window → Devices and Simulators. |

**Troubleshooting for advanced users:** On the Mac in Safari, **Settings → Advanced** → enable "Show features for web
developers". With the app running: Safari → **Develop → [your iPhone] → page** – shows the console of the live view
(please copy error messages into the issue).

---

# Way B: without a Mac – ready-made app with Sideloadly or AltStore

GitHub builds the ready-made app file (**`.ipa`**). It is **not signed** – **Sideloadly** or **AltStore** does that when
installing, with your own free Apple ID. Both are third-party programs (not from Apple) and run on **Windows and
macOS**.

> ⚠️ **The app runs for 7 days only**, then it won't start any more. Just re-install it – settings and password are
> kept. AltStore can renew it automatically (see below).

**Get the app file:** On this project's GitHub page open the latest version under **"Releases"** on the right and
download **`SOCLive-….ipa`**.

**Prepare the iPhone** (as in way A): connect it with the cable, "Trust This Computer" → **Trust**, and switch on
**Developer Mode** (Settings → Privacy & Security → Developer Mode; may only appear after the first install).

### With Sideloadly (easiest)

1. Download and install Sideloadly from the official site **sideloadly.io**. On Windows it also needs **iTunes and
   iCloud** – Sideloadly's site explains which version (the one from Apple's website, not from the Microsoft Store).
2. Connect and unlock the iPhone. It shows up at the top in Sideloadly.
3. Drag the **`.ipa` file** into the Sideloadly window.
4. Enter your Apple ID under **Apple ID** → **Start**. Enter the password and, if asked, the verification code.
5. On the iPhone: **Settings → General → VPN & Device Management** → your Apple ID → **Trust**.
6. Start **S.O.C. Live** – continue as in step 7 above ("First start").

**After 7 days:** repeat steps 2–4.

### With AltStore (renews automatically)

1. Install **AltServer** from the official site **altstore.io** on the PC or Mac (on Windows also iTunes and iCloud
   from Apple's website).
2. Use AltServer to put **AltStore on the iPhone** (AltServer icon in the taskbar/menu bar → "Install AltStore" →
   choose the iPhone → enter Apple ID) and **trust** it on the iPhone as above.
3. Get the **`.ipa` file** onto the iPhone (e.g. download it in Safari → it ends up in "Files").
4. In **AltStore → "My Apps" → "+"** choose the `.ipa`.
5. **Renewing:** AltStore renews the app by itself as long as the PC/Mac with AltServer running is on the same Wi-Fi
   (AltStore shows the remaining days under "My Apps").

**Tip:** If you don't want to enter your main Apple ID into a third-party program, create a second free Apple ID for
it. With a free Apple ID at most **3 own apps** can be on the device at the same time.
