// Einstellungen der App. Adresse und Schalter in UserDefaults, Zugangspasswort des Panels und Tailscale-Auth-Key im
// Schlüsselbund (Keychain) – sie verlassen das iPhone nur in Richtung Panel bzw. Tailscale.

import Foundation
import Security

enum Prefs {
    private static let d = UserDefaults.standard

    /// Adresse des Panels (IP, Name oder Tailnet-Adresse, optional mit :Port), ohne http:// und Pfad
    static var host: String {
        get { d.string(forKey: "host") ?? "" }
        set { d.set(newValue, forKey: "host") }
    }

    /// Name des Panels im Tailnet (nur zur Anzeige)
    static var hostName: String {
        get { d.string(forKey: "host_name") ?? "" }
        set { d.set(newValue, forKey: "host_name") }
    }

    /// Über das eingebaute Tailscale verbinden
    static var useTs: Bool {
        get { d.bool(forKey: "ts") }
        set { d.set(newValue, forKey: "ts") }
    }

    /// Bildschirm anlassen, solange die App vorne ist (ab Werk an)
    static var keepOn: Bool {
        get { d.object(forKey: "keep_on") as? Bool ?? true }
        set { d.set(newValue, forKey: "keep_on") }
    }

    /// Statusleiste ausblenden
    static var fullscreen: Bool {
        get { d.bool(forKey: "fullscreen") }
        set { d.set(newValue, forKey: "fullscreen") }
    }

    /// GPS erneuern: Standort beim Öffnen der Live-Ansicht still ans Panel schicken
    static var gpsAuto: Bool {
        get { d.bool(forKey: "gps_auto") }
        set { d.set(newValue, forKey: "gps_auto") }
    }

    /// Begrüßungsseite schon gesehen
    static var accepted: Bool {
        get { d.bool(forKey: "accepted") }
        set { d.set(newValue, forKey: "accepted") }
    }

    /// Zugangspasswort des Panels (leer = keins gespeichert)
    static var password: String {
        get { Keychain.read("panel-password") ?? "" }
        set { newValue.isEmpty ? Keychain.delete("panel-password") : Keychain.write("panel-password", newValue) }
    }

    /// Tailscale-Auth-Key (leer = Anmeldung per Link)
    static var tsKey: String {
        get { Keychain.read("ts-key") ?? "" }
        set { newValue.isEmpty ? Keychain.delete("ts-key") : Keychain.write("ts-key", newValue) }
    }

    /// Eingabe säubern: "http://192.168.4.1/live" -> "192.168.4.1"
    static func cleanHost(_ raw: String) -> String {
        var h = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if h.lowercased().hasPrefix("http://") { h = String(h.dropFirst(7)) }
        else if h.lowercased().hasPrefix("https://") { h = String(h.dropFirst(8)) }
        if let slash = h.firstIndex(of: "/") { h = String(h[..<slash]) }
        let ok = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.:-[]")
        return String(h.unicodeScalars.filter { ok.contains($0) })
    }
}

private enum Keychain {
    private static let service = "de.simpleopencamper.live"

    private static func base(_ account: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: account]
    }

    static func read(_ account: String) -> String? {
        var q = base(account)
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let data = out as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func write(_ account: String, _ value: String) {
        let data = Data(value.utf8)
        let upd: [String: Any] = [kSecValueData as String: data]
        if SecItemUpdate(base(account) as CFDictionary, upd as CFDictionary) == errSecItemNotFound {
            var add = base(account)
            add[kSecValueData as String] = data
            add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            SecItemAdd(add as CFDictionary, nil)
        }
    }

    static func delete(_ account: String) {
        SecItemDelete(base(account) as CFDictionary)
    }
}
