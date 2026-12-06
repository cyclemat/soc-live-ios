// Einstellungen der App. Adresse und Schalter in UserDefaults, das Zugangspasswort des Panels im Schlüsselbund
// (Keychain) – es verlässt das iPhone nur in Richtung Panel.

import Foundation
import Security

enum Prefs {
    private static let d = UserDefaults.standard

    /// Adresse des Panels (IP oder Name, optional mit :Port), ohne http:// und Pfad
    static var host: String {
        get { d.string(forKey: "host") ?? "" }
        set { d.set(newValue, forKey: "host") }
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

    /// Begrüßungsseite schon gesehen
    static var accepted: Bool {
        get { d.bool(forKey: "accepted") }
        set { d.set(newValue, forKey: "accepted") }
    }

    /// Zugangspasswort des Panels (leer = keins gespeichert)
    static var password: String {
        get { Keychain.read() ?? "" }
        set { newValue.isEmpty ? Keychain.delete() : Keychain.write(newValue) }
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
    private static let account = "panel-password"

    private static var base: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: account]
    }

    static func read() -> String? {
        var q = base
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let data = out as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func write(_ value: String) {
        let data = Data(value.utf8)
        let upd: [String: Any] = [kSecValueData as String: data]
        if SecItemUpdate(base as CFDictionary, upd as CFDictionary) == errSecItemNotFound {
            var add = base
            add[kSecValueData as String] = data
            add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            SecItemAdd(add as CFDictionary, nil)
        }
    }

    static func delete() {
        SecItemDelete(base as CFDictionary)
    }
}
