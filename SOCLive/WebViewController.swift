// S.O.C. Live – die Live-Ansicht des Panels (http://<panel>/live) als App, wie die Android-App.
//
// - Erster Start: Begrüßung (Web/welcome.html), dann Einrichtung (Web/setup.html).
// - Danach direkt http://<adresse>/live. Von unterwegs: Tailscale-App auf dem iPhone, Adresse = 100.x oder Name.
// - Zurück zur Einrichtung: mit zwei Fingern eine Sekunde auf den Bildschirm drücken (oder Knopf auf der Fehlerseite).
// - Anmeldung am Panel: der Editor fragt bei „Bitte anmelden“ zuerst window.SOCApp.password() (still), sonst zeigt er
//   seinen Dialog und meldet das Passwort mit SOCApp.savePassword() zurück. Das Passwort bekommt nur die Seite vom
//   eingestellten Panel.

import UIKit
import WebKit

final class WebViewController: UIViewController {
    static let background = UIColor(red: 7 / 255, green: 11 / 255, blue: 18 / 255, alpha: 1)

    private var web: WKWebView!
    private var lastError = ""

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

        NotificationCenter.default.addObserver(self, selector: #selector(becameActive),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
        applyWindow()
        if Prefs.accepted { openPanel() } else { loadAsset("welcome") }
    }

    @objc private func becameActive() { applyWindow() }

    @objc private func twoFingerPress(_ g: UILongPressGestureRecognizer) {
        if g.state == .began { showSetup() }
    }

    private func applyWindow() {
        UIApplication.shared.isIdleTimerDisabled = Prefs.keepOn
        setNeedsStatusBarAppearanceUpdate()
        setNeedsUpdateOfHomeIndicatorAutoHidden()
    }

    // MARK: - Laden

    private func openPanel() {
        let h = Prefs.host
        if h.isEmpty { showSetup() } else { loadPanel(h) }
    }

    private func loadPanel(_ host: String) {
        guard let url = URL(string: "http://\(host)/live") else { showSetup(); return }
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
    private func installScripts(panel: Bool) {
        let ucc = web.configuration.userContentController
        ucc.removeAllUserScripts()
        let pw = panel ? Prefs.password : ""
        let js = """
        (function(){
          var host = \(jsString(Prefs.host.lowercased())), pw = \(jsString(pw)), cfg = \(configJSON());
          var asset = location.protocol === 'file:';
          var panel = location.protocol === 'http:' && host !== '' &&
            (location.host.toLowerCase() === host || location.host.toLowerCase() + ':80' === host);
          if (!asset && !panel) return;
          function post(fn, a) { try { window.webkit.messageHandlers.soc.postMessage({fn: fn, a: a || []}); } catch (e) {} }
          window.SOCApp = {
            password: function () { return panel ? pw : ''; },
            savePassword: function (p) { if (panel && p) post('savePassword', [String(p)]); },
            config: function () { return asset ? JSON.stringify(cfg) : '{}'; },
            save: function (h, keep, full) { post('save', [String(h || ''), !!keep, !!full]); },
            forgetPassword: function () { post('forgetPassword'); },
            retry: function () { post('retry'); },
            setup: function () { post('setup'); },
            start: function () { post('start'); },
            open: function (u) { post('open', [String(u || '')]); }
          };
        })();
        """
        ucc.addUserScript(WKUserScript(source: js, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        if panel {
            ucc.addUserScript(WKUserScript(source: Self.inject, injectionTime: .atDocumentEnd, forMainFrameOnly: true))
        }
    }

    private func configJSON() -> String {
        let o: [String: Any] = [
            "host": Prefs.host,
            "keep_on": Prefs.keepOn,
            "fullscreen": Prefs.fullscreen,
            "has_pw": !Prefs.password.isEmpty,
            "error": lastError,
            "version": Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "",
        ]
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
        var want = Prefs.host.lowercased()
        if want.hasSuffix(":80") { want = String(want.dropLast(3)) }
        return !want.isEmpty && hostPort(u) == want
    }

    private func openExternal(_ u: URL) {
        guard let s = u.scheme?.lowercased(), ["http", "https", "mailto", "tel"].contains(s) else { return }
        UIApplication.shared.open(u)
    }
}

// MARK: - Brücke (window.SOCApp -> App)

extension WebViewController: WKScriptMessageHandler {
    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.frameInfo.isMainFrame,
              let body = message.body as? [String: Any],
              let fn = body["fn"] as? String else { return }
        let a = body["a"] as? [Any] ?? []
        let origin = message.frameInfo.securityOrigin
        let fromAsset = origin.protocol == "file"
        var fromPanel = false
        if origin.protocol == "http", let u = URL(string: "http://\(origin.host)\(origin.port > 0 ? ":\(origin.port)" : "")/") {
            fromPanel = isPanel(u)
        }

        switch fn {
        case "savePassword":
            if fromPanel, let pw = a.first as? String, !pw.isEmpty { Prefs.password = pw }
        case "save" where fromAsset:
            let h = Prefs.cleanHost(a.first as? String ?? "")
            if h.lowercased() != Prefs.host.lowercased() { Prefs.password = "" }   // anderes Panel: altes Passwort weg
            Prefs.host = h
            Prefs.keepOn = a.count > 1 ? (a[1] as? Bool ?? true) : true
            Prefs.fullscreen = a.count > 2 ? (a[2] as? Bool ?? false) : false
            applyWindow()
            openPanel()
        case "forgetPassword" where fromAsset:
            Prefs.password = ""
        case "retry" where fromAsset:
            openPanel()
        case "setup" where fromAsset:
            showSetup()
        case "start" where fromAsset:
            Prefs.accepted = true
            showSetup()
        case "open" where fromAsset:
            if let s = a.first as? String, s.hasPrefix("https://"), let u = URL(string: s) { openExternal(u) }
        default:
            break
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
        // Alles andere (Wiki, GitHub, Tailscale …) im Browser öffnen
        openExternal(u)
        decisionHandler(.cancel)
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

extension WebViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ g: UIGestureRecognizer,
                           shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
}

/// Kurze Texte der App selbst (Deutsch, sonst Englisch)
private enum L {
    static let de = Locale.preferredLanguages.first?.lowercased().hasPrefix("de") ?? false
    static var cancel: String { de ? "Abbrechen" : "Cancel" }
}

/// WKUserContentController hält seine Empfänger fest – über diesen Umweg ohne Kreis
private final class WeakHandler: NSObject, WKScriptMessageHandler {
    weak var target: WKScriptMessageHandler?
    init(_ t: WKScriptMessageHandler) { target = t }
    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
        target?.userContentController(ucc, didReceive: message)
    }
}
