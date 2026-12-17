// S.O.C. Live – die Live-Ansicht des Panels (http://<panel>/live) als App, wie die Android-App.
//
// - Erster Start: Begrüßung (Web/welcome.html), dann Tailscale-Anmeldung oder Einrichtung (Web/setup.html).
// - Direkt (WLAN): http://<adresse>/live.
// - Über Tailscale (Schalter): eigener Tailscale-Knoten in der App (soctun, Go/tsnet, per gomobile) – keine
//   Tailscale-App, kein VPN. Ein Weiterleiter auf 127.0.0.1:<port> reicht alles ans Panel im Tailnet weiter;
//   Web/ts.html zeigt Anmeldung, Panel-Suche und Verbindungsstand. Nach mehr als einer Minute im Hintergrund wird
//   beim Zurückkommen neu verbunden (iOS hält die App im Hintergrund an).
// - Zurück zur Einrichtung: mit zwei Fingern eine Sekunde auf den Bildschirm drücken (oder Knopf auf der Fehlerseite).
// - Anmeldung am Panel: der Editor fragt bei „Bitte anmelden“ zuerst window.SOCApp.password() (still), sonst zeigt er
//   seinen Dialog und meldet das Passwort mit SOCApp.savePassword() zurück. Das Passwort bekommt nur die Panel-Seite.
// - GPS erneuern (Panel ab 0.2.50, GPS-Quelle „Handy“): Knopf auf der Einrichtung schickt den Standort des iPhones
//   einmal ans Panel (POST /api/gps {"phone":{…}}); eingeschaltet auch still beim Öffnen der Live-Ansicht (höchstens
//   alle 5 min). Nur „Beim Verwenden der App“, nie im Hintergrund.

import UIKit
import WebKit
import CoreLocation
import Soctun

final class WebViewController: UIViewController {
    static let background = UIColor(red: 7 / 255, green: 11 / 255, blue: 18 / 255, alpha: 1)

    private var web: WKWebView!
    private var lastError = ""

    // Tailscale
    private let tsQueue = DispatchQueue(label: "soctun")   // Start/Stopp/Abmelden nacheinander
    private var tsPort = 0
    private var tsStarting = false
    private var tsError = ""
    private var autoLogin = false        // Anmelde-Link einmal von selbst öffnen (nach „Mit Tailscale anmelden“)
    private var pickMode = false         // ts.html: Panel-Liste zeigen, auch wenn schon eins gewählt ist
    private var backgroundSince: Date?

    // GPS erneuern
    private let phoneLoc = PhoneLocation()
    private var gpsLast = Date.distantPast
    private var gpsBusy = false
    private weak var noteVC: UIAlertController?

    // In die Live-Ansicht: Kopfzeile weg (Panel füllt den Bildschirm), Passwort aus dem Anmeldedialog merken
    // (für ältere Firmware, die SOCApp.savePassword noch nicht selbst aufruft). Wie in der Android-App.
    private static let inject =
        "(function(){if(window.__socapp)return;window.__socapp=1;"
        + "var st=document.createElement('style');st.textContent='body.live .top{display:none!important}"
        + "body.live .stage{top:0!important;padding:2px!important}body.live .bezel{padding:0!important;border:0!important;box-shadow:none!important}"
        + ".livehint{display:none!important}';document.head.appendChild(st);"
        + "var of=window.fetch;window.fetch=function(u,o){var p=of.apply(this,arguments);try{"
        + "if(String(u).indexOf('/api/auth')>=0&&o&&o.method==='POST'&&o.body){var b=JSON.parse(o.body);var pw=b.pw||b['new'];"
        + "if(pw)p.then(function(r){if(r.ok&&window.SOCApp)SOCApp.savePassword(pw);});}}catch(e){}return p;};"
        + "setTimeout(function(){window.dispatchEvent(new Event('resize'));},50);})();"

    // Hochkant: Kacheln in Originalgröße untereinander statt winzig verkleinert (Web/portrait.js, wie in der Android-App)
    private static let portrait: String = {
        guard let u = Bundle.main.url(forResource: "portrait", withExtension: "js"),
              let s = try? String(contentsOf: u, encoding: .utf8) else { return "" }
        return s
    }()

    override var prefersStatusBarHidden: Bool { Prefs.fullscreen }
    override var prefersHomeIndicatorAutoHidden: Bool { Prefs.fullscreen }
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Self.background

        let cfg = WKWebViewConfiguration()
        cfg.websiteDataStore = .default()   // Cookies bleiben (Anmeldung am Panel)
        cfg.allowsInlineMediaPlayback = true
        cfg.mediaTypesRequiringUserActionForPlayback = .all
        cfg.userContentController.add(WeakHandler(self), name: "soc")
        cfg.userContentController.addScriptMessageHandler(WeakReplyHandler(self), contentWorld: .page, name: "socr")

        web = WKWebView(frame: .zero, configuration: cfg)
        web.translatesAutoresizingMaskIntoConstraints = false
        web.isOpaque = false
        web.backgroundColor = Self.background
        web.scrollView.backgroundColor = Self.background
        web.allowsBackForwardNavigationGestures = false
        web.navigationDelegate = self
        web.uiDelegate = self
        if #available(iOS 16.4, *) { web.isInspectable = true }   // Fehlersuche mit Safari am Mac (Entwickler-Menü)
        view.addSubview(web)
        // Im sicheren Bereich bleiben (Notch, Dynamic Island, Home-Balken) – der Rand bleibt dunkel
        let g = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            web.leadingAnchor.constraint(equalTo: g.leadingAnchor),
            web.trailingAnchor.constraint(equalTo: g.trailingAnchor),
            web.topAnchor.constraint(equalTo: g.topAnchor),
            web.bottomAnchor.constraint(equalTo: g.bottomAnchor),
        ])

        // Zwei Finger eine Sekunde drücken: Einrichtung
        let lp = UILongPressGestureRecognizer(target: self, action: #selector(twoFingerPress(_:)))
        lp.numberOfTouchesRequired = 2
        lp.minimumPressDuration = 1.0
        lp.delegate = self
        web.addGestureRecognizer(lp)

        let nc = NotificationCenter.default
        nc.addObserver(self, selector: #selector(becameActive), name: UIApplication.didBecomeActiveNotification, object: nil)
        nc.addObserver(self, selector: #selector(enteredBackground), name: UIApplication.didEnterBackgroundNotification, object: nil)
        nc.addObserver(self, selector: #selector(willEnterForeground), name: UIApplication.willEnterForegroundNotification, object: nil)
        applyWindow()
        if Prefs.accepted { openPanel() } else { loadAsset("welcome") }
    }

    @objc private func becameActive() { applyWindow() }

    @objc private func enteredBackground() { backgroundSince = Date() }

    // iOS hält die App im Hintergrund an – danach ist die Tailscale-Verbindung meist weg: neu verbinden
    @objc private func willEnterForeground() {
        defer { backgroundSince = nil }
        guard Prefs.useTs, tsPort != 0, let t = backgroundSince, Date().timeIntervalSince(t) > 60 else { return }
        tsStop()
        openPanel()
    }

    @objc private func twoFingerPress(_ g: UILongPressGestureRecognizer) {
        if g.state == .began { showSetup() }
    }

    private func applyWindow() {
        UIApplication.shared.isIdleTimerDisabled = Prefs.keepOn
        setNeedsStatusBarAppearanceUpdate()
        setNeedsUpdateOfHomeIndicatorAutoHidden()
    }

    // MARK: - Laden

    /// Adresse, unter der die WebView das Panel sieht (direkt bzw. über den Weiterleiter)
    private var viewHost: String {
        Prefs.useTs ? (tsPort != 0 ? "127.0.0.1:\(tsPort)" : "") : Prefs.host
    }

    private func openPanel() {
        if Prefs.useTs {
            tsStart()
            loadAsset("ts")   // Anmeldung, Panel-Suche, dann das Panel
        } else if Prefs.host.isEmpty {
            showSetup()
        } else {
            loadPanel(Prefs.host)
        }
    }

    private func loadViaTs() {
        if tsPort != 0 { loadPanel("127.0.0.1:\(tsPort)") }
    }

    private func loadPanel(_ hostPort: String) {
        guard let url = URL(string: "http://\(hostPort)/live") else { showSetup(); return }
        installScripts(panel: true)
        web.load(URLRequest(url: url))
    }

    private func showSetup() { loadAsset("setup") }

    private func loadAsset(_ name: String) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "html"),
              let dir = Bundle.main.resourceURL else { return }
        installScripts(panel: false)
        web.loadFileURL(url, allowingReadAccessTo: dir)
    }

    /// window.SOCApp für die nächste Seite. Eigene Seiten bekommen die Einstellungen, die Panel-Seite das Passwort –
    /// und nur die (Prüfung der Adresse im Skript und noch einmal hier beim Empfang).
    /// SOCApp.call(fn, …) liefert ein Promise (für Abfragen wie den Tailscale-Stand), alles andere ist „abschicken“.
    private func installScripts(panel: Bool) {
        let ucc = web.configuration.userContentController
        ucc.removeAllUserScripts()
        let pw = panel ? Prefs.password : ""
        let js = """
        (function(){
          var host = \(jsString(viewHost.lowercased())), pw = \(jsString(pw)), cfg = \(configJSON());
          var asset = location.protocol === 'file:';
          var panel = location.protocol === 'http:' && host !== '' &&
            (location.host.toLowerCase() === host || location.host.toLowerCase() + ':80' === host);
          if (!asset && !panel) return;
          function post(fn, a) { try { window.webkit.messageHandlers.soc.postMessage({fn: fn, a: a || []}); } catch (e) {} }
          window.SOCApp = {
            password: function () { return panel ? pw : ''; },
            savePassword: function (p) { if (panel && p) post('savePassword', [String(p)]); },
            config: function () { return asset ? JSON.stringify(cfg) : '{}'; },
            call: function (fn) {
              var a = Array.prototype.slice.call(arguments, 1);
              return window.webkit.messageHandlers.socr.postMessage({fn: fn, a: a});
            },
            save: function (h, keep, full, ts, key) { post('save', [String(h || ''), !!keep, !!full, !!ts, String(key || '')]); },
            forgetPassword: function () { post('forgetPassword'); },
            retry: function () { post('retry'); },
            setup: function () { post('setup'); },
            start: function (mode) { post('start', [String(mode || '')]); },
            open: function (u) { post('open', [String(u || '')]); },
            tsFind: function () { post('tsFind'); },
            tsChoose: function (ip, name) { post('tsChoose', [String(ip || ''), String(name || '')]); },
            tsPick: function () { post('tsPick'); },
            tsConnected: function () { post('tsConnected'); },
            tsLogout: function () { post('tsLogout'); },
            tsRestart: function () { post('tsRestart'); },
            gpsUpdate: function () { post('gpsUpdate'); },
            gpsAuto: function (on) { post('gpsAuto', [!!on]); }
          };
        })();
        """
        ucc.addUserScript(WKUserScript(source: js, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        if panel {
            ucc.addUserScript(WKUserScript(source: Self.inject, injectionTime: .atDocumentEnd, forMainFrameOnly: true))
            ucc.addUserScript(WKUserScript(source: Self.portrait, injectionTime: .atDocumentEnd, forMainFrameOnly: true))
        }
    }

    private func configJSON() -> String {
        let o: [String: Any] = [
            "host": Prefs.host,
            "host_name": Prefs.hostName,
            "keep_on": Prefs.keepOn,
            "fullscreen": Prefs.fullscreen,
            "has_pw": !Prefs.password.isEmpty,
            "ts": Prefs.useTs,
            "has_key": !Prefs.tsKey.isEmpty,
            "ts_known": FileManager.default.fileExists(atPath: (tsDir() as NSString).appendingPathComponent("tailscaled.state")),
            "pick": pickMode,
            "error": lastError,
            "version": Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "",
            "gps_auto": Prefs.gpsAuto,
        ]
        pickMode = false
        guard let d = try? JSONSerialization.data(withJSONObject: o), let s = String(data: d, encoding: .utf8) else { return "{}" }
        return s.replacingOccurrences(of: "</", with: "<\\/")
    }

    private func jsString(_ s: String) -> String {
        guard let d = try? JSONSerialization.data(withJSONObject: [s]), var t = String(data: d, encoding: .utf8) else { return "''" }
        t.removeFirst()
        t.removeLast()
        return t
    }

    /// "host" bzw. "host:port" einer Adresse, klein geschrieben
    private func hostPort(_ u: URL) -> String {
        guard let h = u.host?.lowercased() else { return "" }
        let name = h.contains(":") ? "[\(h)]" : h   // IPv6
        if let p = u.port, p != 80 { return "\(name):\(p)" }
        return name
    }

    private func isPanel(_ u: URL) -> Bool {
        guard u.scheme == "http" else { return false }
        var want = viewHost.lowercased()
        if want.hasSuffix(":80") { want = String(want.dropLast(3)) }
        return !want.isEmpty && hostPort(u) == want
    }

    private func openExternal(_ u: URL) {
        guard let s = u.scheme?.lowercased(), ["http", "https", "mailto", "tel"].contains(s) else { return }
        UIApplication.shared.open(u)
    }

    // MARK: - Tailscale (soctun)

    private func tsDir() -> String {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let d = base.appendingPathComponent("tailscale", isDirectory: true)
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d.path
    }

    private func tsStart() {
        SoctunSetTarget(Prefs.host)
        if tsPort != 0 || tsStarting { return }
        tsStarting = true
        tsError = ""
        let key = Prefs.tsKey, dir = tsDir()
        tsQueue.async {
            var port = 0
            var err: NSError?
            let ok = SoctunStart(dir, "soc-live-ios", key, "", &port, &err)
            DispatchQueue.main.async {
                self.tsStarting = false
                if ok && port != 0 { self.tsPort = port }
                else { self.tsError = err?.localizedDescription ?? "Tailscale startet nicht" }
            }
        }
    }

    private func tsStop() {
        guard tsPort != 0 else { return }
        tsPort = 0
        tsQueue.async { SoctunStop() }
    }

    /// Stand für ts.html (blockiert bis zu 3 s – deshalb nicht im Haupt-Thread)
    private func tsStatusJSON(port: Int, starting: Bool, error: String, target: String) -> String {
        var o: [String: Any] = ["state": "Starting"]
        if port != 0, let d = SoctunStatus().data(using: .utf8),
           let j = (try? JSONSerialization.jsonObject(with: d)) as? [String: Any] { o = j }
        if !error.isEmpty { o["error"] = error }
        o["starting"] = starting
        o["target"] = target
        guard let d = try? JSONSerialization.data(withJSONObject: o), let s = String(data: d, encoding: .utf8) else {
            return "{\"state\":\"Error\"}"
        }
        return s
    }
}

// MARK: - Brücke (window.SOCApp -> App)

extension WebViewController: WKScriptMessageHandler, WKScriptMessageHandlerWithReply {
    private func origin(_ message: WKScriptMessage) -> (asset: Bool, panel: Bool) {
        let o = message.frameInfo.securityOrigin
        var panel = false
        if o.protocol == "http", let u = URL(string: "http://\(o.host)\(o.port > 0 ? ":\(o.port)" : "")/") {
            panel = isPanel(u)
        }
        return (o.protocol == "file", panel)
    }

    // Abschicken (ohne Antwort)
    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.frameInfo.isMainFrame,
              let body = message.body as? [String: Any],
              let fn = body["fn"] as? String else { return }
        let a = body["a"] as? [Any] ?? []
        let (fromAsset, fromPanel) = origin(message)
        func str(_ i: Int) -> String { i < a.count ? (a[i] as? String ?? "") : "" }
        func bool(_ i: Int, _ def: Bool) -> Bool { i < a.count ? (a[i] as? Bool ?? def) : def }

        if fn == "savePassword" {
            if fromPanel, !str(0).isEmpty { Prefs.password = str(0) }
            return
        }
        guard fromAsset else { return }
        switch fn {
        case "save":
            let h = Prefs.cleanHost(str(0))
            if h.lowercased() != Prefs.host.lowercased() { Prefs.password = "" }   // anderes Panel: altes Passwort weg
            Prefs.host = h
            Prefs.keepOn = bool(1, true)
            Prefs.fullscreen = bool(2, false)
            Prefs.useTs = bool(3, false)
            let key = str(4).trimmingCharacters(in: .whitespacesAndNewlines)
            if !key.isEmpty { Prefs.tsKey = key }
            if !Prefs.useTs { tsStop() }
            applyWindow()
            openPanel()
        case "forgetPassword":
            Prefs.password = ""
        case "retry":
            openPanel()
        case "setup":
            showSetup()
        case "start":   // Begrüßung: "ts" = über Tailscale, "wlan" = Adresse von Hand
            Prefs.accepted = true
            Prefs.useTs = str(0) == "ts"
            autoLogin = Prefs.useTs
            if Prefs.useTs { openPanel() } else { showSetup() }
        case "open":
            if str(0).hasPrefix("https://"), let u = URL(string: str(0)) { openExternal(u) }
        case "tsFind":
            if tsPort != 0 { SoctunStartFind() }
        case "tsChoose":
            let h = Prefs.cleanHost(str(0))
            guard !h.isEmpty else { return }
            if h.lowercased() != Prefs.host.lowercased() { Prefs.password = "" }
            Prefs.host = h
            Prefs.hostName = str(1)
            Prefs.useTs = true
            SoctunSetTarget(h)
            loadViaTs()
        case "tsPick":
            Prefs.useTs = true
            tsStart()
            pickMode = true
            loadAsset("ts")
        case "tsConnected":
            loadViaTs()
        case "tsLogout":
            Prefs.tsKey = ""
            tsPort = 0
            let dir = tsDir()
            tsQueue.async { SoctunLogout(dir) }
        case "tsRestart":
            tsStop()
            openPanel()
        case "gpsUpdate":
            gpsUpdate(loud: true)
        case "gpsAuto":
            Prefs.gpsAuto = bool(0, false)
            if Prefs.gpsAuto && !phoneLoc.allowed { gpsUpdate(loud: true) }   // fragt einmal nach der Erlaubnis
        default:
            break
        }
    }

    // Abfragen mit Antwort (SOCApp.call liefert ein Promise) – nur für die eigenen Seiten
    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage,
                               replyHandler: @escaping (Any?, String?) -> Void) {
        guard message.frameInfo.isMainFrame, origin(message).asset,
              let body = message.body as? [String: Any],
              let fn = body["fn"] as? String else { replyHandler(nil, "nicht erlaubt"); return }
        let port = tsPort, starting = tsStarting, error = tsError, target = Prefs.host
        switch fn {
        case "tsStatus":
            DispatchQueue.global(qos: .userInitiated).async {
                let s = self.tsStatusJSON(port: port, starting: starting, error: error, target: target)
                DispatchQueue.main.async { replyHandler(s, nil) }
            }
        case "tsLog":
            replyHandler(SoctunLog(), nil)
        case "tsFindResult":
            replyHandler(port != 0 ? SoctunFindResult() : "{\"running\":true}", nil)
        case "autoLogin":
            let a = autoLogin
            autoLogin = false
            replyHandler(a, nil)
        default:
            replyHandler(nil, "unbekannt")
        }
    }
}

// MARK: - Navigation, Fehler, fremde Links

extension WebViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let u = action.request.url else { decisionHandler(.cancel); return }
        if u.isFileURL || u.scheme == "about" || u.scheme == "blob" || u.scheme == "data" {
            decisionHandler(.allow)
            return
        }
        if action.targetFrame?.isMainFrame == false || isPanel(u) {
            decisionHandler(.allow)
            return
        }
        // Alles andere (Wiki, GitHub, Tailscale-Anmeldung …) im Browser öffnen
        openExternal(u)
        decisionHandler(.cancel)
    }

    // Live-Ansicht geladen: Standort still nachschicken (wenn eingeschaltet, höchstens alle 5 min)
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard let u = webView.url, isPanel(u), Prefs.gpsAuto, Date().timeIntervalSince(gpsLast) > 300 else { return }
        gpsUpdate(loud: false)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        showError(error)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        showError(error)
    }

    private func showError(_ error: Error) {
        let e = error as NSError
        if e.domain == NSURLErrorDomain && e.code == NSURLErrorCancelled { return }
        if e.domain == "WebKitErrorDomain" && e.code == 102 { return }   // Laden durch Richtlinie abgebrochen (externer Link)
        lastError = e.localizedDescription
        loadAsset("error")
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        webView.reload()   // iOS hat die Seite aus dem Speicher geworfen
    }
}

// MARK: - alert/confirm/prompt und neue Fenster

extension WebViewController: WKUIDelegate {
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let u = action.request.url { openExternal(u) }
        return nil
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let ac = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        present(ac, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let ac = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: L.cancel, style: .cancel) { _ in completionHandler(false) })
        ac.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
        present(ac, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
        let ac = UIAlertController(title: nil, message: prompt, preferredStyle: .alert)
        ac.addTextField { $0.text = defaultText }
        ac.addAction(UIAlertAction(title: L.cancel, style: .cancel) { _ in completionHandler(nil) })
        ac.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(ac.textFields?.first?.text) })
        present(ac, animated: true)
    }
}

// MARK: - GPS erneuern (Standort des iPhones ans Panel)

extension WebViewController {
    /// loud = Knopf (fragt nach der Erlaubnis, zeigt das Ergebnis), sonst still beim Öffnen
    fileprivate func gpsUpdate(loud: Bool) {
        guard !gpsBusy else { return }
        gpsBusy = true
        phoneLoc.get(ask: loud) { [weak self] loc, err in
            guard let self = self else { return }
            guard let loc = loc else {
                self.gpsBusy = false
                if loud, let e = err { self.note(e) }
                return
            }
            Task { @MainActor in
                let msg = await self.gpsSend(loc)
                self.gpsBusy = false
                if msg.ok { self.gpsLast = Date() }
                if loud { self.note(msg.text) }
            }
        }
    }

    @MainActor
    private func gpsSend(_ l: CLLocation) async -> (ok: Bool, text: String) {
        let vh = viewHost
        guard !vh.isEmpty, let url = URL(string: "http://\(vh)/api/gps"), let base = URL(string: "http://\(vh)/") else {
            return (false, L.de ? "Kein Panel verbunden." : "No panel connected.")
        }
        var p: [String: Any] = ["lat": l.coordinate.latitude, "lon": l.coordinate.longitude, "t": Int(Date().timeIntervalSince1970)]
        if l.verticalAccuracy >= 0 { p["alt"] = l.altitude }
        if l.horizontalAccuracy >= 0 { p["acc"] = l.horizontalAccuracy }
        guard let body = try? JSONSerialization.data(withJSONObject: ["phone": p]) else { return (false, "JSON") }
        let store = web.configuration.websiteDataStore.httpCookieStore
        do {
            var (code, data) = try await post(url, body, cookies: await cookies(store, for: base))
            if code == 401, await login(base, store) {
                (code, data) = try await post(url, body, cookies: await cookies(store, for: base))
            }
            let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
            if code == 200, obj?["phone"] as? Bool == true {
                let acc = l.horizontalAccuracy >= 0 ? " (± \(Int(l.horizontalAccuracy.rounded())) m)" : ""
                return (true, (L.de ? "Standort ans Panel geschickt" : "Location sent to the panel") + acc)
            }
            if let e = obj?["error"] as? String, !e.isEmpty { return (false, e) }
            if code == 200 || code == 404 {
                return (false, L.de ? "Das Panel kennt das noch nicht – bitte Firmware aktualisieren (ab 0.2.50)."
                                    : "The panel does not support this yet – please update the firmware (0.2.50 or later).")
            }
            if code == 401 {
                return (false, L.de ? "Anmeldung am Panel fehlt – einmal die Live-Ansicht öffnen und das Passwort eingeben."
                                    : "Not signed in to the panel – open the live view once and enter the password.")
            }
            return (false, (L.de ? "Fehler " : "Error ") + String(code))
        } catch {
            return (false, L.de ? "Panel nicht erreichbar." : "Panel not reachable.")
        }
    }

    private func cookies(_ store: WKHTTPCookieStore, for base: URL) async -> [HTTPCookie] {
        let all: [HTTPCookie] = await withCheckedContinuation { c in store.getAllCookies { c.resume(returning: $0) } }
        let host = base.host?.lowercased() ?? ""
        return all.filter { ck in
            let d = ck.domain.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: "."))
            return host == d || host.hasSuffix("." + d)
        }
    }

    private func post(_ url: URL, _ body: Data, cookies: [HTTPCookie]) async throws -> (Int, Data) {
        var r = URLRequest(url: url, timeoutInterval: 8)
        r.httpMethod = "POST"
        r.httpBody = body
        r.setValue("application/json", forHTTPHeaderField: "Content-Type")
        r.httpShouldHandleCookies = false
        for (k, v) in HTTPCookie.requestHeaderFields(with: cookies) { r.setValue(v, forHTTPHeaderField: k) }
        let (data, resp) = try await URLSession.shared.data(for: r)
        return ((resp as? HTTPURLResponse)?.statusCode ?? 0, data)
    }

    /// Mit dem gespeicherten Passwort anmelden; das Cookie kommt auch in die WebView
    private func login(_ base: URL, _ store: WKHTTPCookieStore) async -> Bool {
        let pw = Prefs.password
        guard !pw.isEmpty, let url = URL(string: "api/auth", relativeTo: base),
              let body = try? JSONSerialization.data(withJSONObject: ["pw": pw]) else { return false }
        var r = URLRequest(url: url, timeoutInterval: 8)
        r.httpMethod = "POST"
        r.httpBody = body
        r.setValue("application/json", forHTTPHeaderField: "Content-Type")
        r.httpShouldHandleCookies = false
        guard let res = try? await URLSession.shared.data(for: r), let h = res.1 as? HTTPURLResponse, h.statusCode == 200,
              let sc = h.value(forHTTPHeaderField: "Set-Cookie") else { return false }
        let cks = HTTPCookie.cookies(withResponseHeaderFields: ["Set-Cookie": sc], for: base)
        for ck in cks { await withCheckedContinuation { c in store.setCookie(ck) { c.resume() } } }
        return !cks.isEmpty
    }

    /// Kurzer Hinweis, verschwindet von selbst
    fileprivate func note(_ s: String) {
        noteVC?.dismiss(animated: false)
        guard presentedViewController == nil else { return }
        let ac = UIAlertController(title: nil, message: s, preferredStyle: .alert)
        noteVC = ac
        present(ac, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak ac] in ac?.dismiss(animated: true) }
    }
}

/// Standort einmal holen (nur „Beim Verwenden der App“)
final class PhoneLocation: NSObject, CLLocationManagerDelegate {
    private let lm = CLLocationManager()
    private var done: ((CLLocation?, String?) -> Void)?

    override init() {
        super.init()
        lm.delegate = self
        lm.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    var allowed: Bool { lm.authorizationStatus == .authorizedWhenInUse || lm.authorizationStatus == .authorizedAlways }

    private var denied: String {
        L.de ? "Standort für S.O.C. Live ist nicht erlaubt (Einstellungen → S.O.C. Live → Standort)."
             : "Location is not allowed for S.O.C. Live (Settings → S.O.C. Live → Location)."
    }

    /// ask = Erlaubnis fragen, falls noch nicht entschieden
    func get(ask: Bool, _ cb: @escaping (CLLocation?, String?) -> Void) {
        guard done == nil else { return }
        switch lm.authorizationStatus {
        case .notDetermined:
            guard ask else { cb(nil, nil); return }
            done = cb
            lm.requestWhenInUseAuthorization()   // weiter in locationManagerDidChangeAuthorization
        case .denied, .restricted:
            cb(nil, denied)
        default:
            if let l = lm.location, -l.timestamp.timeIntervalSinceNow < 120 { cb(l, nil); return }
            done = cb
            lm.requestLocation()
        }
    }

    func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
        guard done != nil else { return }
        switch m.authorizationStatus {
        case .notDetermined: return
        case .authorizedWhenInUse, .authorizedAlways: m.requestLocation()
        default: finish(nil, denied)
        }
    }

    func locationManager(_ m: CLLocationManager, didUpdateLocations locs: [CLLocation]) { finish(locs.last, nil) }

    func locationManager(_ m: CLLocationManager, didFailWithError error: Error) {
        let l = m.location
        finish(l, l == nil ? (L.de ? "Kein Standort – sind die Ortungsdienste eingeschaltet?" : "No location – are location services turned on?") : nil)
    }

    private func finish(_ l: CLLocation?, _ e: String?) {
        let cb = done
        done = nil
        DispatchQueue.main.async { cb?(l, e) }
    }
}

extension WebViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ g: UIGestureRecognizer,
                           shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
}

/// Kurze Texte der App selbst (Deutsch, sonst Englisch)
private enum L {
    static let de = Locale.preferredLanguages.first?.lowercased().hasPrefix("de") ?? false
    static var cancel: String { de ? "Abbrechen" : "Cancel" }
}

/// WKUserContentController hält seine Empfänger fest – über diese Umwege ohne Kreis
private final class WeakHandler: NSObject, WKScriptMessageHandler {
    weak var target: WKScriptMessageHandler?
    init(_ t: WKScriptMessageHandler) { target = t }
    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
        target?.userContentController(ucc, didReceive: message)
    }
}

private final class WeakReplyHandler: NSObject, WKScriptMessageHandlerWithReply {
    weak var target: WKScriptMessageHandlerWithReply?
    init(_ t: WKScriptMessageHandlerWithReply) { target = t }
    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage,
                               replyHandler: @escaping (Any?, String?) -> Void) {
        if let t = target { t.userContentController(ucc, didReceive: message, replyHandler: replyHandler) }
        else { replyHandler(nil, "weg") }
    }
}
